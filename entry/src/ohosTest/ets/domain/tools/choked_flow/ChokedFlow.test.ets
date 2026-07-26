import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  validate
} from '../../../../../main/ets/domain/tools/choked_flow/ChokedFlow';
import { ChokedFlowInput } from '../../../../../main/ets/domain/tools/choked_flow/ChokedFlowTypes';

export default function chokedFlowTest() {
  describe('chokedFlow', () => {
    it('classifies non-choked air flow with positive margin', 0, () => {
      const input: ChokedFlowInput = {
        p1: 500,
        p2: 450,
        xT: 0.72,
        k: 1.4,
        gasId: 'air'
      };
      const result = calculate(input);
      expect(Number(result.outputs.pressureDropRatio.toFixed(4))).assertEqual(0.1);
      expect(Number(result.outputs.fk.toFixed(4))).assertEqual(1);
      expect(Number(result.outputs.criticalRatio.toFixed(4))).assertEqual(0.72);
      expect(Number(result.outputs.criticalDownstreamPressure.toFixed(1))).assertEqual(140);
      expect(Number(result.outputs.margin.toFixed(4))).assertEqual(0.62);
      expect(result.outputs.isChoked).assertFalse();
    });

    it('classifies choked air flow at high pressure ratio', 0, () => {
      const input: ChokedFlowInput = {
        p1: 500,
        p2: 100,
        xT: 0.72,
        k: 1.4,
        gasId: 'air'
      };
      const result = calculate(input);
      expect(Number(result.outputs.pressureDropRatio.toFixed(4))).assertEqual(0.8);
      expect(result.outputs.isChoked).assertTrue();
      expect(Number(result.outputs.margin.toFixed(4))).assertEqual(-0.08);
      expect(result.warnings.find((warning) => warning.code === 'CHOKED_FLOW') !== undefined).assertTrue();
    });

    it('applies k correction for hydrogen preset values', 0, () => {
      const input: ChokedFlowInput = {
        p1: 500,
        p2: 450,
        xT: 0.72,
        k: 1.41,
        gasId: 'hydrogen'
      };
      const result = calculate(input);
      expect(Number(result.outputs.fk.toFixed(4))).assertEqual(1.0071);
      expect(Number(result.outputs.criticalRatio.toFixed(4))).assertEqual(0.7251);
      expect(result.warnings.find((warning) => warning.code === 'HAZARDOUS_GAS') !== undefined).assertTrue();
    });

    it('warns near choked flow', 0, () => {
      const input: ChokedFlowInput = {
        p1: 500,
        p2: 150,
        xT: 0.72,
        k: 1.4,
        gasId: 'air'
      };
      const result = calculate(input);
      expect(result.outputs.isChoked).assertFalse();
      expect(Number(result.outputs.margin.toFixed(4))).assertEqual(0.02);
      expect(result.warnings.find((warning) => warning.code === 'NEAR_CHOKED_FLOW') !== undefined).assertTrue();
    });

    it('treats the exact critical downstream pressure as choked', 0, () => {
      const result = calculate({ p1: 500, p2: 140, xT: 0.72, k: 1.4, gasId: 'air' });
      expect(Number(result.outputs.pressureDropRatio.toFixed(4))).assertEqual(0.72);
      expect(Number(result.outputs.margin.toFixed(4))).assertEqual(0);
      expect(result.outputs.isChoked).assertTrue();
    });

    it('accepts zero downstream absolute pressure as a limiting case', 0, () => {
      const result = calculate({ p1: 500, p2: 0, xT: 0.72, k: 1.4, gasId: 'air' });
      expect(Number(result.outputs.pressureDropRatio.toFixed(1))).assertEqual(1);
      expect(result.outputs.isChoked).assertTrue();
    });

    it('reports an unreachable choke threshold when Fk times xT exceeds one', 0, () => {
      const result = calculate({ p1: 500, p2: 0, xT: 1, k: 2, gasId: 'custom' });
      expect(result.outputs.chokeReachable).assertFalse();
      expect(result.outputs.isChoked).assertFalse();
      expect(result.outputs.criticalDownstreamPressure < 0).assertTrue();
      expect(result.warnings.find((warning) => warning.code === 'CHOKE_UNREACHABLE_WITH_INPUTS') !== undefined).assertTrue();
    });

    it('requires custom identity after manually changing a preset k value', 0, () => {
      const mismatch = validate({ p1: 500, p2: 450, xT: 0.72, k: 1.35, gasId: 'air' });
      const custom = validate({ p1: 500, p2: 450, xT: 0.72, k: 1.35, gasId: 'custom' });
      expect(mismatch.valid).assertFalse();
      expect(mismatch.errors.find((issue) => issue.code === 'GAS_PRESET_PROPERTY_MISMATCH') !== undefined).assertTrue();
      expect(custom.valid).assertTrue();
    });

    it('rejects invalid pressure and xT inputs', 0, () => {
      const invalidPressure = validate({
        p1: 500,
        p2: 500,
        xT: 0.72,
        k: 1.4,
        gasId: 'air'
      });
      const invalidXT = validate({
        p1: 500,
        p2: 450,
        xT: 1.2,
        k: 1.4,
        gasId: 'air'
      });
      const invalidK = validate({
        p1: 500,
        p2: 450,
        xT: 0.72,
        k: 1,
        gasId: 'custom'
      });
      const unknownGas = validate({
        p1: 500,
        p2: 450,
        xT: 0.72,
        k: 1.4,
        gasId: 'unknown'
      });
      expect(invalidPressure.valid).assertFalse();
      expect(invalidPressure.errors.find((issue) => issue.code === 'DOWNSTREAM_NOT_LOWER') !== undefined).assertTrue();
      expect(invalidXT.valid).assertFalse();
      expect(invalidXT.errors.find((issue) => issue.code === 'INVALID_XT') !== undefined).assertTrue();
      expect(invalidK.valid).assertFalse();
      expect(invalidK.errors.find((issue) => issue.code === 'INVALID_HEAT_CAPACITY_RATIO') !== undefined).assertTrue();
      expect(unknownGas.valid).assertFalse();
      expect(unknownGas.errors.find((issue) => issue.code === 'UNKNOWN_GAS_PRESET') !== undefined).assertTrue();
    });
  });
}
