import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  SourceStatus,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  CONVECTION_HT_SOURCE,
  CONVECTION_HT_SOURCE_STATUS,
  findConvectionHtPreset,
  getConvectionHtPresets
} from './ConvectionHtData';
import {
  ConvectionHtInput,
  ConvectionHtOutput,
  ConvectionHtPreset
} from './ConvectionHtTypes';

export function defaultInput(): ConvectionHtInput {
  const preset = getConvectionHtPresets()[1];
  return {
    heatTransferCoefficient: preset.typical,
    area: 2,
    temperatureDifference: 80,
    coefficientSource: 'preset_typical',
    presetId: preset.id
  };
}

export function getPresets(): ConvectionHtPreset[] {
  return getConvectionHtPresets();
}

export function inputFromPreset(preset: ConvectionHtPreset): ConvectionHtInput {
  return {
    heatTransferCoefficient: preset.typical,
    area: 2,
    temperatureDifference: 80,
    coefficientSource: 'preset_typical',
    presetId: preset.id
  };
}

export function validate(input: ConvectionHtInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  validatePositive(input.heatTransferCoefficient, 'heatTransferCoefficient', '对流换热系数 h 应大于 0 W/(m2*K)', errors);
  validatePositive(input.area, 'area', '传热面积 A 应大于 0 m2', errors);
  if (!Number.isFinite(input.temperatureDifference)) {
    errors.push({ field: 'temperatureDifference', code: 'INVALID_TEMPERATURE_DIFFERENCE', message: '温差 dT 必须是有效数字' });
  }
  if (input.coefficientSource !== 'preset_typical' && input.coefficientSource !== 'manual') {
    errors.push({ field: 'coefficientSource', code: 'INVALID_COEFFICIENT_SOURCE', message: 'h 来源必须是工况预设典型值或人工输入' });
  }
  const preset = findConvectionHtPreset(input.presetId);
  if (input.presetId !== undefined && preset === undefined) {
    errors.push({ field: 'presetId', code: 'UNKNOWN_PRESET', message: '所选对流工况预设不存在' });
  }
  if (input.coefficientSource === 'preset_typical') {
    if (preset === undefined) {
      errors.push({ field: 'presetId', code: 'PRESET_REQUIRED', message: '使用预设典型 h 时必须选择有效工况预设' });
    } else if (!approximatelyEqual(input.heatTransferCoefficient, preset.typical)) {
      errors.push({ field: 'heatTransferCoefficient', code: 'PRESET_PROPERTY_MISMATCH', message: '当前 h 与所选工况预设典型值不一致，请重新选择预设或标记为人工输入' });
    }
  }
  return { valid: errors.length === 0, errors };
}

export function calculate(input: ConvectionHtInput): CalcResult<ConvectionHtInput, ConvectionHtOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const heatFlow = input.heatTransferCoefficient * input.area * input.temperatureDifference;
  const heatFlux = input.heatTransferCoefficient * input.temperatureDifference;
  const thermalResistance = 1 / (input.heatTransferCoefficient * input.area);
  const conductance = input.heatTransferCoefficient * input.area;
  const preset = findConvectionHtPreset(input.presetId);
  const presetName = preset ? preset.name : '自定义工况';
  const coefficientSourceLabel = input.coefficientSource === 'preset_typical' ? '工况预设典型值' : '人工输入';
  const directionLabel = heatFlow > 0 ? '表面向流体放热' : (heatFlow < 0 ? '流体向表面传热' : '无净对流换热');
  const sourceStatus: SourceStatus = input.coefficientSource === 'manual' ? 'source_required' : CONVECTION_HT_SOURCE_STATUS;

  return {
    toolId: 'convection-ht',
    title: '对流换热计算',
    inputs: input,
    normalizedInputs: [
      { key: 'preset', value: presetName },
      { key: 'heatTransferCoefficient', value: `${formatValue(input.heatTransferCoefficient, 3)} W/(m2*K)` },
      { key: 'coefficientSource', value: coefficientSourceLabel },
      { key: 'area', value: `${formatValue(input.area, 3)} m2` },
      { key: 'temperatureDifference', value: `${formatValue(input.temperatureDifference, 3)} K (surface minus bulk fluid)` }
    ],
    assumptions: [
      '稳态对流换热，表面温度和流体主体温度差用 dT 表示。',
      '对流换热系数 h 在整个面积上均匀。',
      '未计入导热壁阻、污垢热阻、辐射换热、相变细节或 Nu 关联式求解。',
      `sourceStatus=${sourceStatus}`
    ],
    formulaTrace: [
      `Q=h*A*dT=${formatValue(input.heatTransferCoefficient, 3)}*${formatValue(input.area, 3)}*${formatValue(input.temperatureDifference, 3)}=${formatValue(heatFlow, 3)} W`,
      `q=h*dT=${formatValue(input.heatTransferCoefficient, 3)}*${formatValue(input.temperatureDifference, 3)}=${formatValue(heatFlux, 3)} W/m2`,
      `R=1/(h*A)=1/(${formatValue(input.heatTransferCoefficient, 3)}*${formatValue(input.area, 3)})=${formatValue(thermalResistance, 8)} K/W`,
      `UA=h*A=${formatValue(input.heatTransferCoefficient, 3)}*${formatValue(input.area, 3)}=${formatValue(conductance, 3)} W/K`,
      `direction=${directionLabel}`
    ],
    outputs: {
      heatFlow,
      heatFlux,
      thermalResistance,
      conductance,
      presetName,
      coefficientSourceLabel,
      directionLabel,
      sourceStatus
    },
    warnings: buildWarnings(input, heatFlux, preset),
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<ConvectionHtInput, ConvectionHtOutput>): FormattedResult {
  return {
    primary: {
      label: '热流量 Q',
      value: formatValue(result.outputs.heatFlow, 2),
      unit: 'W',
      statusText: result.outputs.directionLabel
    },
    secondary: [
      { label: '热流密度 q', value: formatValue(result.outputs.heatFlux, 2), unit: 'W/m2' },
      { label: '对流热阻 R', value: formatValue(result.outputs.thermalResistance, 8), unit: 'K/W' },
      { label: '对流导纳 UA', value: formatValue(result.outputs.conductance, 2), unit: 'W/K' },
      { label: '工况', value: result.outputs.presetName, unit: '' },
      { label: 'h 来源', value: result.outputs.coefficientSourceLabel, unit: '' }
    ],
    trace: result.formulaTrace,
    source: `${CONVECTION_HT_SOURCE}; status=${result.outputs.sourceStatus}`
  };
}

export function formatInputSummary(input: ConvectionHtInput): string {
  const sourceLabel = input.coefficientSource === 'preset_typical' ? 'preset' : 'manual';
  return `h=${formatValue(input.heatTransferCoefficient, 3)} W/(m2*K) (${sourceLabel}), A=${formatValue(input.area, 3)} m2, dT=${formatValue(input.temperatureDifference, 3)} K`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? (fixed.replace(/0+$/, '').replace(/\.$/, '') || '0') : fixed;
}

function buildWarnings(input: ConvectionHtInput, heatFlux: number, preset: ConvectionHtPreset | undefined): CalcWarning[] {
  const warnings: CalcWarning[] = [
    {
      level: 'info',
      code: 'UNIFORM_H_ASSUMPTION',
      message: '结果基于给定 h 的整体换热估算；实际 h 应由实验、厂商数据或 Nu 关联式确定。'
    }
  ];
  if (input.coefficientSource === 'manual') {
    warnings.push({
      level: 'warning',
      code: 'MANUAL_H_SOURCE_REQUIRED',
      message: 'h 为人工输入，结果来源状态为 source_required；正式设计必须记录关联式、试验或厂家数据及其适用工况。'
    });
  }
  if (input.temperatureDifference === 0) {
    warnings.push({
      level: 'info',
      code: 'ZERO_HEAT_FLOW',
      message: '表面与主体流体温差为 0，当前模型返回零净对流换热量。'
    });
  } else if (input.temperatureDifference < 0) {
    warnings.push({
      level: 'info',
      code: 'NEGATIVE_TEMPERATURE_DIFFERENCE',
      message: 'dT=表面温度-主体流体温度；负值表示流体向表面传热，输出保留符号。'
    });
  }
  if (Math.abs(heatFlux) > 50000) {
    warnings.push({
      level: 'warning',
      code: 'HIGH_HEAT_FLUX',
      message: `热流密度 |q|=${formatValue(Math.abs(heatFlux), 0)} W/m2 较高，请复核 h、温差和相变/沸腾/冷凝边界条件。`
    });
  }
  if (preset !== undefined) {
    if (input.heatTransferCoefficient < preset.min || input.heatTransferCoefficient > preset.max) {
      warnings.push({
        level: 'warning',
        code: 'H_OUTSIDE_PRESET_RANGE',
        message: `${preset.name} 常见 h 范围约 ${formatValue(preset.min, 0)}~${formatValue(preset.max, 0)} W/(m2*K)，当前输入超出该范围。`
      });
    } else {
      warnings.push({
        level: 'info',
        code: 'H_PRESET_RANGE',
        message: `${preset.name} 参考范围 ${formatValue(preset.min, 0)}~${formatValue(preset.max, 0)} W/(m2*K)，典型值 ${formatValue(preset.typical, 0)}。`
      });
    }
    if (preset.requiresDedicatedCorrelation) {
      warnings.push({
        level: 'danger',
        code: 'PHASE_CHANGE_CORRELATION_REQUIRED',
        message: `${preset.name} 属于相变换热，必须核对压力、壁面过热/过冷、流型、临界热流密度或凝液膜/不凝气等条件；本页宽范围 h 不能替代专项设计。`
      });
    }
  }
  return warnings;
}

function approximatelyEqual(left: number, right: number): boolean {
  const scale = Math.max(1, Math.abs(left), Math.abs(right));
  return Math.abs(left - right) <= scale * 1e-9;
}

function validatePositive(value: number | undefined, field: string, message: string, errors: ValidationIssue[]): void {
  if (value === undefined || !Number.isFinite(value) || value <= 0) {
    errors.push({ field, code: 'INVALID_POSITIVE_NUMBER', message });
  }
}
