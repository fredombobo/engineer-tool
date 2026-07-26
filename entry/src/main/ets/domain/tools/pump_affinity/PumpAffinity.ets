import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import { PumpAffinityInput, PumpAffinityOutput, PumpAffinityTargetMode } from './PumpAffinityTypes';

const SOURCE_NOTE = 'Pump affinity laws Q proportional to N, H proportional to N^2, P proportional to N^3; reference project cites API 610 / ISO 9906; source status partial';

export function defaultInput(): PumpAffinityInput {
  return {
    flow1: 100,
    head1: 50,
    power1: 22,
    speed1: 2950,
    targetMode: 'speed',
    targetValue: 1480
  };
}

export function validate(input: PumpAffinityInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  validatePositive(input.flow1, 'flow1', '请输入大于 0 的初始流量', errors);
  validatePositive(input.head1, 'head1', '请输入大于 0 的初始扬程', errors);
  validatePositive(input.power1, 'power1', '请输入大于 0 的初始泵轴功率', errors);
  validatePositive(input.speed1, 'speed1', '请输入大于 0 的初始转速', errors);
  if (!isTargetMode(input.targetMode)) {
    errors.push({ field: 'targetMode', code: 'INVALID_TARGET_MODE', message: '请选择有效的目标反算方式' });
  }
  validatePositive(input.targetValue, 'targetValue', '请输入大于 0 的目标值', errors);
  return { valid: errors.length === 0, errors };
}

export function calculate(input: PumpAffinityInput): CalcResult<PumpAffinityInput, PumpAffinityOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const speedRatio = resolveSpeedRatio(input);
  const flowRatio = speedRatio;
  const headRatio = Math.pow(speedRatio, 2);
  const powerRatio = Math.pow(speedRatio, 3);
  const speed2 = input.speed1 * speedRatio;
  const flow2 = input.flow1 * flowRatio;
  const head2 = input.head1 * headRatio;
  const power2 = input.power1 * powerRatio;
  const warnings: CalcWarning[] = [];
  const trace: string[] = [];

  trace.push(targetTrace(input, speedRatio));
  trace.push(`目标转速: N2 = N1×n = ${formatValue(input.speed1, 2)}×${formatValue(speedRatio, 4)} = ${formatValue(speed2, 2)} rpm`);
  trace.push(`流量: Q2 = Q1×n = ${formatValue(input.flow1, 3)}×${formatValue(flowRatio, 4)} = ${formatValue(flow2, 3)} m³/h`);
  trace.push(`扬程: H2 = H1×n² = ${formatValue(input.head1, 3)}×${formatValue(headRatio, 4)} = ${formatValue(head2, 3)} m`);
  trace.push(`泵轴功率: P2 = P1×n³ = ${formatValue(input.power1, 3)}×${formatValue(powerRatio, 4)} = ${formatValue(power2, 3)} kW`);

  const speedChange = Math.abs(speedRatio - 1);
  if (speedChange > 0.2) {
    warnings.push({
      level: 'warning',
      code: 'LARGE_SPEED_CHANGE',
      message: `转速变化 ${(speedChange * 100).toFixed(0)}%，超出快速估算的 20% 参考范围，必须按制造商泵曲线复核。`
    });
  }
  if (speedRatio > 1) {
    warnings.push({
      level: 'warning',
      code: 'OVERSPEED_REVIEW',
      message: '目标转速高于原工况，应同步复核最大允许转速、电机、轴承、密封和 NPSH。'
    });
  }
  warnings.push({
    level: 'info',
    code: 'AFFINITY_ESTIMATE',
    message: '结果只表示同一泵在几何相似、介质不变且效率近似不变时的相似工况；实际运行点需与系统曲线求交点。'
  });

  return {
    toolId: 'pump-affinity',
    title: '泵相似定律',
    inputs: input,
    normalizedInputs: [
      { key: 'flow1', value: `${input.flow1}` },
      { key: 'head1', value: `${input.head1}` },
      { key: 'power1', value: `${input.power1}` },
      { key: 'speed1', value: `${input.speed1}` },
      { key: 'targetMode', value: input.targetMode },
      { key: 'targetValue', value: `${input.targetValue}` }
    ],
    assumptions: [
      '同一泵几何不变，仅改变转速',
      '介质物性不变，泵效率近似不变',
      'P1 和 P2 是泵轴功率，不是电机铭牌功率',
      '反算目标是相似工况，不是系统实际交点',
      SOURCE_NOTE
    ],
    formulaTrace: trace,
    outputs: { speedRatio, speed2, flow2, head2, power2, flowRatio, headRatio, powerRatio },
    warnings,
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<PumpAffinityInput, PumpAffinityOutput>): FormattedResult {
  return {
    primary: {
      label: '目标流量 Q2',
      value: formatValue(result.outputs.flow2, 3),
      unit: 'm³/h',
      statusText: `n=${formatValue(result.outputs.speedRatio, 4)}`
    },
    secondary: [
      { label: '目标扬程 H2', value: formatValue(result.outputs.head2, 3), unit: 'm' },
      { label: '目标泵轴功率 P2', value: formatValue(result.outputs.power2, 3), unit: 'kW' },
      { label: '目标转速 N2', value: formatValue(result.outputs.speed2, 2), unit: 'rpm' },
      { label: '转速比', value: formatValue(result.outputs.speedRatio, 4), unit: '' },
      { label: '扬程倍率', value: formatValue(result.outputs.headRatio, 4), unit: '' },
      { label: '功率倍率', value: formatValue(result.outputs.powerRatio, 4), unit: '' }
    ],
    trace: result.formulaTrace,
    source: SOURCE_NOTE
  };
}

export function formatInputSummary(input: PumpAffinityInput): string {
  return `Q1=${formatValue(input.flow1, 2)} m³/h, H1=${formatValue(input.head1, 2)} m, ${input.targetMode}=${formatValue(input.targetValue, 2)}`;
}

export function targetModeLabel(mode: PumpAffinityTargetMode): string {
  if (mode === 'speed') return '目标转速 N2';
  if (mode === 'flow') return '目标流量 Q2';
  if (mode === 'head') return '目标扬程 H2';
  return '目标泵轴功率 P2';
}

export function targetModeUnit(mode: PumpAffinityTargetMode): string {
  if (mode === 'speed') return 'rpm';
  if (mode === 'flow') return 'm³/h';
  if (mode === 'head') return 'm';
  return 'kW';
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) return '--';
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? fixed.replace(/0+$/, '').replace(/\.$/, '') : fixed;
}

function resolveSpeedRatio(input: PumpAffinityInput): number {
  if (input.targetMode === 'speed') return input.targetValue / input.speed1;
  if (input.targetMode === 'flow') return input.targetValue / input.flow1;
  if (input.targetMode === 'head') return Math.sqrt(input.targetValue / input.head1);
  return Math.pow(input.targetValue / input.power1, 1 / 3);
}

function targetTrace(input: PumpAffinityInput, ratio: number): string {
  if (input.targetMode === 'speed') {
    return `转速比: n = N2/N1 = ${formatValue(input.targetValue, 3)}/${formatValue(input.speed1, 3)} = ${formatValue(ratio, 4)}`;
  }
  if (input.targetMode === 'flow') {
    return `由流量反算: n = Q2/Q1 = ${formatValue(input.targetValue, 3)}/${formatValue(input.flow1, 3)} = ${formatValue(ratio, 4)}`;
  }
  if (input.targetMode === 'head') {
    return `由扬程反算: n = sqrt(H2/H1) = sqrt(${formatValue(input.targetValue, 3)}/${formatValue(input.head1, 3)}) = ${formatValue(ratio, 4)}`;
  }
  return `由泵轴功率反算: n = cbrt(P2/P1) = cbrt(${formatValue(input.targetValue, 3)}/${formatValue(input.power1, 3)}) = ${formatValue(ratio, 4)}`;
}

function isTargetMode(mode: string): boolean {
  return mode === 'speed' || mode === 'flow' || mode === 'head' || mode === 'power';
}

function validatePositive(value: number, field: string, message: string, errors: ValidationIssue[]): void {
  if (!Number.isFinite(value) || value <= 0) {
    errors.push({ field, code: 'INVALID_POSITIVE_NUMBER', message });
  }
}
