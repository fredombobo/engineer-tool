import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  NPSHA_FORMULA_SOURCE,
  NPSHA_FORMULA_SOURCE_STATUS,
  NPSHA_PRESETS,
  VAPOR_PRESSURE_SOURCE,
  VAPOR_PRESSURE_SOURCE_STATUS,
  findNpshaPreset
} from './NpshaData';
import { NpshaInput, NpshaOutput, NpshaPreset } from './NpshaTypes';

const GRAVITY = 9.81;
const MIN_ABSOLUTE_MARGIN = 1.0;
const MIN_NPSHA_RATIO = 1.3;
const UPSTREAM_FREE_SURFACE_PRESSURE_BASIS = 'P1 是上游储罐自由液面绝压，液面速度头忽略；不可将泵入口法兰压力与 z、hf 重复叠加';

export function defaultInput(): NpshaInput {
  return {
    presetKey: 'water',
    fluidTemperature: 20,
    suctionPressure: 101.3,
    density: 998.2,
    vaporPressure: 2.34,
    staticHead: 2,
    frictionLoss: 1,
    npshr: 3
  };
}

export function getNpshaPresets(): NpshaPreset[] {
  return NPSHA_PRESETS;
}

export function validate(input: NpshaInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  const preset = findNpshaPreset(input.presetKey);
  if (!preset) {
    errors.push({ field: 'presetKey', code: 'UNKNOWN_PRESET', message: '请选择有效的介质预设或自定义介质' });
  }

  validateFinite(input.fluidTemperature, 'fluidTemperature', '请输入有效的介质温度', errors);
  if (preset && preset.key !== 'custom' && Number.isFinite(input.fluidTemperature) &&
    Math.abs(input.fluidTemperature - preset.referenceTemperature) > 0.01) {
    errors.push({
      field: 'fluidTemperature',
      code: 'PRESET_TEMPERATURE_MISMATCH',
      message: `当前预设属性仅适用于 ${preset.referenceTemperature}°C；其他温度请选“自定义”并输入对应密度和饱和蒸汽压`
    });
  }

  const effectiveDensity = preset && preset.key !== 'custom' ? preset.density : input.density;
  const effectiveVaporPressure = preset && preset.key !== 'custom' ? preset.vaporPressure : input.vaporPressure;
  validateNonNegative(input.suctionPressure, 'suctionPressure', '请输入大于或等于 0 的上游液面绝压', errors);
  validatePositive(effectiveDensity, 'density', '请输入大于 0 的介质密度', errors);
  validateNonNegative(effectiveVaporPressure, 'vaporPressure', '请输入大于或等于 0 的饱和蒸汽压', errors);
  validateFinite(input.staticHead, 'staticHead', '请输入有效静压头', errors);
  validateNonNegative(input.frictionLoss, 'frictionLoss', '吸入管摩擦损失应大于或等于 0', errors);

  if (Number.isFinite(input.suctionPressure) && Number.isFinite(effectiveVaporPressure) &&
    effectiveVaporPressure >= input.suctionPressure) {
    errors.push({ field: 'vaporPressure', code: 'VAPOR_PRESSURE_TOO_HIGH', message: '饱和蒸汽压必须小于上游液面绝压，否则介质已汽化' });
  }
  if (input.npshr !== undefined && (!Number.isFinite(input.npshr) || input.npshr <= 0)) {
    errors.push({ field: 'npshr', code: 'INVALID_NPSHR', message: 'NPSHr 应大于 0，或留空不校核' });
  }

  return { valid: errors.length === 0, errors };
}

export function calculate(input: NpshaInput): CalcResult<NpshaInput, NpshaOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const preset = findNpshaPreset(input.presetKey);
  if (!preset) {
    throw new Error('未找到介质预设');
  }
  const effectiveInput: NpshaInput = {
    presetKey: preset.key,
    fluidTemperature: input.fluidTemperature,
    suctionPressure: input.suctionPressure,
    density: preset.key === 'custom' ? input.density : preset.density,
    vaporPressure: preset.key === 'custom' ? input.vaporPressure : preset.vaporPressure,
    staticHead: input.staticHead,
    frictionLoss: input.frictionLoss,
    npshr: input.npshr
  };

  const warnings: CalcWarning[] = [];
  const trace: string[] = [];
  const pressureHead = effectiveInput.suctionPressure * 1000 / (effectiveInput.density * GRAVITY);
  const vaporHead = effectiveInput.vaporPressure * 1000 / (effectiveInput.density * GRAVITY);
  const npsha = pressureHead - vaporHead + effectiveInput.staticHead - effectiveInput.frictionLoss;
  let safetyMargin = 0;
  let marginRatio = 0;
  let npshaRatio = 0;
  let absoluteMarginMet = false;
  let ratioMarginMet = false;
  let isSafe = false;

  trace.push(`上游液面压力头 Hp = P1/(ρg) = ${formatValue(effectiveInput.suctionPressure, 3)}×1000/(${formatValue(effectiveInput.density, 2)}×9.81) = ${formatValue(pressureHead, 3)} m`);
  trace.push(`汽化压力头 Hv = Pv/(ρg) = ${formatValue(effectiveInput.vaporPressure, 3)}×1000/(${formatValue(effectiveInput.density, 2)}×9.81) = ${formatValue(vaporHead, 3)} m`);
  trace.push(`静压头 z = ${formatValue(effectiveInput.staticHead, 3)} m`);
  trace.push(`吸入管摩擦损失 hf = ${formatValue(effectiveInput.frictionLoss, 3)} m`);
  trace.push(`NPSHa = Hp - Hv + z - hf = ${formatValue(pressureHead, 3)} - ${formatValue(vaporHead, 3)} + ${formatValue(effectiveInput.staticHead, 3)} - ${formatValue(effectiveInput.frictionLoss, 3)} = ${formatValue(npsha, 3)} m`);

  if (effectiveInput.npshr !== undefined) {
    safetyMargin = npsha - effectiveInput.npshr;
    marginRatio = safetyMargin / effectiveInput.npshr;
    npshaRatio = npsha / effectiveInput.npshr;
    absoluteMarginMet = safetyMargin >= MIN_ABSOLUTE_MARGIN;
    ratioMarginMet = npshaRatio >= MIN_NPSHA_RATIO;
    isSafe = absoluteMarginMet && ratioMarginMet;
    trace.push(`安全余量: NPSHa - NPSHr = ${formatValue(npsha, 3)} - ${formatValue(effectiveInput.npshr, 3)} = ${formatValue(safetyMargin, 3)} m`);
    trace.push(`NPSHa/NPSHr = ${formatValue(npshaRatio, 3)}`);
    trace.push('本工具保守校核: 绝对余量 >= 1.0 m 且 NPSHa/NPSHr >= 1.3');

    if (safetyMargin < 0.5) {
      warnings.push({ level: 'danger', code: 'CAVITATION_RISK', message: 'NPSH 安全余量小于 0.5 m，汽蚀风险很高。' });
    } else if (!absoluteMarginMet) {
      warnings.push({ level: 'warning', code: 'LOW_NPSH_MARGIN', message: 'NPSH 安全余量小于 1.0 m，建议提高吸入液位、降低损失或重新选泵。' });
    }
    if (!ratioMarginMet) {
      warnings.push({ level: 'warning', code: 'LOW_NPSH_RATIO', message: `NPSHa/NPSHr = ${formatValue(npshaRatio, 2)}，低于本工具保守校核值 1.3。` });
    }
  } else {
    trace.push('未输入 NPSHr，无法完成汽蚀安全校核。');
    warnings.push({ level: 'info', code: 'NO_NPSHR', message: '请输入泵样本 NPSHr 以完成汽蚀安全校核。' });
  }

  if (npsha <= 0) {
    warnings.push({ level: 'danger', code: 'NON_POSITIVE_NPSHA', message: 'NPSHa 不大于 0，吸入条件无法满足泵入口防汽化要求。' });
  }

  if (preset.sourceStatus === 'partial') {
    warnings.push({ level: 'info', code: 'PRESET_PROPERTY_PARTIAL', message: `当前密度和饱和蒸汽压是 ${preset.referenceTemperature}°C 参考值，正式设计应核对物性数据源。` });
  } else {
    warnings.push({ level: 'warning', code: 'CUSTOM_PROPERTY_SOURCE_REQUIRED', message: '自定义密度和饱和蒸汽压需来自同一工况温度的可追溯物性数据。' });
  }

  return {
    toolId: 'npsha',
    title: 'NPSHa 汽蚀余量',
    inputs: effectiveInput,
    normalizedInputs: [
      { key: 'presetKey', value: effectiveInput.presetKey },
      { key: 'fluidTemperature', value: `${effectiveInput.fluidTemperature}` },
      { key: 'suctionPressure', value: `${effectiveInput.suctionPressure}` },
      { key: 'density', value: `${effectiveInput.density}` },
      { key: 'vaporPressure', value: `${effectiveInput.vaporPressure}` },
      { key: 'staticHead', value: `${effectiveInput.staticHead}` },
      { key: 'frictionLoss', value: `${effectiveInput.frictionLoss}` },
      { key: 'npshr', value: effectiveInput.npshr !== undefined ? `${effectiveInput.npshr}` : '' }
    ],
    assumptions: [
      `${NPSHA_FORMULA_SOURCE} (${NPSHA_FORMULA_SOURCE_STATUS})`,
      UPSTREAM_FREE_SURFACE_PRESSURE_BASIS,
      '静压头 z 为正表示液位高于泵入口，为负表示吸上高度',
      `${VAPOR_PRESSURE_SOURCE} (${VAPOR_PRESSURE_SOURCE_STATUS})`
    ],
    formulaTrace: trace,
    outputs: {
      npsha,
      pressureHead,
      vaporHead,
      staticHead: effectiveInput.staticHead,
      frictionLoss: effectiveInput.frictionLoss,
      safetyMargin,
      marginRatio,
      npshaRatio,
      absoluteMarginMet,
      ratioMarginMet,
      isSafe
    },
    warnings,
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<NpshaInput, NpshaOutput>): FormattedResult {
  return {
    primary: {
      label: 'NPSHa',
      value: formatValue(result.outputs.npsha, 3),
      unit: 'm',
      statusText: result.inputs.npshr !== undefined ? (result.outputs.isSafe ? '余量满足' : '需复核') : '未校核 NPSHr'
    },
    secondary: [
      { label: '上游液面压力头', value: formatValue(result.outputs.pressureHead, 3), unit: 'm' },
      { label: '汽化压力头', value: formatValue(result.outputs.vaporHead, 3), unit: 'm' },
      { label: '静压头', value: formatValue(result.outputs.staticHead, 3), unit: 'm' },
      { label: '摩擦损失', value: formatValue(result.outputs.frictionLoss, 3), unit: 'm' },
      { label: '安全余量', value: result.inputs.npshr !== undefined ? formatValue(result.outputs.safetyMargin, 3) : '--', unit: 'm' },
      { label: 'NPSHa/NPSHr', value: result.inputs.npshr !== undefined ? formatValue(result.outputs.npshaRatio, 3) : '--', unit: '' }
    ],
    trace: result.formulaTrace,
    source: `${NPSHA_FORMULA_SOURCE}；常用蒸汽压预设: ${VAPOR_PRESSURE_SOURCE} (${VAPOR_PRESSURE_SOURCE_STATUS})`
  };
}

export function formatInputSummary(input: NpshaInput): string {
  return `${input.presetKey}, ${formatValue(input.fluidTemperature, 1)}°C, P1=${formatValue(input.suctionPressure, 2)} kPa(abs), Pv=${formatValue(input.vaporPressure, 2)} kPa(abs), z=${formatValue(input.staticHead, 2)} m`;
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
