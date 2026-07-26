import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  MAX_PRESSURE_MPA,
  MIN_PRESSURE_MPA,
  SATURATED_STEAM_TABLE
} from '../saturated_steam/SaturatedSteamData';
import { SteamTableRecord } from '../saturated_steam/SaturatedSteamTypes';
import {
  saturatedVaporEntropyEstimate,
  SUPERHEATED_STEAM_CP_KJ_KG_K,
  SUPERHEATED_STEAM_MAX_TEMPERATURE_C,
  SUPERHEATED_STEAM_SOURCE,
  SUPERHEATED_STEAM_SOURCE_STATUS,
  WATER_VAPOR_GAS_CONSTANT_KJ_KG_K
} from './SuperheatedSteamData';
import {
  SuperheatedSteamInput,
  SuperheatedSteamOutput
} from './SuperheatedSteamTypes';

interface SaturationAtPressure {
  lower: SteamTableRecord;
  upper: SteamTableRecord;
  ratio: number;
  pressureMpa: number;
  temperatureC: number;
  enthalpyVaporKjKg: number;
  densityVaporKgM3: number;
}

export function defaultInput(): SuperheatedSteamInput {
  return {
    pressureKpa: 500,
    temperatureC: 200
  };
}

export function validate(input: SuperheatedSteamInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  validateFinite(input.pressureKpa, 'pressureKpa', '绝对压力必须是有效数字', errors);
  validateFinite(input.temperatureC, 'temperatureC', '温度必须是有效数字', errors);
  if (errors.length > 0) {
    return { valid: false, errors };
  }

  const pressureMpa = input.pressureKpa / 1000;
  if (pressureMpa < MIN_PRESSURE_MPA || pressureMpa > MAX_PRESSURE_MPA) {
    errors.push({
      field: 'pressureKpa',
      code: 'PRESSURE_OUT_OF_RANGE',
      message: `压力应位于 ${formatValue(MIN_PRESSURE_MPA * 1000, 3)}~${formatValue(MAX_PRESSURE_MPA * 1000, 1)} kPa(abs)`
    });
  }
  if (input.temperatureC <= -273.15) {
    errors.push({ field: 'temperatureC', code: 'TEMPERATURE_BELOW_ABSOLUTE_ZERO', message: '温度必须高于绝对零度' });
  }
  if (input.temperatureC > SUPERHEATED_STEAM_MAX_TEMPERATURE_C) {
    errors.push({
      field: 'temperatureC',
      code: 'TEMPERATURE_TOO_HIGH',
      message: `V1 估算温度上限为 ${SUPERHEATED_STEAM_MAX_TEMPERATURE_C} degC`
    });
  }
  if (errors.length === 0) {
    const saturation = saturationAtPressure(pressureMpa);
    if (input.temperatureC + 1e-6 < saturation.temperatureC) {
      errors.push({
        field: 'temperatureC',
        code: 'TEMPERATURE_BELOW_SATURATION',
        message: `该压力下饱和温度约 ${formatValue(saturation.temperatureC, 2)} degC，输入温度低于饱和温度，不属于过热蒸汽`
      });
    }
  }
  return { valid: errors.length === 0, errors };
}

export function calculate(input: SuperheatedSteamInput): CalcResult<SuperheatedSteamInput, SuperheatedSteamOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const pressureMpa = input.pressureKpa / 1000;
  const saturation = saturationAtPressure(pressureMpa);
  const temperatureK = input.temperatureC + 273.15;
  const saturationTemperatureK = saturation.temperatureC + 273.15;
  const superheatK = Math.max(0, input.temperatureC - saturation.temperatureC);
  const isSuperheated = superheatK > 0.5;
  const saturatedVaporEnthalpyKjKg = saturation.enthalpyVaporKjKg;
  const saturatedVaporEntropyKjKgK = saturatedVaporEntropyEstimate(saturationTemperatureK);
  const saturatedVaporSpecificVolumeM3Kg = 1 / saturation.densityVaporKgM3;
  const enthalpyKjKg = saturatedVaporEnthalpyKjKg + SUPERHEATED_STEAM_CP_KJ_KG_K * superheatK;
  const entropyKjKgK = saturatedVaporEntropyKjKgK + SUPERHEATED_STEAM_CP_KJ_KG_K * Math.log(temperatureK / saturationTemperatureK);
  const specificVolumeM3Kg = isSuperheated
    ? WATER_VAPOR_GAS_CONSTANT_KJ_KG_K * temperatureK / input.pressureKpa
    : saturatedVaporSpecificVolumeM3Kg;
  const densityKgM3 = 1 / specificVolumeM3Kg;

  const output: SuperheatedSteamOutput = {
    pressureKpa: input.pressureKpa,
    pressureMpa,
    temperatureC: input.temperatureC,
    temperatureK,
    saturationTemperatureC: saturation.temperatureC,
    saturationTemperatureK,
    superheatK,
    isSuperheated,
    enthalpyKjKg,
    entropyKjKgK,
    specificVolumeM3Kg,
    densityKgM3,
    saturatedVaporEnthalpyKjKg,
    saturatedVaporEntropyKjKgK,
    saturatedVaporSpecificVolumeM3Kg,
    sourceStatus: SUPERHEATED_STEAM_SOURCE_STATUS
  };

  return {
    toolId: 'superheated-steam',
    title: '过热蒸汽性质',
    inputs: input,
    normalizedInputs: [
      { key: 'pressure', value: `${formatValue(input.pressureKpa, 3)} kPa(abs)` },
      { key: 'temperature', value: `${formatValue(input.temperatureC, 2)} degC` }
    ],
    assumptions: [
      '饱和温度和饱和汽焓来自已迁移饱和蒸汽表线性插值。',
      '过热段按水蒸气常压比热 Cp=2.08 kJ/(kg*K) 估算焓和熵增量。',
      '过热段比容按理想气体 v=R*T/P 估算，高压下误差会增大。',
      `sourceStatus=${SUPERHEATED_STEAM_SOURCE_STATUS}`
    ],
    formulaTrace: buildTrace(input, saturation, output),
    outputs: output,
    warnings: buildWarnings(output, saturation),
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<SuperheatedSteamInput, SuperheatedSteamOutput>): FormattedResult {
  const output = result.outputs;
  return {
    primary: {
      label: '比焓 h',
      value: formatValue(output.enthalpyKjKg, 1),
      unit: 'kJ/kg',
      statusText: output.isSuperheated ? `过热 ${formatValue(output.superheatK, 1)} K` : '饱和边界'
    },
    secondary: [
      { label: '饱和温度 Tsat', value: formatValue(output.saturationTemperatureC, 2), unit: 'degC' },
      { label: '过热度', value: formatValue(output.superheatK, 1), unit: 'K' },
      { label: '比熵 s', value: formatValue(output.entropyKjKgK, 4), unit: 'kJ/(kg*K)' },
      { label: '比容 v', value: formatValue(output.specificVolumeM3Kg, 6), unit: 'm3/kg' },
      { label: '密度 rho', value: formatValue(output.densityKgM3, 3), unit: 'kg/m3' },
      { label: '饱和汽焓 h_sat', value: formatValue(output.saturatedVaporEnthalpyKjKg, 1), unit: 'kJ/kg' }
    ],
    trace: result.formulaTrace,
    source: `${SUPERHEATED_STEAM_SOURCE}; status=${output.sourceStatus}`
  };
}

export function formatInputSummary(input: SuperheatedSteamInput): string {
  return `P=${formatValue(input.pressureKpa, 1)} kPa(abs), T=${formatValue(input.temperatureC, 1)} degC`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? (fixed.replace(/0+$/, '').replace(/\.$/, '') || '0') : fixed;
}

function saturationAtPressure(pressureMpa: number): SaturationAtPressure {
  const first = SATURATED_STEAM_TABLE[0];
  if (sameValue(pressureMpa, first.pressureMpa)) {
    return saturationFromPair(first, first, 0, pressureMpa);
  }
  for (let index = 0; index < SATURATED_STEAM_TABLE.length - 1; index++) {
    const lower = SATURATED_STEAM_TABLE[index];
    const upper = SATURATED_STEAM_TABLE[index + 1];
    if (sameValue(pressureMpa, lower.pressureMpa)) {
      return saturationFromPair(lower, lower, 0, pressureMpa);
    }
    if (pressureMpa > lower.pressureMpa && pressureMpa < upper.pressureMpa) {
      return saturationFromPair(lower, upper, (pressureMpa - lower.pressureMpa) / (upper.pressureMpa - lower.pressureMpa), pressureMpa);
    }
    if (sameValue(pressureMpa, upper.pressureMpa)) {
      return saturationFromPair(upper, upper, 0, pressureMpa);
    }
  }
  const last = SATURATED_STEAM_TABLE[SATURATED_STEAM_TABLE.length - 1];
  return saturationFromPair(last, last, 0, pressureMpa);
}

function saturationFromPair(lower: SteamTableRecord, upper: SteamTableRecord, ratio: number, pressureMpa: number): SaturationAtPressure {
  return {
    lower,
    upper,
    ratio,
    pressureMpa,
    temperatureC: interpolate(lower.temperatureC, upper.temperatureC, ratio),
    enthalpyVaporKjKg: interpolate(lower.enthalpyVaporKjKg, upper.enthalpyVaporKjKg, ratio),
    densityVaporKgM3: interpolate(lower.densityVaporKgM3, upper.densityVaporKgM3, ratio)
  };
}

function interpolate(lower: number, upper: number, ratio: number): number {
  return lower + (upper - lower) * ratio;
}

function buildTrace(input: SuperheatedSteamInput, saturation: SaturationAtPressure, output: SuperheatedSteamOutput): string[] {
  const ratioText = saturation.lower === saturation.upper ? '0 (命中表格点)' : formatValue(saturation.ratio, 6);
  return [
    `P=${formatValue(input.pressureKpa, 3)} kPa(abs)=${formatValue(output.pressureMpa, 6)} MPa`,
    `饱和表插值: P=${formatValue(saturation.lower.pressureMpa, 6)}~${formatValue(saturation.upper.pressureMpa, 6)} MPa, ratio=${ratioText}`,
    `Tsat=${formatValue(output.saturationTemperatureC, 3)} degC, T=${formatValue(output.temperatureC, 3)} degC`,
    `superheat=T-Tsat=${formatValue(output.temperatureC, 3)}-${formatValue(output.saturationTemperatureC, 3)}=${formatValue(output.superheatK, 3)} K`,
    `h=h_sat+Cp*superheat=${formatValue(output.saturatedVaporEnthalpyKjKg, 3)}+${formatValue(SUPERHEATED_STEAM_CP_KJ_KG_K, 3)}*${formatValue(output.superheatK, 3)}=${formatValue(output.enthalpyKjKg, 3)} kJ/kg`,
    `s=s_sat+Cp*ln(T/Tsat)=${formatValue(output.saturatedVaporEntropyKjKgK, 5)}+${formatValue(SUPERHEATED_STEAM_CP_KJ_KG_K, 3)}*ln(${formatValue(output.temperatureK, 3)}/${formatValue(output.saturationTemperatureK, 3)})=${formatValue(output.entropyKjKgK, 5)} kJ/(kg*K)`,
    output.isSuperheated
      ? `v=R*T/P=${formatValue(WATER_VAPOR_GAS_CONSTANT_KJ_KG_K, 4)}*${formatValue(output.temperatureK, 3)}/${formatValue(input.pressureKpa, 3)}=${formatValue(output.specificVolumeM3Kg, 6)} m3/kg`
      : `v=v_sat=${formatValue(output.saturatedVaporSpecificVolumeM3Kg, 6)} m3/kg`,
    `rho=1/v=${formatValue(output.densityKgM3, 5)} kg/m3`
  ];
}

function buildWarnings(output: SuperheatedSteamOutput, saturation: SaturationAtPressure): CalcWarning[] {
  const warnings: CalcWarning[] = [
    {
      level: 'info',
      code: 'SUPERHEATED_STEAM_APPROXIMATION',
      message: '过热蒸汽性质按常压比热和理想气体近似估算，仅适合工程初筛；精确设计应使用完整 IAPWS-IF97 或蒸汽表。'
    }
  ];
  if (saturation.lower !== saturation.upper) {
    warnings.push({
      level: 'info',
      code: 'SATURATION_TABLE_INTERPOLATION',
      message: '饱和温度和饱和汽焓由饱和蒸汽表相邻压力点线性插值得到。'
    });
  }
  if (output.superheatK < 10) {
    warnings.push({
      level: 'warning',
      code: 'LOW_SUPERHEAT',
      message: `过热度仅 ${formatValue(output.superheatK, 1)} K，靠近饱和线，含湿风险和测量误差需复核。`
    });
  }
  if (output.pressureKpa > 2000) {
    warnings.push({
      level: 'warning',
      code: 'HIGH_PRESSURE_IDEAL_GAS',
      message: `压力 ${formatValue(output.pressureKpa, 0)} kPa(abs) 较高，理想气体比容近似误差会增大。`
    });
  }
  if (output.superheatK > 200) {
    warnings.push({
      level: 'warning',
      code: 'HIGH_SUPERHEAT_CP_APPROXIMATION',
      message: '过热度超过 200 K，定压比热随温度变化会影响焓和熵估算。'
    });
  }
  if (output.pressureMpa >= 20 || output.saturationTemperatureC >= 366) {
    warnings.push({
      level: 'warning',
      code: 'NEAR_CRITICAL',
      message: '压力或饱和温度接近临界区，常压比热和理想气体近似不适合精确计算。'
    });
  }
  return warnings;
}

function validateFinite(value: number | undefined, field: string, message: string, errors: ValidationIssue[]): void {
  if (value === undefined || !Number.isFinite(value)) {
    errors.push({ field, code: 'INVALID_NUMBER', message });
  }
}

function sameValue(left: number, right: number): boolean {
  return Math.abs(left - right) <= 1e-9;
}
