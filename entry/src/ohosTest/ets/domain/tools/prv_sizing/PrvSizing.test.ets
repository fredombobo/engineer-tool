import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  validate
} from '../../../../../main/ets/domain/tools/prv_sizing/PrvSizing';
import { PrvSizingInput } from '../../../../../main/ets/domain/tools/prv_sizing/PrvSizingTypes';

export default function prvSizingTest() {
  describe('prvSizing', () => {
    it('calculates default gas PRV Cv', 0, () => {
      const input: PrvSizingInput = {
        phase: 'gas',
        massFlow: 500,
        p1: 800,
        p2: 400,
        temperature: 323,
        molecularWeight: 29,
        heatCapacityRatio: 1.4,
        compressibility: 1,
        xT: 0.72
      };
      const result = calculate(input);
      expect(Number(result.outputs.cv.toFixed(3))).assertEqual(4.054);
      expect(Number(result.outputs.expansionFactor.toFixed(4))).assertEqual(0.7685);
      expect(Number(result.outputs.criticalRatio.toFixed(3))).assertEqual(0.72);
      expect(result.outputs.isChoked).assertFalse();
      expect(Number(result.outputs.criticalDownstreamPressure.toFixed(1))).assertEqual(224);
      expect(result.warnings.find((warning) => warning.code === 'NOT_PRESSURE_RELIEF_DEVICE_SIZING') !== undefined).assertTrue();
    });

    it('detects choked gas flow', 0, () => {
      const input: PrvSizingInput = {
        phase: 'gas',
        massFlow: 500,
        p1: 800,
        p2: 100,
        temperature: 323,
        molecularWeight: 29,
        heatCapacityRatio: 1.4,
        compressibility: 1,
        xT: 0.72
      };
      const result = calculate(input);
      expect(Number(result.outputs.cv.toFixed(3))).assertEqual(3.893);
      expect(Number(result.outputs.xCalc.toFixed(3))).assertEqual(0.72);
      expect(result.outputs.isChoked).assertTrue();
      expect(result.warnings.find((warning) => warning.code === 'CHOKED_FLOW') !== undefined).assertTrue();
    });

    it('treats the exact gas critical outlet pressure as choked', 0, () => {
      const result = calculate({
        phase: 'gas', massFlow: 500, p1: 800, p2: 224, temperature: 323,
        molecularWeight: 29, heatCapacityRatio: 1.4, compressibility: 1, xT: 0.72
      });
      expect(Number(result.outputs.pressureDropRatio.toFixed(2))).assertEqual(0.72);
      expect(result.outputs.isChoked).assertTrue();
    });

    it('calculates steam branch with steam xT', 0, () => {
      const input: PrvSizingInput = {
        phase: 'steam',
        massFlow: 500,
        p1: 800,
        p2: 400,
        temperature: 453,
        molecularWeight: 18.015,
        heatCapacityRatio: 1.33,
        compressibility: 1,
        xT: 0.70
      };
      const result = calculate(input);
      expect(Number(result.outputs.cv.toFixed(3))).assertEqual(6.247);
      expect(Number(result.outputs.criticalRatio.toFixed(3))).assertEqual(0.665);
      expect(Number(result.outputs.expansionFactor.toFixed(4))).assertEqual(0.7494);
      expect(result.warnings.find((warning) => warning.code === 'STEAM_DENSITY_APPROXIMATION') !== undefined).assertTrue();
    });

    it('calculates liquid PRV Cv with reviewed SI factor', 0, () => {
      const input: PrvSizingInput = {
        phase: 'liquid',
        massFlow: 500,
        p1: 800,
        p2: 400,
        temperature: 293.15,
        sg: 1,
        vaporPressure: 0,
        criticalPressure: 22100,
        fl: 0.9
      };
      const result = calculate(input);
      expect(Number(result.outputs.cv.toFixed(3))).assertEqual(0.289);
      expect(Number(result.outputs.dpMax.toFixed(1))).assertEqual(648);
      expect(result.outputs.isChoked).assertFalse();
      expect(Number(result.outputs.criticalDownstreamPressure.toFixed(1))).assertEqual(152);
    });

    it('detects choked liquid flow', 0, () => {
      const input: PrvSizingInput = {
        phase: 'liquid',
        massFlow: 500,
        p1: 800,
        p2: 100,
        temperature: 293.15,
        sg: 1,
        vaporPressure: 100,
        criticalPressure: 22100,
        fl: 0.9
      };
      const result = calculate(input);
      expect(Number(result.outputs.cv.toFixed(3))).assertEqual(0.242);
      expect(Number(result.outputs.dpMax.toFixed(3))).assertEqual(571.766);
      expect(result.outputs.isChoked).assertTrue();
      expect(result.warnings.find((warning) => warning.code === 'CHOKED_FLOW') !== undefined).assertTrue();
    });

    it('treats the exact liquid blocked-flow pressure as choked', 0, () => {
      const result = calculate({
        phase: 'liquid', massFlow: 500, p1: 800, p2: 152, temperature: 293.15,
        sg: 1, vaporPressure: 0, criticalPressure: 22100, fl: 0.9
      });
      expect(Number(result.outputs.deltaP.toFixed(1))).assertEqual(648);
      expect(result.outputs.isChoked).assertTrue();
    });

    it('reports an unreachable compressible choke threshold', 0, () => {
      const result = calculate({
        phase: 'gas', massFlow: 500, p1: 800, p2: 0, temperature: 323,
        molecularWeight: 29, heatCapacityRatio: 2, compressibility: 1, xT: 1
      });
      expect(result.outputs.chokeReachable).assertFalse();
      expect(result.outputs.isChoked).assertFalse();
      expect(result.outputs.criticalDownstreamPressure < 0).assertTrue();
      expect(result.warnings.find((warning) => warning.code === 'CHOKE_UNREACHABLE_WITH_INPUTS') !== undefined).assertTrue();
    });

    it('requires explicit phase properties and valve coefficients', 0, () => {
      const missingGas = validate({
        phase: 'gas', massFlow: 500, p1: 800, p2: 400, temperature: 323
      });
      const missingLiquid = validate({
        phase: 'liquid', massFlow: 500, p1: 800, p2: 400, temperature: 293.15
      });
      expect(missingGas.valid).assertFalse();
      expect(missingGas.errors.find((issue) => issue.field === 'molecularWeight') !== undefined).assertTrue();
      expect(missingGas.errors.find((issue) => issue.field === 'xT') !== undefined).assertTrue();
      expect(missingLiquid.valid).assertFalse();
      expect(missingLiquid.errors.find((issue) => issue.field === 'vaporPressure') !== undefined).assertTrue();
      expect(missingLiquid.errors.find((issue) => issue.field === 'fl') !== undefined).assertTrue();
    });

    it('rejects invalid pressures and phase parameters', 0, () => {
      const invalidPressure = validate({
        phase: 'gas',
        massFlow: 500,
        p1: 400,
        p2: 400,
        temperature: 323,
        molecularWeight: 29,
        heatCapacityRatio: 1.4,
        compressibility: 1
      });
      const invalidK = validate({
        phase: 'gas',
        massFlow: 500,
        p1: 800,
        p2: 400,
        temperature: 323,
        molecularWeight: 29,
        heatCapacityRatio: 1,
        compressibility: 1
      });
      const invalidSg = validate({
        phase: 'liquid',
        massFlow: 500,
        p1: 800,
        p2: 400,
        temperature: 293.15,
        sg: 0
      });
      expect(invalidPressure.valid).assertFalse();
      expect(invalidPressure.errors.find((issue) => issue.code === 'DOWNSTREAM_NOT_LOWER') !== undefined).assertTrue();
      expect(invalidK.valid).assertFalse();
      expect(invalidK.errors.find((issue) => issue.code === 'INVALID_HEAT_CAPACITY_RATIO') !== undefined).assertTrue();
      expect(invalidSg.valid).assertFalse();
      expect(invalidSg.errors.find((issue) => issue.field === 'sg') !== undefined).assertTrue();
    });
  });
}
