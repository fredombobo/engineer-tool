import {
  DryGasId,
  GasConditionGasId,
  GasMixtureComponent,
  GasMixtureInput,
  GasMixtureProperty,
  GasProperty
} from './GasConditionTypes';

const R = 8.314462618;
const WATER_MOLAR_MASS_KG_PER_MOL = 0.01801528;
const DOUBLE_SPLITTER = 134217729;

interface GasCard {
  id: GasConditionGasId;
  name: string;
  molarMassKgPerMol: number;
  criticalTemperatureK: number;
  criticalPressureKPa: number;
  acentricFactor: number;
  specificHeat: number;
  thermalConductivity: number;
  referenceViscosityPaS: number;
  sutherlandConstantK: number;
  gamma: number;
}

interface DoubleDouble {
  high: number;
  low: number;
}

interface PrCubicCoefficients {
  quadratic: DoubleDouble;
  linear: DoubleDouble;
  constant: DoubleDouble;
}

function gasCard(gas: GasConditionGasId): GasCard {
  if (gas === 'air') {
    return { id: gas, name: '空气', molarMassKgPerMol: 0.0289652, criticalTemperatureK: 132.50,
      criticalPressureKPa: 3770.0, acentricFactor: 0.0350, specificHeat: 1005,
      thermalConductivity: 0.0241, referenceViscosityPaS: 1.716e-5, sutherlandConstantK: 111, gamma: 1.400 };
  }
  if (gas === 'nitrogen') {
    return { id: gas, name: '氮气', molarMassKgPerMol: 0.0280134, criticalTemperatureK: 126.20,
      criticalPressureKPa: 3395.8, acentricFactor: 0.0372, specificHeat: 1040,
      thermalConductivity: 0.0242, referenceViscosityPaS: 1.663e-5, sutherlandConstantK: 111, gamma: 1.400 };
  }
  if (gas === 'oxygen') {
    return { id: gas, name: '氧气', molarMassKgPerMol: 0.0319988, criticalTemperatureK: 154.58,
      criticalPressureKPa: 5043.0, acentricFactor: 0.0222, specificHeat: 918,
      thermalConductivity: 0.0240, referenceViscosityPaS: 1.920e-5, sutherlandConstantK: 127, gamma: 1.395 };
  }
  if (gas === 'hydrogen') {
    return { id: gas, name: '氢气', molarMassKgPerMol: 0.00201588, criticalTemperatureK: 33.18,
      criticalPressureKPa: 1296.0, acentricFactor: -0.2160, specificHeat: 14300,
      thermalConductivity: 0.1680, referenceViscosityPaS: 8.760e-6, sutherlandConstantK: 72, gamma: 1.405 };
  }
  if (gas === 'chlorine') {
    return { id: gas, name: '氯气', molarMassKgPerMol: 0.070906, criticalTemperatureK: 417.00,
      criticalPressureKPa: 7990.0, acentricFactor: 0.0690, specificHeat: 480,
      thermalConductivity: 0.0089, referenceViscosityPaS: 1.330e-5, sutherlandConstantK: 250, gamma: 1.340 };
  }
  if (gas === 'water') {
    return { id: gas, name: '水蒸气', molarMassKgPerMol: WATER_MOLAR_MASS_KG_PER_MOL,
      criticalTemperatureK: 647.10, criticalPressureKPa: 22064.0, acentricFactor: 0.3440,
      specificHeat: 1860, thermalConductivity: 0.0250, referenceViscosityPaS: 1.300e-5,
      sutherlandConstantK: 1064, gamma: 1.330 };
  }
  throw new Error(`不支持的气体标识: ${gas}`);
}

function doubleDouble(value: number): DoubleDouble {
  return { high: value, low: 0 };
}

function twoSum(first: number, second: number): DoubleDouble {
  const sum = first + second;
  const virtualSecond = sum - first;
  const error = (first - (sum - virtualSecond)) + (second - virtualSecond);
  return { high: sum, low: error };
}

function twoProduct(first: number, second: number): DoubleDouble {
  const product = first * second;
  const firstSplit = DOUBLE_SPLITTER * first;
  const firstHigh = firstSplit - (firstSplit - first);
  const firstLow = first - firstHigh;
  const secondSplit = DOUBLE_SPLITTER * second;
  const secondHigh = secondSplit - (secondSplit - second);
  const secondLow = second - secondHigh;
  const error = ((firstHigh * secondHigh - product) + firstHigh * secondLow +
    firstLow * secondHigh) + firstLow * secondLow;
  return { high: product, low: error };
}

function addDoubleDouble(first: DoubleDouble, second: DoubleDouble): DoubleDouble {
  const highSum = twoSum(first.high, second.high);
  const lowSum = twoSum(first.low, second.low);
  const middleSum = twoSum(highSum.low, lowSum.high);
  const normalizedHigh = twoSum(highSum.high, middleSum.high);
  return twoSum(normalizedHigh.high, normalizedHigh.low + middleSum.low + lowSum.low);
}

function negateDoubleDouble(value: DoubleDouble): DoubleDouble {
  return { high: -value.high, low: -value.low };
}

function multiplyDoubleDouble(first: DoubleDouble, second: DoubleDouble): DoubleDouble {
  const highProduct = twoProduct(first.high, second.high);
  const correction = highProduct.low + first.high * second.low + first.low * second.high +
    first.low * second.low;
  return twoSum(highProduct.high, correction);
}

function multiplyDoubleDoubleByNumber(value: DoubleDouble, factor: number): DoubleDouble {
  return multiplyDoubleDouble(value, doubleDouble(factor));
}

function doubleDoubleValue(value: DoubleDouble): number {
  return value.high + value.low;
}

function doubleDoubleSign(value: DoubleDouble): number {
  if (!Number.isFinite(value.high) || !Number.isFinite(value.low)) {
    throw new Error('Peng-Robinson 补偿计算产生了非有限值');
  }
  if (value.high > 0) return 1;
  if (value.high < 0) return -1;
  if (value.low > 0) return 1;
  if (value.low < 0) return -1;
  return 0;
}

function prCubicCoefficients(aValue: number, bValue: number): PrCubicCoefficients {
  const a = doubleDouble(aValue);
  const b = doubleDouble(bValue);
  const bSquared = multiplyDoubleDouble(b, b);
  const bCubed = multiplyDoubleDouble(bSquared, b);
  const aTimesB = multiplyDoubleDouble(a, b);
  return {
    quadratic: addDoubleDouble(b, doubleDouble(-1)),
    linear: addDoubleDouble(addDoubleDouble(a, multiplyDoubleDoubleByNumber(bSquared, -3)),
      multiplyDoubleDoubleByNumber(b, -2)),
    constant: addDoubleDouble(addDoubleDouble(negateDoubleDouble(aTimesB), bSquared), bCubed)
  };
}

function compensatedPrCubicValue(z: number, coefficients: PrCubicCoefficients): DoubleDouble {
  let value = doubleDouble(1);
  value = addDoubleDouble(multiplyDoubleDoubleByNumber(value, z), coefficients.quadratic);
  value = addDoubleDouble(multiplyDoubleDoubleByNumber(value, z), coefficients.linear);
  return addDoubleDouble(multiplyDoubleDoubleByNumber(value, z), coefficients.constant);
}

function prResidualScale(z: number, aValue: number, bValue: number): number {
  const linearCoefficient = aValue - 3 * Math.pow(bValue, 2) - 2 * bValue;
  const constantCoefficient = -(aValue * bValue - Math.pow(bValue, 2) - Math.pow(bValue, 3));
  return Math.max(1, Math.abs(Math.pow(z, 3)),
    Math.abs((1 - bValue) * Math.pow(z, 2)), Math.abs(linearCoefficient * z),
    Math.abs(constantCoefficient));
}

function validatePrRoot(z: number, aValue: number, bValue: number,
  coefficients: PrCubicCoefficients): number {
  const compensatedResidual = compensatedPrCubicValue(z, coefficients);
  const residual = doubleDoubleValue(compensatedResidual);
  const scale = prResidualScale(z, aValue, bValue);
  if (!Number.isFinite(z) || z <= bValue || !Number.isFinite(residual) || !Number.isFinite(scale) ||
    Math.abs(residual) > 1e-10 * scale) {
    throw new Error('Peng-Robinson 未找到满足 Z>B 的有效实根');
  }
  return z;
}

function bisectPrRoot(lowerStart: number, upperStart: number, aValue: number, bValue: number,
  coefficients: PrCubicCoefficients): number {
  let lower = lowerStart;
  let upper = upperStart;
  const lowerSign = doubleDoubleSign(compensatedPrCubicValue(lower, coefficients));
  const upperSign = doubleDoubleSign(compensatedPrCubicValue(upper, coefficients));
  if (lowerSign === 0) {
    return validatePrRoot(lower, aValue, bValue, coefficients);
  }
  if (upperSign === 0) {
    return validatePrRoot(upper, aValue, bValue, coefficients);
  }
  if (lowerSign > 0 || upperSign < 0) {
    throw new Error('Peng-Robinson 实根区间无效');
  }
  for (let index = 0; index < 200; index += 1) {
    const middle = (lower + upper) / 2;
    if (middle === lower || middle === upper) {
      break;
    }
    const middleSign = doubleDoubleSign(compensatedPrCubicValue(middle, coefficients));
    if (middleSign > 0) {
      upper = middle;
    } else if (middleSign < 0) {
      lower = middle;
    } else {
      return validatePrRoot(middle, aValue, bValue, coefficients);
    }
  }
  return validatePrRoot((lower + upper) / 2, aValue, bValue, coefficients);
}

function solvePrZ(aValue: number, bValue: number): number {
  if (!Number.isFinite(aValue) || !Number.isFinite(bValue)) {
    throw new Error('Peng-Robinson 无量纲参数必须为有限值');
  }
  const coefficients = prCubicCoefficients(aValue, bValue);
  const derivativeDiscriminant = addDoubleDouble(
    multiplyDoubleDoubleByNumber(multiplyDoubleDouble(coefficients.quadratic, coefficients.quadratic), 4),
    multiplyDoubleDoubleByNumber(coefficients.linear, -12)
  );
  const derivativeSign = doubleDoubleSign(derivativeDiscriminant);
  let lower = bValue;
  let upper = 0;
  let hasUpper = false;

  if (derivativeSign > 0) {
    const derivativeValue = doubleDoubleValue(derivativeDiscriminant);
    if (!Number.isFinite(derivativeValue) || derivativeValue <= 0) {
      throw new Error('Peng-Robinson 导数判别式无效');
    }
    const largerStationaryPoint = (-2 * doubleDoubleValue(coefficients.quadratic) +
      Math.sqrt(derivativeValue)) / 6;
    if (largerStationaryPoint > bValue) {
      const stationarySign = doubleDoubleSign(compensatedPrCubicValue(largerStationaryPoint, coefficients));
      if (stationarySign < 0) {
        lower = largerStationaryPoint;
      } else if (stationarySign === 0) {
        return validatePrRoot(largerStationaryPoint, aValue, bValue, coefficients);
      } else {
        upper = largerStationaryPoint;
        hasUpper = true;
      }
    }
  }

  if (!hasUpper) {
    upper = Math.max(1, 2 * lower + 1);
    for (let index = 0; index < 100; index += 1) {
      if (!Number.isFinite(upper)) {
        throw new Error('Peng-Robinson 无法建立有限实根区间');
      }
      if (doubleDoubleSign(compensatedPrCubicValue(upper, coefficients)) > 0) {
        hasUpper = true;
        break;
      }
      upper = 2 * upper + 1;
    }
  }
  if (!hasUpper) {
    throw new Error('Peng-Robinson 无法建立有效实根区间');
  }
  return bisectPrRoot(lower, upper, aValue, bValue, coefficients);
}

function validateTemperatureAndPressure(temperatureC: number, pressureKPaAbs: number): void {
  if (!Number.isFinite(temperatureC) || temperatureC < 0 || temperatureC > 100) {
    throw new Error('气体温度必须在 0..100 °C 范围内');
  }
  if (!Number.isFinite(pressureKPaAbs) || pressureKPaAbs <= 0) {
    throw new Error('气体绝对压力必须是大于 0 kPa 的有限值');
  }
}

export function gasProperty(
  gas: GasConditionGasId,
  temperatureC: number,
  pressureKPaAbs: number
): GasProperty {
  validateTemperatureAndPressure(temperatureC, pressureKPaAbs);
  const card = gasCard(gas);
  const temperatureK = temperatureC + 273.15;
  const kappa = 0.37464 + 1.54226 * card.acentricFactor - 0.26992 * Math.pow(card.acentricFactor, 2);
  const alphaTerm = 1 + kappa * (1 - Math.sqrt(temperatureK / card.criticalTemperatureK));
  const a = 0.45724 * Math.pow(R * card.criticalTemperatureK, 2) /
    (card.criticalPressureKPa * 1000) * Math.pow(alphaTerm, 2);
  const b = 0.07780 * R * card.criticalTemperatureK / (card.criticalPressureKPa * 1000);
  const pressurePa = pressureKPaAbs * 1000;
  const aValue = a * pressurePa / (Math.pow(R, 2) * Math.pow(temperatureK, 2));
  const bValue = b * pressurePa / (R * temperatureK);
  const z = solvePrZ(aValue, bValue);
  const density = pressurePa * card.molarMassKgPerMol / (z * R * temperatureK);
  const viscosityPaS = card.referenceViscosityPaS * Math.pow(temperatureK / 273.15, 1.5) *
    (273.15 + card.sutherlandConstantK) / (temperatureK + card.sutherlandConstantK);
  const thermalConductivity = card.thermalConductivity * Math.pow(temperatureK / 298.15, 0.75);
  if (!Number.isFinite(density) || density <= 0 || !Number.isFinite(viscosityPaS) || viscosityPaS <= 0 ||
    !Number.isFinite(thermalConductivity) || thermalConductivity <= 0 || !Number.isFinite(z) || z <= 0) {
    throw new Error('气体物性计算产生了非有限或非物理结果');
  }
  return {
    id: gas,
    name: card.name,
    molarMassKgPerMol: card.molarMassKgPerMol,
    density,
    viscosityPaS,
    specificHeat: card.specificHeat,
    thermalConductivity,
    z,
    gamma: card.gamma
  };
}

export function saturationPressureKPa(temperatureC: number): number {
  if (!Number.isFinite(temperatureC) || temperatureC < 0 || temperatureC > 100) {
    throw new Error('水蒸气饱和压力公式的温度范围是 0..100 °C');
  }
  return 0.61094 * Math.exp(17.625 * temperatureC / (temperatureC + 243.04));
}

function requiresRelativeHumidity(input: GasMixtureInput): boolean {
  return input.humidityMode === 'saturated-rh' || input.humidityMode === 'both';
}

function requiresExtraSteam(input: GasMixtureInput): boolean {
  return input.humidityMode === 'extra-steam' || input.humidityMode === 'both';
}

function validateMixtureInput(input: GasMixtureInput): void {
  validateTemperatureAndPressure(input.temperatureC, input.pressureKPaAbs);
  if (!Number.isFinite(input.dryMassFlowKgH) || input.dryMassFlowKgH <= 0) {
    throw new Error('干气质量流量必须是大于 0 kg/h 的有限值');
  }
  if (requiresRelativeHumidity(input) &&
    (input.relativeHumidity === undefined || !Number.isFinite(input.relativeHumidity) ||
      input.relativeHumidity < 0 || input.relativeHumidity > 1)) {
    throw new Error('相对湿度必须是 0..1 范围内的有限值');
  }
  if (requiresExtraSteam(input) &&
    (input.extraSteamKgH === undefined || !Number.isFinite(input.extraSteamKgH) || input.extraSteamKgH < 0)) {
    throw new Error('额外蒸汽质量流量必须是非负有限值');
  }
}

function component(
  id: GasConditionGasId,
  moleFraction: number,
  property: GasProperty
): GasMixtureComponent {
  return { id, moleFraction, molarMassKgPerMol: property.molarMassKgPerMol };
}

export function buildGasMixture(input: GasMixtureInput): GasMixtureProperty {
  validateMixtureInput(input);
  const dryGasId: DryGasId = input.gasId;
  const dryProperty = gasProperty(dryGasId, input.temperatureC, input.pressureKPaAbs);
  const waterProperty = gasProperty('water', input.temperatureC, input.pressureKPaAbs);
  const saturationPressure = saturationPressureKPa(input.temperatureC);
  const relativeHumidity = requiresRelativeHumidity(input) ? input.relativeHumidity as number : 0;
  const extraSteamMass = requiresExtraSteam(input) ? input.extraSteamKgH as number : 0;
  const dryKmolH = input.dryMassFlowKgH / (dryProperty.molarMassKgPerMol * 1000);
  if (!Number.isFinite(dryKmolH) || dryKmolH <= 0) {
    throw new Error('干气质量流量换算为摩尔流量时发生数值上溢或下溢');
  }
  const relativeHumidityPartialPressure = saturationPressure * relativeHumidity;
  if (relativeHumidityPartialPressure >= input.pressureKPaAbs) {
    throw new Error('相对湿度对应的水蒸气分压达到或超过总绝对压力，存在冷凝/两相风险');
  }
  const relativeHumidityWaterKmolH = dryKmolH * relativeHumidityPartialPressure /
    (input.pressureKPaAbs - relativeHumidityPartialPressure);
  const extraWaterKmolH = extraSteamMass / (WATER_MOLAR_MASS_KG_PER_MOL * 1000);
  const waterKmolH = relativeHumidityWaterKmolH + extraWaterKmolH;
  const totalKmolH = dryKmolH + waterKmolH;
  if (!Number.isFinite(relativeHumidityWaterKmolH) || relativeHumidityWaterKmolH < 0 ||
    !Number.isFinite(extraWaterKmolH) || extraWaterKmolH < 0 || !Number.isFinite(waterKmolH) || waterKmolH < 0 ||
    !Number.isFinite(totalKmolH) || totalKmolH <= 0) {
    throw new Error('湿气摩尔流量计算产生了非有限结果');
  }
  const waterMoleFraction = waterKmolH / totalKmolH;
  const waterPartialPressure = waterMoleFraction * input.pressureKPaAbs;
  if (!Number.isFinite(waterMoleFraction) || waterMoleFraction < 0 || waterMoleFraction >= 1 ||
    !Number.isFinite(waterPartialPressure) || waterPartialPressure < 0) {
    throw new Error('湿气组成计算产生了非有限或非物理结果');
  }
  if (waterPartialPressure > saturationPressure * (1 + 1e-9)) {
    throw new Error('水蒸气分压超过饱和压力，存在冷凝/两相风险');
  }

  const dryMoleFraction = dryKmolH / totalKmolH;
  if (!Number.isFinite(dryMoleFraction) || dryMoleFraction <= 0 || dryMoleFraction > 1) {
    throw new Error('干气摩尔分数计算产生了非有限或非物理结果');
  }
  const components: GasMixtureComponent[] = [component(dryGasId, dryMoleFraction, dryProperty)];
  if (waterKmolH > 0) {
    components.push(component('water', waterMoleFraction, waterProperty));
  }
  const molarMass = dryMoleFraction * dryProperty.molarMassKgPerMol +
    waterMoleFraction * waterProperty.molarMassKgPerMol;
  const viscosityPaS = dryMoleFraction * dryProperty.viscosityPaS +
    waterMoleFraction * waterProperty.viscosityPaS;
  const thermalConductivity = dryMoleFraction * dryProperty.thermalConductivity +
    waterMoleFraction * waterProperty.thermalConductivity;
  const z = dryMoleFraction * dryProperty.z + waterMoleFraction * waterProperty.z;
  const gamma = dryMoleFraction * dryProperty.gamma + waterMoleFraction * waterProperty.gamma;
  const relativeHumidityWaterMass = relativeHumidityWaterKmolH * WATER_MOLAR_MASS_KG_PER_MOL * 1000;
  const totalMassFlow = input.dryMassFlowKgH + relativeHumidityWaterMass + extraSteamMass;
  const dryMassFraction = dryMoleFraction * dryProperty.molarMassKgPerMol / molarMass;
  const waterMassFraction = waterMoleFraction * waterProperty.molarMassKgPerMol / molarMass;
  const specificHeat = dryMassFraction * dryProperty.specificHeat + waterMassFraction * waterProperty.specificHeat;
  const density = input.pressureKPaAbs * 1000 * molarMass /
    (z * R * (input.temperatureC + 273.15));
  if (!Number.isFinite(relativeHumidityWaterMass) || relativeHumidityWaterMass < 0 ||
    !Number.isFinite(totalMassFlow) || totalMassFlow <= 0 || !Number.isFinite(molarMass) || molarMass <= 0 ||
    !Number.isFinite(density) || density <= 0 || !Number.isFinite(viscosityPaS) || viscosityPaS <= 0 ||
    !Number.isFinite(specificHeat) || specificHeat <= 0 ||
    !Number.isFinite(thermalConductivity) || thermalConductivity <= 0 || !Number.isFinite(z) || z <= 0 ||
    !Number.isFinite(gamma) || gamma <= 0 || !Number.isFinite(dryMassFraction) || dryMassFraction <= 0 ||
    !Number.isFinite(waterMassFraction) || waterMassFraction < 0) {
    throw new Error('湿气物性或质量流量计算产生了非有限结果');
  }

  return {
    temperatureC: input.temperatureC,
    pressureKPaAbs: input.pressureKPaAbs,
    molarMass,
    density,
    viscosityPaS,
    specificHeat,
    thermalConductivity,
    z,
    gamma,
    dryMassFlowKgH: input.dryMassFlowKgH,
    relativeHumidityWaterKgH: relativeHumidityWaterMass,
    extraSteamKgH: extraSteamMass,
    totalMassFlowKgH: totalMassFlow,
    saturationPressureKPa: saturationPressure,
    waterPartialPressureKPa: waterPartialPressure,
    waterMoleFraction,
    components
  };
}
