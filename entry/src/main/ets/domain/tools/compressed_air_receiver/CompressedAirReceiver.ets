import { CalcResult, CalcWarning, FormattedPrimaryResult, FormattedResult, ValidationIssue, ValidationResult } from '../../core/Models';
import { COMPRESSED_AIR_SOURCE, COMPRESSED_AIR_SOURCE_STATUS, CompressedAirModeOption, getCompressedAirModes } from './CompressedAirReceiverData';
import { CompressedAirReceiverInput, CompressedAirReceiverOutput } from './CompressedAirReceiverTypes';

export function defaultInput(): CompressedAirReceiverInput {
  return { mode: 'available_storage', receiverVolume: 1, highPressure: 800, lowPressure: 600,
    duration: 60, standardFlow: 2, gasTemperature: 20, standardTemperature: 20, standardPressure: 101.325 };
}

export function getModes(): CompressedAirModeOption[] { return getCompressedAirModes(); }

export function validate(input: CompressedAirReceiverInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  if (input.mode !== 'available_storage' && input.mode !== 'receiver_size' && input.mode !== 'pressure_decay_leak') {
    errors.push({ field: 'mode', code: 'INVALID_MODE', message: '不支持的压缩空气计算模式' });
  }
  if (input.mode !== 'receiver_size') validatePositive(input.receiverVolume, 'receiverVolume', '储气罐/系统几何容积应大于 0 m3', errors);
  validateRange(input.highPressure, 1, 5000, 'highPressure', '高压应在 1..5000 kPa(a) 范围内', errors);
  validateRange(input.lowPressure, 1, 5000, 'lowPressure', '低压应在 1..5000 kPa(a) 范围内', errors);
  if (Number.isFinite(input.highPressure) && Number.isFinite(input.lowPressure) && input.highPressure <= input.lowPressure) {
    errors.push({ field: 'lowPressure', code: 'PRESSURE_ORDER_INVALID', message: '高压必须严格大于低压' });
  }
  if (input.mode === 'receiver_size' || input.mode === 'pressure_decay_leak') {
    validatePositive(input.duration, 'duration', '持续/压降时间应大于 0 s', errors);
  }
  if (input.mode === 'receiver_size') validatePositive(input.standardFlow, 'standardFlow', '标准状态需求流量应大于 0 Sm3/min', errors);
  validateRange(input.gasTemperature, -100, 200, 'gasTemperature', '罐内平均气体温度应在 -100..200 degC 范围内', errors);
  validateRange(input.standardTemperature, -100, 100, 'standardTemperature', '标准状态温度应在 -100..100 degC 范围内', errors);
  validateRange(input.standardPressure, 1, 500, 'standardPressure', '标准状态绝对压力应在 1..500 kPa(a) 范围内', errors);
  return { valid: errors.length === 0, errors };
}

export function calculate(input: CompressedAirReceiverInput): CalcResult<CompressedAirReceiverInput, CompressedAirReceiverOutput> {
  const validation = validate(input);
  if (!validation.valid) throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  const pressureDifference = input.highPressure - input.lowPressure;
  const temperatureFactor = (input.standardTemperature + 273.15) / (input.gasTemperature + 273.15);
  let receiverVolume = input.receiverVolume;
  let standardVolume = receiverVolume * pressureDifference / input.standardPressure * temperatureFactor;
  let standardFlow = 0;
  let duration = input.duration;
  if (input.mode === 'receiver_size') {
    standardFlow = input.standardFlow;
    standardVolume = standardFlow * duration / 60;
    receiverVolume = standardVolume * input.standardPressure / pressureDifference / temperatureFactor;
  } else if (input.mode === 'pressure_decay_leak') {
    standardFlow = standardVolume / (duration / 60);
  }

  return {
    toolId: 'compressed-air-receiver', title: '压缩空气储气与泄漏', inputs: input,
    normalizedInputs: [
      { key: 'mode', value: input.mode },
      { key: 'highPressure', value: `${formatValue(input.highPressure, 3)} kPa(a)` },
      { key: 'lowPressure', value: `${formatValue(input.lowPressure, 3)} kPa(a)` },
      { key: 'standardState', value: `${formatValue(input.standardTemperature, 2)} degC, ${formatValue(input.standardPressure, 3)} kPa(a)` }
    ],
    assumptions: [
      '压力均为绝对压力，标准体积仅对应用户输入的标准温压。',
      '过程按理想气体、罐内均匀温度和等温压力变化估算。',
      '压降估漏要求隔离压缩机和所有正常用气点，系统有效容积已知。',
      `sourceStatus=${COMPRESSED_AIR_SOURCE_STATUS}`
    ],
    formulaTrace: [
      `dP=P_high-P_low=${formatValue(pressureDifference, 3)} kPa`,
      `V_s=V*dP/P_s*T_s/T_g=${formatValue(standardVolume, 5)} Sm3`,
      input.mode === 'receiver_size' ? `V=Q_s*t*P_s/dP*T_g/T_s=${formatValue(receiverVolume, 5)} m3` :
        (input.mode === 'pressure_decay_leak' ? `Q_leak=V_s/(t/60)=${formatValue(standardFlow, 5)} Sm3/min` : 'storage mode: standard flow is not inferred')
    ],
    outputs: { receiverVolume, pressureDifference, standardVolume, standardFlow, duration, sourceStatus: COMPRESSED_AIR_SOURCE_STATUS },
    warnings: buildWarnings(input, receiverVolume, standardFlow), createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<CompressedAirReceiverInput, CompressedAirReceiverOutput>): FormattedResult {
  const mode = result.inputs.mode;
  const primary: FormattedPrimaryResult = mode === 'receiver_size' ?
    { label: '所需储气罐容积', value: formatValue(result.outputs.receiverVolume, 3), unit: 'm3', statusText: '等温理想气体估算' } :
    (mode === 'pressure_decay_leak' ?
      { label: '标准状态泄漏流量', value: formatValue(result.outputs.standardFlow, 3), unit: 'Sm3/min', statusText: '隔离压降估算' } :
      { label: '可用标准储气量', value: formatValue(result.outputs.standardVolume, 3), unit: 'Sm3', statusText: '自定义标准状态' });
  return { primary, secondary: [
    { label: '几何容积', value: formatValue(result.outputs.receiverVolume, 3), unit: 'm3' },
    { label: '压力差', value: formatValue(result.outputs.pressureDifference, 3), unit: 'kPa' },
    { label: '标准体积', value: formatValue(result.outputs.standardVolume, 3), unit: 'Sm3' },
    { label: '标准流量', value: mode === 'available_storage' ? '--' : formatValue(result.outputs.standardFlow, 3), unit: 'Sm3/min' },
    { label: '持续时间', value: mode === 'available_storage' ? '--' : formatValue(result.outputs.duration, 2), unit: 's' }
  ], trace: result.formulaTrace, source: `${COMPRESSED_AIR_SOURCE}; status=${result.outputs.sourceStatus}` };
}

export function formatInputSummary(input: CompressedAirReceiverInput): string {
  return `${input.mode}, P=${formatValue(input.highPressure, 1)}->${formatValue(input.lowPressure, 1)} kPa(a), V=${formatValue(input.receiverVolume, 2)} m3`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) return '--';
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? (fixed.replace(/0+$/, '').replace(/\.$/, '') || '0') : fixed;
}

function buildWarnings(input: CompressedAirReceiverInput, receiverVolume: number, standardFlow: number): CalcWarning[] {
  const warnings: CalcWarning[] = [{ level: 'warning', code: 'ISOTHERMAL_SCREENING_ONLY',
    message: '仅为理想气体等温筛查；快速充放气、温度恢复、管网压降、压缩机控制和安全容积需专项分析。' }];
  if (Math.abs(input.standardTemperature - 20) > 0.001 || Math.abs(input.standardPressure - 101.325) > 0.001) {
    warnings.push({ level: 'info', code: 'CUSTOM_STANDARD_STATE', message: '当前 Sm3 使用自定义标准温压，比较流量或设备铭牌前必须确认基准一致。' });
  }
  if ((input.highPressure - input.lowPressure) / input.highPressure > 0.5) {
    warnings.push({ level: 'warning', code: 'LARGE_PRESSURE_SWING', message: '压力变化超过高压的 50%，等温与恒温假设误差可能增大。' });
  }
  if (input.mode === 'receiver_size' && receiverVolume > 100) {
    warnings.push({ level: 'warning', code: 'LARGE_RECEIVER_RESULT', message: '反算容积超过 100 m3，应复核负荷持续时间、允许压差和供气策略。' });
  }
  if (input.mode === 'pressure_decay_leak' && standardFlow > 10) {
    warnings.push({ level: 'warning', code: 'LARGE_LEAK_RATE', message: '估算泄漏流量超过 10 Sm3/min，应核对系统有效容积和隔离状态。' });
  }
  return warnings;
}

function validatePositive(value: number, field: string, message: string, errors: ValidationIssue[]): void {
  if (!Number.isFinite(value) || value <= 0) errors.push({ field, code: 'INVALID_POSITIVE_NUMBER', message });
}
function validateRange(value: number, min: number, max: number, field: string, message: string, errors: ValidationIssue[]): void {
  if (!Number.isFinite(value) || value < min || value > max) errors.push({ field, code: 'VALUE_OUT_OF_RANGE', message });
}
