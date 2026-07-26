import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  HEAT_LOSS_SOURCE,
  HEAT_LOSS_SOURCE_STATUS,
  findHeatLossMaterial,
  getHeatLossMaterials
} from './HeatLossData';
import {
  HeatLossInput,
  HeatLossMaterial,
  HeatLossOutput
} from './HeatLossTypes';

export function defaultInput(): HeatLossInput {
  const material = getHeatLossMaterials()[0];
  return {
    innerTemperature: 150,
    ambientTemperature: 25,
    thermalConductivity: material.thermalConductivity,
    insulationThickness: 0.05,
    outerConvectionCoefficient: 10,
    area: 10,
    materialId: material.id
  };
}

export function getMaterialPresets(): HeatLossMaterial[] {
  return getHeatLossMaterials();
}

export function inputFromMaterial(material: HeatLossMaterial): HeatLossInput {
  return {
    innerTemperature: 150,
    ambientTemperature: 25,
    thermalConductivity: material.thermalConductivity,
    insulationThickness: 0.05,
    outerConvectionCoefficient: 10,
    area: 10,
    materialId: material.id
  };
}

export function validate(input: HeatLossInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  validateFinite(input.innerTemperature, 'innerTemperature', '介质温度必须是有效数字', errors);
  validateFinite(input.ambientTemperature, 'ambientTemperature', '环境温度必须是有效数字', errors);
  validatePositive(input.thermalConductivity, 'thermalConductivity', '保温材料导热系数 k 应大于 0 W/(m*K)', errors);
  validatePositive(input.insulationThickness, 'insulationThickness', '保温厚度 delta 应大于 0 m', errors);
  validatePositive(input.outerConvectionCoefficient, 'outerConvectionCoefficient', '外表面对流系数 h 应大于 0 W/(m2*K)', errors);
  validatePositive(input.area, 'area', '传热面积 A 应大于 0 m2', errors);
  if (Number.isFinite(input.innerTemperature) && Number.isFinite(input.ambientTemperature) && input.innerTemperature <= input.ambientTemperature) {
    errors.push({ field: 'innerTemperature', code: 'INNER_NOT_HOTTER_THAN_AMBIENT', message: '热损失计算要求介质温度高于环境温度' });
  }
  return { valid: errors.length === 0, errors };
}

export function calculate(input: HeatLossInput): CalcResult<HeatLossInput, HeatLossOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const temperatureDifference = input.innerTemperature - input.ambientTemperature;
  const conductionResistance = input.insulationThickness / input.thermalConductivity;
  const convectionResistance = 1 / input.outerConvectionCoefficient;
  const totalResistance = conductionResistance + convectionResistance;
  const heatFlux = temperatureDifference / totalResistance;
  const heatLoss = heatFlux * input.area;
  const heatLossKw = heatLoss / 1000;
  const surfaceTemperature = input.ambientTemperature + heatFlux / input.outerConvectionCoefficient;
  const material = findHeatLossMaterial(input.materialId);
  const materialName = material ? material.name : '自定义材料';

  return {
    toolId: 'heat-loss',
    title: '热损失计算',
    inputs: input,
    normalizedInputs: [
      { key: 'material', value: materialName },
      { key: 'innerTemperature', value: `${formatValue(input.innerTemperature, 2)} degC` },
      { key: 'ambientTemperature', value: `${formatValue(input.ambientTemperature, 2)} degC` },
      { key: 'thermalConductivity', value: `${formatValue(input.thermalConductivity, 4)} W/(m*K)` },
      { key: 'insulationThickness', value: `${formatValue(input.insulationThickness, 4)} m` },
      { key: 'outerConvectionCoefficient', value: `${formatValue(input.outerConvectionCoefficient, 3)} W/(m2*K)` },
      { key: 'area', value: `${formatValue(input.area, 3)} m2` }
    ],
    assumptions: [
      '单层平壁稳态热损失估算。',
      '外表面对流按输入 h 处理；若辐射已折算进等效 h，可在 h 中体现。',
      '未使用圆筒径向导热、多层保温、保护层、热桥、接触热阻或温度相关导热系数模型。',
      `sourceStatus=${HEAT_LOSS_SOURCE_STATUS}`
    ],
    formulaTrace: [
      `dT=T_inner-T_ambient=${formatValue(input.innerTemperature, 3)}-${formatValue(input.ambientTemperature, 3)}=${formatValue(temperatureDifference, 3)} K`,
      `R_cond=delta/k=${formatValue(input.insulationThickness, 5)}/${formatValue(input.thermalConductivity, 4)}=${formatValue(conductionResistance, 6)} m2*K/W`,
      `R_conv=1/h=${formatValue(convectionResistance, 6)} m2*K/W`,
      `R_total=R_cond+R_conv=${formatValue(totalResistance, 6)} m2*K/W`,
      `q=dT/R_total=${formatValue(temperatureDifference, 3)}/${formatValue(totalResistance, 6)}=${formatValue(heatFlux, 3)} W/m2`,
      `Q=q*A=${formatValue(heatFlux, 3)}*${formatValue(input.area, 3)}=${formatValue(heatLoss, 3)} W`,
      `T_surface=T_ambient+q/h=${formatValue(input.ambientTemperature, 3)}+${formatValue(heatFlux, 3)}/${formatValue(input.outerConvectionCoefficient, 3)}=${formatValue(surfaceTemperature, 2)} degC`
    ],
    outputs: {
      heatLoss,
      heatLossKw,
      heatFlux,
      surfaceTemperature,
      temperatureDifference,
      conductionResistance,
      convectionResistance,
      totalResistance,
      materialName,
      sourceStatus: HEAT_LOSS_SOURCE_STATUS
    },
    warnings: buildWarnings(input, heatFlux, heatLoss, surfaceTemperature, material),
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<HeatLossInput, HeatLossOutput>): FormattedResult {
  return {
    primary: {
      label: '总热损失 Q',
      value: formatValue(result.outputs.heatLoss, 0),
      unit: 'W',
      statusText: '平壁稳态估算'
    },
    secondary: [
      { label: '总热损失', value: formatValue(result.outputs.heatLossKw, 3), unit: 'kW' },
      { label: '热流密度 q', value: formatValue(result.outputs.heatFlux, 1), unit: 'W/m2' },
      { label: '外表面温度', value: formatValue(result.outputs.surfaceTemperature, 1), unit: 'degC' },
      { label: '总热阻', value: formatValue(result.outputs.totalResistance, 6), unit: 'm2*K/W' },
      { label: '材料', value: result.outputs.materialName, unit: '' }
    ],
    trace: result.formulaTrace,
    source: `${HEAT_LOSS_SOURCE}; status=${result.outputs.sourceStatus}`
  };
}

export function formatInputSummary(input: HeatLossInput): string {
  return `k=${formatValue(input.thermalConductivity, 4)} W/(m*K), delta=${formatValue(input.insulationThickness, 3)} m, T=${formatValue(input.innerTemperature, 1)}->${formatValue(input.ambientTemperature, 1)} degC, A=${formatValue(input.area, 2)} m2`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? (fixed.replace(/0+$/, '').replace(/\.$/, '') || '0') : fixed;
}

function buildWarnings(
  input: HeatLossInput,
  heatFlux: number,
  heatLoss: number,
  surfaceTemperature: number,
  material: HeatLossMaterial | undefined
): CalcWarning[] {
  const warnings: CalcWarning[] = [
    {
      level: 'info',
      code: 'PLANE_WALL_APPROXIMATION',
      message: '本工具按单层平壁热阻估算热损失；管道圆筒、球壳、多层保温、金属保护层和热桥需使用专用模型复核。'
    },
    {
      level: 'info',
      code: 'RADIATION_NOT_SEPARATE',
      message: '辐射换热未单独求解；若表面温度较高，应将辐射折算进等效外表面 h 或使用辐射模型复核。'
    }
  ];
  if (surfaceTemperature > 60) {
    warnings.push({
      level: 'warning',
      code: 'HOT_SURFACE_TEMPERATURE',
      message: `外表面温度约 ${formatValue(surfaceTemperature, 1)} degC，可能超过防烫或人员接触要求。`
    });
  }
  if (heatFlux > 1000) {
    warnings.push({
      level: 'warning',
      code: 'HIGH_HEAT_FLUX',
      message: `热流密度 ${formatValue(heatFlux, 0)} W/m2 较高，请复核厚度、导热系数、面积和外表面对流条件。`
    });
  }
  if (heatLoss > 50000) {
    warnings.push({
      level: 'warning',
      code: 'LARGE_HEAT_LOSS',
      message: `总热损失 ${formatValue(heatLoss / 1000, 1)} kW 较大，请复核面积单位和保温结构。`
    });
  }
  if (material !== undefined) {
    if (input.innerTemperature > material.maxTemperature) {
      warnings.push({
        level: 'warning',
        code: 'MATERIAL_TEMPERATURE_LIMIT',
        message: `${material.name} 参考最高使用温度约 ${formatValue(material.maxTemperature, 0)} degC，当前介质温度 ${formatValue(input.innerTemperature, 1)} degC 可能超限。`
      });
    } else {
      warnings.push({
        level: 'info',
        code: 'MATERIAL_K_PRESET',
        message: `${material.name} k=${formatValue(material.thermalConductivity, 4)} W/(m*K) 为参考值；正式设计应按平均温度和产品牌号取值。`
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

function validateFinite(value: number | undefined, field: string, message: string, errors: ValidationIssue[]): void {
  if (value === undefined || !Number.isFinite(value)) {
    errors.push({ field, code: 'INVALID_NUMBER', message });
  }
}
