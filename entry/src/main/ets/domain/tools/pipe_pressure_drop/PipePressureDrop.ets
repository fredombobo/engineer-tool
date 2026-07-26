import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import { getRoughnessPresets, ROUGHNESS_SOURCE, ROUGHNESS_SOURCE_STATUS } from './RoughnessData';
import { PipePressureDropInput, PipePressureDropOutput, RoughnessPreset } from './PipePressureDropTypes';

const GRAVITY = 9.81;

export function defaultInput(): PipePressureDropInput {
  return {
    flow: 10,
    innerDiameter: 100,
    length: 100,
    density: 998.2,
    viscosity: 0.001002,
    roughness: 0.046,
    kSum: 0,
    elevationChange: 0
  };
}

export function validate(input: PipePressureDropInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  validatePositive(input.flow, 'flow', '请输入有效流量 (>0)', errors);
  validatePositive(input.innerDiameter, 'innerDiameter', '请输入有效管径 (>0)', errors);
  validatePositive(input.length, 'length', '请输入有效管长 (>0)', errors);
  validatePositive(input.density, 'density', '请输入有效密度 (>0)', errors);
  validatePositive(input.viscosity, 'viscosity', '请输入有效黏度 (>0)', errors);

  if (!Number.isFinite(input.roughness) || input.roughness < 0) {
    errors.push({ field: 'roughness', code: 'INVALID_ROUGHNESS', message: '粗糙度应大于或等于 0' });
  }
  if (!Number.isFinite(input.kSum) || input.kSum < 0) {
    errors.push({ field: 'kSum', code: 'INVALID_K_SUM', message: '局部阻力系数 ΣK 应大于或等于 0' });
  }
  if (!Number.isFinite(input.elevationChange)) {
    errors.push({ field: 'elevationChange', code: 'INVALID_ELEVATION', message: '请输入有效高程差' });
  }

  return { valid: errors.length === 0, errors };
}

export function calculate(input: PipePressureDropInput): CalcResult<PipePressureDropInput, PipePressureDropOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const warnings: CalcWarning[] = [];
  const trace: string[] = [];
  const diameterM = input.innerDiameter / 1000;
  const area = Math.PI * Math.pow(diameterM, 2) / 4;
  const velocity = (input.flow / 3600) / area;

  trace.push(`管径 D = ${formatValue(input.innerDiameter, 2)} mm = ${formatValue(diameterM, 4)} m`);
  trace.push(`截面积 A = πD²/4 = ${formatValue(area, 6)} m²`);
  trace.push(`流速 v = Q/A = ${formatValue(velocity, 4)} m/s`);

  const reynolds = input.density * velocity * diameterM / input.viscosity;
  trace.push(`Re = ρvD/μ = ${formatValue(input.density, 2)}×${formatValue(velocity, 3)}×${formatValue(diameterM, 4)}/${formatValue(input.viscosity, 8)} = ${formatValue(reynolds, 0)}`);

  const relativeRoughness = input.roughness / input.innerDiameter;
  trace.push(`相对粗糙度 ε/D = ${formatValue(input.roughness, 4)}/${formatValue(input.innerDiameter, 2)} = ${formatValue(relativeRoughness, 6)}`);

  let frictionFactor = 0;
  if (reynolds < 2300) {
    frictionFactor = 64 / reynolds;
    trace.push(`层流: f = 64/Re = ${formatValue(frictionFactor, 6)}`);
  } else {
    frictionFactor = solveColebrook(reynolds, relativeRoughness);
    trace.push(`Colebrook 迭代求解: f = ${formatValue(frictionFactor, 6)}`);
  }

  const dynamicPressure = input.density * Math.pow(velocity, 2) / 2;
  const frictionDeltaP = frictionFactor * (input.length / diameterM) * dynamicPressure / 1000;
  trace.push(`沿程压降 ΔPf = f×(L/D)×(ρv²/2) = ${formatValue(frictionDeltaP, 3)} kPa`);

  const localDeltaP = input.kSum * dynamicPressure / 1000;
  if (input.kSum > 0) {
    trace.push(`局部压降 ΔPl = ΣK×(ρv²/2) = ${formatValue(localDeltaP, 3)} kPa`);
  }

  const elevationDeltaP = input.density * GRAVITY * input.elevationChange / 1000;
  if (input.elevationChange !== 0) {
    trace.push(`高程压降 ΔPz = ρgh = ${formatValue(elevationDeltaP, 3)} kPa`);
  }

  const totalDeltaP = frictionDeltaP + localDeltaP + elevationDeltaP;
  const liquidHead = totalDeltaP / input.density / GRAVITY * 1000;
  trace.push(`总压降 ΔP = ${formatValue(totalDeltaP, 3)} kPa = ${formatValue(liquidHead, 3)} m液柱`);

  const pressureGrade = totalDeltaP / input.length * 1000;
  let pressureGradeText = '正常';
  if (pressureGrade > 500) {
    pressureGradeText = '偏高';
    warnings.push({ level: 'warning', code: 'HIGH_PRESSURE_GRADE', message: `单位压降 ${formatValue(pressureGrade, 0)} Pa/m > 500 Pa/m，建议增大管径` });
  }
  if (velocity > 5) {
    warnings.push({ level: 'warning', code: 'HIGH_VELOCITY', message: `流速 ${formatValue(velocity, 2)} m/s 较高，可能引起冲蚀和噪声` });
  }
  if (reynolds >= 2300 && reynolds < 4000) {
    warnings.push({ level: 'info', code: 'TRANSITIONAL_FLOW', message: '雷诺数处于过渡区，摩擦系数对工况扰动较敏感' });
  }
  if (totalDeltaP < 0) {
    warnings.push({ level: 'info', code: 'NET_PRESSURE_GAIN', message: '下降高程提供的静压增益大于沿程和局部损失，结果为净压力升高' });
  }

  return {
    toolId: 'pipe-pressure-drop',
    title: '管道压降计算',
    inputs: input,
    normalizedInputs: [
      { key: 'flow', value: `${input.flow}` },
      { key: 'innerDiameter', value: `${input.innerDiameter}` },
      { key: 'length', value: `${input.length}` },
      { key: 'density', value: `${input.density}` },
      { key: 'viscosity', value: `${input.viscosity}` },
      { key: 'roughness', value: `${input.roughness}` },
      { key: 'kSum', value: `${input.kSum}` },
      { key: 'elevationChange', value: `${input.elevationChange}` }
    ],
    assumptions: [
      'Darcy-Weisbach 公式',
      'Colebrook 方程求解湍流摩擦系数',
      `粗糙度 ε=${formatValue(input.roughness, 4)} mm`,
      '不可压缩流，圆管满管流动'
    ],
    formulaTrace: trace,
    outputs: {
      velocity,
      reynolds,
      frictionFactor,
      frictionDeltaP,
      localDeltaP,
      elevationDeltaP,
      totalDeltaP,
      pressureGrade,
      pressureGradeText
    },
    warnings,
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<PipePressureDropInput, PipePressureDropOutput>): FormattedResult {
  return {
    primary: {
      label: '总压降',
      value: formatValue(result.outputs.totalDeltaP, 3),
      unit: 'kPa',
      statusText: `${formatValue(result.outputs.totalDeltaP / result.inputs.density / GRAVITY * 1000, 3)} m液柱`
    },
    secondary: [
      { label: '沿程压降', value: formatValue(result.outputs.frictionDeltaP, 3), unit: 'kPa' },
      { label: '局部压降', value: formatValue(result.outputs.localDeltaP, 3), unit: 'kPa' },
      { label: '高程压降', value: formatValue(result.outputs.elevationDeltaP, 3), unit: 'kPa' },
      { label: '流速', value: formatValue(result.outputs.velocity, 2), unit: 'm/s' },
      { label: '雷诺数', value: formatRe(result.outputs.reynolds), unit: '' },
      { label: '摩擦系数', value: formatValue(result.outputs.frictionFactor, 6), unit: '' },
      { label: '单位压降', value: formatValue(result.outputs.pressureGrade, 1), unit: 'Pa/m' }
    ],
    trace: result.formulaTrace,
    source: `Crane TP 410 / Darcy-Weisbach；粗糙度: ${ROUGHNESS_SOURCE}；数据状态: ${ROUGHNESS_SOURCE_STATUS}`
  };
}

export function formatInputSummary(input: PipePressureDropInput): string {
  return `Q=${formatValue(input.flow, 2)} m³/h, D=${formatValue(input.innerDiameter, 1)} mm, L=${formatValue(input.length, 1)} m`;
}

export function getRoughnessOptions(): RoughnessPreset[] {
  return getRoughnessPresets();
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? fixed.replace(/0+$/, '').replace(/\.$/, '') : fixed;
}

function solveColebrook(reynolds: number, relativeRoughness: number): number {
  let frictionFactor = 0.25 / Math.pow(Math.log10(relativeRoughness / 3.7 + 5.74 / Math.pow(reynolds, 0.9)), 2);
  let iterations = 0;
  const maxIterations = 100;
  const tolerance = 1e-8;

  while (iterations < maxIterations) {
    const rhs = -2 * Math.log10(relativeRoughness / 3.7 + 2.51 / (reynolds * Math.sqrt(Math.abs(frictionFactor))));
    const next = Math.pow(1 / rhs, 2);
    if (Math.abs(next - frictionFactor) / Math.abs(frictionFactor) < tolerance) {
      return next;
    }
    frictionFactor = next;
    iterations++;
  }

  return frictionFactor;
}

function validatePositive(value: number, field: string, message: string, errors: ValidationIssue[]): void {
  if (!Number.isFinite(value) || value <= 0) {
    errors.push({ field, code: 'INVALID_POSITIVE_NUMBER', message });
  }
}

function formatRe(reynolds: number): string {
  if (reynolds >= 100000) {
    return `${formatValue(reynolds / 10000, 1)}×10⁴`;
  }
  return formatValue(reynolds, 0);
}


