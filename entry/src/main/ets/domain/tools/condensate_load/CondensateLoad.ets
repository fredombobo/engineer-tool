import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  CONDENSATE_LOAD_SOURCE,
  CONDENSATE_LOAD_SOURCE_STATUS
} from './CondensateLoadData';
import {
  CondensateLoadInput,
  CondensateLoadOutput
} from './CondensateLoadTypes';

export function defaultInput(): CondensateLoadInput {
  return {
    heatLoadKw: 100,
    latentHeatKjKg: 2257,
    loadFactor: 1.5
  };
}

export function validate(input: CondensateLoadInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  validatePositive(input.heatLoadKw, 'heatLoadKw', '热负荷 Q 必须大于 0 kW', errors);
  validatePositive(input.latentHeatKjKg, 'latentHeatKjKg', '汽化潜热 hfg 必须大于 0 kJ/kg', errors);
  validatePositive(input.loadFactor, 'loadFactor', '负荷系数必须大于 0', errors);
  if (Number.isFinite(input.loadFactor) && input.loadFactor > 3) {
    errors.push({ field: 'loadFactor', code: 'LOAD_FACTOR_TOO_HIGH', message: 'V1 负荷系数上限为 3.0，请拆分启动/运行工况复核' });
  }
  return { valid: errors.length === 0, errors };
}

export function calculate(input: CondensateLoadInput): CalcResult<CondensateLoadInput, CondensateLoadOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const operatingCondensateKgH = input.heatLoadKw * 3600 / input.latentHeatKjKg;
  const designCondensateKgH = operatingCondensateKgH * input.loadFactor;
  const designCondensateTH = designCondensateKgH / 1000;

  const output: CondensateLoadOutput = {
    heatLoadKw: input.heatLoadKw,
    latentHeatKjKg: input.latentHeatKjKg,
    operatingCondensateKgH,
    designCondensateKgH,
    designCondensateTH,
    loadFactor: input.loadFactor,
    sourceStatus: CONDENSATE_LOAD_SOURCE_STATUS
  };

  return {
    toolId: 'condensate-load',
    title: '冷凝水量',
    inputs: input,
    normalizedInputs: [
      { key: 'heatLoad', value: `${formatValue(input.heatLoadKw, 2)} kW` },
      { key: 'latentHeat', value: `${formatValue(input.latentHeatKjKg, 2)} kJ/kg` },
      { key: 'loadFactor', value: formatValue(input.loadFactor, 3) }
    ],
    assumptions: [
      '稳态换热，蒸汽凝结放热按汽化潜热 hfg 估算。',
      '设计冷凝水量用负荷系数覆盖启动、暖管或短时峰值。',
      '不包含疏水器泄漏、闪蒸回收、管网排凝分区和多台设备同时系数。',
      `sourceStatus=${CONDENSATE_LOAD_SOURCE_STATUS}`
    ],
    formulaTrace: [
      `m_run=Q*3600/hfg=${formatValue(input.heatLoadKw, 3)}*3600/${formatValue(input.latentHeatKjKg, 3)}=${formatValue(operatingCondensateKgH, 3)} kg/h`,
      `m_design=m_run*K=${formatValue(operatingCondensateKgH, 3)}*${formatValue(input.loadFactor, 3)}=${formatValue(designCondensateKgH, 3)} kg/h`
    ],
    outputs: output,
    warnings: buildWarnings(output),
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<CondensateLoadInput, CondensateLoadOutput>): FormattedResult {
  const output = result.outputs;
  return {
    primary: {
      label: '设计冷凝水量',
      value: formatValue(output.designCondensateKgH, 1),
      unit: 'kg/h',
      statusText: `${formatValue(output.designCondensateTH, 3)} t/h`
    },
    secondary: [
      { label: '运行冷凝水量', value: formatValue(output.operatingCondensateKgH, 1), unit: 'kg/h' },
      { label: '热负荷 Q', value: formatValue(output.heatLoadKw, 1), unit: 'kW' },
      { label: '汽化潜热 hfg', value: formatValue(output.latentHeatKjKg, 1), unit: 'kJ/kg' },
      { label: '负荷系数 K', value: formatValue(output.loadFactor, 2), unit: '' }
    ],
    trace: result.formulaTrace,
    source: `${CONDENSATE_LOAD_SOURCE}; status=${output.sourceStatus}`
  };
}

export function formatInputSummary(input: CondensateLoadInput): string {
  return `Q=${formatValue(input.heatLoadKw, 1)} kW, hfg=${formatValue(input.latentHeatKjKg, 0)} kJ/kg, K=${formatValue(input.loadFactor, 2)}`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? (fixed.replace(/0+$/, '').replace(/\.$/, '') || '0') : fixed;
}

function buildWarnings(output: CondensateLoadOutput): CalcWarning[] {
  const warnings: CalcWarning[] = [
    {
      level: 'info',
      code: 'CONDENSATE_LOAD_SCOPE',
      message: '冷凝水量按热负荷和汽化潜热估算；疏水器选型还需考虑压差、背压、排空气、启动负荷和安全系数。'
    }
  ];
  if (output.loadFactor > 2) {
    warnings.push({
      level: 'warning',
      code: 'HIGH_LOAD_FACTOR',
      message: `负荷系数 ${formatValue(output.loadFactor, 2)} 较高，应区分启动暖管排凝和连续运行排凝。`
    });
  } else if (output.loadFactor < 1) {
    warnings.push({
      level: 'warning',
      code: 'LOW_LOAD_FACTOR',
      message: '负荷系数小于 1 会低估设计排凝能力，通常只用于已折减的运行工况。'
    });
  }
  if (output.latentHeatKjKg < 1000 || output.latentHeatKjKg > 2600) {
    warnings.push({
      level: 'warning',
      code: 'UNUSUAL_LATENT_HEAT',
      message: `汽化潜热 ${formatValue(output.latentHeatKjKg, 1)} kJ/kg 不在常见水蒸汽范围内，请复核蒸汽压力和单位。`
    });
  }
  if (output.designCondensateKgH > 10000) {
    warnings.push({
      level: 'warning',
      code: 'LARGE_CONDENSATE_LOAD',
      message: `设计冷凝水量 ${formatValue(output.designCondensateTH, 2)} t/h 较大，应按设备分区核算疏水能力。`
    });
  }
  return warnings;
}

function validatePositive(value: number | undefined, field: string, message: string, errors: ValidationIssue[]): void {
  if (value === undefined || !Number.isFinite(value) || value <= 0) {
    errors.push({ field, code: 'INVALID_POSITIVE_NUMBER', message });
  }
}
