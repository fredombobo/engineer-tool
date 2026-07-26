import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  getGravityFlowMedia,
  validate
} from '../../../../../main/ets/domain/tools/gravity_flow/GravityFlow';
import { GravityFlowInput } from '../../../../../main/ets/domain/tools/gravity_flow/GravityFlowTypes';

export default function gravityFlowTest() {
  describe('gravityFlow', () => {
    it('calculates water gravity flow with local loss', 0, () => {
      const input: GravityFlowInput = {
        medium: 'water',
        concentration: 0,
        temperature: 20,
        head: 5,
        innerDiameter: 100,
        pipeLength: 100,
        roughness: 0.046,
        localK: 1.5
      };
      const result = calculate(input);
      expect(Number(result.outputs.flow.toFixed(3))).assertEqual(62.713);
      expect(Number(result.outputs.velocity.toFixed(3))).assertEqual(2.218);
      expect(Math.round(result.outputs.reynolds)).assertEqual(220961);
      expect(Number(result.outputs.localLoss.toFixed(3))).assertEqual(0.376);
      expect(result.outputs.converged).assertTrue();
    });

    it('shows local K reduces gravity flow', 0, () => {
      const base: GravityFlowInput = {
        medium: 'water',
        concentration: 0,
        temperature: 20,
        head: 5,
        innerDiameter: 100,
        pipeLength: 100,
        roughness: 0.046,
        localK: 0
      };
      const noLocal = calculate(base);
      const withLocal = calculate({
        medium: 'water',
        concentration: 0,
        temperature: 20,
        head: 5,
        innerDiameter: 100,
        pipeLength: 100,
        roughness: 0.046,
        localK: 1.5
      });
      expect(Number(noLocal.outputs.flow.toFixed(3))).assertEqual(65.333);
      expect(withLocal.outputs.flow < noLocal.outputs.flow).assertTrue();
      expect(noLocal.warnings.find((warning) => warning.code === 'NO_LOCAL_LOSS') !== undefined).assertTrue();
    });

    it('interpolates solution properties and converges', 0, () => {
      const input: GravityFlowInput = {
        medium: 'naoh_solution',
        concentration: 28,
        temperature: 30,
        head: 5,
        innerDiameter: 100,
        pipeLength: 100,
        roughness: 0.046,
        localK: 1.5
      };
      const result = calculate(input);
      expect(result.outputs.converged).assertTrue();
      expect(result.outputs.density > 1200).assertTrue();
      expect(result.outputs.viscosity > 0).assertTrue();
    });

    it('warns when local loss dominates available head', 0, () => {
      const input: GravityFlowInput = {
        medium: 'water',
        concentration: 0,
        temperature: 20,
        head: 5,
        innerDiameter: 100,
        pipeLength: 1,
        roughness: 0.046,
        localK: 100
      };
      const result = calculate(input);
      expect(result.warnings.find((warning) => warning.code === 'LOCAL_LOSS_DOMINANT') !== undefined).assertTrue();
    });

    it('validates concentration range for acid data', 0, () => {
      const input: GravityFlowInput = {
        medium: 'sulfuric_acid',
        concentration: 50,
        temperature: 40,
        head: 5,
        innerDiameter: 100,
        pipeLength: 100,
        roughness: 0.046,
        localK: 1.5
      };
      const validation = validate(input);
      expect(validation.valid).assertFalse();
    });

    it('rejects negative local resistance coefficient', 0, () => {
      const input: GravityFlowInput = {
        medium: 'water',
        concentration: 0,
        temperature: 20,
        head: 5,
        innerDiameter: 100,
        pipeLength: 100,
        roughness: 0.046,
        localK: -1
      };
      const validation = validate(input);
      expect(validation.valid).assertFalse();
    });

    it('exposes the migrated media catalog', 0, () => {
      expect(getGravityFlowMedia().length).assertEqual(5);
    });
  });
}
