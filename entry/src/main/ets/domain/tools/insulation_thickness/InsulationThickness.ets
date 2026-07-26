import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  INSULATION_THICKNESS_SOURCE,
  INSULATION_THICKNESS_SOURCE_STATUS,
  findInsulationMaterial,
  getInsulationMaterials
} from './InsulationThicknessData';
import {
  InsulationMaterial,
  InsulationThicknessInput,
  InsulationThicknessOutput
} from './InsulationThicknessTypes';

export function defaultInput(): InsulationThicknessInput {
  const material = getInsulationMaterials()[0];
  return {
    thermalConductivity: material.thermalConductivity,
    innerTemperature: 150,
    ambientTemperature: 25,
    outerConvectionCoefficient: 10,
    maxHeatLoss: 100,
    pipeOuterDiameter: 100,
    materialId: material.id
  };
}

export function getMaterialPresets(): InsulationMaterial[] {
  return getInsulationMaterials();
}

export function inputFromMaterial(material: InsulationMaterial): InsulationThicknessInput {
  return {
    thermalConductivity: material.thermalConductivity,
    innerTemperature: 150,
    ambientTemperature: 25,
    outerConvectionCoefficient: 10,
    maxHeatLoss: 100,
    pipeOuterDiameter: 100,
    materialId: material.id
  };
}

export function validate(input: InsulationThicknessInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  validatePositive(input.thermalConductivity, 'thermalConductivity', '保温材料导热系数 k 应大于 0 W/(m*K)', errors);
  validateFinite(input.innerTemperature, 'innerTemperature', '介质温度必须是有效数字', errors);
  validateFinite(input.ambientTemperature, 'ambientTemperature', '环境温度必须是有效数字', errors);
  validatePositive(input.outerConvectionCoefficient, 'outerConvectionCoefficient', '外表面对流系数 h 应大于 0 W/(m2*K)', errors);
  validatePositive(input.maxHeatLoss, 'maxHeatLoss', '最大允许热损失 qmax 应大于 0 W/m2', errors);
  if (input.pipeOuterDiameter !== undefined) {
    validatePositive(input.pipeOuterDiameter, 'pipeOuterDiameter', '管道外径 D 应大于 0 mm', errors);
  }
  if (Number.isFinite(input.innerTemperature) && Number.isFinite(input.ambientTemperature) && input.innerTemperature <= input.ambientTemperature) {
    errors.push({ field: 'innerTemperature', code: 'INNER_NOT_HOTTER_THAN_AMBIENT', message: '保温厚度计算要求介质温度高于环境温度' });
  }
  return { valid: errors.length === 0, errors };
}

export function calculate(input: InsulationThicknessInput): CalcResult<InsulationThicknessInput, InsulationThicknessOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const temperatureDifference = input.innerTemperature - input.ambientTemperature;
  const requiredTotalResistance = temperatureDifference / input.maxHeatLoss;
  const convectionResistance = 1 / input.outerConvectionCoefficient;
  const rawInsulationResistance = requiredTotalResistance - convectionResistance;
  const insulationResistance = Math.max(0, rawInsulationResistance);
  const thicknessM = input.thermalConductivity * insulationResistance;
  const thicknessMm = thicknessM * 1000;
  const totalThermalResistance = insulationResistance + convectionResistance;
  const actualHeatLoss = temperatureDifference / totalThermalResistance;
  const surfaceTemperature = input.ambientTemperature + actualHeatLoss / input.outerConvectionCoefficient;
  const material = findInsulationMaterial(input.materialId);
  const materialName = material ? material.name : '自定义材料';

  return {
    toolId: 'insulation-thickness',
    title: '保温层厚度',
    inputs: input,
    normalizedInputs: [
      { key: 'material', value: materialName },
      { key: 'thermalConductivity', value: `${formatValue(input.thermalConductivity, 4)} W/(m*K)` },
      { key: 'innerTemperature', value: `${formatValue(input.innerTemperature, 2)} degC` },
      { key: 'ambientTemperature', value: `${formatValue(input.ambientTemperature, 2)} degC` },
      { key: 'outerConvectionCoefficient', value: `${formatValue(input.outerConvectionCoefficient, 3)} W/(m2*K)` },
      { key: 'maxHeatLoss', value: `${formatValue(input.maxHeatLoss, 3)} W/m2` },
      { key: 'pipeOuterDiameter', value: input.pipeOuterDiameter !== undefined ? `${formatValue(input.pipeOuterDiameter, 2)} mm` : 'not used' }
    ],
    assumptions: [
      '单层平壁保温厚度估算。',
      '外表面对流热阻已按 h 输入；辐射换热未单独求解，需折算进等效 h 或后续复核。',
      '若用于管道，当前 V1 仍采用平壁近似，未使用圆筒径向导热公式。',
      `sourceStatus=${INSULATION_THICKNESS_SOURCE_STATUS}`
    ],
    formulaTrace: [
      `dT=T_inner-T_ambient=${formatValue(input.innerTemperature, 3)}-${formatValue(input.ambientTemperature, 3)}=${formatValue(temperatureDifference, 3)} K`,
      `R_required=dT/qmax=${formatValue(temperatureDifference, 3)}/${formatValue(input.maxHeatLoss, 3)}=${formatValue(requiredTotalResistance, 6)} m2*K/W`,
      `R_conv=1/h=${formatValue(convectionResistance, 6)} m2*K/W`,
      rawInsulationResistance <= 0 ?
        `R_ins=max(0,R_required-R_conv)=0, 允许热损失高于裸露对流热损失，不需要保温层` :
        `R_ins=R_required-R_conv=${formatValue(requiredTotalResistance, 6)}-${formatValue(convectionResistance, 6)}=${formatValue(insulationResistance, 6)} m2*K/W`,
      `delta=k*R_ins=${formatValue(input.thermalConductivity, 4)}*${formatValue(insulationResistance, 6)}=${formatValue(thicknessMm, 2)} mm`,
      `q_actual=dT/(R_ins+R_conv)=${formatValue(actualHeatLoss, 3)} W/m2`,
      `T_surface=T_ambient+q_actual/h=${formatValue(input.ambientTemperature, 3)}+${formatValue(actualHeatLoss, 3)}/${formatValue(input.outerConvectionCoefficient, 3)}=${formatValue(surfaceTemperature, 2)} degC`
    ],
    outputs: {
      thicknessM,
      thicknessMm,
      actualHeatLoss,
      surfaceTemperature,
      temperatureDifference,
      requiredTotalResistance,
      convectionResistance,
      insulationResistance,
      totalThermalResistance,
      materialName,
      sourceStatus: INSULATION_THICKNESS_SOURCE_STATUS
    },
    warnings: buildWarnings(input, rawInsulationResistance, thicknessMm, surfaceTemperature, material),
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<InsulationThicknessInput, InsulationThicknessOutput>): FormattedResult {
  return {
    primary: {
      label: '保温层厚度 delta',
      value: formatValue(result.outputs.thicknessMm, 1),
      unit: 'mm',
      statusText: '平壁近似'
    },
    secondary: [
      { label: '实际热损失 q', value: formatValue(result.outputs.actualHeatLoss, 1), unit: 'W/m2' },
      { label: '外表面温度', value: formatValue(result.outputs.surfaceTemperature, 1), unit: 'degC' },
      { label: '总热阻', value: formatValue(result.outputs.totalThermalResistance, 6), unit: 'm2*K/W' },
      { label: '保温热阻', value: formatValue(result.outputs.insulationResistance, 6), unit: 'm2*K/W' },
      { label: '材料', value: result.outputs.materialName, unit: '' }
    ],
    trace: result.formulaTrace,
    source: `${INSULATION_THICKNESS_SOURCE}; status=${result.outputs.sourceStatus}`
  };
}

export function formatInputSummary(input: InsulationThicknessInput): string {
  return `k=${formatValue(input.thermalConductivity, 4)} W/(m*K), T=${formatValue(input.innerTemperature, 1)}->${formatValue(input.ambientTemperature, 1)} degC, h=${formatValue(input.outerConvectionCoefficient, 1)} W/(m2*K), qmax=${formatValue(input.maxHeatLoss, 1)} W/m2`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? (fixed.replace(/0+$/, '').replace(/\.$/, '') || '0') : fixed;
}

function buildWarnings(
  input: InsulationThicknessInput,
  rawInsulationResistance: number,
  thicknessMm: number,
  surfaceTemperature: number,
  material: InsulationMaterial | undefined
): CalcWarning[] {
  const warnings: CalcWarning[] = [
    {
      level: 'info',
      code: 'PLANE_WALL_APPROXIMATION',
      message: '本工具按单层平壁热阻估算厚度；管道、球壳、多层保温、金属保护层和热桥需要专用模型复核。'
    }
  ];
  if (input.pipeOuterDiameter !== undefined) {
    warnings.push({
      level: 'warning',
      code: 'PIPE_DIAMETER_NOT_IN_FORMULA',
      message: `已记录管道外径 D=${formatValue(input.pipeOuterDiameter, 1)} mm，但 V1 公式仍为平壁近似，未按圆筒径向导热修正。`
    });
  }
  if (rawInsulationResistance <= 0) {
    warnings.push({
      level: 'info',
      code: 'NO_INSULATION_REQUIRED',
      message: '按当前允许热损失和外表面对流条件，裸露对流热损失已低于上限，计算厚度取 0。'
    });
  }
  if (surfaceTemperature > 60) {
    warnings.push({
      level: 'warning',
      code: 'HOT_SURFACE_TEMPERATURE',
      message: `外表面温度约 ${formatValue(surfaceTemperature, 1)} degC，可能超过防烫或人员接触要求。`
    });
  }
  if (thicknessMm > 200) {
    warnings.push({
      level: 'warning',
      code: 'VERY_THICK_INSULATION',
      message: `计算厚度 ${formatValue(thicknessMm, 1)} mm 较大，请复核 qmax、h、材料 k 和安装空间。`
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
