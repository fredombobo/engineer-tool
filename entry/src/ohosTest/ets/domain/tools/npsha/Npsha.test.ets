import { describe, expect, it } from '@ohos/hypium';
import { calculate, validate } from '../../../../../main/ets/domain/tools/npsha/Npsha';
import { NpshaInput } from '../../../../../main/ets/domain/tools/npsha/NpshaTypes';

export default function npshaTest() {
  describe('npsha', () => {
    it('calculates the reviewed water reference case', 0, () => {
      const input: NpshaInput = {
        presetKey: 'water', fluidTemperature: 20,
        suctionPressure: 101.3, density: 998.2, vaporPressure: 2.34,
        staticHead: 2, frictionLoss: 1, npshr: 3
      };
      const result = calculate(input);
      expect(Number(result.outputs.pressureHead.toFixed(3))).assertEqual(10.345);
      expect(Number(result.outputs.vaporHead.toFixed(3))).assertEqual(0.239);
      expect(Number(result.outputs.npsha.toFixed(3))).assertEqual(11.106);
      expect(result.outputs.absoluteMarginMet).assertTrue();
      expect(result.outputs.ratioMarginMet).assertTrue();
      expect(result.outputs.isSafe).assertTrue();
    });

    it('requires both absolute margin and ratio criteria', 0, () => {
      const absoluteOnly: NpshaInput = {
        presetKey: 'custom', fluidTemperature: 35,
        suctionPressure: 112.815, density: 1000, vaporPressure: 0,
        staticHead: 0, frictionLoss: 0, npshr: 10
      };
      const absoluteOnlyResult = calculate(absoluteOnly);
      expect(Number(absoluteOnlyResult.outputs.npsha.toFixed(3))).assertEqual(11.5);
      expect(absoluteOnlyResult.outputs.absoluteMarginMet).assertTrue();
      expect(absoluteOnlyResult.outputs.ratioMarginMet).assertFalse();
      expect(absoluteOnlyResult.outputs.isSafe).assertFalse();
      expect(absoluteOnlyResult.warnings.some((warning) => warning.code === 'LOW_NPSH_RATIO')).assertTrue();

      const ratioOnly: NpshaInput = {
        presetKey: 'custom', fluidTemperature: 35,
        suctionPressure: 27.468, density: 1000, vaporPressure: 0,
        staticHead: 0, frictionLoss: 0, npshr: 2
      };
      const ratioOnlyResult = calculate(ratioOnly);
      expect(Number(ratioOnlyResult.outputs.npsha.toFixed(3))).assertEqual(2.8);
      expect(ratioOnlyResult.outputs.absoluteMarginMet).assertFalse();
      expect(ratioOnlyResult.outputs.ratioMarginMet).assertTrue();
      expect(ratioOnlyResult.outputs.isSafe).assertFalse();
      expect(ratioOnlyResult.warnings.some((warning) => warning.code === 'LOW_NPSH_MARGIN')).assertTrue();
    });

    it('normalizes built-in preset properties and marks their source partial', 0, () => {
      const input: NpshaInput = {
        presetKey: 'water', fluidTemperature: 20,
        suctionPressure: 101.3, density: 500, vaporPressure: 50,
        staticHead: 2, frictionLoss: 1, npshr: 3
      };
      const result = calculate(input);
      expect(result.inputs.density).assertEqual(998.2);
      expect(result.inputs.vaporPressure).assertEqual(2.34);
      expect(Number(result.outputs.npsha.toFixed(3))).assertEqual(11.106);
      expect(result.warnings.some((warning) => warning.code === 'PRESET_PROPERTY_PARTIAL')).assertTrue();
    });

    it('allows custom properties and requires a traceable source', 0, () => {
      const input: NpshaInput = {
        presetKey: 'custom', fluidTemperature: 40,
        suctionPressure: 80, density: 1000, vaporPressure: 20,
        staticHead: -2, frictionLoss: 1, npshr: 2.5
      };
      const result = calculate(input);
      expect(Number(result.outputs.npsha.toFixed(3))).assertEqual(3.116);
      expect(result.outputs.isSafe).assertFalse();
      expect(result.warnings.some((warning) => warning.code === 'CUSTOM_PROPERTY_SOURCE_REQUIRED')).assertTrue();
    });

    it('allows calculation without NPSHr but does not claim safety', 0, () => {
      const input: NpshaInput = {
        presetKey: 'water', fluidTemperature: 20,
        suctionPressure: 101.3, density: 998.2, vaporPressure: 2.34,
        staticHead: 0, frictionLoss: 1
      };
      const result = calculate(input);
      expect(result.outputs.npsha > 0).assertTrue();
      expect(result.outputs.isSafe).assertFalse();
      expect(result.warnings.some((warning) => warning.code === 'NO_NPSHR')).assertTrue();
    });

    it('rejects preset temperature mismatch and unknown preset', 0, () => {
      const mismatch: NpshaInput = {
        presetKey: 'water', fluidTemperature: 30,
        suctionPressure: 101.3, density: 998.2, vaporPressure: 2.34,
        staticHead: 0, frictionLoss: 0
      };
      const unknown: NpshaInput = {
        presetKey: 'unknown', fluidTemperature: 20,
        suctionPressure: 101.3, density: 998.2, vaporPressure: 2.34,
        staticHead: 0, frictionLoss: 0
      };
      expect(validate(mismatch).errors.some((issue) => issue.code === 'PRESET_TEMPERATURE_MISMATCH')).assertTrue();
      expect(validate(unknown).errors.some((issue) => issue.code === 'UNKNOWN_PRESET')).assertTrue();
    });

    it('rejects vapor pressure at source pressure and negative loss', 0, () => {
      const vaporized: NpshaInput = {
        presetKey: 'custom', fluidTemperature: 20,
        suctionPressure: 10, density: 1000, vaporPressure: 10,
        staticHead: 0, frictionLoss: 0
      };
      const negativeLoss: NpshaInput = {
        presetKey: 'water', fluidTemperature: 20,
        suctionPressure: 101.3, density: 998.2, vaporPressure: 2.34,
        staticHead: 0, frictionLoss: -1
      };
      expect(validate(vaporized).valid).assertFalse();
      expect(validate(negativeLoss).valid).assertFalse();
    });
  });
}
