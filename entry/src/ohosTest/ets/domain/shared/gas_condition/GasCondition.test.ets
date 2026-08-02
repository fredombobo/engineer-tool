import { describe, expect, it } from '@ohos/hypium';
import {
  buildGasMixture,
  gasProperty,
  saturationPressureKPa
} from '../../../../../main/ets/domain/shared/gas_condition/GasCondition';
import {
  GasConditionGasId,
  GasMixtureInput
} from '../../../../../main/ets/domain/shared/gas_condition/GasConditionTypes';

const R = 8.314462618;

interface GasExpectation {
  id: GasConditionGasId;
  name: string;
  molarMassKgPerMol: number;
  criticalTemperatureK: number;
  criticalPressureKPa: number;
  acentricFactor: number;
  specificHeat: number;
  thermalConductivity: number;
  viscosityPaSAt25C: number;
  zAt25C101325KPa: number;
  densityAt25C101325KPa: number;
  gamma: number;
}

const GAS_EXPECTATIONS: GasExpectation[] = [
  { id: 'air', name: '空气', molarMassKgPerMol: 0.0289652, criticalTemperatureK: 132.50,
    criticalPressureKPa: 3770.0, acentricFactor: 0.0350, specificHeat: 1005,
    thermalConductivity: 0.0241, viscosityPaSAt25C: 0.000018373249761568956,
    zAt25C101325KPa: 0.9994338032497356, densityAt25C101325KPa: 1.184595588628766, gamma: 1.400 },
  { id: 'nitrogen', name: '氮气', molarMassKgPerMol: 0.0280134, criticalTemperatureK: 126.20,
    criticalPressureKPa: 3395.8, acentricFactor: 0.0372, specificHeat: 1040,
    thermalConductivity: 0.0242, viscosityPaSAt25C: 0.00001780577759527341,
    zAt25C101325KPa: 0.9995437316962523, densityAt25C101325KPa: 1.145543634128663, gamma: 1.400 },
  { id: 'oxygen', name: '氧气', molarMassKgPerMol: 0.0319988, criticalTemperatureK: 154.58,
    criticalPressureKPa: 5043.0, acentricFactor: 0.0222, specificHeat: 918,
    thermalConductivity: 0.0240, viscosityPaSAt25C: 0.000020607830792201193,
    zAt25C101325KPa: 0.9990661076258915, densityAt25C101325KPa: 1.3091429745656773, gamma: 1.395 },
  { id: 'hydrogen', name: '氢气', molarMassKgPerMol: 0.00201588, criticalTemperatureK: 33.18,
    criticalPressureKPa: 1296.0, acentricFactor: -0.2160, specificHeat: 14300,
    thermalConductivity: 0.1680, viscosityPaSAt25C: 0.000009315038268392034,
    zAt25C101325KPa: 1.0002847655506717, densityAt25C101325KPa: 0.0823737116803377, gamma: 1.405 },
  { id: 'chlorine', name: '氯气', molarMassKgPerMol: 0.070906, criticalTemperatureK: 417.00,
    criticalPressureKPa: 7990.0, acentricFactor: 0.0690, specificHeat: 480,
    thermalConductivity: 0.0089, viscosityPaSAt25C: 0.000014475343069761763,
    zAt25C101325KPa: 0.9881930984417976, densityAt25C101325KPa: 2.9328427871152565, gamma: 1.340 },
  { id: 'water', name: '水蒸气', molarMassKgPerMol: 0.01801528, criticalTemperatureK: 647.10,
    criticalPressureKPa: 22064.0, acentricFactor: 0.3440, specificHeat: 1860,
    thermalConductivity: 0.0250, viscosityPaSAt25C: 0.00001455288037628522,
    zAt25C101325KPa: 0.9843378877519048, densityAt25C101325KPa: 0.7480737722287647, gamma: 1.330 }
];

function expectClose(actual: number, expected: number): void {
  const scale = Math.max(Math.abs(expected), 1e-12);
  expect(Math.abs(actual - expected) / scale < 1e-9).assertTrue();
}

function baseMixtureInput(): GasMixtureInput {
  return {
    gasId: 'air',
    temperatureC: 25,
    pressureKPaAbs: 500,
    dryMassFlowKgH: 100,
    humidityMode: 'dry'
  };
}

function rejectionMessage(input: GasMixtureInput): string {
  try {
    buildGasMixture(input);
  } catch (error) {
    return `${error}`;
  }
  return '';
}

function expectPrGasRoot(card: GasExpectation, temperatureC: number, pressureKPaAbs: number,
  expectedZ: number): void {
  const property = gasProperty(card.id, temperatureC, pressureKPaAbs);
  const temperatureK = temperatureC + 273.15;
  const kappa = 0.37464 + 1.54226 * card.acentricFactor - 0.26992 * Math.pow(card.acentricFactor, 2);
  const alphaTerm = 1 + kappa * (1 - Math.sqrt(temperatureK / card.criticalTemperatureK));
  const a = 0.45724 * Math.pow(R * card.criticalTemperatureK, 2) /
    (card.criticalPressureKPa * 1000) * Math.pow(alphaTerm, 2);
  const b = 0.07780 * R * card.criticalTemperatureK / (card.criticalPressureKPa * 1000);
  const pressurePa = pressureKPaAbs * 1000;
  const aValue = a * pressurePa / (Math.pow(R, 2) * Math.pow(temperatureK, 2));
  const bValue = b * pressurePa / (R * temperatureK);
  const z = property.z;
  const residual = Math.pow(z, 3) - (1 - bValue) * Math.pow(z, 2) +
    (aValue - 3 * Math.pow(bValue, 2) - 2 * bValue) * z -
    (aValue * bValue - Math.pow(bValue, 2) - Math.pow(bValue, 3));
  expect(Math.abs(z - expectedZ) < 1e-9).assertTrue();
  expect(z > bValue).assertTrue();
  expect(Math.abs(residual) < 1e-12).assertTrue();
}

export default function gasConditionTest() {
  describe('gasCondition', () => {
    it('matches every exposed gas-card property at 25 C and 101.325 kPa absolute', 0, () => {
      for (let index = 0; index < GAS_EXPECTATIONS.length; index += 1) {
        const expected = GAS_EXPECTATIONS[index];
        const property = gasProperty(expected.id, 25, 101.325);
        expect(property.id).assertEqual(expected.id);
        expect(property.name).assertEqual(expected.name);
        expect(property.molarMassKgPerMol).assertEqual(expected.molarMassKgPerMol);
        expect(property.specificHeat).assertEqual(expected.specificHeat);
        expect(property.thermalConductivity).assertEqual(expected.thermalConductivity);
        expect(property.gamma).assertEqual(expected.gamma);
        expectClose(property.viscosityPaS, expected.viscosityPaSAt25C);
        expectClose(property.z, expected.zAt25C101325KPa);
        expectClose(property.density, expected.densityAt25C101325KPa);
      }
    });

    it('calculates air properties at 20 C and 500 kPa absolute', 0, () => {
      const property = gasProperty('air', 20, 500);
      expect(property.molarMassKgPerMol).assertEqual(0.0289652);
      expect(property.density > 0).assertTrue();
      expect(property.z > 0).assertTrue();
    });

    it('calculates nitrogen properties at 20 C and 500 kPa absolute', 0, () => {
      const property = gasProperty('nitrogen', 20, 500);
      expect(property.molarMassKgPerMol).assertEqual(0.0280134);
      expect(property.density > 0).assertTrue();
      expect(property.z > 0).assertTrue();
    });

    it('selects the Peng-Robinson gas root for air at 25 C and 40000 kPa absolute', 0, () => {
      const property = gasProperty('air', 25, 40000);
      expect(Math.abs(property.z - 1.1381897) < 1e-6).assertTrue();
    });

    it('selects the only real chlorine root at the stationary-point boundary', 0, () => {
      expectPrGasRoot(GAS_EXPECTATIONS[4], 0, 1979.571228936758, 0.038511647576749575);
    });

    it('selects the largest chlorine root immediately below and above the boundary', 0, () => {
      expectPrGasRoot(GAS_EXPECTATIONS[4], 0, 1979.571227936758, 0.46604208118324264);
      expectPrGasRoot(GAS_EXPECTATIONS[4], 0, 1979.571229936758, 0.03851164759613168);
    });

    it('selects the largest water root across its reproducible boundary', 0, () => {
      expectPrGasRoot(GAS_EXPECTATIONS[5], 0, 1380.924529398764, 0.48789152198762253);
      expectPrGasRoot(GAS_EXPECTATIONS[5], 0, 1380.924530398764, 0.4878780810520287);
      expectPrGasRoot(GAS_EXPECTATIONS[5], 0, 1380.924531398764, 0.012708378231711559);
    });

    it('selects the largest represented water root at 1380.9245303987643 kPa', 0, () => {
      expectPrGasRoot(GAS_EXPECTATIONS[5], 0, 1380.9245303987643, 0.487878075355);
    });

    it('selects the largest represented water root at 1380.9245303987645 kPa', 0, () => {
      expectPrGasRoot(GAS_EXPECTATIONS[5], 0, 1380.9245303987645, 0.487878076125);
    });

    it('preserves exactly 100 kg/h for a dry mixture', 0, () => {
      const mixture = buildGasMixture({
        gasId: 'air',
        temperatureC: 20,
        pressureKPaAbs: 500,
        dryMassFlowKgH: 100,
        humidityMode: 'dry'
      });
      expect(mixture.totalMassFlowKgH).assertEqual(100);
      expect(mixture.relativeHumidityWaterKgH).assertEqual(0);
      expect(mixture.extraSteamKgH).assertEqual(0);
      expect(mixture.components.length).assertEqual(1);
    });

    it('combines relative-humidity water and extra steam on one molar basis', 0, () => {
      const mixture = buildGasMixture({
        gasId: 'air',
        temperatureC: 25,
        pressureKPaAbs: 500,
        dryMassFlowKgH: 100,
        humidityMode: 'both',
        relativeHumidity: 0.5,
        extraSteamKgH: 0.05
      });
      expectClose(
        mixture.totalMassFlowKgH,
        mixture.dryMassFlowKgH + mixture.relativeHumidityWaterKgH + mixture.extraSteamKgH
      );
      expect(mixture.waterMoleFraction > 0).assertTrue();
      expect(mixture.totalMassFlowKgH > 100.05).assertTrue();
    });

    it('matches the independent wet-air mass and composition golden values', 0, () => {
      const mixture = buildGasMixture({
        gasId: 'air',
        temperatureC: 25,
        pressureKPaAbs: 500,
        dryMassFlowKgH: 100,
        humidityMode: 'both',
        relativeHumidity: 0.5,
        extraSteamKgH: 0.05
      });
      expectClose(mixture.relativeHumidityWaterKgH, 0.1972719756);
      expectClose(mixture.waterMoleFraction, 0.00395992741);
      expectClose(mixture.totalMassFlowKgH, 100.2472719756);
    });

    it('allows the relative-humidity one boundary below total pressure', 0, () => {
      const mixture = buildGasMixture({
        gasId: 'nitrogen',
        temperatureC: 25,
        pressureKPaAbs: 101.325,
        dryMassFlowKgH: 100,
        humidityMode: 'saturated-rh',
        relativeHumidity: 1
      });
      expectClose(mixture.waterPartialPressureKPa, saturationPressureKPa(25));
      expect(mixture.waterMoleFraction > 0).assertTrue();
    });

    it('rejects extra steam added to a saturated gas when condensation would occur', 0, () => {
      let rejected = false;
      try {
        buildGasMixture({
          gasId: 'nitrogen',
          temperatureC: 25,
          pressureKPaAbs: 101.325,
          dryMassFlowKgH: 100,
          humidityMode: 'both',
          relativeHumidity: 1,
          extraSteamKgH: 1
        });
      } catch (error) {
        rejected = `${error}`.indexOf('冷凝') >= 0;
      }
      expect(rejected).assertTrue();
    });

    it('rejects temperatures outside the supported range', 0, () => {
      const below = baseMixtureInput();
      below.temperatureC = -0.001;
      const above = baseMixtureInput();
      above.temperatureC = 100.001;
      expect(rejectionMessage(below).length > 0).assertTrue();
      expect(rejectionMessage(above).length > 0).assertTrue();
    });

    it('rejects nonpositive or nonfinite absolute pressure', 0, () => {
      const zero = baseMixtureInput();
      zero.pressureKPaAbs = 0;
      const infinite = baseMixtureInput();
      infinite.pressureKPaAbs = Number.POSITIVE_INFINITY;
      expect(rejectionMessage(zero).length > 0).assertTrue();
      expect(rejectionMessage(infinite).length > 0).assertTrue();
    });

    it('rejects nonpositive or nonfinite dry flow', 0, () => {
      const zero = baseMixtureInput();
      zero.dryMassFlowKgH = 0;
      const infinite = baseMixtureInput();
      infinite.dryMassFlowKgH = Number.POSITIVE_INFINITY;
      expect(rejectionMessage(zero).length > 0).assertTrue();
      expect(rejectionMessage(infinite).length > 0).assertTrue();
    });

    it('rejects missing and out-of-range required relative humidity', 0, () => {
      const missing = baseMixtureInput();
      missing.humidityMode = 'saturated-rh';
      const negative = baseMixtureInput();
      negative.humidityMode = 'saturated-rh';
      negative.relativeHumidity = -0.001;
      const above = baseMixtureInput();
      above.humidityMode = 'saturated-rh';
      above.relativeHumidity = 1.001;
      expect(rejectionMessage(missing).length > 0).assertTrue();
      expect(rejectionMessage(negative).length > 0).assertTrue();
      expect(rejectionMessage(above).length > 0).assertTrue();
    });

    it('rejects missing, negative, and nonfinite required extra steam', 0, () => {
      const missing = baseMixtureInput();
      missing.humidityMode = 'extra-steam';
      const negative = baseMixtureInput();
      negative.humidityMode = 'extra-steam';
      negative.extraSteamKgH = -0.001;
      const infinite = baseMixtureInput();
      infinite.humidityMode = 'extra-steam';
      infinite.extraSteamKgH = Number.POSITIVE_INFINITY;
      expect(rejectionMessage(missing).length > 0).assertTrue();
      expect(rejectionMessage(negative).length > 0).assertTrue();
      expect(rejectionMessage(infinite).length > 0).assertTrue();
    });

    it('rejects when relative-humidity partial pressure reaches total pressure', 0, () => {
      const input = baseMixtureInput();
      input.pressureKPaAbs = saturationPressureKPa(input.temperatureC);
      input.humidityMode = 'saturated-rh';
      input.relativeHumidity = 1;
      expect(rejectionMessage(input).indexOf('冷凝') >= 0).assertTrue();
    });

    it('rejects dry-flow conversion underflow', 0, () => {
      const input = baseMixtureInput();
      input.dryMassFlowKgH = Number.MIN_VALUE;
      expect(rejectionMessage(input).length > 0).assertTrue();
    });

    it('keeps all mixture outputs finite for a huge finite dry flow', 0, () => {
      const input = baseMixtureInput();
      input.dryMassFlowKgH = 1e306;
      const mixture = buildGasMixture(input);
      expect(Number.isFinite(mixture.molarMass)).assertTrue();
      expect(Number.isFinite(mixture.density)).assertTrue();
      expect(Number.isFinite(mixture.viscosityPaS)).assertTrue();
      expect(Number.isFinite(mixture.specificHeat)).assertTrue();
      expect(Number.isFinite(mixture.thermalConductivity)).assertTrue();
      expect(Number.isFinite(mixture.z)).assertTrue();
      expect(Number.isFinite(mixture.gamma)).assertTrue();
      expect(Number.isFinite(mixture.totalMassFlowKgH)).assertTrue();
    });

    it('throws for an invalid runtime gas identifier', 0, () => {
      let rejected = false;
      try {
        gasProperty('invalid-gas' as GasConditionGasId, 25, 101.325);
      } catch (error) {
        rejected = `${error}`.length > 0;
      }
      expect(rejected).assertTrue();
    });
  });
}
