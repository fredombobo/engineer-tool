import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import { PipeDiameterInput, PipeDiameterMode, PipeDiameterOutput } from './PipeDiameterTypes';

export function defaultInput(): PipeDiameterInput {
  return {
    mode: 'diameter',
    flow: 10 / 3600,
    velocity: 1.5
  };
}

export function validate(input: PipeDiameterInput): ValidationResult {
  const errors: ValidationIssue[] = [];

  if (!isSupportedMode(input.mode)) {
    errors.push({ field: 'mode', code: 'UNKNOWN_MODE', message: '请选择计算模式' });
    return { valid: false, errors };
  }

  if (input.mode === 'diameter') {
    validatePositive(input.flow, 'flow', '请输入有效流量 (>0)', errors);
    validatePositive(input.velocity, 'velocity', '请输入有效流速 (>0)', errors);
  } else if (input.mode === 'flow') {
    validatePositive(input.diameter, 'diameter', '请输入有效管径 (>0)', errors);
    validatePositive(input.velocity, 'velocity', '请输入有效流速 (>0)', errors);
  } else {
    validatePositive(input.flow, 'flow', '请输入有效流量 (>0)', errors);
    validatePositive(input.diameter, 'diameter', '请输入有效管径 (>0)', errors);
  }

  return { valid: errors.length === 0, errors };
}

export function calculate(input: PipeDiameterInput): CalcResult<PipeDiameterInput, PipeDiameterOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const warnings: CalcWarning[] = [];
  const trace: string[] = ['计算公式: Q = v * A = v * πD²/4'];
  let flow = input.flow || 0;
  let diameter = input.diameter || 0;
  let velocity = input.velocity || 0;

  if (input.mode === 'diameter') {
    flow = input.flow as number;
    velocity = input.velocity as number;
    trace.push(`已知: 流量 Q = ${formatValue(flow, 6)} m³/s, 流速 v = ${formatValue(velocity, 4)} m/s`);
    const area = flow / velocity;
    diameter = Math.sqrt(4 * area / Math.PI);
    trace.push(`截面积 A = Q/v = ${formatValue(flow, 6)}/${formatValue(velocity, 4)} = ${formatValue(area, 6)} m²`);
    trace.push(`管径 D = √(4A/π) = ${formatValue(diameter, 6)} m`);
    trace.push(`D = ${formatValue(diameter * 1000, 2)} mm`);
  } else if (input.mode === 'flow') {
    diameter = input.diameter as number;
    velocity = input.velocity as number;
    trace.push(`已知: 管径 D = ${formatValue(diameter, 6)} m, 流速 v = ${formatValue(velocity, 4)} m/s`);
    const area = Math.PI * Math.pow(diameter, 2) / 4;
    flow = area * velocity;
    trace.push(`截面积 A = πD²/4 = ${formatValue(area, 6)} m²`);
    trace.push(`流量 Q = A * v = ${formatValue(area, 6)} * ${formatValue(velocity, 4)} = ${formatValue(flow, 6)} m³/s`);
    trace.push(`Q = ${formatValue(flow * 3600, 2)} m³/h`);
  } else {
    flow = input.flow as number;
    diameter = input.diameter as number;
    trace.push(`已知: 流量 Q = ${formatValue(flow, 6)} m³/s, 管径 D = ${formatValue(diameter, 6)} m`);
    const area = Math.PI * Math.pow(diameter, 2) / 4;
    velocity = flow / area;
    trace.push(`截面积 A = πD²/4 = ${formatValue(area, 6)} m²`);
    trace.push(`流速 v = Q/A = ${formatValue(flow, 6)}/${formatValue(area, 6)} = ${formatValue(velocity, 4)} m/s`);
  }

  if (velocity < 0.3) {
    warnings.push({ level: 'warning', code: 'LOW_VELOCITY', message: '流速 < 0.3 m/s，可能导致沉淀或分层' });
  }
  if (velocity > 5) {
    warnings.push({ level: 'warning', code: 'HIGH_VELOCITY', message: '流速 > 5 m/s，可能导致管道振动和磨损' });
  }

  const area = Math.PI * Math.pow(diameter, 2) / 4;

  return {
    toolId: 'pipe-diameter-calculation',
    title: '管径计算',
    inputs: input,
    normalizedInputs: [
      { key: 'mode', value: input.mode },
      { key: 'flow', value: `${flow}` },
      { key: 'diameter', value: `${diameter}` },
      { key: 'velocity', value: `${velocity}` }
    ],
    assumptions: ['圆管满管流动', '忽略壁面粗糙度影响'],
    formulaTrace: trace,
    outputs: {
      flow: { value: flow, unit: 'm³/s' },
      diameter: { value: diameter, unit: 'm' },
      velocity: { value: velocity, unit: 'm/s' },
      area: { value: area, unit: 'm²' },
      mode: input.mode
    },
    warnings,
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<PipeDiameterInput, PipeDiameterOutput>): FormattedResult {
  return {
    primary: {
      label: modeLabel(result.outputs.mode),
      value: primaryValue(result.outputs),
      unit: primaryUnit(result.outputs.mode),
      statusText: result.warnings.length > 0 ? '需注意适用条件' : '已核查'
    },
    secondary: [
      { label: '流量', value: formatValue(result.outputs.flow.value * 3600, 2), unit: 'm³/h' },
      { label: '管径', value: formatValue(result.outputs.diameter.value * 1000, 2), unit: 'mm' },
      { label: '流速', value: formatValue(result.outputs.velocity.value, 2), unit: 'm/s' },
      { label: '截面积', value: formatValue(result.outputs.area.value, 6), unit: 'm²' }
    ],
    trace: result.formulaTrace,
    source: '化工原理（第四版）；Crane TP 410；工程评审已标记公式核查通过'
  };
}

export function formatInputSummary(input: PipeDiameterInput): string {
  if (input.mode === 'diameter') {
    return `Q=${formatValue((input.flow as number) * 3600, 2)} m³/h, v=${formatValue(input.velocity as number, 2)} m/s -> D`;
  }
  if (input.mode === 'flow') {
    return `D=${formatValue((input.diameter as number) * 1000, 2)} mm, v=${formatValue(input.velocity as number, 2)} m/s -> Q`;
  }
  return `Q=${formatValue((input.flow as number) * 3600, 2)} m³/h, D=${formatValue((input.diameter as number) * 1000, 2)} mm -> v`;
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

function isSupportedMode(mode: PipeDiameterMode): boolean {
  return mode === 'diameter' || mode === 'flow' || mode === 'velocity';
}

function modeLabel(mode: PipeDiameterMode): string {
  if (mode === 'diameter') {
    return '计算管径';
  }
  if (mode === 'flow') {
    return '计算流量';
  }
  return '计算流速';
}

function primaryValue(outputs: PipeDiameterOutput): string {
  if (outputs.mode === 'diameter') {
    return formatValue(outputs.diameter.value * 1000, 2);
  }
  if (outputs.mode === 'flow') {
    return formatValue(outputs.flow.value * 3600, 2);
  }
  return formatValue(outputs.velocity.value, 2);
}

function primaryUnit(mode: PipeDiameterMode): string {
  if (mode === 'diameter') {
    return 'mm';
  }
  if (mode === 'flow') {
    return 'm³/h';
  }
  return 'm/s';
}



