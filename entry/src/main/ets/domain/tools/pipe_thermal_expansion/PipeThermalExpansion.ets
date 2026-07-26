import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  findPipeThermalMaterial,
  getPipeThermalMaterials,
  PIPE_THERMAL_EXPANSION_SOURCE,
  PIPE_THERMAL_EXPANSION_SOURCE_STATUS
} from './PipeThermalExpansionData';
import {
  PipeThermalExpansionInput,
  PipeThermalExpansionOutput,
  PipeThermalMaterial
} from './PipeThermalExpansionTypes';

export function defaultInput(): PipeThermalExpansionInput {
  return inputFromMaterial(getPipeThermalMaterials()[0]);
}

export function getMaterialPresets(): PipeThermalMaterial[] {
  return getPipeThermalMaterials();
}

export function inputFromMaterial(material: PipeThermalMaterial): PipeThermalExpansionInput {
  return {
    length: 100,
    installationTemperature: 20,
    operatingTemperature: 100,
    expansionCoefficient: material.expansionCoefficient,
    youngModulus: material.youngModulus,
    restraintFactor: 0,
    allowableStress: 138,
    materialId: material.id
  };
}

export function validate(input: PipeThermalExpansionInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  validatePositive(input.length, 'length', '管道计算长度 L 应大于 0 m', errors);
  validateTemperature(input.installationTemperature, 'installationTemperature', '安装温度必须高于绝对零度', errors);
  validateTemperature(input.operatingTemperature, 'operatingTemperature', '运行温度必须高于绝对零度', errors);
  if (!Number.isFinite(input.expansionCoefficient) || input.expansionCoefficient <= 0 || input.expansionCoefficient > 50) {
    errors.push({
      field: 'expansionCoefficient',
      code: 'INVALID_EXPANSION_COEFFICIENT',
      message: '线膨胀系数 alpha 应在 (0, 50] x10^-6/K 范围内'
    });
  }
  if (!Number.isFinite(input.youngModulus) || input.youngModulus <= 0 || input.youngModulus > 500) {
    errors.push({
      field: 'youngModulus',
      code: 'INVALID_YOUNG_MODULUS',
      message: '弹性模量 E 应在 (0, 500] GPa 范围内'
    });
  }
  if (!Number.isFinite(input.restraintFactor) || input.restraintFactor < 0 || input.restraintFactor > 1) {
    errors.push({
      field: 'restraintFactor',
      code: 'INVALID_RESTRAINT_FACTOR',
      message: '约束系数应在 0 至 1 之间'
    });
  }
  if (input.allowableStress !== undefined &&
    (!Number.isFinite(input.allowableStress) || input.allowableStress <= 0 || input.allowableStress > 2000)) {
    errors.push({
      field: 'allowableStress',
      code: 'INVALID_ALLOWABLE_STRESS',
      message: '许用应力留空或输入 (0, 2000] MPa 的有效数值'
    });
  }
  const material = findPipeThermalMaterial(input.materialId);
  if (input.materialId !== undefined && material === undefined) {
    errors.push({ field: 'materialId', code: 'UNKNOWN_MATERIAL', message: '未知管道材料预设' });
  } else if (material !== undefined &&
    (Math.abs(material.expansionCoefficient - input.expansionCoefficient) > 0.000001 ||
      Math.abs(material.youngModulus - input.youngModulus) > 0.000001)) {
    errors.push({
      field: 'materialId',
      code: 'MATERIAL_PROPERTY_MISMATCH',
      message: '修改 alpha 或 E 后应切换为自定义材料'
    });
  }
  return { valid: errors.length === 0, errors };
}

export function calculate(input: PipeThermalExpansionInput): CalcResult<PipeThermalExpansionInput, PipeThermalExpansionOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const temperatureDifference = input.operatingTemperature - input.installationTemperature;
  const thermalStrain = input.expansionCoefficient * 0.000001 * temperatureDifference;
  const freeExpansion = input.length * thermalStrain * 1000;
  // Tension is positive: restrained heating produces compression.
  const fullyRestrainedStress = -input.youngModulus * 1000 * thermalStrain;
  const screenedStress = fullyRestrainedStress * input.restraintFactor;
  const stressRatio = input.allowableStress === undefined ? undefined : Math.abs(screenedStress) / input.allowableStress;
  const material = findPipeThermalMaterial(input.materialId);
  const materialName = material === undefined ? '自定义材料' : material.name;

  return {
    toolId: 'pipe-thermal-expansion',
    title: '管道热膨胀筛查',
    inputs: input,
    normalizedInputs: [
      { key: 'length', value: `${formatValue(input.length, 3)} m` },
      { key: 'installationTemperature', value: `${formatValue(input.installationTemperature, 2)} degC` },
      { key: 'operatingTemperature', value: `${formatValue(input.operatingTemperature, 2)} degC` },
      { key: 'expansionCoefficient', value: `${formatValue(input.expansionCoefficient, 3)} x10^-6/K` },
      { key: 'youngModulus', value: `${formatValue(input.youngModulus, 3)} GPa` },
      { key: 'restraintFactor', value: formatValue(input.restraintFactor, 3) }
    ],
    assumptions: [
      '均匀温差、常数线膨胀系数与线弹性材料。',
      '应力采用拉应力为正、压应力为负的符号约定。',
      '约束系数仅用于将完全约束热应力线性折减，不是管系应力分析。',
      '自由伸缩量是位移需求，不是补偿弯或伸缩节几何尺寸。',
      `sourceStatus=${PIPE_THERMAL_EXPANSION_SOURCE_STATUS}`
    ],
    formulaTrace: [
      `dT=T_operating-T_installation=${formatValue(input.operatingTemperature, 2)}-${formatValue(input.installationTemperature, 2)}=${formatValue(temperatureDifference, 2)} K`,
      `epsilon=alpha*dT=${formatValue(input.expansionCoefficient, 3)}e-6*${formatValue(temperatureDifference, 2)}=${formatValue(thermalStrain, 8)}`,
      `dL=L*epsilon=${formatValue(input.length, 3)}*${formatValue(thermalStrain, 8)}*1000=${formatValue(freeExpansion, 3)} mm`,
      `sigma_full=-E*epsilon=-${formatValue(input.youngModulus, 3)}*1000*${formatValue(thermalStrain, 8)}=${formatValue(fullyRestrainedStress, 3)} MPa`,
      `sigma_screen=sigma_full*R=${formatValue(fullyRestrainedStress, 3)}*${formatValue(input.restraintFactor, 3)}=${formatValue(screenedStress, 3)} MPa`
    ],
    outputs: {
      temperatureDifference,
      thermalStrain,
      freeExpansion,
      fullyRestrainedStress,
      screenedStress,
      stressRatio,
      materialName,
      sourceStatus: PIPE_THERMAL_EXPANSION_SOURCE_STATUS
    },
    warnings: buildWarnings(input, material, freeExpansion, screenedStress, stressRatio),
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<PipeThermalExpansionInput, PipeThermalExpansionOutput>): FormattedResult {
  const ratioText = result.outputs.stressRatio === undefined ? '--' : formatValue(result.outputs.stressRatio, 3);
  return {
    primary: {
      label: '自由伸缩量 dL',
      value: formatValue(result.outputs.freeExpansion, 2),
      unit: 'mm',
      statusText: result.outputs.freeExpansion > 0 ? '热伸长' :
        (result.outputs.freeExpansion < 0 ? '冷收缩' : '无热位移')
    },
    secondary: [
      { label: '温差 dT', value: formatValue(result.outputs.temperatureDifference, 2), unit: 'K' },
      { label: '热应变 epsilon', value: formatValue(result.outputs.thermalStrain, 8), unit: '' },
      { label: '完全约束应力（拉+）', value: formatValue(result.outputs.fullyRestrainedStress, 2), unit: 'MPa' },
      { label: '折减筛查应力（拉+）', value: formatValue(result.outputs.screenedStress, 2), unit: 'MPa' },
      { label: '许用应力比', value: ratioText, unit: '' },
      { label: '材料', value: result.outputs.materialName, unit: '' }
    ],
    trace: result.formulaTrace,
    source: `${PIPE_THERMAL_EXPANSION_SOURCE}; status=${result.outputs.sourceStatus}`
  };
}

export function formatInputSummary(input: PipeThermalExpansionInput): string {
  return `L=${formatValue(input.length, 2)} m, T=${formatValue(input.installationTemperature, 1)}->${formatValue(input.operatingTemperature, 1)} degC, alpha=${formatValue(input.expansionCoefficient, 2)}e-6/K`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? (fixed.replace(/0+$/, '').replace(/\.$/, '') || '0') : fixed;
}

function buildWarnings(
  input: PipeThermalExpansionInput,
  material: PipeThermalMaterial | undefined,
  freeExpansion: number,
  screenedStress: number,
  stressRatio: number | undefined
): CalcWarning[] {
  const warnings: CalcWarning[] = [
    {
      level: 'warning',
      code: 'SCREENING_ONLY',
      message: '本结果仅用于热位移与约束应力初步筛查，不替代管系柔性、疲劳、支吊架、补偿器和设备管口载荷分析。'
    }
  ];
  if (input.restraintFactor > 0 && input.restraintFactor < 1) {
    warnings.push({
      level: 'warning',
      code: 'LINEAR_RESTRAINT_FACTOR',
      message: '部分约束系数是线性筛查假设，不能代表真实管系刚度与边界条件。'
    });
  }
  if (input.restraintFactor === 0) {
    warnings.push({
      level: 'info',
      code: 'FREE_EXPANSION_ASSUMED',
      message: '约束系数为 0，折减筛查应力为 0；完全约束应力仍作为上限参考显示。'
    });
  }
  if (Math.abs(freeExpansion) > 50) {
    warnings.push({
      level: 'warning',
      code: 'LARGE_THERMAL_MOVEMENT',
      message: `自由伸缩量 |dL|=${formatValue(Math.abs(freeExpansion), 1)} mm 较大，需进行管系柔性与支吊架专项复核。`
    });
  }
  if (stressRatio === undefined) {
    warnings.push({
      level: 'info',
      code: 'ALLOWABLE_STRESS_NOT_PROVIDED',
      message: '未输入设计温度下许用应力，不输出应力比判定。'
    });
  } else if (stressRatio > 1) {
    warnings.push({
      level: 'danger',
      code: 'ALLOWABLE_STRESS_EXCEEDED',
      message: `筛查应力绝对值 ${formatValue(Math.abs(screenedStress), 1)} MPa 超过输入许用应力，不得直接用于设计放行。`
    });
  } else if (stressRatio > 0.8) {
    warnings.push({
      level: 'warning',
      code: 'ALLOWABLE_STRESS_MARGIN_LOW',
      message: `筛查应力比为 ${formatValue(stressRatio, 3)}，余量偏低，需采用适用规范和详细管系模型复核。`
    });
  }
  if (input.operatingTemperature < input.installationTemperature) {
    warnings.push({
      level: 'info',
      code: 'THERMAL_CONTRACTION',
      message: '运行温度低于安装温度，位移与热应力保留负号表示收缩方向。'
    });
  }
  if (material !== undefined &&
    (Math.min(input.installationTemperature, input.operatingTemperature) < material.referenceTemperatureMin ||
      Math.max(input.installationTemperature, input.operatingTemperature) > material.referenceTemperatureMax)) {
    warnings.push({
      level: 'warning',
      code: 'MATERIAL_REFERENCE_RANGE_EXCEEDED',
      message: `${material.name} 预设是常温工程参考值；当前温度超出 ${formatValue(material.referenceTemperatureMin, 0)}..${formatValue(material.referenceTemperatureMax, 0)} degC 参考范围，应采用材料牌号的温变物性。`
    });
  }
  return warnings;
}

function validatePositive(value: number, field: string, message: string, errors: ValidationIssue[]): void {
  if (!Number.isFinite(value) || value <= 0) {
    errors.push({ field, code: 'INVALID_POSITIVE_NUMBER', message });
  }
}

function validateTemperature(value: number, field: string, message: string, errors: ValidationIssue[]): void {
  if (!Number.isFinite(value) || value < -273.15) {
    errors.push({ field, code: 'INVALID_TEMPERATURE', message });
  }
}
