import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  defaultInput,
  format,
  validate
} from '../../../../../main/ets/domain/tools/pipe_thermal_expansion/PipeThermalExpansion';
import { PipeThermalExpansionInput } from '../../../../../main/ets/domain/tools/pipe_thermal_expansion/PipeThermalExpansionTypes';

export default function pipeThermalExpansionTest() {
  describe('pipeThermalExpansion', () => {
    it('calculates signed expansion and restrained stress', 0, () => {
      const input: PipeThermalExpansionInput = {
        length: 100,
        installationTemperature: 20,
        operatingTemperature: 100,
        expansionCoefficient: 12,
        youngModulus: 200,
        restraintFactor: 0.5,
        allowableStress: 138,
        materialId: 'carbon_steel'
      };
      const result = calculate(input);
      expect(Number(result.outputs.temperatureDifference.toFixed(3))).assertEqual(80);
      expect(Number(result.outputs.thermalStrain.toFixed(6))).assertEqual(0.00096);
      expect(Number(result.outputs.freeExpansion.toFixed(3))).assertEqual(96);
      expect(Number(result.outputs.fullyRestrainedStress.toFixed(3))).assertEqual(-192);
      expect(Number(result.outputs.screenedStress.toFixed(3))).assertEqual(-96);
      expect(Number((result.outputs.stressRatio || 0).toFixed(6))).assertEqual(0.695652);
    });

    it('keeps full stress as reference when free expansion is selected', 0, () => {
      const result = calculate(defaultInput());
      expect(Number(result.outputs.freeExpansion.toFixed(3))).assertEqual(96);
      expect(Number(result.outputs.fullyRestrainedStress.toFixed(3))).assertEqual(-192);
      expect(Number(result.outputs.screenedStress.toFixed(3))).assertEqual(0);
      expect(result.warnings.find((warning) => warning.code === 'FREE_EXPANSION_ASSUMED') !== undefined).assertTrue();
    });

    it('preserves contraction direction and tensile restraint stress', 0, () => {
      const result = calculate({
        length: 100,
        installationTemperature: 100,
        operatingTemperature: 50,
        expansionCoefficient: 12,
        youngModulus: 200,
        restraintFactor: 1,
        materialId: 'carbon_steel'
      });
      expect(Number(result.outputs.freeExpansion.toFixed(3))).assertEqual(-60);
      expect(Number(result.outputs.fullyRestrainedStress.toFixed(3))).assertEqual(120);
      expect(result.warnings.find((warning) => warning.code === 'THERMAL_CONTRACTION') !== undefined).assertTrue();
    });

    it('handles zero temperature difference without a false direction', 0, () => {
      const result = calculate({
        length: 10,
        installationTemperature: 20,
        operatingTemperature: 20,
        expansionCoefficient: 12,
        youngModulus: 200,
        restraintFactor: 1
      });
      expect(Number(result.outputs.freeExpansion.toFixed(3))).assertEqual(0);
      expect(Number(result.outputs.screenedStress.toFixed(3))).assertEqual(0);
      expect(format(result).primary.statusText).assertEqual('无热位移');
    });

    it('warns on exceeded allowable stress and preset temperature range', 0, () => {
      const exceeded = calculate({
        length: 100,
        installationTemperature: 20,
        operatingTemperature: 100,
        expansionCoefficient: 12,
        youngModulus: 200,
        restraintFactor: 1,
        allowableStress: 138,
        materialId: 'carbon_steel'
      });
      const outsideRange = calculate({
        length: 10,
        installationTemperature: 20,
        operatingTemperature: 250,
        expansionCoefficient: 12,
        youngModulus: 200,
        restraintFactor: 0,
        materialId: 'carbon_steel'
      });
      expect(exceeded.warnings.find((warning) => warning.code === 'ALLOWABLE_STRESS_EXCEEDED') !== undefined).assertTrue();
      expect(outsideRange.warnings.find((warning) => warning.code === 'MATERIAL_REFERENCE_RANGE_EXCEEDED') !== undefined).assertTrue();
    });

    it('rejects invalid ranges and preset property mismatches', 0, () => {
      const invalid = validate({
        length: 0,
        installationTemperature: -274,
        operatingTemperature: Number.NaN,
        expansionCoefficient: 0,
        youngModulus: 0,
        restraintFactor: 1.1,
        allowableStress: -1,
        materialId: 'missing'
      });
      const mismatch = validate({
        length: 10,
        installationTemperature: 20,
        operatingTemperature: 100,
        expansionCoefficient: 13,
        youngModulus: 200,
        restraintFactor: 0,
        materialId: 'carbon_steel'
      });
      expect(invalid.valid).assertFalse();
      expect(invalid.errors.length >= 7).assertTrue();
      expect(mismatch.errors.find((issue) => issue.code === 'MATERIAL_PROPERTY_MISMATCH') !== undefined).assertTrue();
    });
  });
}
