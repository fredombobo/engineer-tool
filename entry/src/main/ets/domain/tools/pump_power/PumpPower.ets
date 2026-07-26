import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  DEFAULT_HIGH_POWER_SAFETY_FACTOR,
  EFFICIENCY_TABLE,
  MOTOR_POWER_GRADES,
  MOTOR_POWER_SOURCE,
  MOTOR_POWER_SOURCE_STATUS,
  PUMP_POWER_CONFIG_SOURCE,
  PUMP_POWER_CONFIG_SOURCE_STATUS,
  SAFETY_FACTOR_TABLE
} from './PumpPowerData';
import { PumpPowerInput, PumpPowerOutput } from './PumpPowerTypes';

const GRAVITY = 9.81;

export function defaultInput(): PumpPowerInput {
  return {
    density: 1000,
    flow: 100,
    head: 50
  };
}

export function validate(input: PumpPowerInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  validatePositive(input.density, 'density', '请输入大于 0 的介质密度', errors);
  validatePositive(input.flow, 'flow', '请输入大于 0 的流量', errors);
  validatePositive(input.head, 'head', '请输入大于 0 的扬程', errors);

  if (input.efficiencyPercent !== undefined &&
    (!Number.isFinite(input.efficiencyPercent) || input.efficiencyPercent <= 0 || input.efficiencyPercent > 100)) {
    errors.push({ field: 'efficiencyPercent', code: 'INVALID_EFFICIENCY', message: '泵效率应在 0% 到 100% 之间' });
  }
  if (input.safetyFactor !== undefined &&
    (!Number.isFinite(input.safetyFactor) || input.safetyFactor < 1)) {
    errors.push({ field: 'safetyFactor', code: 'INVALID_SAFETY_FACTOR', message: '安全系数应大于或等于 1' });
  }

  return { valid: errors.length === 0, errors };
}

export function calculate(input: PumpPowerInput): CalcResult<PumpPowerInput, PumpPowerOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const warnings: CalcWarning[] = [];
  const trace: string[] = [];
  const efficiencySource = input.efficiencyPercent !== undefined ? 'input' : 'estimated';
  const efficiency = input.efficiencyPercent !== undefined ? input.efficiencyPercent / 100 : estimateEfficiency(input.flow);
  const efficiencyPercent = efficiency * 100;
  const flowSI = input.flow / 3600;
  const hydraulicPower = input.density * GRAVITY * flowSI * input.head / 1000;
  const shaftPower = hydraulicPower / efficiency;
  const safetyFactorSource = input.safetyFactor !== undefined ? 'input' : 'estimated';
  const safetyFactor = input.safetyFactor !== undefined ? input.safetyFactor : estimateSafetyFactor(shaftPower);
  const requiredMotorPower = shaftPower * safetyFactor;
  const recommendedMotorPower = selectMotorPower(requiredMotorPower);
  const motorGradeAvailable = recommendedMotorPower > 0;
  const recommendedMotorGrade = motorGradeAvailable ? `${formatValue(recommendedMotorPower, 2)} kW` : '超出 1000 kW 档位表';
  const powerMarginPercent = motorGradeAvailable ? (recommendedMotorPower - requiredMotorPower) / requiredMotorPower * 100 : 0;

  trace.push(`流量换算: Q = ${formatValue(input.flow, 3)} / 3600 = ${formatValue(flowSI, 6)} m³/s`);
  trace.push(`水力功率: Ph = ρgQH/1000 = ${formatValue(input.density, 2)}×9.81×${formatValue(flowSI, 6)}×${formatValue(input.head, 3)}/1000 = ${formatValue(hydraulicPower, 3)} kW`);
  trace.push(`泵效率: η = ${formatValue(efficiencyPercent, 2)}% (${efficiencySource === 'input' ? '用户输入' : '按流量配置表估算'})`);
  trace.push(`轴功率: Ps = Ph/η = ${formatValue(hydraulicPower, 3)}/${formatValue(efficiency, 4)} = ${formatValue(shaftPower, 3)} kW`);
  trace.push(`安全系数: K = ${formatValue(safetyFactor, 2)} (${safetyFactorSource === 'input' ? '用户输入' : '按轴功率配置表估算'})`);
  trace.push(`计算电机功率: Pm = Ps×K = ${formatValue(shaftPower, 3)}×${formatValue(safetyFactor, 2)} = ${formatValue(requiredMotorPower, 3)} kW`);
  trace.push(motorGradeAvailable
    ? `标准电机功率向上取整: ${formatValue(requiredMotorPower, 3)} kW -> ${recommendedMotorGrade}`
    : `计算需求 ${formatValue(requiredMotorPower, 3)} kW 超过当前档位表上限，不输出不足额的推荐电机。`);

  if (efficiencySource === 'estimated') {
    warnings.push({
      level: 'info',
      code: 'ESTIMATED_EFFICIENCY',
      message: `泵效率 ${formatValue(efficiencyPercent, 1)}% 来自流量经验表，仅用于预估；正式选型应使用泵曲线工况点效率。`
    });
  }
  if (safetyFactorSource === 'estimated') {
    warnings.push({
      level: 'info',
      code: 'ESTIMATED_SAFETY_FACTOR',
      message: `安全系数 ${formatValue(safetyFactor, 2)} 来自项目配置分档，并非对所有泵型和驱动方式通用。`
    });
  }

  if (efficiencySource === 'estimated' && input.flow > EFFICIENCY_TABLE[EFFICIENCY_TABLE.length - 1].maxFlow) {
    warnings.push({
      level: 'warning',
      code: 'EFFICIENCY_EXTRAPOLATED',
      message: '流量超出效率配置表上限，当前按最高档效率估算，请用设备样本复核。'
    });
  }
  if (efficiencyPercent < 50) {
    warnings.push({
      level: 'warning',
      code: 'LOW_EFFICIENCY',
      message: `泵效率 ${formatValue(efficiencyPercent, 1)}% 较低，建议复核泵型和工况点。`
    });
  }
  if (!motorGradeAvailable) {
    warnings.push({
      level: 'danger',
      code: 'MOTOR_POWER_OUT_OF_RANGE',
      message: `计算电机功率 ${formatValue(requiredMotorPower, 1)} kW 超过当前档位表上限 1000 kW，未给出标准档推荐，请使用制造商设备样本选型。`
    });
  }
  if (powerMarginPercent < 5 && motorGradeAvailable) {
    warnings.push({
      level: 'info',
      code: 'LOW_STANDARD_MARGIN',
      message: `标准档位裕量 ${formatValue(powerMarginPercent, 1)}%，建议结合启动方式和工况波动复核。`
    });
  }

  return {
    toolId: 'pump-power',
    title: '泵功率选择',
    inputs: input,
    normalizedInputs: [
      { key: 'density', value: `${input.density}` },
      { key: 'flow', value: `${input.flow}` },
      { key: 'head', value: `${input.head}` },
      { key: 'efficiencyPercent', value: input.efficiencyPercent !== undefined ? `${input.efficiencyPercent}` : `auto:${formatValue(efficiencyPercent, 2)}` },
      { key: 'safetyFactor', value: input.safetyFactor !== undefined ? `${input.safetyFactor}` : `auto:${formatValue(safetyFactor, 2)}` }
    ],
    assumptions: [
      '水力功率 Ph=ρgQH/1000',
      '轴功率 Ps=Ph/η',
      '电机功率按安全系数后向上选 IEC 标准档',
      `${PUMP_POWER_CONFIG_SOURCE} (${PUMP_POWER_CONFIG_SOURCE_STATUS})`,
      `${MOTOR_POWER_SOURCE} (${MOTOR_POWER_SOURCE_STATUS})`
    ],
    formulaTrace: trace,
    outputs: {
      hydraulicPower,
      shaftPower,
      requiredMotorPower,
      recommendedMotorPower,
      recommendedMotorGrade,
      powerMarginPercent,
      efficiencyPercent,
      efficiencySource,
      safetyFactor,
      safetyFactorSource
    },
    warnings,
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<PumpPowerInput, PumpPowerOutput>): FormattedResult {
  return {
    primary: {
      label: result.outputs.recommendedMotorPower > 0 ? '建议电机功率' : '计算所需电机功率',
      value: formatValue(result.outputs.recommendedMotorPower > 0 ? result.outputs.recommendedMotorPower : result.outputs.requiredMotorPower, 2),
      unit: 'kW',
      statusText: result.outputs.recommendedMotorGrade
    },
    secondary: [
      { label: '水力功率', value: formatValue(result.outputs.hydraulicPower, 3), unit: 'kW' },
      { label: '轴功率', value: formatValue(result.outputs.shaftPower, 3), unit: 'kW' },
      { label: '计算电机功率', value: formatValue(result.outputs.requiredMotorPower, 3), unit: 'kW' },
      { label: '标准档裕量', value: formatValue(result.outputs.powerMarginPercent, 1), unit: '%' },
      { label: '泵效率', value: formatValue(result.outputs.efficiencyPercent, 1), unit: '%' },
      { label: '安全系数', value: formatValue(result.outputs.safetyFactor, 2), unit: '' }
    ],
    trace: result.formulaTrace,
    source: `${PUMP_POWER_CONFIG_SOURCE}；电机功率档: ${MOTOR_POWER_SOURCE} (${MOTOR_POWER_SOURCE_STATUS})`
  };
}

export function formatInputSummary(input: PumpPowerInput): string {
  return `Q=${formatValue(input.flow, 2)} m³/h, H=${formatValue(input.head, 2)} m, ρ=${formatValue(input.density, 1)} kg/m³`;
}

export function estimateEfficiency(flow: number): number {
  for (let index = 0; index < EFFICIENCY_TABLE.length; index++) {
    const point = EFFICIENCY_TABLE[index];
    if (flow <= point.maxFlow) {
      return point.efficiency;
    }
  }
  return EFFICIENCY_TABLE[EFFICIENCY_TABLE.length - 1].efficiency;
}

export function estimateSafetyFactor(shaftPower: number): number {
  for (let index = 0; index < SAFETY_FACTOR_TABLE.length; index++) {
    const point = SAFETY_FACTOR_TABLE[index];
    if (shaftPower <= point.maxPower) {
      return point.factor;
    }
  }
  return DEFAULT_HIGH_POWER_SAFETY_FACTOR;
}

export function selectMotorPower(requiredPower: number): number {
  for (let index = 0; index < MOTOR_POWER_GRADES.length; index++) {
    const grade = MOTOR_POWER_GRADES[index];
    if (grade.power >= requiredPower) {
      return grade.power;
    }
  }
  return 0;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? fixed.replace(/0+$/, '').replace(/\.$/, '') : fixed;
}

function validatePositive(value: number, field: string, message: string, errors: ValidationIssue[]): void {
  if (!Number.isFinite(value) || value <= 0) {
    errors.push({ field, code: 'INVALID_POSITIVE_NUMBER', message });
  }
}
