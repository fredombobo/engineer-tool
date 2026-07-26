import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  DRY_AIR_GAS_CONSTANT,
  HUMID_AIR_SOURCE,
  HUMID_AIR_SOURCE_STATUS,
  TRIPLE_POINT_WATER_C,
  WATER_DRY_AIR_MASS_RATIO,
  WATER_DRY_AIR_VOLUME_RATIO
} from './HumidAirPropertiesData';
import { HumidAirPropertiesInput, HumidAirPropertiesOutput } from './HumidAirPropertiesTypes';

const MIN_DRY_BULB_C: number = -40;
const MAX_DRY_BULB_C: number = 80;
const MIN_PRESSURE_KPA: number = 20;
const MAX_PRESSURE_KPA: number = 200;

export function defaultInput(): HumidAirPropertiesInput {
  return {
    dryBulbTemperature: 25,
    relativeHumidity: 50,
    pressure: 101.325
  };
}

export function validate(input: HumidAirPropertiesInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  if (!Number.isFinite(input.dryBulbTemperature) ||
    input.dryBulbTemperature < MIN_DRY_BULB_C || input.dryBulbTemperature > MAX_DRY_BULB_C) {
    errors.push({
      field: 'dryBulbTemperature',
      code: 'INVALID_DRY_BULB_TEMPERATURE',
      message: `干球温度应在 ${MIN_DRY_BULB_C}..${MAX_DRY_BULB_C} degC 范围内`
    });
  }
  if (!Number.isFinite(input.relativeHumidity) || input.relativeHumidity < 1 || input.relativeHumidity > 100) {
    errors.push({
      field: 'relativeHumidity',
      code: 'INVALID_RELATIVE_HUMIDITY',
      message: '相对湿度应在 1..100% 范围内'
    });
  }
  if (!Number.isFinite(input.pressure) || input.pressure < MIN_PRESSURE_KPA || input.pressure > MAX_PRESSURE_KPA) {
    errors.push({
      field: 'pressure',
      code: 'INVALID_ABSOLUTE_PRESSURE',
      message: `绝对压力应在 ${MIN_PRESSURE_KPA}..${MAX_PRESSURE_KPA} kPa(a) 范围内`
    });
  }

  if (errors.length === 0) {
    const saturationPressure = saturationVaporPressurePascal(input.dryBulbTemperature);
    const pressure = input.pressure * 1000;
    const vaporPressure = saturationPressure * input.relativeHumidity / 100;
    if (saturationPressure >= pressure) {
      errors.push({
        field: 'pressure',
        code: 'SATURATION_PRESSURE_NOT_BELOW_TOTAL',
        message: '当前温度下饱和水蒸气压不低于总绝对压力，超出本湿空气状态模型范围'
      });
    } else if (vaporPressure >= pressure) {
      errors.push({
        field: 'relativeHumidity',
        code: 'VAPOR_PRESSURE_NOT_BELOW_TOTAL',
        message: '水蒸气分压力必须低于总绝对压力'
      });
    }
  }
  return { valid: errors.length === 0, errors };
}

export function calculate(input: HumidAirPropertiesInput): CalcResult<HumidAirPropertiesInput, HumidAirPropertiesOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const pressurePa = input.pressure * 1000;
  const relativeHumidity = input.relativeHumidity / 100;
  const saturationVaporPressure = saturationVaporPressurePascal(input.dryBulbTemperature);
  const vaporPressure = saturationVaporPressure * relativeHumidity;
  const humidityRatio = WATER_DRY_AIR_MASS_RATIO * vaporPressure / (pressurePa - vaporPressure);
  const saturatedHumidityRatio = WATER_DRY_AIR_MASS_RATIO * saturationVaporPressure /
    (pressurePa - saturationVaporPressure);
  const moistureContent = humidityRatio * 1000;
  const dewPointTemperature = dewPointFromVaporPressure(input.dryBulbTemperature, vaporPressure);
  const enthalpy = 1.006 * input.dryBulbTemperature +
    humidityRatio * (2501 + 1.86 * input.dryBulbTemperature);
  const specificVolume = DRY_AIR_GAS_CONSTANT * (input.dryBulbTemperature + 273.15) *
    (1 + WATER_DRY_AIR_VOLUME_RATIO * humidityRatio) / pressurePa;
  const moistAirDensity = (1 + humidityRatio) / specificVolume;
  const degreeOfSaturation = humidityRatio / saturatedHumidityRatio;

  return {
    toolId: 'humid-air-properties',
    title: '湿空气性质',
    inputs: input,
    normalizedInputs: [
      { key: 'dryBulbTemperature', value: `${formatValue(input.dryBulbTemperature, 2)} degC` },
      { key: 'relativeHumidity', value: `${formatValue(input.relativeHumidity, 2)} %` },
      { key: 'pressure', value: `${formatValue(input.pressure, 3)} kPa(a)` }
    ],
    assumptions: [
      '干空气与水蒸气按理想混合气体处理。',
      '焓以 0 degC 干空气/液态水参考基准表示，单位为 kJ/kg 干空气。',
      '密度由每 kg 干空气对应的湿空气总质量除以比容得到。',
      `sourceStatus=${HUMID_AIR_SOURCE_STATUS}`
    ],
    formulaTrace: [
      `p_ws=f_ASHRAE(T_db)=${formatValue(saturationVaporPressure / 1000, 5)} kPa`,
      `p_v=RH*p_ws=${formatValue(relativeHumidity, 4)}*${formatValue(saturationVaporPressure / 1000, 5)}=${formatValue(vaporPressure / 1000, 5)} kPa`,
      `W=0.621945*p_v/(P-p_v)=${formatValue(humidityRatio, 8)} kg/kg_da`,
      `T_dp=f_ASHRAE^-1(p_v)=${formatValue(dewPointTemperature, 3)} degC`,
      `h=1.006*T_db+W*(2501+1.86*T_db)=${formatValue(enthalpy, 3)} kJ/kg_da`,
      `v=R_da*T_K*(1+1.607858W)/P=${formatValue(specificVolume, 6)} m3/kg_da`,
      `rho_ma=(1+W)/v=${formatValue(moistAirDensity, 5)} kg/m3`
    ],
    outputs: {
      saturationVaporPressure: saturationVaporPressure / 1000,
      vaporPressure: vaporPressure / 1000,
      humidityRatio,
      moistureContent,
      dewPointTemperature,
      enthalpy,
      specificVolume,
      moistAirDensity,
      degreeOfSaturation,
      sourceStatus: HUMID_AIR_SOURCE_STATUS
    },
    warnings: buildWarnings(input, dewPointTemperature),
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<HumidAirPropertiesInput, HumidAirPropertiesOutput>): FormattedResult {
  return {
    primary: {
      label: '含湿量 W',
      value: formatValue(result.outputs.moistureContent, 3),
      unit: 'g/kg 干空气',
      statusText: result.outputs.dewPointTemperature < 0 ? '霜点区' : '露点区'
    },
    secondary: [
      { label: '露点/霜点温度', value: formatValue(result.outputs.dewPointTemperature, 2), unit: 'degC' },
      { label: '湿空气焓', value: formatValue(result.outputs.enthalpy, 2), unit: 'kJ/kg_da' },
      { label: '湿空气比容', value: formatValue(result.outputs.specificVolume, 4), unit: 'm3/kg_da' },
      { label: '湿空气密度', value: formatValue(result.outputs.moistAirDensity, 4), unit: 'kg/m3' },
      { label: '水蒸气分压力', value: formatValue(result.outputs.vaporPressure, 4), unit: 'kPa' },
      { label: '饱和度', value: formatValue(result.outputs.degreeOfSaturation * 100, 2), unit: '%' }
    ],
    trace: result.formulaTrace,
    source: `${HUMID_AIR_SOURCE}; status=${result.outputs.sourceStatus}`
  };
}

export function formatInputSummary(input: HumidAirPropertiesInput): string {
  return `Tdb=${formatValue(input.dryBulbTemperature, 1)} degC, RH=${formatValue(input.relativeHumidity, 1)}%, P=${formatValue(input.pressure, 3)} kPa(a)`;
}

export function saturationVaporPressurePascal(dryBulbTemperature: number): number {
  const absoluteTemperature = dryBulbTemperature + 273.15;
  let logarithm: number;
  if (dryBulbTemperature <= TRIPLE_POINT_WATER_C) {
    logarithm = -5674.5359 / absoluteTemperature + 6.3925247 - 0.009677843 * absoluteTemperature +
      0.00000062215701 * Math.pow(absoluteTemperature, 2) +
      0.0000000020747825 * Math.pow(absoluteTemperature, 3) -
      0.0000000000009484024 * Math.pow(absoluteTemperature, 4) + 4.1635019 * Math.log(absoluteTemperature);
  } else {
    logarithm = -5800.2206 / absoluteTemperature + 1.3914993 - 0.048640239 * absoluteTemperature +
      0.000041764768 * Math.pow(absoluteTemperature, 2) -
      0.000000014452093 * Math.pow(absoluteTemperature, 3) + 6.5459673 * Math.log(absoluteTemperature);
  }
  return Math.exp(logarithm);
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? (fixed.replace(/0+$/, '').replace(/\.$/, '') || '0') : fixed;
}

function dewPointFromVaporPressure(dryBulbTemperature: number, vaporPressure: number): number {
  let lower = -100;
  let upper = dryBulbTemperature;
  for (let index = 0; index < 80; index += 1) {
    const middle = (lower + upper) / 2;
    if (saturationVaporPressurePascal(middle) < vaporPressure) {
      lower = middle;
    } else {
      upper = middle;
    }
  }
  return (lower + upper) / 2;
}

function buildWarnings(input: HumidAirPropertiesInput, dewPointTemperature: number): CalcWarning[] {
  const warnings: CalcWarning[] = [{
    level: 'warning',
    code: 'PSYCHROMETRIC_SCREENING_ONLY',
    message: '结果用于湿空气状态点初步估算；精密计量、加压混合气、污染气体和规范设计应使用适用标准及经验证软件。'
  }];
  if (input.relativeHumidity >= 90) {
    warnings.push({
      level: 'warning',
      code: 'NEAR_SATURATION',
      message: '状态接近饱和，温度小幅下降或冷表面可能引起凝露。'
    });
  } else if (input.relativeHumidity <= 20) {
    warnings.push({
      level: 'info',
      code: 'LOW_RELATIVE_HUMIDITY',
      message: '相对湿度较低，传感器误差会明显影响露点/霜点结果。'
    });
  }
  if (dewPointTemperature < 0) {
    warnings.push({
      level: 'info',
      code: 'FROST_POINT_REGION',
      message: '结果低于 0 degC，饱和相关温度按冰面支路计算，应理解为霜点区结果。'
    });
  }
  if (input.dryBulbTemperature > 50) {
    warnings.push({
      level: 'warning',
      code: 'HIGH_DRY_BULB_TEMPERATURE',
      message: '干球温度高于 50 degC，常规舒适性图表和设备经验范围可能不适用。'
    });
  }
  if (Math.abs(input.pressure - 101.325) > 10) {
    warnings.push({
      level: 'info',
      code: 'NONSTANDARD_PRESSURE',
      message: '绝对压力偏离标准大气压，含湿量、比容和密度不可直接套用海平面图表。'
    });
  }
  return warnings;
}
