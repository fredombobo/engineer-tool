import {
  CalcResult,
  CalcWarning,
  FormattedSecondaryResult,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  findFittingOption,
  FITTING_OPTIONS,
  FITTING_RESISTANCE_SOURCE,
  FITTING_RESISTANCE_SOURCE_STATUS
} from './FittingResistanceData';
import {
  FittingItemInput,
  FittingOption,
  FittingResistanceInput,
  FittingResistanceOutput,
  FittingResult
} from './FittingResistanceTypes';

export function defaultInput(): FittingResistanceInput {
  return {
    fittings: [
      { typeId: 'elbow_90_long', quantity: 2 },
      { typeId: 'gate_valve_open', quantity: 1 }
    ],
    pipeInnerDiameter: 100,
    density: 1000,
    velocity: 2
  };
}

export function getFittingOptions(): FittingOption[] {
  return FITTING_OPTIONS.slice();
}

export function validate(input: FittingResistanceInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  if (!input.fittings || input.fittings.length === 0) {
    errors.push({ field: 'fittings', code: 'NO_FITTINGS', message: '请至少启用 1 个管件' });
  } else {
    input.fittings.forEach((item: FittingItemInput, index: number) => {
      if (!findFittingOption(item.typeId)) {
        errors.push({ field: 'fittings', code: 'UNKNOWN_FITTING', message: `第 ${index + 1} 个管件类型未在 K 值表中找到` });
      }
      if (!Number.isFinite(item.quantity) || item.quantity <= 0 || Math.floor(item.quantity) !== item.quantity) {
        errors.push({ field: 'fittings', code: 'INVALID_QUANTITY', message: `第 ${index + 1} 个管件数量应为大于 0 的整数` });
      }
    });
  }

  const hasDiameter = input.pipeInnerDiameter !== undefined;
  const hasDensity = input.density !== undefined;
  const hasVelocity = input.velocity !== undefined;
  const hasAnyHydraulic = hasDiameter || hasDensity || hasVelocity;
  if (hasAnyHydraulic) {
    validatePositive(input.pipeInnerDiameter, 'pipeInnerDiameter', '内径应大于 0，或留空只累计 K 值', errors);
    validatePositive(input.density, 'density', '密度应大于 0，或留空只累计 K 值', errors);
    validatePositive(input.velocity, 'velocity', '流速应大于 0，或留空只累计 K 值', errors);
  }

  return { valid: errors.length === 0, errors };
}

export function calculate(input: FittingResistanceInput): CalcResult<FittingResistanceInput, FittingResistanceOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const warnings: CalcWarning[] = [];
  const trace: string[] = [];
  const results: FittingResult[] = [];
  let totalK = 0;
  let totalLeOverD = 0;
  let hasPartialSource = false;

  input.fittings.forEach((item: FittingItemInput) => {
    const option = findFittingOption(item.typeId) as FittingOption;
    const totalItemK = option.kValue * item.quantity;
    const totalItemLeOverD = option.leOverD * item.quantity;
    totalK += totalItemK;
    totalLeOverD += totalItemLeOverD;
    if (option.sourceStatus === 'partial') {
      hasPartialSource = true;
    }
    results.push({
      typeId: option.id,
      name: option.name,
      size: option.size,
      kValue: option.kValue,
      leOverD: option.leOverD,
      quantity: item.quantity,
      totalK: totalItemK,
      totalLeOverD: totalItemLeOverD,
      sourceStatus: option.sourceStatus
    });
    trace.push(`${option.name}: K=${formatValue(option.kValue, 3)} * ${formatValue(item.quantity, 0)} = ${formatValue(totalItemK, 3)}; Le/D=${formatValue(option.leOverD, 0)} * ${formatValue(item.quantity, 0)} = ${formatValue(totalItemLeOverD, 0)}`);
  });

  trace.push(`总阻力系数: ΣK = ${formatValue(totalK, 3)}`);
  trace.push(`总当量长度比: ΣLe/D = ${formatValue(totalLeOverD, 0)}`);

  let equivalentLength = 0;
  let dynamicPressure = 0;
  let localDeltaP = 0;
  const hydraulicCalculated = input.pipeInnerDiameter !== undefined && input.density !== undefined && input.velocity !== undefined;

  if (hydraulicCalculated) {
    const diameterM = (input.pipeInnerDiameter as number) / 1000;
    equivalentLength = totalLeOverD * diameterM;
    dynamicPressure = (input.density as number) * Math.pow(input.velocity as number, 2) / 2;
    localDeltaP = totalK * dynamicPressure / 1000;
    trace.push(`当量长度: Le = ΣLe/D * D = ${formatValue(totalLeOverD, 0)} * ${formatValue(diameterM, 4)} = ${formatValue(equivalentLength, 3)} m`);
    trace.push(`动压: ρv2/2 = ${formatValue(input.density as number, 2)} * ${formatValue(input.velocity as number, 3)}^2 / 2 = ${formatValue(dynamicPressure, 1)} Pa`);
    trace.push(`局部压降: ΔP = ΣK * ρv2/2 = ${formatValue(totalK, 3)} * ${formatValue(dynamicPressure, 1)} / 1000 = ${formatValue(localDeltaP, 3)} kPa`);
  } else {
    warnings.push({
      level: 'info',
      code: 'K_ONLY',
      message: '未输入完整内径、密度和流速，本次仅累计 K 值与 Le/D。'
    });
  }

  if (hasPartialSource) {
    warnings.push({
      level: 'info',
      code: 'CORRECTED_FITTING_DATA',
      message: '截止阀或升降式止回阀采用工程评审后的保守 K 值，建议按厂商样本复核。'
    });
  }
  if (totalK > 10) {
    warnings.push({
      level: 'warning',
      code: 'HIGH_LOCAL_RESISTANCE',
      message: `ΣK=${formatValue(totalK, 1)} 较高，局部阻力可能已成为压降主导项。`
    });
  }
  if (hydraulicCalculated && (input.velocity as number) > 5) {
    warnings.push({
      level: 'warning',
      code: 'HIGH_VELOCITY',
      message: `流速 ${formatValue(input.velocity as number, 2)} m/s 较高，请同步复核噪声、冲蚀和压降。`
    });
  }

  return {
    toolId: 'fitting-resistance',
    title: '管件局部阻力',
    inputs: input,
    normalizedInputs: [
      { key: 'fittings', value: `${input.fittings.length}` },
      { key: 'pipeInnerDiameter', value: input.pipeInnerDiameter !== undefined ? `${input.pipeInnerDiameter}` : '' },
      { key: 'density', value: input.density !== undefined ? `${input.density}` : '' },
      { key: 'velocity', value: input.velocity !== undefined ? `${input.velocity}` : '' }
    ],
    assumptions: [
      '局部阻力系数按 ΣK 可加性累计',
      '可选局部压降按 ΔP=ΣK*ρv2/2 计算',
      '当量长度按 Le=ΣLe/D*D 计算',
      `${FITTING_RESISTANCE_SOURCE}; 数据状态 ${FITTING_RESISTANCE_SOURCE_STATUS}`
    ],
    formulaTrace: trace,
    outputs: {
      results,
      totalK,
      totalLeOverD,
      equivalentLength,
      dynamicPressure,
      localDeltaP,
      hydraulicCalculated
    },
    warnings,
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<FittingResistanceInput, FittingResistanceOutput>): FormattedResult {
  const secondary: FormattedSecondaryResult[] = [];
  result.outputs.results.forEach((item: FittingResult) => {
    const resultItem: FormattedSecondaryResult = {
      label: `${item.name} x${formatValue(item.quantity, 0)}`,
      value: `K=${formatValue(item.totalK, 3)}`,
      unit: `Le/D=${formatValue(item.totalLeOverD, 0)}`
    };
    secondary.push(resultItem);
  });
  secondary.push({
    label: '总 Le/D',
    value: formatValue(result.outputs.totalLeOverD, 0),
    unit: ''
  });
  secondary.push({
    label: '当量长度',
    value: result.outputs.hydraulicCalculated ? formatValue(result.outputs.equivalentLength, 3) : '--',
    unit: 'm'
  });
  secondary.push({
    label: '局部压降',
    value: result.outputs.hydraulicCalculated ? formatValue(result.outputs.localDeltaP, 3) : '--',
    unit: 'kPa'
  });

  return {
    primary: {
      label: '总阻力系数',
      value: formatValue(result.outputs.totalK, 3),
      unit: 'ΣK',
      statusText: result.outputs.hydraulicCalculated ? `${formatValue(result.outputs.localDeltaP, 3)} kPa` : '仅累计 K 值'
    },
    secondary,
    trace: result.formulaTrace,
    source: `${FITTING_RESISTANCE_SOURCE}; 截止阀/升降式止回阀已按工程评审修正 (${FITTING_RESISTANCE_SOURCE_STATUS})`
  };
}

export function formatInputSummary(input: FittingResistanceInput): string {
  return `${input.fittings.length} 类管件, D=${input.pipeInnerDiameter !== undefined ? formatValue(input.pipeInnerDiameter, 1) : '--'} mm, v=${input.velocity !== undefined ? formatValue(input.velocity, 2) : '--'} m/s`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? fixed.replace(/0+$/, '').replace(/\.$/, '') : fixed;
}

function validatePositive(value: number | undefined, field: string, message: string, errors: ValidationIssue[]): void {
  if (value === undefined || !Number.isFinite(value) || value <= 0) {
    errors.push({ field, code: 'INVALID_POSITIVE_NUMBER', message });
  }
}



