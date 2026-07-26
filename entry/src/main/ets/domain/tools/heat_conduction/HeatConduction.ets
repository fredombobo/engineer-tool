import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  HEAT_CONDUCTION_SOURCE,
  HEAT_CONDUCTION_SOURCE_STATUS,
  findHeatConductionMaterial,
  getHeatConductionMaterials
} from './HeatConductionData';
import {
  HeatConductionInput,
  HeatConductionMaterial,
  HeatConductionOutput
} from './HeatConductionTypes';

export function defaultInput(): HeatConductionInput {
  const preset = getHeatConductionMaterials()[0];
  return {
    thermalConductivity: preset.thermalConductivity,
    area: 2,
    temperatureDifference: 100,
    thickness: 0.01,
    meanTemperature: 20,
    materialId: preset.id
  };
}

export function getMaterialPresets(): HeatConductionMaterial[] {
  return getHeatConductionMaterials();
}

export function inputFromMaterial(preset: HeatConductionMaterial): HeatConductionInput {
  return {
    thermalConductivity: preset.thermalConductivity,
    area: 2,
    temperatureDifference: 100,
    thickness: 0.01,
    meanTemperature: 20,
    materialId: preset.id
  };
}

export function validate(input: HeatConductionInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  validatePositive(input.thermalConductivity, 'thermalConductivity', '导热系数 k 应大于 0 W/(m*K)', errors);
  validatePositive(input.area, 'area', '传热面积 A 应大于 0 m2', errors);
  if (!Number.isFinite(input.temperatureDifference)) {
    errors.push({ field: 'temperatureDifference', code: 'INVALID_TEMPERATURE_DIFFERENCE', message: '温差 dT 必须是有效数字' });
  }
  validatePositive(input.thickness, 'thickness', '壁面厚度 delta 应大于 0 m', errors);
  if (!Number.isFinite(input.meanTemperature) || input.meanTemperature < -273.15) {
    errors.push({ field: 'meanTemperature', code: 'INVALID_MEAN_TEMPERATURE', message: '材料平均温度应为不低于 -273.15 degC 的有效数字' });
  }
  const material = findHeatConductionMaterial(input.materialId);
  if (input.materialId !== undefined && material === undefined) {
    errors.push({ field: 'materialId', code: 'UNKNOWN_MATERIAL', message: '请选择已知材料或使用自定义导热系数' });
  } else if (material !== undefined && Math.abs(input.thermalConductivity - material.thermalConductivity) > 0.0000001) {
    errors.push({ field: 'thermalConductivity', code: 'MATERIAL_PROPERTY_MISMATCH', message: '手工修改 k 后应切换为自定义材料，避免预设身份与物性不一致' });
  }
  return { valid: errors.length === 0, errors };
}

export function calculate(input: HeatConductionInput): CalcResult<HeatConductionInput, HeatConductionOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const thermalResistance = input.thickness / (input.thermalConductivity * input.area);
  const conductance = 1 / thermalResistance;
  const heatFlow = input.thermalConductivity * input.area * input.temperatureDifference / input.thickness;
  const heatFlux = heatFlow / input.area;
  const material = findHeatConductionMaterial(input.materialId);
  const materialName = material ? material.name : '自定义材料';
  const directionLabel = input.temperatureDifference > 0 ? '沿定义正方向' :
    input.temperatureDifference < 0 ? '沿定义反方向' : '无净导热';

  return {
    toolId: 'heat-conduction',
    title: '热传导计算',
    inputs: input,
    normalizedInputs: [
      { key: 'material', value: materialName },
      { key: 'thermalConductivity', value: `${formatValue(input.thermalConductivity, 4)} W/(m*K)` },
      { key: 'area', value: `${formatValue(input.area, 4)} m2` },
      { key: 'temperatureDifference', value: `${formatValue(input.temperatureDifference, 4)} K` },
      { key: 'thickness', value: `${formatValue(input.thickness, 5)} m` },
      { key: 'meanTemperature', value: `${formatValue(input.meanTemperature, 2)} degC` }
    ],
    assumptions: [
      '一维稳态平壁导热。',
      '材料均匀各向同性，导热系数不随温度变化。',
      '未计入多层墙体、圆筒/球壳几何、接触热阻、污垢热阻、边界对流和辐射。',
      `sourceStatus=${HEAT_CONDUCTION_SOURCE_STATUS}`
    ],
    formulaTrace: [
      `R=delta/(k*A)=${formatValue(input.thickness, 5)}/(${formatValue(input.thermalConductivity, 4)}*${formatValue(input.area, 4)})=${formatValue(thermalResistance, 8)} K/W`,
      `Q=k*A*dT/delta=${formatValue(input.thermalConductivity, 4)}*${formatValue(input.area, 4)}*${formatValue(input.temperatureDifference, 4)}/${formatValue(input.thickness, 5)}=${formatValue(heatFlow, 3)} W`,
      `q=Q/A=${formatValue(heatFlow, 3)}/${formatValue(input.area, 4)}=${formatValue(heatFlux, 3)} W/m2`,
      `UA=1/R=${formatValue(conductance, 3)} W/K`
    ],
    outputs: {
      heatFlow,
      heatFlux,
      thermalResistance,
      conductance,
      materialName,
      directionLabel,
      sourceStatus: HEAT_CONDUCTION_SOURCE_STATUS
    },
    warnings: buildWarnings(input, heatFlux, material),
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<HeatConductionInput, HeatConductionOutput>): FormattedResult {
  return {
    primary: {
      label: '热流量 Q',
      value: formatValue(result.outputs.heatFlow, 2),
      unit: 'W',
      statusText: 'Fourier 一维导热'
    },
    secondary: [
      { label: '热流密度 q', value: formatValue(result.outputs.heatFlux, 2), unit: 'W/m2' },
      { label: '导热热阻 R', value: formatValue(result.outputs.thermalResistance, 8), unit: 'K/W' },
      { label: '导热导纳 UA', value: formatValue(result.outputs.conductance, 2), unit: 'W/K' },
      { label: '材料', value: result.outputs.materialName, unit: '' },
      { label: '热流方向', value: result.outputs.directionLabel, unit: '' }
    ],
    trace: result.formulaTrace,
    source: `${HEAT_CONDUCTION_SOURCE}; status=${result.outputs.sourceStatus}`
  };
}

export function formatInputSummary(input: HeatConductionInput): string {
  return `k=${formatValue(input.thermalConductivity, 4)} W/(m*K), A=${formatValue(input.area, 3)} m2, dT=${formatValue(input.temperatureDifference, 3)} K, delta=${formatValue(input.thickness, 4)} m`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? (fixed.replace(/0+$/, '').replace(/\.$/, '') || '0') : fixed;
}

function buildWarnings(input: HeatConductionInput, heatFlux: number, material: HeatConductionMaterial | undefined): CalcWarning[] {
  const warnings: CalcWarning[] = [
    {
      level: 'info',
      code: 'ONE_DIMENSION_STEADY_ASSUMPTION',
      message: '结果基于一维稳态平壁导热；复杂设备保温、管道、球壳或多层结构需要专用模型。'
    }
  ];
  if (input.temperatureDifference < 0) {
    warnings.push({
      level: 'info',
      code: 'NEGATIVE_TEMPERATURE_DIFFERENCE',
      message: '温差为负表示热流方向与默认正方向相反，热流量输出保留符号。'
    });
  }
  if (input.temperatureDifference === 0) {
    warnings.push({
      level: 'info',
      code: 'ZERO_HEAT_FLOW',
      message: '温差为 0，当前模型下净导热量与热流密度均为 0。'
    });
  }
  if (Math.abs(heatFlux) > 20000) {
    warnings.push({
      level: 'warning',
      code: 'HIGH_HEAT_FLUX',
      message: `热流密度 |q|=${formatValue(Math.abs(heatFlux), 0)} W/m2 较高，请复核温差、厚度、单位和边界散热条件。`
    });
  }
  if (material !== undefined) {
    warnings.push({
      level: 'info',
      code: 'MATERIAL_K_PRESET',
      message: `${material.name} k=${formatValue(material.thermalConductivity, 4)} W/(m*K) 为参考预设；正式设计应按材料牌号和平均温度取值。`
    });
    if (input.meanTemperature > material.maxTemperature) {
      warnings.push({
        level: 'danger',
        code: 'MATERIAL_TEMPERATURE_EXCEEDED',
        message: `${material.name} 平均温度 ${formatValue(input.meanTemperature, 1)} degC 超过预设参考上限 ${formatValue(material.maxTemperature, 1)} degC，预设 k 不可直接使用。`
      });
    }
  }
  return warnings;
}

function validatePositive(value: number | undefined, field: string, message: string, errors: ValidationIssue[]): void {
  if (value === undefined || !Number.isFinite(value) || value <= 0) {
    errors.push({ field, code: 'INVALID_POSITIVE_NUMBER', message });
  }
}
