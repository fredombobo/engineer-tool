import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  getSteamQueryModeOptions,
  MAX_PRESSURE_MPA,
  MAX_TEMPERATURE_C,
  MIN_PRESSURE_MPA,
  MIN_TEMPERATURE_C,
  SATURATED_STEAM_SOURCE,
  SATURATED_STEAM_SOURCE_STATUS,
  SATURATED_STEAM_TABLE
} from './SaturatedSteamData';
import {
  SaturatedSteamInput,
  SaturatedSteamOutput,
  SteamQueryMode,
  SteamQueryModeOption,
  SteamTableRecord
} from './SaturatedSteamTypes';

interface SteamInterpolationPair {
  lower: SteamTableRecord;
  upper: SteamTableRecord;
  ratio: number;
}

export function defaultInput(): SaturatedSteamInput {
  return {
    mode: 'pressure',
    value: 0.1
  };
}

export function queryModeOptions(): SteamQueryModeOption[] {
  return getSteamQueryModeOptions();
}

export function validate(input: SaturatedSteamInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  if (!isSupportedMode(input.mode)) {
    errors.push({ field: 'mode', code: 'INVALID_QUERY_MODE', message: '查询模式必须是按压力或按温度' });
  }
  if (!Number.isFinite(input.value)) {
    errors.push({ field: 'value', code: 'INVALID_NUMBER', message: '查询值必须是有效数字' });
    return { valid: errors.length === 0, errors };
  }
  if (input.value <= 0) {
    errors.push({ field: 'value', code: 'INVALID_POSITIVE_NUMBER', message: '查询值必须大于 0' });
  }
  if (input.mode === 'pressure') {
    if (input.value < MIN_PRESSURE_MPA || input.value > MAX_PRESSURE_MPA) {
      errors.push({
        field: 'value',
        code: 'PRESSURE_OUT_OF_RANGE',
        message: `压力应位于 ${formatValue(MIN_PRESSURE_MPA, 4)}~${formatValue(MAX_PRESSURE_MPA, 3)} MPa`
      });
    }
  } else if (input.mode === 'temperature') {
    if (input.value < MIN_TEMPERATURE_C || input.value > MAX_TEMPERATURE_C) {
      errors.push({
        field: 'value',
        code: 'TEMPERATURE_OUT_OF_RANGE',
        message: `温度应位于 ${formatValue(MIN_TEMPERATURE_C, 2)}~${formatValue(MAX_TEMPERATURE_C, 2)} degC`
      });
    }
  }
  return { valid: errors.length === 0, errors };
}

export function calculate(input: SaturatedSteamInput): CalcResult<SaturatedSteamInput, SaturatedSteamOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const pair = findInterpolationPair(input.mode, input.value);
  const pressureMpa = input.mode === 'pressure' ? input.value : interpolate(pair, 'pressure');
  const temperatureC = input.mode === 'temperature' ? input.value : interpolate(pair, 'temperature');
  const enthalpyLiquidKjKg = interpolate(pair, 'enthalpyLiquid');
  const enthalpyVaporKjKg = interpolate(pair, 'enthalpyVapor');
  // Keep the displayed latent heat consistent with the enthalpy values and trace.
  const latentHeatKjKg = enthalpyVaporKjKg - enthalpyLiquidKjKg;
  const densityLiquidKgM3 = interpolate(pair, 'densityLiquid');
  const densityVaporKgM3 = interpolate(pair, 'densityVapor');
  const specificVolumeLiquidM3Kg = 1 / densityLiquidKgM3;
  const specificVolumeVaporM3Kg = 1 / densityVaporKgM3;
  const interpolationField = input.mode === 'pressure' ? 'pressureMpa' : 'temperatureC';
  const interpolationFrom = tableField(pair.lower, input.mode);
  const interpolationTo = tableField(pair.upper, input.mode);

  const output: SaturatedSteamOutput = {
    pressureMpa,
    temperatureC,
    enthalpyLiquidKjKg,
    enthalpyVaporKjKg,
    latentHeatKjKg,
    densityLiquidKgM3,
    densityVaporKgM3,
    specificVolumeLiquidM3Kg,
    specificVolumeVaporM3Kg,
    interpolationField,
    interpolationFrom,
    interpolationTo,
    sourceStatus: SATURATED_STEAM_SOURCE_STATUS
  };

  return {
    toolId: 'saturated-steam',
    title: '饱和蒸汽性质',
    inputs: input,
    normalizedInputs: [
      { key: 'queryMode', value: input.mode === 'pressure' ? '按压力查询' : '按温度查询' },
      { key: input.mode === 'pressure' ? 'pressure' : 'temperature', value: `${formatValue(input.value, 4)} ${input.mode === 'pressure' ? 'MPa' : 'degC'}` }
    ],
    assumptions: [
      '按饱和水/饱和蒸汽表做线性插值，仅用于工程初算。',
      '压力输入按绝对压力处理，不处理表压/海拔修正。',
      `数据范围 ${formatValue(MIN_PRESSURE_MPA, 4)}~${formatValue(MAX_PRESSURE_MPA, 3)} MPa / ${formatValue(MIN_TEMPERATURE_C, 2)}~${formatValue(MAX_TEMPERATURE_C, 2)} degC。`,
      `sourceStatus=${SATURATED_STEAM_SOURCE_STATUS}`
    ],
    formulaTrace: buildTrace(input, pair, output),
    outputs: output,
    warnings: buildWarnings(output, pair),
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<SaturatedSteamInput, SaturatedSteamOutput>): FormattedResult {
  const output = result.outputs;
  const pressureMode = result.inputs.mode === 'pressure';
  return {
    primary: {
      label: pressureMode ? '饱和温度 Ts' : '饱和压力 Ps',
      value: pressureMode ? formatValue(output.temperatureC, 2) : formatValue(output.pressureMpa, 5),
      unit: pressureMode ? 'degC' : 'MPa',
      statusText: pressureMode ? '按压力查询' : '按温度查询'
    },
    secondary: [
      { label: '汽化潜热 r', value: formatValue(output.latentHeatKjKg, 1), unit: 'kJ/kg' },
      { label: '饱和水焓 h_liq', value: formatValue(output.enthalpyLiquidKjKg, 1), unit: 'kJ/kg' },
      { label: '饱和汽焓 h_vap', value: formatValue(output.enthalpyVaporKjKg, 1), unit: 'kJ/kg' },
      { label: '饱和水密度 rho_liq', value: formatValue(output.densityLiquidKgM3, 2), unit: 'kg/m3' },
      { label: '饱和汽密度 rho_vap', value: formatValue(output.densityVaporKgM3, 4), unit: 'kg/m3' },
      { label: '饱和汽比容 v_vap', value: formatValue(output.specificVolumeVaporM3Kg, 5), unit: 'm3/kg' }
    ],
    trace: result.formulaTrace,
    source: `${SATURATED_STEAM_SOURCE}; status=${output.sourceStatus}`
  };
}

export function formatInputSummary(input: SaturatedSteamInput): string {
  return input.mode === 'pressure'
    ? `P=${formatValue(input.value, 4)} MPa`
    : `T=${formatValue(input.value, 2)} degC`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? (fixed.replace(/0+$/, '').replace(/\.$/, '') || '0') : fixed;
}

function findInterpolationPair(mode: SteamQueryMode, value: number): SteamInterpolationPair {
  const first = SATURATED_STEAM_TABLE[0];
  const last = SATURATED_STEAM_TABLE[SATURATED_STEAM_TABLE.length - 1];
  if (sameValue(value, tableField(first, mode))) {
    return { lower: first, upper: first, ratio: 0 };
  }
  for (let index = 0; index < SATURATED_STEAM_TABLE.length - 1; index++) {
    const lower = SATURATED_STEAM_TABLE[index];
    const upper = SATURATED_STEAM_TABLE[index + 1];
    const lowerValue = tableField(lower, mode);
    const upperValue = tableField(upper, mode);
    if (sameValue(value, lowerValue)) {
      return { lower, upper: lower, ratio: 0 };
    }
    if (value > lowerValue && value < upperValue) {
      return { lower, upper, ratio: (value - lowerValue) / (upperValue - lowerValue) };
    }
    if (sameValue(value, upperValue)) {
      return { lower: upper, upper, ratio: 0 };
    }
  }
  return { lower: last, upper: last, ratio: 0 };
}

function interpolate(pair: SteamInterpolationPair, field: string): number {
  const lowerValue = propertyValue(pair.lower, field);
  const upperValue = propertyValue(pair.upper, field);
  return lowerValue + (upperValue - lowerValue) * pair.ratio;
}

function propertyValue(record: SteamTableRecord, field: string): number {
  if (field === 'pressure') {
    return record.pressureMpa;
  }
  if (field === 'temperature') {
    return record.temperatureC;
  }
  if (field === 'enthalpyLiquid') {
    return record.enthalpyLiquidKjKg;
  }
  if (field === 'enthalpyVapor') {
    return record.enthalpyVaporKjKg;
  }
  if (field === 'latentHeat') {
    return record.latentHeatKjKg;
  }
  if (field === 'densityLiquid') {
    return record.densityLiquidKgM3;
  }
  if (field === 'densityVapor') {
    return record.densityVaporKgM3;
  }
  return 0;
}

function tableField(record: SteamTableRecord, mode: SteamQueryMode): number {
  return mode === 'pressure' ? record.pressureMpa : record.temperatureC;
}

function buildTrace(input: SaturatedSteamInput, pair: SteamInterpolationPair, output: SaturatedSteamOutput): string[] {
  const modeText = input.mode === 'pressure' ? '压力 P' : '温度 T';
  const unit = input.mode === 'pressure' ? 'MPa' : 'degC';
  const lowerValue = tableField(pair.lower, input.mode);
  const upperValue = tableField(pair.upper, input.mode);
  const ratioText = pair.lower === pair.upper ? '0 (命中表格点)' : formatValue(pair.ratio, 6);
  return [
    `查询条件: ${modeText}=${formatValue(input.value, 5)} ${unit}`,
    `插值区间: ${formatValue(lowerValue, 5)}~${formatValue(upperValue, 5)} ${unit}, ratio=${ratioText}`,
    `Ps=${formatValue(output.pressureMpa, 5)} MPa`,
    `Ts=${formatValue(output.temperatureC, 2)} degC`,
    `h_liq=${formatValue(output.enthalpyLiquidKjKg, 2)} kJ/kg, h_vap=${formatValue(output.enthalpyVaporKjKg, 2)} kJ/kg`,
    `r=h_vap-h_liq=${formatValue(output.latentHeatKjKg, 2)} kJ/kg`,
    `rho_liq=${formatValue(output.densityLiquidKgM3, 3)} kg/m3, rho_vap=${formatValue(output.densityVaporKgM3, 5)} kg/m3`,
    `v_vap=1/rho_vap=${formatValue(output.specificVolumeVaporM3Kg, 6)} m3/kg`
  ];
}

function buildWarnings(output: SaturatedSteamOutput, pair: SteamInterpolationPair): CalcWarning[] {
  const warnings: CalcWarning[] = [
    {
      level: 'info',
      code: 'SATURATED_STEAM_TABLE_SCOPE',
      message: '饱和蒸汽性质按离散表线性插值，适合工程初算；正式热力计算应复核完整 IAPWS-IF97 或设计手册。'
    }
  ];
  if (pair.lower !== pair.upper) {
    warnings.push({
      level: 'info',
      code: 'LINEAR_INTERPOLATION',
      message: `结果由 ${formatValue(output.interpolationFrom, 5)} 到 ${formatValue(output.interpolationTo, 5)} 的相邻表格点线性插值得到。`
    });
  }
  if (output.pressureMpa >= 20 || output.temperatureC >= 366) {
    warnings.push({
      level: 'warning',
      code: 'NEAR_CRITICAL',
      message: '工况接近水的临界点 22.064 MPa / 373.95 degC，物性变化很快，线性插值误差会放大。'
    });
  }
  if (output.latentHeatKjKg < 200) {
    warnings.push({
      level: 'warning',
      code: 'LOW_LATENT_HEAT_NEAR_CRITICAL',
      message: `汽化潜热仅 ${formatValue(output.latentHeatKjKg, 1)} kJ/kg，已接近临界区，需用高精度蒸汽表复核。`
    });
  }
  return warnings;
}

function isSupportedMode(mode: SteamQueryMode): boolean {
  return mode === 'pressure' || mode === 'temperature';
}

function sameValue(left: number, right: number): boolean {
  return Math.abs(left - right) <= 1e-9;
}
