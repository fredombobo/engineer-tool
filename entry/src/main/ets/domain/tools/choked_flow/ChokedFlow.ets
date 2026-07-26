import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  CHOKED_FLOW_SOURCE,
  CHOKED_FLOW_SOURCE_STATUS,
  findChokedFlowGasPreset,
  getChokedFlowGasPresets
} from './ChokedFlowData';
import { ChokedFlowGasPreset, ChokedFlowInput, ChokedFlowOutput } from './ChokedFlowTypes';

export function defaultInput(): ChokedFlowInput {
  return {
    p1: 500,
    p2: 450,
    xT: 0.72,
    k: 1.4,
    gasId: 'air'
  };
}

export function getGasPresets(): ChokedFlowGasPreset[] {
  return getChokedFlowGasPresets();
}

export function validate(input: ChokedFlowInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  validatePositive(input.p1, 'p1', '上游压力 P1 应大于 0 kPa(abs)', errors);
  if (!Number.isFinite(input.p2) || input.p2 < 0) {
    errors.push({ field: 'p2', code: 'INVALID_DOWNSTREAM_PRESSURE', message: '下游压力 P2 应大于或等于 0 kPa(abs)' });
  }
  if (Number.isFinite(input.p1) && Number.isFinite(input.p2) && input.p2 >= input.p1) {
    errors.push({ field: 'p2', code: 'DOWNSTREAM_NOT_LOWER', message: '下游压力 P2 必须小于上游压力 P1' });
  }
  if (!Number.isFinite(input.xT) || input.xT <= 0 || input.xT > 1) {
    errors.push({ field: 'xT', code: 'INVALID_XT', message: 'xT 系数应位于 (0, 1] 区间' });
  }
  if (!Number.isFinite(input.k) || input.k <= 1 || input.k > 2) {
    errors.push({ field: 'k', code: 'INVALID_HEAT_CAPACITY_RATIO', message: '绝热指数 k 应位于 (1, 2] 区间' });
  }
  const preset = findChokedFlowGasPreset(input.gasId);
  if (preset === undefined) {
    errors.push({ field: 'gasId', code: 'UNKNOWN_GAS_PRESET', message: '请选择已知气体预设或自定义介质' });
  } else if (preset.id !== 'custom' && Number.isFinite(input.k) && Math.abs(input.k - preset.k) > 0.000001) {
    errors.push({ field: 'k', code: 'GAS_PRESET_PROPERTY_MISMATCH', message: '手工修改 k 后应切换为自定义介质，避免预设身份与物性不一致' });
  }
  return { valid: errors.length === 0, errors };
}

export function calculate(input: ChokedFlowInput): CalcResult<ChokedFlowInput, ChokedFlowOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const preset = findChokedFlowGasPreset(input.gasId);
  const gasName = preset ? preset.name : input.gasId;
  const pressureDropRatio = (input.p1 - input.p2) / input.p1;
  const fk = input.k / 1.4;
  const criticalRatio = fk * input.xT;
  const criticalDownstreamPressure = input.p1 * (1 - criticalRatio);
  const chokeReachable = criticalRatio <= 1;
  const isChoked = chokeReachable && pressureDropRatio + 1e-12 >= criticalRatio;
  const margin = criticalRatio - pressureDropRatio;
  const warnings = buildWarnings(input, isChoked, chokeReachable, margin, preset);
  const trace: string[] = [
    `压差比: x=(P1-P2)/P1=(${formatValue(input.p1, 3)}-${formatValue(input.p2, 3)})/${formatValue(input.p1, 3)}=${formatValue(pressureDropRatio, 4)}`,
    `比热比修正: Fk=k/1.4=${formatValue(input.k, 4)}/1.4=${formatValue(fk, 4)}`,
    `临界压差比: xcrit=Fk*xT=${formatValue(fk, 4)}*${formatValue(input.xT, 4)}=${formatValue(criticalRatio, 4)}`,
    `临界下游压力: P2,crit=P1*(1-xcrit)=${formatValue(input.p1, 3)}*(1-${formatValue(criticalRatio, 4)})=${formatValue(criticalDownstreamPressure, 3)} kPa(abs)`,
    isChoked
      ? `判定: x ${formatValue(pressureDropRatio, 4)} >= xcrit ${formatValue(criticalRatio, 4)}，发生阻塞流。`
      : `判定: x ${formatValue(pressureDropRatio, 4)} < xcrit ${formatValue(criticalRatio, 4)}，非阻塞流，裕度=${formatValue(margin, 4)}。`
  ];

  return {
    toolId: 'choked-flow',
    title: '气体阻塞流判断',
    inputs: input,
    normalizedInputs: [
      { key: 'gas', value: gasName },
      { key: 'p1', value: `${input.p1} kPa(abs)` },
      { key: 'p2', value: `${input.p2} kPa(abs)` },
      { key: 'xT', value: `${input.xT}` },
      { key: 'k', value: `${input.k}` }
    ],
    assumptions: [
      '按 ISA 75.01.01 xT 系数法判断气体调节阀阻塞流。',
      '阻塞流条件为 x >= Fk*xT，其中 x=(P1-P2)/P1，Fk=k/1.4。',
      'xT 必须来自具体阀型或厂家数据；页面默认值只用于初步判断。',
      `sourceStatus=${CHOKED_FLOW_SOURCE_STATUS}`
    ],
    formulaTrace: trace,
    outputs: {
      pressureDropRatio,
      fk,
      criticalRatio,
      criticalDownstreamPressure,
      isChoked,
      chokeReachable,
      margin,
      gasName,
      sourceStatus: CHOKED_FLOW_SOURCE_STATUS
    },
    warnings,
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<ChokedFlowInput, ChokedFlowOutput>): FormattedResult {
  return {
    primary: {
      label: '判断结果',
      value: result.outputs.isChoked ? '阻塞流' : '非阻塞流',
      unit: '',
      statusText: result.outputs.isChoked
        ? `x=${formatValue(result.outputs.pressureDropRatio, 3)} >= xcrit=${formatValue(result.outputs.criticalRatio, 3)}`
        : `裕度 ${formatValue(result.outputs.margin, 4)}`
    },
    secondary: [
      { label: '气体', value: result.outputs.gasName, unit: '' },
      { label: 'x=(P1-P2)/P1', value: formatValue(result.outputs.pressureDropRatio, 4), unit: '' },
      { label: 'Fk=k/1.4', value: formatValue(result.outputs.fk, 4), unit: '' },
      { label: 'xcrit=Fk*xT', value: formatValue(result.outputs.criticalRatio, 4), unit: '' },
      { label: '临界下游压力 P2,crit', value: formatValue(result.outputs.criticalDownstreamPressure, 3), unit: 'kPa(abs)' },
      { label: 'xT 系数', value: formatValue(result.inputs.xT, 4), unit: '' },
      { label: '裕度', value: formatValue(result.outputs.margin, 4), unit: '' }
    ],
    trace: result.formulaTrace,
    source: `${CHOKED_FLOW_SOURCE}; status=${result.outputs.sourceStatus}`
  };
}

export function formatInputSummary(input: ChokedFlowInput): string {
  const preset = findChokedFlowGasPreset(input.gasId);
  return `${preset ? preset.name : input.gasId}, P1=${formatValue(input.p1, 1)} kPa(abs), P2=${formatValue(input.p2, 1)} kPa(abs), xT=${formatValue(input.xT, 3)}, k=${formatValue(input.k, 3)}`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? (fixed.replace(/0+$/, '').replace(/\.$/, '') || '0') : fixed;
}

function buildWarnings(input: ChokedFlowInput, isChoked: boolean, chokeReachable: boolean, margin: number, preset: ChokedFlowGasPreset | undefined): CalcWarning[] {
  const warnings: CalcWarning[] = [];
  if (isChoked) {
    warnings.push({
      level: 'warning',
      code: 'CHOKED_FLOW',
      message: `阻塞流发生：x 已达到或超过 Fk*xT，通过阀门的质量流量不再随下游压力继续降低而线性增加。`
    });
  } else if (!chokeReachable) {
    warnings.push({
      level: 'info',
      code: 'CHOKE_UNREACHABLE_WITH_INPUTS',
      message: '当前 Fk*xT 大于 1；在 P2 不低于绝对真空的输入范围内无法达到该临界压差比，请复核 k 与 xT。'
    });
  } else if (margin < 0.05) {
    warnings.push({
      level: 'info',
      code: 'NEAR_CHOKED_FLOW',
      message: `当前距离阻塞流裕度仅 ${formatValue(margin, 4)}，建议复核 xT、阀型和最大压差工况。`
    });
  }
  if (preset && (preset.id === 'chlorine' || preset.id === 'hydrogen' || preset.id === 'oxygen' || preset.id === 'methane')) {
    warnings.push({
      level: 'danger',
      code: 'HAZARDOUS_GAS',
      message: preset.note
    });
  }
  warnings.push({
    level: 'info',
    code: 'XT_REQUIRES_VALVE_DATA',
    message: 'xT 是阀型相关参数，正式选型必须使用厂家阀门数据，而不是只用典型值。'
  });
  warnings.push({
    level: 'info',
    code: 'K_REQUIRES_DUTY_PROPERTY',
    message: '预设 k 仅是典型值；正式判断应使用介质在实际温度、压力和相态下的比热比。'
  });
  return warnings;
}

function validatePositive(value: number, field: string, message: string, errors: ValidationIssue[]): void {
  if (!Number.isFinite(value) || value <= 0) {
    errors.push({ field, code: 'INVALID_POSITIVE_NUMBER', message });
  }
}
