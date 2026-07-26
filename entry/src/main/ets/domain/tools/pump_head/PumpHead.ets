import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import { PumpHeadInput, PumpHeadOutput } from './PumpHeadTypes';

const GRAVITY = 9.81;

export function defaultInput(): PumpHeadInput {
  return {
    elevationDiff: 10,
    pressureDiff: 98.1,
    density: 1000,
    frictionLoss: 2,
    localLoss: 1,
    inletVelocity: 0,
    outletVelocity: 2
  };
}

export function validate(input: PumpHeadInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  validateFinite(input.elevationDiff, 'elevationDiff', '请输入有效位差', errors);
  validateFinite(input.pressureDiff, 'pressureDiff', '请输入有效压差', errors);
  validatePositive(input.density, 'density', '请输入大于 0 的介质密度', errors);
  validateNonNegative(input.frictionLoss, 'frictionLoss', '沿程损失应大于或等于 0', errors);
  validateNonNegative(input.localLoss, 'localLoss', '局部损失应大于或等于 0', errors);
  validateNonNegative(input.inletVelocity, 'inletVelocity', '入口流速应大于或等于 0', errors);
  validateNonNegative(input.outletVelocity, 'outletVelocity', '出口流速应大于或等于 0', errors);
  return { valid: errors.length === 0, errors };
}

export function calculate(input: PumpHeadInput): CalcResult<PumpHeadInput, PumpHeadOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const warnings: CalcWarning[] = [];
  const trace: string[] = [];
  const elevationHead = input.elevationDiff;
  const pressureHead = input.pressureDiff * 1000 / (input.density * GRAVITY);
  const frictionHead = input.frictionLoss;
  const localHead = input.localLoss;
  const velocityHead = (Math.pow(input.outletVelocity, 2) - Math.pow(input.inletVelocity, 2)) / (2 * GRAVITY);
  const totalHead = elevationHead + pressureHead + frictionHead + localHead + velocityHead;

  trace.push(`位差水头: Hz = Δz = ${formatValue(elevationHead, 3)} m`);
  trace.push(`压差水头: Hp = ΔP/(ρg) = ${formatValue(input.pressureDiff, 3)}×1000/(${formatValue(input.density, 2)}×9.81) = ${formatValue(pressureHead, 3)} m`);
  trace.push(`损失水头: Hloss = hf + hm = ${formatValue(frictionHead, 3)} + ${formatValue(localHead, 3)} = ${formatValue(frictionHead + localHead, 3)} m`);
  trace.push(`速度水头差: Hv = (v2²-v1²)/(2g) = (${formatValue(input.outletVelocity, 3)}²-${formatValue(input.inletVelocity, 3)}²)/(2×9.81) = ${formatValue(velocityHead, 3)} m`);
  trace.push(`总扬程: H = (z2-z1) + (P2-P1)/(ρg) + hf + hm + (v2²-v1²)/(2g) = ${formatValue(totalHead, 3)} m`);

  if (totalHead <= 0) {
    warnings.push({
      level: 'danger',
      code: 'NON_POSITIVE_HEAD',
      message: '总扬程不大于 0，请确认位差和压差方向是否与泵送方向一致。'
    });
  }
  if (input.outletVelocity > 5 || input.inletVelocity > 5) {
    warnings.push({
      level: 'warning',
      code: 'HIGH_OUTLET_VELOCITY',
      message: `入口/出口流速达到 ${formatValue(Math.max(input.inletVelocity, input.outletVelocity), 2)} m/s，请复核速度水头和管路损失。`
    });
  }
  if (Math.abs(totalHead) > 0 && velocityHead / Math.abs(totalHead) > 0.2) {
    warnings.push({
      level: 'info',
      code: 'VELOCITY_HEAD_DOMINANT',
      message: '速度水头占比较高，请确认出口流速来自设计工况。'
    });
  }

  return {
    toolId: 'pump-head',
    title: '泵扬程计算',
    inputs: input,
    normalizedInputs: [
      { key: 'elevationDiff', value: `${input.elevationDiff}` },
      { key: 'pressureDiff', value: `${input.pressureDiff}` },
      { key: 'density', value: `${input.density}` },
      { key: 'frictionLoss', value: `${input.frictionLoss}` },
      { key: 'localLoss', value: `${input.localLoss}` },
      { key: 'inletVelocity', value: `${input.inletVelocity}` },
      { key: 'outletVelocity', value: `${input.outletVelocity}` }
    ],
    assumptions: [
      'Bernoulli 能量方程',
      '不可压缩流体，稳态流动',
      'Δz=z2-z1、ΔP=P2-P1；入口和出口压力必须使用同一表压或绝压基准',
      `重力加速度 g=${formatValue(GRAVITY, 2)} m/s²`
    ],
    formulaTrace: trace,
    outputs: {
      elevationHead,
      pressureHead,
      frictionHead,
      localHead,
      velocityHead,
      totalHead
    },
    warnings,
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<PumpHeadInput, PumpHeadOutput>): FormattedResult {
  return {
    primary: {
      label: '总扬程',
      value: formatValue(result.outputs.totalHead, 3),
      unit: 'm',
      statusText: '已核查'
    },
    secondary: [
      { label: '位差水头', value: formatValue(result.outputs.elevationHead, 3), unit: 'm' },
      { label: '压差水头', value: formatValue(result.outputs.pressureHead, 3), unit: 'm' },
      { label: '沿程损失', value: formatValue(result.outputs.frictionHead, 3), unit: 'm' },
      { label: '局部损失', value: formatValue(result.outputs.localHead, 3), unit: 'm' },
      { label: '速度水头差', value: formatValue(result.outputs.velocityHead, 3), unit: 'm' }
    ],
    trace: result.formulaTrace,
    source: 'Bernoulli 能量方程；H=(z2-z1)+(P2-P1)/(ρg)+hf+hm+(v2²-v1²)/(2g)'
  };
}

export function formatInputSummary(input: PumpHeadInput): string {
  return `Δz=${formatValue(input.elevationDiff, 2)} m, ΔP=${formatValue(input.pressureDiff, 2)} kPa, ρ=${formatValue(input.density, 1)} kg/m³`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? fixed.replace(/0+$/, '').replace(/\.$/, '') : fixed;
}

function validateFinite(value: number, field: string, message: string, errors: ValidationIssue[]): void {
  if (!Number.isFinite(value)) {
    errors.push({ field, code: 'INVALID_NUMBER', message });
  }
}

function validatePositive(value: number, field: string, message: string, errors: ValidationIssue[]): void {
  if (!Number.isFinite(value) || value <= 0) {
    errors.push({ field, code: 'INVALID_POSITIVE_NUMBER', message });
  }
}

function validateNonNegative(value: number, field: string, message: string, errors: ValidationIssue[]): void {
  if (!Number.isFinite(value) || value < 0) {
    errors.push({ field, code: 'INVALID_NON_NEGATIVE_NUMBER', message });
  }
}
