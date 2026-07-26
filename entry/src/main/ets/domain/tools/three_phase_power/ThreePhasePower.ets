import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  getThreePhaseModes,
  THREE_PHASE_POWER_SOURCE,
  THREE_PHASE_POWER_SOURCE_STATUS,
  ThreePhaseModeOption
} from './ThreePhasePowerData';
import { ThreePhasePowerInput, ThreePhasePowerOutput } from './ThreePhasePowerTypes';

const SQRT_THREE: number = 1.7320508075688772;

export function defaultInput(): ThreePhasePowerInput {
  return {
    mode: 'current_to_power',
    lineVoltage: 400,
    current: 100,
    outputPower: 57.365,
    powerFactor: 0.9,
    efficiency: 92,
    lineLength: 50,
    resistance: 0.4,
    reactance: 0.08,
    maxVoltageDrop: 5
  };
}

export function getModes(): ThreePhaseModeOption[] {
  return getThreePhaseModes();
}

export function validate(input: ThreePhasePowerInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  if (input.mode !== 'current_to_power' && input.mode !== 'output_power_to_current') {
    errors.push({ field: 'mode', code: 'INVALID_MODE', message: '不支持的三相计算模式' });
  }
  validateRange(input.lineVoltage, 50, 35000, 'lineVoltage', '线电压应在 50..35000 V 范围内', errors);
  if (input.mode === 'current_to_power') {
    validatePositive(input.current, 'current', '线电流应大于 0 A', errors);
  } else if (input.mode === 'output_power_to_current') {
    validatePositive(input.outputPower, 'outputPower', '目标输出功率应大于 0 kW', errors);
  }
  validateRange(input.powerFactor, 0.01, 1, 'powerFactor', '功率因数应在 0.01..1 范围内', errors);
  validateRange(input.efficiency, 1, 100, 'efficiency', '效率应在 1..100% 范围内', errors);
  validateRange(input.lineLength, 0, 100000, 'lineLength', '线路单程长度应在 0..100000 m 范围内', errors);
  validateRange(input.resistance, 0, 100, 'resistance', '每相电阻应在 0..100 ohm/km 范围内', errors);
  validateRange(input.reactance, 0, 100, 'reactance', '每相电抗应在 0..100 ohm/km 范围内', errors);
  validateRange(input.maxVoltageDrop, 0.1, 20, 'maxVoltageDrop', '允许电压降应在 0.1..20% 范围内', errors);

  if (errors.length === 0) {
    const current = resolveCurrent(input);
    const voltageDrop = calculateVoltageDrop(input, current);
    if (voltageDrop >= input.lineVoltage) {
      errors.push({
        field: 'lineLength',
        code: 'VOLTAGE_DROP_EXCEEDS_SOURCE',
        message: '近似电压降达到或超过源线电压，输入工况无效或已超出线性电压降模型范围'
      });
    }
  }
  return { valid: errors.length === 0, errors };
}

export function calculate(input: ThreePhasePowerInput): CalcResult<ThreePhasePowerInput, ThreePhasePowerOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const efficiency = input.efficiency / 100;
  const current = resolveCurrent(input);
  const apparentPower = SQRT_THREE * input.lineVoltage * current / 1000;
  const inputActivePower = apparentPower * input.powerFactor;
  const usefulOutputPower = inputActivePower * efficiency;
  const phaseAngle = Math.acos(input.powerFactor) * 180 / Math.PI;
  const reactivePower = apparentPower * Math.sin(Math.acos(input.powerFactor));
  const voltageDrop = calculateVoltageDrop(input, current);
  const voltageDropPercent = voltageDrop / input.lineVoltage * 100;
  const receivingVoltage = input.lineVoltage - voltageDrop;
  const lineResistance = input.resistance * input.lineLength / 1000;
  const lineLoss = 3 * current * current * lineResistance / 1000;

  return {
    toolId: 'three-phase-power',
    title: '三相电功率',
    inputs: input,
    normalizedInputs: [
      { key: 'mode', value: input.mode },
      { key: 'lineVoltage', value: `${formatValue(input.lineVoltage, 2)} V` },
      { key: 'current', value: `${formatValue(current, 3)} A` },
      { key: 'powerFactor', value: formatValue(input.powerFactor, 3) },
      { key: 'efficiency', value: `${formatValue(input.efficiency, 2)} %` },
      { key: 'lineLength', value: `${formatValue(input.lineLength, 2)} m` }
    ],
    assumptions: [
      '三相电压、电流和功率因数平衡，输入电压为线电压 RMS。',
      '功率因数按滞后负载处理，效率用于电气输入功率与有用输出功率之间的换算。',
      '电压降采用用户给定每相 R/X 的集中末端负载近似式。',
      `sourceStatus=${THREE_PHASE_POWER_SOURCE_STATUS}`
    ],
    formulaTrace: [
      `S=sqrt(3)*U_L*I=${formatValue(apparentPower, 4)} kVA`,
      `P_in=S*PF=${formatValue(apparentPower, 4)}*${formatValue(input.powerFactor, 3)}=${formatValue(inputActivePower, 4)} kW`,
      `P_out=P_in*eta=${formatValue(inputActivePower, 4)}*${formatValue(efficiency, 4)}=${formatValue(usefulOutputPower, 4)} kW`,
      `Q=S*sin(acos(PF))=${formatValue(reactivePower, 4)} kvar`,
      `dU=sqrt(3)*I*L*(R*PF+X*sin(phi))/1000=${formatValue(voltageDrop, 4)} V`,
      `dU%=${formatValue(voltageDropPercent, 4)}%, U_receive=${formatValue(receivingVoltage, 3)} V`,
      `P_loss=3*I^2*R*L/1000/1000=${formatValue(lineLoss, 4)} kW`
    ],
    outputs: {
      current,
      apparentPower,
      inputActivePower,
      usefulOutputPower,
      reactivePower,
      phaseAngle,
      voltageDrop,
      voltageDropPercent,
      receivingVoltage,
      lineLoss,
      sourceStatus: THREE_PHASE_POWER_SOURCE_STATUS
    },
    warnings: buildWarnings(input, current, inputActivePower, voltageDropPercent, lineLoss),
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<ThreePhasePowerInput, ThreePhasePowerOutput>): FormattedResult {
  const currentMode = result.inputs.mode === 'current_to_power';
  return {
    primary: currentMode ? {
      label: '有用输出功率', value: formatValue(result.outputs.usefulOutputPower, 3), unit: 'kW', statusText: '平衡三相估算'
    } : {
      label: '所需线电流', value: formatValue(result.outputs.current, 3), unit: 'A', statusText: '平衡三相估算'
    },
    secondary: [
      { label: '电气输入有功功率', value: formatValue(result.outputs.inputActivePower, 3), unit: 'kW' },
      { label: '视在功率', value: formatValue(result.outputs.apparentPower, 3), unit: 'kVA' },
      { label: '无功功率（滞后）', value: formatValue(result.outputs.reactivePower, 3), unit: 'kvar' },
      { label: '功率因数角', value: formatValue(result.outputs.phaseAngle, 2), unit: 'deg' },
      { label: '线电压降', value: formatValue(result.outputs.voltageDrop, 3), unit: 'V' },
      { label: '电压降比例', value: formatValue(result.outputs.voltageDropPercent, 3), unit: '%' },
      { label: '线路有功损耗', value: formatValue(result.outputs.lineLoss, 3), unit: 'kW' }
    ],
    trace: result.formulaTrace,
    source: `${THREE_PHASE_POWER_SOURCE}; status=${result.outputs.sourceStatus}`
  };
}

export function formatInputSummary(input: ThreePhasePowerInput): string {
  const demand = input.mode === 'current_to_power' ? `I=${formatValue(input.current, 2)} A` :
    `Pout=${formatValue(input.outputPower, 2)} kW`;
  return `${demand}, U=${formatValue(input.lineVoltage, 1)} V, PF=${formatValue(input.powerFactor, 3)}, eta=${formatValue(input.efficiency, 1)}%`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? (fixed.replace(/0+$/, '').replace(/\.$/, '') || '0') : fixed;
}

function resolveCurrent(input: ThreePhasePowerInput): number {
  if (input.mode === 'current_to_power') {
    return input.current;
  }
  return input.outputPower * 1000 /
    (SQRT_THREE * input.lineVoltage * input.powerFactor * (input.efficiency / 100));
}

function calculateVoltageDrop(input: ThreePhasePowerInput, current: number): number {
  const sine = Math.sin(Math.acos(input.powerFactor));
  return SQRT_THREE * current * input.lineLength / 1000 *
    (input.resistance * input.powerFactor + input.reactance * sine);
}

function buildWarnings(
  input: ThreePhasePowerInput,
  current: number,
  inputActivePower: number,
  voltageDropPercent: number,
  lineLoss: number
): CalcWarning[] {
  const warnings: CalcWarning[] = [{
    level: 'warning', code: 'BALANCED_SCREENING_ONLY',
    message: '仅用于平衡三相初步估算，不替代电缆载流量、短路、保护整定、谐波、不平衡和法规校核。'
  }];
  if (input.powerFactor < 0.8) {
    warnings.push({ level: 'warning', code: 'LOW_POWER_FACTOR', message: '功率因数低于 0.8，电流、无功和电压降可能显著增加。' });
  }
  if (input.efficiency < 80) {
    warnings.push({ level: 'warning', code: 'LOW_EFFICIENCY', message: '效率低于 80%，请核对其定义、负载点和设备数据。' });
  }
  if (input.lineLength === 0 || (input.resistance === 0 && input.reactance === 0)) {
    warnings.push({
      level: 'info', code: 'VOLTAGE_DROP_NOT_MODELED',
      message: '线路长度为 0 或 R/X 均为 0，电压降与线路损耗未形成有效筛查。'
    });
  } else if (voltageDropPercent > input.maxVoltageDrop) {
    warnings.push({
      level: 'danger', code: 'VOLTAGE_DROP_LIMIT_EXCEEDED',
      message: `近似电压降 ${formatValue(voltageDropPercent, 2)}% 超过输入限值 ${formatValue(input.maxVoltageDrop, 2)}%。`
    });
  }
  if (current > 1000) {
    warnings.push({ level: 'warning', code: 'HIGH_LINE_CURRENT', message: '线电流超过 1000 A，需专项复核母线、并联回路、温升和保护配合。' });
  }
  if (inputActivePower > 0 && lineLoss / inputActivePower > 0.03) {
    warnings.push({ level: 'warning', code: 'HIGH_LINE_LOSS', message: '估算线路有功损耗超过输入有功功率的 3%。' });
  }
  return warnings;
}

function validatePositive(value: number, field: string, message: string, errors: ValidationIssue[]): void {
  if (!Number.isFinite(value) || value <= 0) {
    errors.push({ field, code: 'INVALID_POSITIVE_NUMBER', message });
  }
}

function validateRange(
  value: number, minimum: number, maximum: number, field: string,
  message: string, errors: ValidationIssue[]
): void {
  if (!Number.isFinite(value) || value < minimum || value > maximum) {
    errors.push({ field, code: 'VALUE_OUT_OF_RANGE', message });
  }
}
