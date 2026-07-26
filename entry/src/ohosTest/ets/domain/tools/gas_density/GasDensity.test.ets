import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  validate
} from '../../../../../main/ets/domain/tools/gas_density/GasDensity';
import { GasDensityInput } from '../../../../../main/ets/domain/tools/gas_density/GasDensityTypes';

export default function gasDensityTest() {
  describe('gasDensity', () => {
    it('calculates air density at 20 degC and 1 atm', 0, () => {
      const input: GasDensityInput = {
        presetId: 'air',
        molarMass: 28.97,
        temperatureK: 293.15,
        pressureKPa: 101.325
      };
      const result = calculate(input);
      expect(Number(result.outputs.density.toFixed(3))).assertEqual(1.204);
    });

    it('calculates hydrogen density at 20 degC and 1 atm', 0, () => {
      const input: GasDensityInput = {
        presetId: 'hydrogen',
        molarMass: 2.016,
        temperatureK: 293.15,
        pressureKPa: 101.325
      };
      const result = calculate(input);
      expect(Number(result.outputs.density.toFixed(4))).assertEqual(0.0838);
    });

    it('calculates oxygen density at 20 degC and 1 atm', 0, () => {
      const input: GasDensityInput = {
        presetId: 'oxygen',
        molarMass: 32,
        temperatureK: 293.15,
        pressureKPa: 101.325
      };
      const result = calculate(input);
      expect(Number(result.outputs.density.toFixed(3))).assertEqual(1.33);
    });

    it('uses the selected preset molar mass instead of a conflicting input value', 0, () => {
      const input: GasDensityInput = {
        presetId: 'air',
        molarMass: 44.01,
        temperatureK: 293.15,
        pressureKPa: 101.325
      };
      const result = calculate(input);
      expect(Number(result.outputs.density.toFixed(3))).assertEqual(1.204);
      expect(result.outputs.molarMass).assertEqual(28.97);
    });

    it('uses a custom molar mass when custom gas is selected', 0, () => {
      const input: GasDensityInput = {
        presetId: 'custom',
        molarMass: 44.01,
        temperatureK: 293.15,
        pressureKPa: 101.325
      };
      const result = calculate(input);
      expect(Number(result.outputs.density.toFixed(3))).assertEqual(1.83);
      expect(result.warnings.find((warning) => warning.code === 'CUSTOM_MOLAR_MASS') !== undefined).assertTrue();
    });

    it('warns for high pressure ideal gas scope', 0, () => {
      const input: GasDensityInput = {
        presetId: 'nitrogen',
        molarMass: 28.01,
        temperatureK: 300,
        pressureKPa: 5000
      };
      const result = calculate(input);
      expect(result.warnings.find((warning) => warning.code === 'HIGH_PRESSURE_REAL_GAS') !== undefined).assertTrue();
    });

    it('warns for low temperature and non-standard pressure', 0, () => {
      const input: GasDensityInput = {
        presetId: 'nitrogen',
        molarMass: 0,
        temperatureK: 190,
        pressureKPa: 200
      };
      const result = calculate(input);
      expect(result.warnings.find((warning) => warning.code === 'LOW_TEMPERATURE_LIQUEFACTION') !== undefined).assertTrue();
      expect(result.warnings.find((warning) => warning.code === 'NON_STANDARD_PRESSURE') !== undefined).assertTrue();
      expect(result.outputs.molarMass).assertEqual(28.01);
    });

    it('rejects ideal-gas inputs outside the hard scope', 0, () => {
      const input: GasDensityInput = {
        presetId: 'air',
        molarMass: 28.97,
        temperatureK: 2001,
        pressureKPa: 50001
      };
      const validation = validate(input);
      expect(validation.valid).assertFalse();
      expect(validation.errors.length).assertEqual(2);
    });

    it('rejects invalid pressure temperature and molar mass', 0, () => {
      const input: GasDensityInput = {
        presetId: 'custom',
        molarMass: 0,
        temperatureK: 0,
        pressureKPa: -1
      };
      const validation = validate(input);
      expect(validation.valid).assertFalse();
      expect(validation.errors.length).assertEqual(3);
    });
  });
}
