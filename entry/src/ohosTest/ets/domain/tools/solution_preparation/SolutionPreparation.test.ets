import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  validate
} from '../../../../../main/ets/domain/tools/solution_preparation/SolutionPreparation';
import { SolutionPreparationInput } from '../../../../../main/ets/domain/tools/solution_preparation/SolutionPreparationTypes';

export default function solutionPreparationTest() {
  describe('solutionPreparation', () => {
    it('calculates diluent volume from target concentration', 0, () => {
      const input: SolutionPreparationInput = {
        mode: 'dilute',
        sourceConcentration: 1,
        sourceVolume: 100,
        targetConcentration: 0.5
      };
      const result = calculate(input);
      expect(Number((result.outputs.finalVolume || 0).toFixed(2))).assertEqual(200);
      expect(Number((result.outputs.diluentVolume || 0).toFixed(2))).assertEqual(100);
      expect(Number((result.outputs.dilutionFactor || 0).toFixed(2))).assertEqual(2);
    });

    it('calculates final concentration from target volume', 0, () => {
      const input: SolutionPreparationInput = {
        mode: 'dilute',
        sourceConcentration: 1,
        sourceVolume: 100,
        targetVolume: 500
      };
      const result = calculate(input);
      expect(Number((result.outputs.finalConcentration || 0).toFixed(4))).assertEqual(0.2);
      expect(Number((result.outputs.diluentVolume || 0).toFixed(2))).assertEqual(400);
    });

    it('warns when target concentration and target volume do not balance', 0, () => {
      const input: SolutionPreparationInput = {
        mode: 'dilute',
        sourceConcentration: 1,
        sourceVolume: 100,
        targetConcentration: 0.5,
        targetVolume: 500
      };
      const result = calculate(input);
      expect(Number((result.outputs.finalConcentration || 0).toFixed(4))).assertEqual(0.2);
      expect(result.warnings.find((warning) => warning.code === 'MATERIAL_BALANCE_MISMATCH') !== undefined).assertTrue();
    });

    it('accepts a consistent target concentration and target volume balance', 0, () => {
      const input: SolutionPreparationInput = {
        mode: 'dilute',
        sourceConcentration: 1,
        sourceVolume: 100,
        targetConcentration: 0.5,
        targetVolume: 200
      };
      const result = calculate(input);
      expect(result.outputs.solveMode).assertEqual('balance_check');
      expect(Number((result.outputs.diluentVolume || 0).toFixed(2))).assertEqual(100);
      expect(Number((result.outputs.balanceRelativeError || 0).toFixed(6))).assertEqual(0);
      expect(result.warnings.length).assertEqual(0);
    });

    it('calculates two-solution mixed concentration', 0, () => {
      const input: SolutionPreparationInput = {
        mode: 'mix',
        solutionAConcentration: 1,
        solutionAVolume: 50,
        solutionBConcentration: 2,
        solutionBVolume: 50
      };
      const result = calculate(input);
      expect(Number((result.outputs.mixConcentration || 0).toFixed(4))).assertEqual(1.5);
      expect(Number((result.outputs.mixVolume || 0).toFixed(2))).assertEqual(100);
    });

    it('allows zero concentration as a solvent in mix mode', 0, () => {
      const input: SolutionPreparationInput = {
        mode: 'mix',
        solutionAConcentration: 10,
        solutionAVolume: 10,
        solutionBConcentration: 0,
        solutionBVolume: 90
      };
      const result = calculate(input);
      expect(Number((result.outputs.mixConcentration || 0).toFixed(4))).assertEqual(1);
    });

    it('rejects missing dilute target and non-dilution concentration', 0, () => {
      const missingTarget: SolutionPreparationInput = {
        mode: 'dilute',
        sourceConcentration: 1,
        sourceVolume: 100
      };
      expect(validate(missingTarget).valid).assertFalse();

      const invalidTarget: SolutionPreparationInput = {
        mode: 'dilute',
        sourceConcentration: 1,
        sourceVolume: 100,
        targetConcentration: 2
      };
      expect(validate(invalidTarget).valid).assertFalse();
    });

    it('rejects a target volume that cannot dilute the source', 0, () => {
      const input: SolutionPreparationInput = {
        mode: 'dilute',
        sourceConcentration: 1,
        sourceVolume: 100,
        targetVolume: 100
      };
      expect(validate(input).valid).assertFalse();
    });

    it('rejects mixing two zero-concentration streams', 0, () => {
      const input: SolutionPreparationInput = {
        mode: 'mix',
        solutionAConcentration: 0,
        solutionAVolume: 50,
        solutionBConcentration: 0,
        solutionBVolume: 50
      };
      expect(validate(input).valid).assertFalse();
    });
  });
}
