import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  getMediaOptions,
  getMediaTable,
  getPropertyDefinition,
  getPropertyOptions,
  MEDIA_PROPERTY_SOURCE_NOTE
} from './MediaPropertyData';
import {
  MediaId,
  MediaOption,
  MediaPropertyDefinition,
  MediaPropertyInput,
  MediaPropertyKey,
  MediaPropertyOutput,
  MediaPropertyPoint,
  MediaPropertyTable
} from './MediaPropertyTypes';

interface BracketValues {
  lower: number;
  upper: number;
}

export function defaultInput(): MediaPropertyInput {
  return {
    mediaId: 'water',
    temperature: 20,
    property: 'density'
  };
}

export function mediaOptions(): MediaOption[] {
  return getMediaOptions();
}

export function propertyOptions(mediaId: MediaId): MediaPropertyDefinition[] {
  return getPropertyOptions(mediaId);
}

export function validate(input: MediaPropertyInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  if (!isSupportedMedia(input.mediaId)) {
    errors.push({ field: 'mediaId', code: 'UNKNOWN_MEDIA', message: '请选择有效介质' });
  }
  if (!Number.isFinite(input.temperature) || input.temperature < -50 || input.temperature > 500) {
    errors.push({ field: 'temperature', code: 'INVALID_TEMPERATURE', message: '温度范围应为 -50 到 500 degC' });
  }
  if (isSupportedMedia(input.mediaId)) {
    const table = getMediaTable(input.mediaId);
    if (!table.properties.includes(input.property)) {
      errors.push({ field: 'property', code: 'UNSUPPORTED_PROPERTY', message: '当前介质不支持该物性字段' });
    }
    if (table.concentrationRange !== undefined) {
      if (input.concentration === undefined || input.concentration === null || !Number.isFinite(input.concentration)) {
        errors.push({ field: 'concentration', code: 'MISSING_CONCENTRATION', message: '该介质需要输入浓度' });
      } else if (input.concentration < 0) {
        errors.push({ field: 'concentration', code: 'INVALID_CONCENTRATION', message: '浓度不能为负数' });
      }
    }
  }
  return { valid: errors.length === 0, errors };
}

export function calculate(input: MediaPropertyInput): CalcResult<MediaPropertyInput, MediaPropertyOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const warnings: CalcWarning[] = [];
  const trace: string[] = [];
  const table = getMediaTable(input.mediaId);
  const property = getPropertyDefinition(input.property);
  const concentration = input.concentration === undefined ? undefined : input.concentration;
  const interpolationMode = table.concentrationRange === undefined ? '一维线性插值' : '二维双线性插值';

  addRangeWarnings(input, table, warnings);
  addSafetyWarnings(table, warnings);

  let value = 0;
  if (table.concentrationRange === undefined) {
    value = interpolate1D(table, input.temperature, input.property);
  } else {
    value = interpolate2D(table, input.temperature, concentration as number, input.property);
  }

  trace.push(`介质: ${table.name} (${table.formula})`);
  trace.push(`查询温度: ${formatValue(input.temperature, 3)} degC`);
  if (table.concentrationRange !== undefined) {
    trace.push(`查询浓度: ${formatValue(concentration as number, 3)} ${table.concentrationUnit || ''}`);
  }
  trace.push(`查询物性: ${property.name}`);
  trace.push(`插值方法: ${interpolationMode}`);
  trace.push(`数据来源: ${table.source}`);
  if (table.pressureBasis !== undefined) {
    trace.push(`压力基准: ${table.pressureBasis}; 密度未做压力修正`);
  }
  trace.push(`结果: ${formatValue(value, property.precision)} ${property.unit}`);

  return {
    toolId: 'media-property-query',
    title: '介质物性查询',
    inputs: input,
    normalizedInputs: [
      { key: 'mediaId', value: table.name },
      { key: 'temperature', value: `${input.temperature}` },
      { key: 'concentration', value: concentration === undefined ? '' : `${concentration}` },
      { key: 'property', value: property.name }
    ],
    assumptions: [
      MEDIA_PROPERTY_SOURCE_NOTE,
      `数据来源: ${table.source}`,
      table.pressureBasis === undefined ? '液体/溶液仅按温度或温度-浓度插值' : `气体数据压力基准为 ${table.pressureBasis}，不含压力修正`
    ],
    formulaTrace: trace,
    outputs: {
      value,
      unit: property.unit,
      propertyName: property.name,
      mediaName: table.name,
      formula: table.formula,
      temperature: input.temperature,
      concentration,
      concentrationUnit: table.concentrationUnit,
      interpolationMode,
      source: table.source,
      sourceStatus: table.sourceStatus,
      pressureBasis: table.pressureBasis
    },
    warnings,
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<MediaPropertyInput, MediaPropertyOutput>): FormattedResult {
  const property = getPropertyDefinition(result.inputs.property);
  const concentrationLabel = result.outputs.concentration === undefined
    ? ''
    : `, ${formatValue(result.outputs.concentration, 3)} ${result.outputs.concentrationUnit || ''}`;
  return {
    primary: {
      label: `${result.outputs.propertyName} @ ${formatValue(result.outputs.temperature, 2)} degC${concentrationLabel}`,
      value: formatValue(result.outputs.value, property.precision),
      unit: result.outputs.unit,
      statusText: result.outputs.interpolationMode
    },
    secondary: [
      { label: '介质', value: `${result.outputs.mediaName} (${result.outputs.formula})`, unit: '' },
      { label: '温度', value: formatValue(result.outputs.temperature, 2), unit: 'degC' },
      { label: '浓度', value: result.outputs.concentration === undefined ? '不适用' : formatValue(result.outputs.concentration, 2), unit: result.outputs.concentration === undefined ? '' : result.outputs.concentrationUnit || '' },
      { label: '压力基准', value: result.outputs.pressureBasis || '不适用', unit: '' }
    ],
    trace: result.formulaTrace,
    source: `${result.outputs.source}; status=${result.outputs.sourceStatus}`
  };
}

export function formatInputSummary(input: MediaPropertyInput): string {
  const table = getMediaTable(input.mediaId);
  const property = getPropertyDefinition(input.property);
  const concentration = input.concentration === undefined ? '' : `, c=${formatValue(input.concentration, 2)}${table.concentrationUnit || ''}`;
  return `${table.name} ${property.name}, T=${formatValue(input.temperature, 1)} degC${concentration}`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? fixed.replace(/0+$/, '').replace(/\.$/, '') : fixed;
}

function interpolate1D(table: MediaPropertyTable, temperature: number, property: MediaPropertyKey): number {
  const sorted = table.data.slice().sort((a: MediaPropertyPoint, b: MediaPropertyPoint) => a.temperature - b.temperature);
  const bracket = bracketValues(getTemperatures(sorted), temperature);
  if (bracket.lower === bracket.upper) {
    return valueFor(pointAtTemperature(sorted, bracket.lower), property);
  }
  const lower = pointAtTemperature(sorted, bracket.lower);
  const upper = pointAtTemperature(sorted, bracket.upper);
  const ratio = (temperature - bracket.lower) / (bracket.upper - bracket.lower);
  return lerp(valueFor(lower, property), valueFor(upper, property), ratio);
}

function interpolate2D(table: MediaPropertyTable, temperature: number, concentration: number, property: MediaPropertyKey): number {
  const tempBracket = bracketValues(getTemperatures(table.data), temperature);
  const concBracket = bracketValues(getConcentrations(table.data), concentration);

  if (tempBracket.lower === tempBracket.upper && concBracket.lower === concBracket.upper) {
    return valueFor(pointAt(table.data, tempBracket.lower, concBracket.lower), property);
  }
  if (tempBracket.lower === tempBracket.upper) {
    const vLow = valueFor(pointAt(table.data, tempBracket.lower, concBracket.lower), property);
    const vHigh = valueFor(pointAt(table.data, tempBracket.lower, concBracket.upper), property);
    return lerp(vLow, vHigh, safeRatio(concentration, concBracket.lower, concBracket.upper));
  }
  if (concBracket.lower === concBracket.upper) {
    const vLow = valueFor(pointAt(table.data, tempBracket.lower, concBracket.lower), property);
    const vHigh = valueFor(pointAt(table.data, tempBracket.upper, concBracket.lower), property);
    return lerp(vLow, vHigh, safeRatio(temperature, tempBracket.lower, tempBracket.upper));
  }

  const v11 = valueFor(pointAt(table.data, tempBracket.lower, concBracket.lower), property);
  const v21 = valueFor(pointAt(table.data, tempBracket.upper, concBracket.lower), property);
  const v12 = valueFor(pointAt(table.data, tempBracket.lower, concBracket.upper), property);
  const v22 = valueFor(pointAt(table.data, tempBracket.upper, concBracket.upper), property);
  const tr = safeRatio(temperature, tempBracket.lower, tempBracket.upper);
  const cr = safeRatio(concentration, concBracket.lower, concBracket.upper);
  return (1 - tr) * (1 - cr) * v11 + tr * (1 - cr) * v21 + (1 - tr) * cr * v12 + tr * cr * v22;
}

function addRangeWarnings(input: MediaPropertyInput, table: MediaPropertyTable, warnings: CalcWarning[]): void {
  if (input.temperature < table.temperatureRange[0] || input.temperature > table.temperatureRange[1]) {
    warnings.push({
      level: 'warning',
      code: 'TEMP_OUT_OF_RANGE',
      message: `温度 ${formatValue(input.temperature, 2)} degC 超出数据范围 ${table.temperatureRange[0]}-${table.temperatureRange[1]} degC，结果为线性外推。`
    });
  }
  if (table.concentrationRange !== undefined && input.concentration !== undefined) {
    if (input.concentration < table.concentrationRange[0] || input.concentration > table.concentrationRange[1]) {
      warnings.push({
        level: 'warning',
        code: 'CONC_OUT_OF_RANGE',
        message: `浓度 ${formatValue(input.concentration, 2)} ${table.concentrationUnit || ''} 超出数据范围 ${table.concentrationRange[0]}-${table.concentrationRange[1]} ${table.concentrationUnit || ''}，结果为线性外推。`
      });
    }
  }
}

function addSafetyWarnings(table: MediaPropertyTable, warnings: CalcWarning[]): void {
  if (table.hazardLevel === 'danger' && table.safetyNote !== undefined) {
    warnings.push({ level: 'danger', code: 'HAZARDOUS_MEDIUM', message: table.safetyNote });
  } else if (table.hazardLevel === 'warning' && table.safetyNote !== undefined) {
    warnings.push({ level: 'warning', code: 'MEDIUM_CAUTION', message: table.safetyNote });
  }
  if (table.pressureBasis !== undefined) {
    warnings.push({
      level: 'info',
      code: 'PRESSURE_BASIS',
      message: `该气体物性为 ${table.pressureBasis} 数据；非大气压工况下，密度需按压力和温度修正。`
    });
  }
}

function isSupportedMedia(id: MediaId): boolean {
  return id === 'water' || id === 'steam' || id === 'sulfuric_acid' || id === 'hydrochloric_acid' ||
    id === 'nacl_solution' || id === 'naoh_solution' || id === 'chlorine' ||
    id === 'hydrogen' || id === 'oxygen' || id === 'air';
}

function pointAtTemperature(points: MediaPropertyPoint[], temperature: number): MediaPropertyPoint {
  const found = points.find((point: MediaPropertyPoint) => point.temperature === temperature);
  if (!found) {
    throw new Error(`缺少温度 ${temperature} degC 的数据点`);
  }
  return found;
}

function pointAt(points: MediaPropertyPoint[], temperature: number, concentration: number): MediaPropertyPoint {
  const exact = points.find((point: MediaPropertyPoint) => point.temperature === temperature && point.concentration === concentration);
  if (exact) {
    return exact;
  }
  throw new Error(`缺少二维插值网格点: T=${temperature} degC, c=${concentration}`);
}

function getTemperatures(points: MediaPropertyPoint[]): number[] {
  const values: number[] = [];
  points.forEach((point: MediaPropertyPoint) => {
    if (!values.includes(point.temperature)) {
      values.push(point.temperature);
    }
  });
  return values.sort((a: number, b: number) => a - b);
}

function getConcentrations(points: MediaPropertyPoint[]): number[] {
  const values: number[] = [];
  points.forEach((point: MediaPropertyPoint) => {
    if (point.concentration !== undefined && !values.includes(point.concentration)) {
      values.push(point.concentration);
    }
  });
  return values.sort((a: number, b: number) => a - b);
}

function bracketValues(values: number[], target: number): BracketValues {
  if (values.length === 0) {
    throw new Error('数据表为空');
  }
  if (values.length === 1) {
    const bracket: BracketValues = { lower: values[0], upper: values[0] };
    return bracket;
  }
  if (target <= values[0]) {
    const bracket: BracketValues = target === values[0] ?
      { lower: values[0], upper: values[0] } :
      { lower: values[0], upper: values[1] };
    return bracket;
  }
  const lastIndex = values.length - 1;
  if (target >= values[lastIndex]) {
    const bracket: BracketValues = target === values[lastIndex] ?
      { lower: values[lastIndex], upper: values[lastIndex] } :
      { lower: values[lastIndex - 1], upper: values[lastIndex] };
    return bracket;
  }
  for (let i = 0; i < values.length - 1; i++) {
    if (target === values[i]) {
      const bracket: BracketValues = { lower: values[i], upper: values[i] };
      return bracket;
    }
    if (target > values[i] && target < values[i + 1]) {
      const bracket: BracketValues = { lower: values[i], upper: values[i + 1] };
      return bracket;
    }
  }
  const bracket: BracketValues = { lower: values[0], upper: values[0] };
  return bracket;
}

function safeRatio(value: number, lower: number, upper: number): number {
  if (upper === lower) {
    return 0;
  }
  return (value - lower) / (upper - lower);
}

function lerp(a: number, b: number, ratio: number): number {
  return a + ratio * (b - a);
}

function valueFor(point: MediaPropertyPoint, property: MediaPropertyKey): number {
  let value: number | undefined;
  if (property === 'density') {
    value = point.density;
  } else if (property === 'viscosity') {
    value = point.viscosity;
  } else if (property === 'specificHeat') {
    value = point.specificHeat;
  } else if (property === 'thermalConductivity') {
    value = point.thermalConductivity;
  } else if (property === 'saturatedPressure') {
    value = point.saturatedPressure;
  } else if (property === 'latentHeat') {
    value = point.latentHeat;
  } else if (property === 'liquidEnthalpy') {
    value = point.liquidEnthalpy;
  } else if (property === 'vaporEnthalpy') {
    value = point.vaporEnthalpy;
  }
  if (value === undefined || !Number.isFinite(value)) {
    throw new Error('当前数据点缺少请求的物性字段');
  }
  return value;
}
