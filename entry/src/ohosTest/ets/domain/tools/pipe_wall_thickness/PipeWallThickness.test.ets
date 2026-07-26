import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  getPipeWallStandardOptions,
  validate
} from '../../../../../main/ets/domain/tools/pipe_wall_thickness/PipeWallThickness';
import { PipeWallThicknessInput } from '../../../../../main/ets/domain/tools/pipe_wall_thickness/PipeWallThicknessTypes';

export default function pipeWallThicknessTest() {
  describe('pipeWallThickness', () => {
    it('calculates the migrated ASME sample', 0, () => {
      const input: PipeWallThicknessInput = {
        standard: 'ASME_B31_3',
        designPressure: 1.6,
        outerDiameter: 114.3,
        allowableStress: 137.9,
        weldJointEfficiency: 1,
        weldStrengthReduction: 1,
        coefficientY: 0.4,
        corrosionAllowance: 1.5,
        additionalAllowance: 0,
        millTolerance: 0.125
      };
      const result = calculate(input);
      expect(Number(result.outputs.calculationThickness.toFixed(3))).assertEqual(0.66);
      expect(Number(result.outputs.minimumThickness.toFixed(3))).assertEqual(2.16);
      expect(Number(result.outputs.millAllowance.toFixed(3))).assertEqual(0.309);
      expect(Number(result.outputs.nominalThickness.toFixed(2))).assertEqual(2.47);
      expect(Number(result.outputs.thicknessRatio.toFixed(4))).assertEqual(0.0216);
      expect(result.warnings.some((item) => item.code === 'STANDARD_SIZE_NOT_SELECTED')).assertTrue();
    });

    it('uses current GB formula with quality and weld reduction factors', 0, () => {
      const result = calculate({
        standard: 'GB_T_20801_1_2025',
        designPressure: 10,
        outerDiameter: 200,
        allowableStress: 120,
        weldJointEfficiency: 0.9,
        weldStrengthReduction: 0.8,
        coefficientY: 0.4,
        corrosionAllowance: 1,
        additionalAllowance: 0.5,
        millTolerance: 0.125
      });
      expect(Number(result.outputs.calculationThickness.toFixed(4))).assertEqual(11.0619);
      expect(Number(result.outputs.minimumThickness.toFixed(4))).assertEqual(12.5619);
      expect(Number(result.outputs.nominalThickness.toFixed(2))).assertEqual(14.36);
      expect(Number(result.outputs.additionalAllowance.toFixed(1))).assertEqual(0.5);
    });

    it('rejects mill tolerance greater than or equal to one', 0, () => {
      const input: PipeWallThicknessInput = {
        standard: 'ASME_B31_3',
        designPressure: 1.6,
        outerDiameter: 114.3,
        allowableStress: 137.9,
        weldJointEfficiency: 1,
        weldStrengthReduction: 1,
        coefficientY: 0.4,
        corrosionAllowance: 1.5,
        additionalAllowance: 0,
        millTolerance: 1
      };
      const validation = validate(input);
      expect(validation.valid).assertFalse();
    });

    it('rejects negative corrosion allowance', 0, () => {
      const input: PipeWallThicknessInput = {
        standard: 'GB_T_20801_1_2025',
        designPressure: 1.6,
        outerDiameter: 114.3,
        allowableStress: 137.9,
        weldJointEfficiency: 1,
        weldStrengthReduction: 1,
        coefficientY: 0.4,
        corrosionAllowance: -1,
        additionalAllowance: 0,
        millTolerance: 0.125
      };
      const validation = validate(input);
      expect(validation.valid).assertFalse();
    });

    it('warns when thick-wall review is required', 0, () => {
      const input: PipeWallThicknessInput = {
        standard: 'ASME_B31_3',
        designPressure: 100,
        outerDiameter: 100,
        allowableStress: 100,
        weldJointEfficiency: 0.5,
        weldStrengthReduction: 1,
        coefficientY: 0.4,
        corrosionAllowance: 0,
        additionalAllowance: 0,
        millTolerance: 0
      };
      const result = calculate(input);
      expect(result.warnings.some((item) => item.code === 'THICK_WALL_CHECK_REQUIRED')).assertTrue();
      expect(result.warnings.some((item) => item.code === 'FORMULA_SCOPE_EXCEEDED')).assertTrue();
    });

    it('rejects invalid weld reduction and additional allowance', 0, () => {
      const invalidW = validate({
        standard: 'ASME_B31_3',
        designPressure: 1.6,
        outerDiameter: 114.3,
        allowableStress: 137.9,
        weldJointEfficiency: 1,
        weldStrengthReduction: 1.1,
        coefficientY: 0.4,
        corrosionAllowance: 1.5,
        additionalAllowance: 0,
        millTolerance: 0.125
      });
      expect(invalidW.valid).assertFalse();
      const invalidAllowance = validate({
        standard: 'ASME_B31_3',
        designPressure: 1.6,
        outerDiameter: 114.3,
        allowableStress: 137.9,
        weldJointEfficiency: 1,
        weldStrengthReduction: 1,
        coefficientY: 0.4,
        corrosionAllowance: 1.5,
        additionalAllowance: -0.1,
        millTolerance: 0.125
      });
      expect(invalidAllowance.valid).assertFalse();
    });

    it('exposes standard options', 0, () => {
      expect(getPipeWallStandardOptions().length).assertEqual(2);
    });
  });
}
