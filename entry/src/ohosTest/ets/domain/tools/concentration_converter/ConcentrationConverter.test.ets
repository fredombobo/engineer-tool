import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  swapInput,
  validate
} from '../../../../../main/ets/domain/tools/concentration_converter/ConcentrationConverter';
import { ConcentrationConverterInput } from '../../../../../main/ets/domain/tools/concentration_converter/ConcentrationConverterTypes';

export default function concentrationConverterTest() {
  describe('concentrationConverter', () => {
    it('converts 1 mol/L HCl to 3.646 wt percent with reviewed formula', 0, () => {
      const input: ConcentrationConverterInput = {
        value: 1,
        fromUnit: 'mol/L',
        toUnit: 'wt%',
        density: 1000,
        molarMass: 36.46,
        mediumId: 'custom'
      };
      const result = calculate(input);
      expect(Number(result.outputs.value.toFixed(3))).assertEqual(3.646);
      expect(result.outputs.wtPct < 100).assertTrue();
    });

    it('converts HCl 31 wt percent to mol/L', 0, () => {
      const input: ConcentrationConverterInput = {
        value: 31,
        fromUnit: 'wt%',
        toUnit: 'mol/L',
        density: 1153,
        molarMass: 36.46,
        mediumId: 'hcl_31'
      };
      const result = calculate(input);
      expect(Number(result.outputs.value.toFixed(3))).assertEqual(9.803);
    });

    it('converts 10 g/L NaOH to mol/L', 0, () => {
      const input: ConcentrationConverterInput = {
        value: 10,
        fromUnit: 'g/L',
        toUnit: 'mol/L',
        density: 1000,
        molarMass: 40,
        mediumId: 'naoh_32'
      };
      const result = calculate(input);
      expect(Number(result.outputs.value.toFixed(3))).assertEqual(0.25);
      expect(Number(result.outputs.wtPct.toFixed(3))).assertEqual(1);
    });

    it('converts 1000 ppm to 1 g/L at water density', 0, () => {
      const input: ConcentrationConverterInput = {
        value: 1000,
        fromUnit: 'ppm',
        toUnit: 'g/L',
        density: 1000,
        molarMass: 58.44,
        mediumId: 'custom'
      };
      const result = calculate(input);
      expect(Number(result.outputs.value.toFixed(3))).assertEqual(1);
      expect(Number(result.outputs.wtPct.toFixed(3))).assertEqual(0.1);
    });

    it('warns for vol percent estimate', 0, () => {
      const input: ConcentrationConverterInput = {
        value: 10,
        fromUnit: 'vol%',
        toUnit: 'wt%',
        density: 1000,
        molarMass: 18.02,
        mediumId: 'water'
      };
      const result = calculate(input);
      expect(result.outputs.value).assertEqual(10);
      expect(result.warnings.find((warning) => warning.code === 'VOL_TO_WT_ESTIMATE') !== undefined).assertTrue();
    });

    it('warns for Be estimate', 0, () => {
      const input: ConcentrationConverterInput = {
        value: 10,
        fromUnit: 'wt%',
        toUnit: 'Be',
        density: 1000,
        molarMass: 18.02,
        mediumId: 'water'
      };
      const result = calculate(input);
      expect(result.outputs.value > 0).assertTrue();
      expect(result.warnings.find((warning) => warning.code === 'WT_TO_BE_ESTIMATE') !== undefined).assertTrue();
    });

    it('swaps concentration units while preserving the converted quantity', 0, () => {
      const original: ConcentrationConverterInput = {
        value: 1,
        fromUnit: 'mol/L',
        toUnit: 'wt%',
        density: 1000,
        molarMass: 36.46,
        mediumId: 'custom'
      };
      const swapped = swapInput(original);
      expect(swapped.fromUnit).assertEqual('wt%');
      expect(swapped.toUnit).assertEqual('mol/L');
      expect(Number(swapped.value.toFixed(3))).assertEqual(3.646);
      expect(Number(calculate(swapped).outputs.value.toFixed(3))).assertEqual(1);
    });

    it('rejects invalid molar mass for mol/L conversion', 0, () => {
      const input: ConcentrationConverterInput = {
        value: 1,
        fromUnit: 'mol/L',
        toUnit: 'wt%',
        density: 1000,
        molarMass: 0,
        mediumId: 'custom'
      };
      const validation = validate(input);
      expect(validation.valid).assertFalse();
    });
  });
}
