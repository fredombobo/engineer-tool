import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  validate
} from '../../../../../main/ets/domain/tools/insulation_thickness/InsulationThickness';
import { InsulationThicknessInput } from '../../../../../main/ets/domain/tools/insulation_thickness/InsulationThicknessTypes';

export default function insulationThicknessTest() {
  describe('insulationThickness', () => {
    it('calculates default rock wool thickness', 0, () => {
      const input: InsulationThicknessInput = {
        thermalConductivity: 0.044,
        innerTemperature: 150,
        ambientTemperature: 25,
        outerConvectionCoefficient: 10,
        maxHeatLoss: 100,
        pipeOuterDiameter: 100,
        materialId: 'rock_wool'
      };
      const result = calculate(input);
      expect(Number(result.outputs.temperatureDifference.toFixed(3))).assertEqual(125);
      expect(Number(result.outputs.requiredTotalResistance.toFixed(6))).assertEqual(1.25);
      expect(Number(result.outputs.convectionResistance.toFixed(6))).assertEqual(0.1);
      expect(Number(result.outputs.insulationResistance.toFixed(6))).assertEqual(1.15);
      expect(Number(result.outputs.thicknessMm.toFixed(1))).assertEqual(50.6);
      expect(Number(result.outputs.actualHeatLoss.toFixed(1))).assertEqual(100);
      expect(Number(result.outputs.surfaceTemperature.toFixed(1))).assertEqual(35);
      expect(result.warnings.find((warning) => warning.code === 'PIPE_DIAMETER_NOT_IN_FORMULA') !== undefined).assertTrue();
    });

    it('calculates glass wool preset with the same heat-loss target', 0, () => {
      const result = calculate({
        thermalConductivity: 0.04,
        innerTemperature: 150,
        ambientTemperature: 25,
        outerConvectionCoefficient: 10,
        maxHeatLoss: 100,
        materialId: 'glass_wool'
      });
      expect(Number(result.outputs.thicknessMm.toFixed(1))).assertEqual(46);
      expect(Number(result.outputs.surfaceTemperature.toFixed(1))).assertEqual(35);
      expect(result.warnings.find((warning) => warning.code === 'MATERIAL_K_PRESET') !== undefined).assertTrue();
    });

    it('returns zero thickness when bare convection is already below the heat-loss limit', 0, () => {
      const result = calculate({
        thermalConductivity: 0.044,
        innerTemperature: 50,
        ambientTemperature: 25,
        outerConvectionCoefficient: 10,
        maxHeatLoss: 500
      });
      expect(Number(result.outputs.thicknessMm.toFixed(3))).assertEqual(0);
      expect(Number(result.outputs.actualHeatLoss.toFixed(1))).assertEqual(250);
      expect(Number(result.outputs.surfaceTemperature.toFixed(1))).assertEqual(50);
      expect(result.warnings.find((warning) => warning.code === 'NO_INSULATION_REQUIRED') !== undefined).assertTrue();
    });

    it('warns about hot surface and material temperature limit', 0, () => {
      const result = calculate({
        thermalConductivity: 0.024,
        innerTemperature: 150,
        ambientTemperature: 25,
        outerConvectionCoefficient: 10,
        maxHeatLoss: 500,
        materialId: 'polyurethane_foam'
      });
      expect(Number(result.outputs.surfaceTemperature.toFixed(1))).assertEqual(75);
      expect(result.warnings.find((warning) => warning.code === 'HOT_SURFACE_TEMPERATURE') !== undefined).assertTrue();
      expect(result.warnings.find((warning) => warning.code === 'MATERIAL_TEMPERATURE_LIMIT') !== undefined).assertTrue();
    });

    it('rejects invalid input ranges', 0, () => {
      const invalidTemperature = validate({
        thermalConductivity: 0.044,
        innerTemperature: 20,
        ambientTemperature: 25,
        outerConvectionCoefficient: 10,
        maxHeatLoss: 100
      });
      const invalidConductivity = validate({
        thermalConductivity: 0,
        innerTemperature: 150,
        ambientTemperature: 25,
        outerConvectionCoefficient: 10,
        maxHeatLoss: 100
      });
      const invalidDiameter = validate({
        thermalConductivity: 0.044,
        innerTemperature: 150,
        ambientTemperature: 25,
        outerConvectionCoefficient: 10,
        maxHeatLoss: 100,
        pipeOuterDiameter: -1
      });
      expect(invalidTemperature.valid).assertFalse();
      expect(invalidTemperature.errors.find((issue) => issue.code === 'INNER_NOT_HOTTER_THAN_AMBIENT') !== undefined).assertTrue();
      expect(invalidConductivity.valid).assertFalse();
      expect(invalidConductivity.errors.find((issue) => issue.field === 'thermalConductivity') !== undefined).assertTrue();
      expect(invalidDiameter.valid).assertFalse();
      expect(invalidDiameter.errors.find((issue) => issue.field === 'pipeOuterDiameter') !== undefined).assertTrue();
    });
  });
}
