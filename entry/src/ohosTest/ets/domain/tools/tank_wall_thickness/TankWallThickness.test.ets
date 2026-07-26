import { describe, expect, it } from '@ohos/hypium';
import { calculate, format, validate } from '../../../../../main/ets/domain/tools/tank_wall_thickness/TankWallThickness';
import { TankWallThicknessInput } from '../../../../../main/ets/domain/tools/tank_wall_thickness/TankWallThicknessTypes';

export default function tankWallThicknessTest() {
  describe('tankWallThickness', () => {
    it('uses the current internal-diameter cylinder denominator and additions', 0, () => {
      const input: TankWallThicknessInput = {
        pressure: 1.6, diameter: 2000, designTemperature: 20,
        allowableStress: 185, weldEfficiency: 0.85,
        corrosionAllowance: 2, negativeToleranceAllowance: 0.3, material: 'Q345R'
      };
      const result = calculate(input);
      expect(Number(result.outputs.denominator.toFixed(3))).assertEqual(312.9);
      expect(Number(result.outputs.calculatedThickness.toFixed(3))).assertEqual(10.227);
      expect(Number(result.outputs.designThickness.toFixed(3))).assertEqual(12.227);
      expect(Number(result.outputs.requiredNominalThickness.toFixed(3))).assertEqual(12.527);
      expect(result.outputs.nominalThickness).assertEqual(14);
      expect(result.outputs.standardThicknessMatched).assertTrue();
    });

    it('always requires certified pressure-vessel and source review', 0, () => {
      const result = calculate({
        pressure: 1.6, diameter: 2000, designTemperature: 20,
        allowableStress: 185, weldEfficiency: 0.85,
        corrosionAllowance: 2, negativeToleranceAllowance: 0.3, material: 'Q345R'
      });
      expect(result.warnings.some((warning) => warning.code === 'PRESSURE_VESSEL_REVIEW_REQUIRED')).assertTrue();
      expect(result.warnings.some((warning) => warning.code === 'SOURCE_PARTIAL')).assertTrue();
    });

    it('warns for unusually low weld efficiency', 0, () => {
      const result = calculate({
        pressure: 1.6, diameter: 2000, designTemperature: 20,
        allowableStress: 185, weldEfficiency: 0.6,
        corrosionAllowance: 2, negativeToleranceAllowance: 0.3, material: 'Q345R'
      });
      expect(result.warnings.some((warning) => warning.code === 'LOW_WELD_EFFICIENCY')).assertTrue();
    });

    it('does not fabricate a listed plate thickness above the table ceiling', 0, () => {
      const result = calculate({
        pressure: 4, diameter: 10000, designTemperature: 200,
        allowableStress: 120, weldEfficiency: 0.85,
        corrosionAllowance: 20, negativeToleranceAllowance: 0.5, material: 'Q345R'
      });
      const formatted = format(result);
      expect(Number(result.outputs.requiredNominalThickness.toFixed(3))).assertEqual(220.5);
      expect(result.outputs.standardThicknessMatched).assertFalse();
      expect(result.outputs.nominalThickness).assertEqual(0);
      expect(formatted.primary.label).assertEqual('所需最小公称厚度');
      expect(result.warnings.some((warning) => warning.code === 'PLATE_TABLE_EXCEEDED')).assertTrue();
    });

    it('rejects formula scope even while denominator remains positive', 0, () => {
      const validation = validate({
        pressure: 50, diameter: 2000, designTemperature: 20,
        allowableStress: 100, weldEfficiency: 1,
        corrosionAllowance: 2, negativeToleranceAllowance: 0.3, material: 'Q345R'
      });
      expect(validation.valid).assertFalse();
      expect(validation.errors.some((issue) => issue.code === 'FORMULA_SCOPE_EXCEEDED')).assertTrue();
      expect(validation.errors.some((issue) => issue.code === 'INVALID_DENOMINATOR')).assertFalse();
    });

    it('rejects invalid coefficient, additions, temperature, and missing material', 0, () => {
      const validation = validate({
        pressure: 1.6, diameter: 2000, designTemperature: Number.NaN,
        allowableStress: 185, weldEfficiency: 1.2,
        corrosionAllowance: -1, negativeToleranceAllowance: -0.1, material: ' '
      });
      expect(validation.valid).assertFalse();
      expect(validation.errors.some((issue) => issue.code === 'INVALID_DESIGN_TEMPERATURE')).assertTrue();
      expect(validation.errors.some((issue) => issue.code === 'EFFICIENCY_TOO_HIGH')).assertTrue();
      expect(validation.errors.some((issue) => issue.code === 'INVALID_NEGATIVE_TOLERANCE')).assertTrue();
      expect(validation.errors.some((issue) => issue.code === 'MATERIAL_REQUIRED')).assertTrue();
    });
  });
}
