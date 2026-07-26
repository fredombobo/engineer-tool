import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  COMMON_CONCENTRATIONS,
  CONCENTRATION_MEDIA,
  CONCENTRATION_SOURCE,
  CONCENTRATION_SOURCE_STATUS,
  CONCENTRATION_UNITS,
  getMediumPreset
} from './ConcentrationConverterData';
import {
  CommonConcentrationPreset,
  ConcentrationConverterInput,
  ConcentrationConverterOutput,
  ConcentrationMediumId,
  ConcentrationMediumPreset,
  ConcentrationUnit,
  ConcentrationUnitDefinition
} from './ConcentrationConverterTypes';

export function defaultInput(): ConcentrationConverterInput {
  const medium = getMediumPreset('hcl_31');
  return {
    value: 1,
    fromUnit: 'mol/L',
    toUnit: 'wt%',
    density: medium.density,
    molarMass: medium.molarMass,
    mediumId: medium.id
  };
}

export function getUnitOptions(): ConcentrationUnitDefinition[] {
  return CONCENTRATION_UNITS.slice();
}

export function getMediumOptions(): ConcentrationMediumPreset[] {
  return CONCENTRATION_MEDIA.slice();
}

export function getCommonConcentrations(): CommonConcentrationPreset[] {
  return COMMON_CONCENTRATIONS.slice();
}

export function swapInput(input: ConcentrationConverterInput): ConcentrationConverterInput {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }
  const convertedValue = calculate(input).outputs.value;
  return {
    value: convertedValue,
    fromUnit: input.toUnit,
    toUnit: input.fromUnit,
    density: input.density,
    molarMass: input.molarMass,
    mediumId: input.mediumId
  };
}

export function validate(input: ConcentrationConverterInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  if (!Number.isFinite(input.value) || input.value < 0) {
    errors.push({ field: 'value', code: 'INVALID_VALUE', message: '浓度值必须为非负有限数' });
  }
  if (!isSupportedUnit(input.fromUnit)) {
    errors.push({ field: 'fromUnit', code: 'UNKNOWN_FROM_UNIT', message: '请选择有效的源浓度单位' });
  }
  if (!isSupportedUnit(input.toUnit)) {
    errors.push({ field: 'toUnit', code: 'UNKNOWN_TO_UNIT', message: '请选择有效的目标浓度单位' });
  }
  if (!isSupportedMedium(input.mediumId)) {
    errors.push({ field: 'mediumId', code: 'UNKNOWN_MEDIUM', message: '请选择有效介质' });
  }
  if (!Number.isFinite(input.density) || input.density <= 0) {
    errors.push({ field: 'density', code: 'INVALID_DENSITY', message: '溶液密度必须大于 0 kg/m3' });
  }
  if ((input.fromUnit === 'mol/L' || input.toUnit === 'mol/L') && (!Number.isFinite(input.molarMass) || input.molarMass <= 0)) {
    errors.push({ field: 'molarMass', code: 'INVALID_MOLAR_MASS', message: '涉及 mol/L 时，摩尔质量必须大于 0 g/mol' });
  }
  if (input.fromUnit === 'Be' && input.value >= 145) {
    errors.push({ field: 'value', code: 'INVALID_BE', message: '重液波美度必须小于 145' });
  }
  return { valid: errors.length === 0, errors };
}

export function calculate(input: ConcentrationConverterInput): CalcResult<ConcentrationConverterInput, ConcentrationConverterOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const warnings: CalcWarning[] = [];
  const trace: string[] = [];
  const medium = getMediumPreset(input.mediumId);
  const wtPct = normalizeToWtPct(input, trace, warnings);
  const outputValue = convertFromWtPct(wtPct, input, trace, warnings);
  const outputUnit = input.toUnit;

  if (wtPct > 100) {
    warnings.push({
      level: 'danger',
      code: 'WT_PERCENT_OUT_OF_RANGE',
      message: `折算质量分数为 ${formatValue(wtPct, 3)} wt%，超过 100%，请复核输入、密度或摩尔质量。`
    });
  }
  if (input.mediumId === 'custom') {
    warnings.push({
      level: 'info',
      code: 'CUSTOM_PROPERTIES',
      message: '自定义介质依赖用户输入的密度和摩尔质量，未绑定外部数据源。'
    });
  }

  trace.push(`介质: ${medium.name}`);
  trace.push(`密度: rho=${formatValue(input.density, 3)} kg/m3 = ${formatValue(input.density, 3)} g/L`);
  trace.push(`摩尔质量: M=${formatValue(input.molarMass, 4)} g/mol`);
  trace.push(`质量分数中间值: ${formatValue(wtPct, 6)} wt%`);
  trace.push(`输出: ${formatValue(outputValue, unitPrecision(outputUnit))} ${outputUnit}`);

  return {
    toolId: 'concentration-converter',
    title: '溶液浓度换算',
    inputs: input,
    normalizedInputs: [
      { key: 'value', value: `${input.value}` },
      { key: 'fromUnit', value: input.fromUnit },
      { key: 'toUnit', value: input.toUnit },
      { key: 'density', value: `${input.density}` },
      { key: 'molarMass', value: `${input.molarMass}` },
      { key: 'mediumId', value: medium.name }
    ],
    assumptions: [
      '质量换算以 1 L 溶液为基准，rho kg/m3 等价为 rho g/L',
      `介质参数来源: ${medium.source}`,
      'vol% 与波美度换算为估算关系，精确换算需要溶质/溶剂密度或专用物性表',
      `sourceStatus=${CONCENTRATION_SOURCE_STATUS}`
    ],
    formulaTrace: trace,
    outputs: {
      value: outputValue,
      unit: outputUnit,
      wtPct,
      density: input.density,
      molarMass: input.molarMass,
      sourceStatus: input.mediumId === 'custom' ? 'source_required' : medium.sourceStatus,
      conversionMode: `${input.fromUnit} -> ${input.toUnit}`
    },
    warnings,
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<ConcentrationConverterInput, ConcentrationConverterOutput>): FormattedResult {
  return {
    primary: {
      label: `${result.inputs.fromUnit} -> ${result.inputs.toUnit}`,
      value: formatValue(result.outputs.value, unitPrecision(result.outputs.unit)),
      unit: result.outputs.unit,
      statusText: '已折算'
    },
    secondary: [
      { label: '质量分数', value: formatValue(result.outputs.wtPct, 4), unit: 'wt%' },
      { label: '密度', value: formatValue(result.outputs.density, 2), unit: 'kg/m3' },
      { label: '摩尔质量', value: formatValue(result.outputs.molarMass, 3), unit: 'g/mol' }
    ],
    trace: result.formulaTrace,
    source: `${CONCENTRATION_SOURCE}; status=${result.outputs.sourceStatus}`
  };
}

export function formatInputSummary(input: ConcentrationConverterInput): string {
  return `${formatValue(input.value, 4)} ${input.fromUnit} -> ${input.toUnit}, rho=${formatValue(input.density, 1)} kg/m3`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? (fixed.replace(/0+$/, '').replace(/\.$/, '') || '0') : fixed;
}

function normalizeToWtPct(input: ConcentrationConverterInput, trace: string[], warnings: CalcWarning[]): number {
  if (input.fromUnit === 'wt%') {
    trace.push(`输入即质量分数: ${formatValue(input.value, 6)} wt%`);
    return input.value;
  }
  if (input.fromUnit === 'vol%') {
    warnings.push({ level: 'warning', code: 'VOL_TO_WT_ESTIMATE', message: 'vol% -> wt% 暂按数值相等估算；精确换算需要溶质和溶剂密度。' });
    trace.push(`vol% -> wt% 估算: wt% ~= ${formatValue(input.value, 6)}`);
    return input.value;
  }
  if (input.fromUnit === 'mol/L') {
    const wtPct = input.value * input.molarMass * 100 / input.density;
    trace.push(`mol/L -> wt%: wt% = c*M*100/rho = ${formatValue(input.value, 6)}*${formatValue(input.molarMass, 4)}*100/${formatValue(input.density, 3)} = ${formatValue(wtPct, 6)} wt%`);
    return wtPct;
  }
  if (input.fromUnit === 'g/L') {
    const wtPct = input.value * 100 / input.density;
    trace.push(`g/L -> wt%: wt% = (g/L)*100/rho = ${formatValue(input.value, 6)}*100/${formatValue(input.density, 3)} = ${formatValue(wtPct, 6)} wt%`);
    return wtPct;
  }
  if (input.fromUnit === 'ppm') {
    const wtPct = input.value / 10000;
    trace.push(`ppm -> wt%: wt% = ppm/10000 = ${formatValue(input.value, 6)}/10000 = ${formatValue(wtPct, 8)} wt%`);
    return wtPct;
  }
  const sg = 145 / (145 - input.value);
  const wtPct = Math.max(0, (sg - 1) * 100);
  warnings.push({ level: 'warning', code: 'BE_TO_WT_ESTIMATE', message: '波美度 -> wt% 为通用估算，精确值应查对应介质浓度-密度表。' });
  trace.push(`Be -> SG: SG = 145/(145-Be) = ${formatValue(sg, 6)}`);
  trace.push(`SG -> wt% 估算: wt% ~= (SG-1)*100 = ${formatValue(wtPct, 6)} wt%`);
  return wtPct;
}

function convertFromWtPct(wtPct: number, input: ConcentrationConverterInput, trace: string[], warnings: CalcWarning[]): number {
  if (input.toUnit === 'wt%') {
    return wtPct;
  }
  if (input.toUnit === 'vol%') {
    warnings.push({ level: 'warning', code: 'WT_TO_VOL_ESTIMATE', message: 'wt% -> vol% 暂按数值相等估算；精确换算需要溶质和溶剂密度。' });
    trace.push(`wt% -> vol% 估算: vol% ~= ${formatValue(wtPct, 6)}`);
    return wtPct;
  }
  if (input.toUnit === 'mol/L') {
    const molL = wtPct * input.density / (100 * input.molarMass);
    trace.push(`wt% -> mol/L: c = wt%*rho/(100*M) = ${formatValue(wtPct, 6)}*${formatValue(input.density, 3)}/(100*${formatValue(input.molarMass, 4)}) = ${formatValue(molL, 8)} mol/L`);
    return molL;
  }
  if (input.toUnit === 'g/L') {
    const gL = wtPct * input.density / 100;
    trace.push(`wt% -> g/L: g/L = wt%*rho/100 = ${formatValue(wtPct, 6)}*${formatValue(input.density, 3)}/100 = ${formatValue(gL, 6)} g/L`);
    return gL;
  }
  if (input.toUnit === 'ppm') {
    const ppm = wtPct * 10000;
    trace.push(`wt% -> ppm: ppm = wt%*10000 = ${formatValue(ppm, 4)} ppm`);
    return ppm;
  }
  const sg = 1 + wtPct / 100;
  const be = Math.max(0, 145 - 145 / sg);
  warnings.push({ level: 'warning', code: 'WT_TO_BE_ESTIMATE', message: 'wt% -> 波美度为通用估算，精确值应查对应介质浓度-密度表。' });
  trace.push(`wt% -> SG 估算: SG ~= 1 + wt%/100 = ${formatValue(sg, 6)}`);
  trace.push(`SG -> Be: Be = 145 - 145/SG = ${formatValue(be, 6)}`);
  return be;
}

function unitPrecision(unit: ConcentrationUnit): number {
  const found = CONCENTRATION_UNITS.find((item: ConcentrationUnitDefinition) => item.symbol === unit);
  return found ? found.precision : 4;
}

function isSupportedUnit(unit: ConcentrationUnit): boolean {
  return unit === 'wt%' || unit === 'vol%' || unit === 'mol/L' || unit === 'g/L' || unit === 'ppm' || unit === 'Be';
}

function isSupportedMedium(medium: ConcentrationMediumId): boolean {
  return medium === 'water' || medium === 'hcl_31' || medium === 'h2so4_98' ||
    medium === 'naoh_32' || medium === 'nacl_sat' || medium === 'custom';
}
