import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  validate
} from '../../../../../main/ets/domain/tools/ph_calculator/PhCalculator';
import { PhCalculatorInput } from '../../../../../main/ets/domain/tools/ph_calculator/PhCalculatorTypes';

export default function phCalculatorTest() {
  describe('phCalculator', () => {
    it('calculates 0.1 mol/L strong acid pH', 0, () => {
      const input: PhCalculatorInput = {
        mode: 'strong-acid',
        concentration: 0.1
      };
      const result = calculate(input);
      expect(Number(result.outputs.pH.toFixed(2))).assertEqual(1);
      expect(Number(result.outputs.pOH.toFixed(2))).assertEqual(13);
    });

    it('calculates 0.01 mol/L strong base pH', 0, () => {
      const input: PhCalculatorInput = {
        mode: 'strong-base',
        concentration: 0.01
      };
      const result = calculate(input);
      expect(Number(result.outputs.pH.toFixed(2))).assertEqual(12);
      expect(Number(result.outputs.pOH.toFixed(2))).assertEqual(2);
    });

    it('calculates weak acid using charge balance', 0, () => {
      const input: PhCalculatorInput = {
        mode: 'weak-acid',
        concentration: 0.1,
        ka: 1.8e-5
      };
      const result = calculate(input);
      expect(Number(result.outputs.pH.toFixed(2))).assertEqual(2.88);
    });

    it('calculates weak base using charge balance', 0, () => {
      const input: PhCalculatorInput = {
        mode: 'weak-base',
        concentration: 0.1,
        kb: 1.8e-5
      };
      const result = calculate(input);
      expect(Number(result.outputs.pH.toFixed(2))).assertEqual(11.12);
    });

    it('keeps an ultra-dilute weak acid near neutral by including water autoionization', 0, () => {
      const input: PhCalculatorInput = {
        mode: 'weak-acid',
        concentration: 1e-12,
        ka: 1.8e-5
      };
      const result = calculate(input);
      expect(Number(result.outputs.pH.toFixed(4))).assertEqual(7);
      expect(result.warnings.find((warning) => warning.code === 'WATER_AUTOIONIZATION_SIGNIFICANT') !== undefined).assertTrue();
    });

    it('keeps an ultra-dilute weak base near neutral by including water autoionization', 0, () => {
      const input: PhCalculatorInput = {
        mode: 'weak-base',
        concentration: 1e-12,
        kb: 1.8e-5
      };
      const result = calculate(input);
      expect(Number(result.outputs.pH.toFixed(4))).assertEqual(7);
    });

    it('accepts pKa as an alternative to Ka', 0, () => {
      const input: PhCalculatorInput = {
        mode: 'weak-acid',
        concentration: 0.1,
        pKa: 4.7447
      };
      const result = calculate(input);
      expect(Number(result.outputs.pH.toFixed(2))).assertEqual(2.88);
    });

    it('calculates buffer pH with Henderson-Hasselbalch', 0, () => {
      const input: PhCalculatorInput = {
        mode: 'buffer',
        concentration: 0.1,
        pKa: 4.76,
        acidConcentration: 0.1,
        baseConcentration: 0.1
      };
      const result = calculate(input);
      expect(Number(result.outputs.pH.toFixed(2))).assertEqual(4.76);
    });

    it('warns when a buffer ratio is outside the effective range', 0, () => {
      const input: PhCalculatorInput = {
        mode: 'buffer',
        concentration: 0.1,
        pKa: 4.76,
        acidConcentration: 1,
        baseConcentration: 0.01
      };
      const result = calculate(input);
      expect(result.warnings.find((warning) => warning.code === 'BUFFER_RATIO_OUT_OF_RANGE') !== undefined).assertTrue();
    });

    it('warns when water autoionization matters', 0, () => {
      const input: PhCalculatorInput = {
        mode: 'strong-acid',
        concentration: 1e-8
      };
      const result = calculate(input);
      expect(Number(result.outputs.pH.toFixed(2))).assertEqual(6.98);
      expect(result.warnings.find((warning) => warning.code === 'WATER_AUTOIONIZATION_SIGNIFICANT') !== undefined).assertTrue();
    });

    it('rejects missing weak acid dissociation data', 0, () => {
      const input: PhCalculatorInput = {
        mode: 'weak-acid',
        concentration: 0.1
      };
      const validation = validate(input);
      expect(validation.valid).assertFalse();
    });

    it('rejects ambiguous Ka and pKa or Kb and pKb inputs', 0, () => {
      const acidInput: PhCalculatorInput = {
        mode: 'weak-acid',
        concentration: 0.1,
        ka: 1.8e-5,
        pKa: 4.74
      };
      const baseInput: PhCalculatorInput = {
        mode: 'weak-base',
        concentration: 0.1,
        kb: 1.8e-5,
        pKb: 4.74
      };
      expect(validate(acidInput).valid).assertFalse();
      expect(validate(baseInput).valid).assertFalse();
    });
  });
}
