import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  MOTOR_POWER_GRADES,
  MOTOR_POWER_SOURCE,
  MOTOR_POWER_SOURCE_STATUS
} from '../pump_power/PumpPowerData';
import { FanPowerInput, FanPowerOutput } from './FanPowerTypes';

const DEFAULT_TRANSMISSION_EFFICIENCY = 98;
const DEFAULT_SAFETY_FACTOR = 1.15;
const FAN_POWER_SOURCE = 'GB/T 1236-2017 (current) and ANSI/AMCA 210-25 / ASHRAE 51-25 fan aerodynamic performance terminology';
const SELECTION_FACTOR_SOURCE = 'Reference-project transmission efficiency 98% and safety factor 1.15; source status partial';

export function defaultInput(): FanPowerInput {
  return {
    flow: 5000,
    totalPressure: 1200,
    fanTotalEfficiencyPercent: 75,
    transmissionEfficiencyPercent: DEFAULT_TRANSMISSION_EFFICIENCY,
    safetyFactor: DEFAULT_SAFETY_FACTOR
  };
}

export function validate(input: FanPowerInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  validatePositive(input.flow, 'flow', '请输入大于 0 的风量', errors);
  validatePositive(input.totalPressure, 'totalPressure', '请输入大于 0 的风机全压升', errors);
  validatePercent(input.fanTotalEfficiencyPercent, 'fanTotalEfficiencyPercent', '风机全压效率应在 0% 到 100% 之间', errors);
  if (input.transmissionEfficiencyPercent !== undefined) {
    validatePercent(input.transmissionEfficiencyPercent, 'transmissionEfficiencyPercent', '传动效率应在 0% 到 100% 之间', errors);
  }
  if (input.safetyFactor !== undefined && (!Number.isFinite(input.safetyFactor) || input.safetyFactor < 1)) {
    errors.push({ field: 'safetyFactor', code: 'INVALID_SAFETY_FACTOR', message: '安全系数应大于或等于 1' });
  }
  return { valid: errors.length === 0, errors };
}

export function calculate(input: FanPowerInput): CalcResult<FanPowerInput, FanPowerOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const warnings: CalcWarning[] = [];
  const trace: string[] = [];
  const transmissionEfficiencyPercent = input.transmissionEfficiencyPercent !== undefined
    ? input.transmissionEfficiencyPercent
    : DEFAULT_TRANSMISSION_EFFICIENCY;
  const safetyFactor = input.safetyFactor !== undefined ? input.safetyFactor : DEFAULT_SAFETY_FACTOR;
  const fanTotalEfficiency = input.fanTotalEfficiencyPercent / 100;
  const transmissionEfficiency = transmissionEfficiencyPercent / 100;

  const airPower = input.flow * input.totalPressure / 3600 / 1000;
  const fanShaftPower = airPower / fanTotalEfficiency;
  const transmissionInputPower = fanShaftPower / transmissionEfficiency;
  const calculatedMotorPower = transmissionInputPower * safetyFactor;
  const recommendedMotorPower = selectMotorPower(calculatedMotorPower);
  const motorGradeAvailable = recommendedMotorPower > 0;
  const powerMarginPercent = motorGradeAvailable
    ? (recommendedMotorPower - calculatedMotorPower) / calculatedMotorPower * 100
    : 0;

  trace.push(`空气功率: Pair = Q×ΔPt/3600/1000 = ${formatValue(input.flow, 2)}×${formatValue(input.totalPressure, 2)}/3600/1000 = ${formatValue(airPower, 3)} kW`);
  trace.push(`风机轴功率: Pfan = Pair/ηt = ${formatValue(airPower, 3)}/${formatValue(fanTotalEfficiency, 4)} = ${formatValue(fanShaftPower, 3)} kW`);
  trace.push(`传动输入功率: Pdrive = Pfan/ηtr = ${formatValue(fanShaftPower, 3)}/${formatValue(transmissionEfficiency, 4)} = ${formatValue(transmissionInputPower, 3)} kW`);
  trace.push(`电机需求输出: Pmotor = Pdrive×K = ${formatValue(transmissionInputPower, 3)}×${formatValue(safetyFactor, 2)} = ${formatValue(calculatedMotorPower, 3)} kW`);
  trace.push(motorGradeAvailable
    ? `标准功率档: ${formatValue(calculatedMotorPower, 3)} kW -> ${formatValue(recommendedMotorPower, 2)} kW`
    : `电机需求 ${formatValue(calculatedMotorPower, 3)} kW 超出内置功率档上限，不生成伪标准推荐`);

  if (input.fanTotalEfficiencyPercent < 50) {
    warnings.push({ level: 'warning', code: 'LOW_FAN_EFFICIENCY', message: `风机全压效率 ${formatValue(input.fanTotalEfficiencyPercent, 1)}% 较低，请复核风机选型和运行点。` });
  }
  if (input.fanTotalEfficiencyPercent > 90) {
    warnings.push({ level: 'info', code: 'HIGH_FAN_EFFICIENCY', message: '风机全压效率高于 90%，请确认该值来自厂家性能曲线或测试数据。' });
  }
  if (!motorGradeAvailable) {
    warnings.push({ level: 'danger', code: 'MOTOR_POWER_OUT_OF_RANGE', message: '电机需求超出内置标准功率档上限，必须按制造商样本、电压、极数、启动和调速方案专项选型。' });
  } else if (powerMarginPercent < 5) {
    warnings.push({ level: 'info', code: 'LOW_STANDARD_MARGIN', message: `标准档余量 ${formatValue(powerMarginPercent, 1)}%，建议复核启动方式和工况波动。` });
  }
  if (input.transmissionEfficiencyPercent === undefined) {
    warnings.push({ level: 'info', code: 'DEFAULT_TRANSMISSION_EFFICIENCY', message: '未输入传动效率，已使用参考默认值 98%，应按直联、联轴器或带传动实际方案复核。' });
  }
  if (input.safetyFactor === undefined) {
    warnings.push({ level: 'info', code: 'DEFAULT_SAFETY_FACTOR', message: '未输入安全系数，已使用参考默认值 1.15，应按启动、密度、调节和工况波动复核。' });
  }
  warnings.push({ level: 'info', code: 'PRESSURE_EFFICIENCY_BASIS', message: '本工具使用风机全压升与同一工况的风机全压效率；不得与静压效率混用。' });

  return {
    toolId: 'fan-power',
    title: '风机功率',
    inputs: input,
    normalizedInputs: [
      { key: 'flow', value: `${input.flow}` },
      { key: 'totalPressure', value: `${input.totalPressure}` },
      { key: 'fanTotalEfficiencyPercent', value: `${input.fanTotalEfficiencyPercent}` },
      { key: 'transmissionEfficiencyPercent', value: `${transmissionEfficiencyPercent}` },
      { key: 'safetyFactor', value: `${safetyFactor}` }
    ],
    assumptions: [
      '全压空气功率 Pair=Q×ΔPt/3600/1000',
      '风机全压效率只用于空气功率到风机轴功率',
      '传动效率只用于风机轴与电机输出之间，避免重复计入机械损失',
      FAN_POWER_SOURCE,
      SELECTION_FACTOR_SOURCE,
      `${MOTOR_POWER_SOURCE} (${MOTOR_POWER_SOURCE_STATUS})`
    ],
    formulaTrace: trace,
    outputs: {
      airPower,
      fanShaftPower,
      transmissionInputPower,
      calculatedMotorPower,
      recommendedMotorPower,
      motorGradeAvailable,
      powerMarginPercent,
      transmissionEfficiencyPercent,
      safetyFactor
    },
    warnings,
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<FanPowerInput, FanPowerOutput>): FormattedResult {
  return {
    primary: {
      label: result.outputs.motorGradeAvailable ? '推荐电机输出' : '电机需求输出',
      value: formatValue(result.outputs.motorGradeAvailable ? result.outputs.recommendedMotorPower : result.outputs.calculatedMotorPower, 3),
      unit: 'kW',
      statusText: result.outputs.motorGradeAvailable ? `${formatValue(result.outputs.calculatedMotorPower, 3)} kW 计算值` : '超出内置功率档'
    },
    secondary: [
      { label: '空气功率', value: formatValue(result.outputs.airPower, 3), unit: 'kW' },
      { label: '风机轴功率', value: formatValue(result.outputs.fanShaftPower, 3), unit: 'kW' },
      { label: '传动输入功率', value: formatValue(result.outputs.transmissionInputPower, 3), unit: 'kW' },
      { label: '电机需求输出', value: formatValue(result.outputs.calculatedMotorPower, 3), unit: 'kW' },
      { label: '标准档余量', value: result.outputs.motorGradeAvailable ? formatValue(result.outputs.powerMarginPercent, 1) : '--', unit: '%' },
      { label: '传动效率', value: formatValue(result.outputs.transmissionEfficiencyPercent, 1), unit: '%' },
      { label: '安全系数', value: formatValue(result.outputs.safetyFactor, 2), unit: '' }
    ],
    trace: result.formulaTrace,
    source: `${FAN_POWER_SOURCE}; ${MOTOR_POWER_SOURCE} (${MOTOR_POWER_SOURCE_STATUS})`
  };
}

export function formatInputSummary(input: FanPowerInput): string {
  return `Q=${formatValue(input.flow, 2)} m³/h, ΔPt=${formatValue(input.totalPressure, 1)} Pa, ηt=${formatValue(input.fanTotalEfficiencyPercent, 1)}%`;
}

export function selectMotorPower(power: number): number {
  for (let index = 0; index < MOTOR_POWER_GRADES.length; index++) {
    const grade = MOTOR_POWER_GRADES[index];
    if (grade.power >= power) return grade.power;
  }
  return 0;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) return '--';
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? fixed.replace(/0+$/, '').replace(/\.$/, '') : fixed;
}

function validatePositive(value: number, field: string, message: string, errors: ValidationIssue[]): void {
  if (!Number.isFinite(value) || value <= 0) errors.push({ field, code: 'INVALID_POSITIVE_NUMBER', message });
}

function validatePercent(value: number, field: string, message: string, errors: ValidationIssue[]): void {
  if (!Number.isFinite(value) || value <= 0 || value > 100) errors.push({ field, code: 'INVALID_PERCENT', message });
}
