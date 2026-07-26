import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  EXCHANGER_AREA_SOURCE,
  EXCHANGER_AREA_SOURCE_STATUS,
  findExchangerUPreset,
  getExchangerUPresets
} from './ExchangerAreaData';
import {
  ExchangerAreaInput,
  ExchangerAreaOutput,
  ExchangerUPreset,
  HeatDutyUnit
} from './ExchangerAreaTypes';

export function defaultInput(): ExchangerAreaInput {
  return {
    heatDuty: 100,
    heatDutyUnit: 'kW',
    overallCoefficient: 500,
    lmtd: 30,
    correctionFactor: 1,
    presetId: 'water_oil'
  };
}

export function getUPresets(): ExchangerUPreset[] {
  return getExchangerUPresets();
}

export function inputFromPreset(preset: ExchangerUPreset): ExchangerAreaInput {
  return {
    heatDuty: 100,
    heatDutyUnit: 'kW',
    overallCoefficient: preset.typical,
    lmtd: 30,
    correctionFactor: 1,
    presetId: preset.id
  };
}

export function validate(input: ExchangerAreaInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  validatePositive(input.heatDuty, 'heatDuty', '热负荷 Q 应大于 0', errors);
  if (input.heatDutyUnit !== 'W' && input.heatDutyUnit !== 'kW') {
    errors.push({ field: 'heatDutyUnit', code: 'INVALID_HEAT_DUTY_UNIT', message: '热负荷单位必须为 W 或 kW' });
  }
  validatePositive(input.overallCoefficient, 'overallCoefficient', '总传热系数 U 应大于 0 W/(m2*K)', errors);
  validatePositive(input.lmtd, 'lmtd', 'LMTD 应大于 0 K', errors);
  const correctionFactor = correctionFactorFor(input);
  if (!Number.isFinite(correctionFactor) || correctionFactor <= 0 || correctionFactor > 1) {
    errors.push({ field: 'correctionFactor', code: 'INVALID_CORRECTION_FACTOR', message: '温差修正系数 Ft 应位于 (0, 1] 区间' });
  }
  return { valid: errors.length === 0, errors };
}

export function calculate(input: ExchangerAreaInput): CalcResult<ExchangerAreaInput, ExchangerAreaOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const heatDutyW = input.heatDutyUnit === 'kW' ? input.heatDuty * 1000 : input.heatDuty;
  const correctionFactor = correctionFactorFor(input);
  const effectiveTemperatureDifference = input.lmtd * correctionFactor;
  const area = heatDutyW / (input.overallCoefficient * effectiveTemperatureDifference);
  const preset = findExchangerUPreset(input.presetId);
  const presetName = preset ? preset.name : '自定义 U';

  return {
    toolId: 'exchanger-area',
    title: '换热器面积计算',
    inputs: input,
    normalizedInputs: [
      { key: 'preset', value: presetName },
      { key: 'heatDuty', value: `${formatValue(input.heatDuty, 3)} ${input.heatDutyUnit}` },
      { key: 'heatDutyW', value: `${formatValue(heatDutyW, 3)} W` },
      { key: 'overallCoefficient', value: `${formatValue(input.overallCoefficient, 3)} W/(m2*K)` },
      { key: 'lmtd', value: `${formatValue(input.lmtd, 3)} K` },
      { key: 'correctionFactor', value: `${formatValue(correctionFactor, 4)}` }
    ],
    assumptions: [
      '稳态换热器初步面积估算。',
      '总传热系数 U 已包含管壁、污垢、翅片和两侧对流综合影响。',
      'LMTD 与 Ft 由用户输入；V1 不从冷热端温度自动计算 LMTD。',
      `sourceStatus=${EXCHANGER_AREA_SOURCE_STATUS}`
    ],
    formulaTrace: [
      input.heatDutyUnit === 'kW' ? `Q=Q[kW]*1000=${formatValue(input.heatDuty, 3)}*1000=${formatValue(heatDutyW, 3)} W` : `Q=${formatValue(heatDutyW, 3)} W`,
      `dT_eff=LMTD*Ft=${formatValue(input.lmtd, 3)}*${formatValue(correctionFactor, 4)}=${formatValue(effectiveTemperatureDifference, 3)} K`,
      `A=Q/(U*dT_eff)=${formatValue(heatDutyW, 3)}/(${formatValue(input.overallCoefficient, 3)}*${formatValue(effectiveTemperatureDifference, 3)})=${formatValue(area, 4)} m2`
    ],
    outputs: {
      area,
      heatDutyW,
      overallCoefficient: input.overallCoefficient,
      lmtd: input.lmtd,
      correctionFactor,
      effectiveTemperatureDifference,
      presetName,
      sourceStatus: EXCHANGER_AREA_SOURCE_STATUS
    },
    warnings: buildWarnings(input, area, preset),
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<ExchangerAreaInput, ExchangerAreaOutput>): FormattedResult {
  return {
    primary: {
      label: '换热面积 A',
      value: formatValue(result.outputs.area, 3),
      unit: 'm2',
      statusText: '面积初算'
    },
    secondary: [
      { label: '热负荷 Q', value: formatValue(result.outputs.heatDutyW, 0), unit: 'W' },
      { label: '热负荷', value: formatValue(result.outputs.heatDutyW / 1000, 3), unit: 'kW' },
      { label: '总传热系数 U', value: formatValue(result.outputs.overallCoefficient, 2), unit: 'W/(m2*K)' },
      { label: '有效温差', value: formatValue(result.outputs.effectiveTemperatureDifference, 3), unit: 'K' },
      { label: 'U 预设', value: result.outputs.presetName, unit: '' }
    ],
    trace: result.formulaTrace,
    source: `${EXCHANGER_AREA_SOURCE}; status=${result.outputs.sourceStatus}`
  };
}

export function formatInputSummary(input: ExchangerAreaInput): string {
  return `Q=${formatValue(input.heatDuty, 3)} ${input.heatDutyUnit}, U=${formatValue(input.overallCoefficient, 3)} W/(m2*K), LMTD=${formatValue(input.lmtd, 3)} K, Ft=${formatValue(correctionFactorFor(input), 3)}`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? (fixed.replace(/0+$/, '').replace(/\.$/, '') || '0') : fixed;
}

function buildWarnings(input: ExchangerAreaInput, area: number, preset: ExchangerUPreset | undefined): CalcWarning[] {
  const warnings: CalcWarning[] = [
    {
      level: 'info',
      code: 'PRELIMINARY_AREA_ESTIMATE',
      message: '换热面积为初步估算，正式设计需复核 U、污垢热阻、压降、相变、布管、裕量和制造约束。'
    }
  ];
  const correctionFactor = correctionFactorFor(input);
  if (correctionFactor < 0.75) {
    warnings.push({
      level: 'warning',
      code: 'LOW_LMTD_CORRECTION_FACTOR',
      message: `Ft=${formatValue(correctionFactor, 3)} 偏低，换热器流程布置或温度交叉风险需要复核。`
    });
  }
  if (area > 1000) {
    warnings.push({
      level: 'warning',
      code: 'LARGE_HEAT_TRANSFER_AREA',
      message: `面积 ${formatValue(area, 1)} m2 较大，请复核热负荷单位、U 值和温差。`
    });
  }
  if (preset !== undefined) {
    if (input.overallCoefficient < preset.min || input.overallCoefficient > preset.max) {
      warnings.push({
        level: 'warning',
        code: 'U_OUTSIDE_PRESET_RANGE',
        message: `${preset.name} 常见 U 范围约 ${formatValue(preset.min, 0)}~${formatValue(preset.max, 0)} W/(m2*K)，当前输入超出该范围。`
      });
    } else {
      warnings.push({
        level: 'info',
        code: 'U_PRESET_RANGE',
        message: `${preset.name} 参考 U 范围 ${formatValue(preset.min, 0)}~${formatValue(preset.max, 0)} W/(m2*K)，典型值 ${formatValue(preset.typical, 0)}。`
      });
    }
  }
  return warnings;
}

function correctionFactorFor(input: ExchangerAreaInput): number {
  return input.correctionFactor !== undefined && Number.isFinite(input.correctionFactor) ? input.correctionFactor : 1;
}

function validatePositive(value: number | undefined, field: string, message: string, errors: ValidationIssue[]): void {
  if (value === undefined || !Number.isFinite(value) || value <= 0) {
    errors.push({ field, code: 'INVALID_POSITIVE_NUMBER', message });
  }
}
