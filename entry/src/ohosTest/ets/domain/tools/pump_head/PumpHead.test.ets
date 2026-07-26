import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  validate
} from '../../../../../main/ets/domain/tools/pump_head/PumpHead';
import { PumpHeadInput } from '../../../../../main/ets/domain/tools/pump_head/PumpHeadTypes';

export default function pumpHeadTest() {
  describe('pumpHead', () => {
    it('calculates total pump head from Bernoulli components', 0, () => {
      const input: PumpHeadInput = {
        elevationDiff: 10,
        pressureDiff: 98.1,
        density: 1000,
        frictionLoss: 2,
        localLoss: 1,
        inletVelocity: 0,
        outletVelocity: 2
      };
      const result = calculate(input);
      expect(Number(result.outputs.pressureHead.toFixed(3))).assertEqual(10);
      expect(Number(result.outputs.velocityHead.toFixed(3))).assertEqual(0.204);
      expect(Number(result.outputs.totalHead.toFixed(3))).assertEqual(23.204);
    });

    it('uses zero outlet velocity when provided as zero', 0, () => {
      const input: PumpHeadInput = {
        elevationDiff: 5,
        pressureDiff: 49.05,
        density: 1000,
        frictionLoss: 1,
        localLoss: 0.5,
        inletVelocity: 0,
        outletVelocity: 0
      };
      const result = calculate(input);
      expect(Number(result.outputs.velocityHead.toFixed(3))).assertEqual(0);
      expect(Number(result.outputs.totalHead.toFixed(3))).assertEqual(11.5);
    });

    it('allows negative pressure or elevation direction', 0, () => {
      const input: PumpHeadInput = {
        elevationDiff: -2,
        pressureDiff: -19.62,
        density: 1000,
        frictionLoss: 1,
        localLoss: 0,
        inletVelocity: 0,
        outletVelocity: 0
      };
      const result = calculate(input);
      expect(Number(result.outputs.totalHead.toFixed(3))).assertEqual(-3);
      expect(result.warnings.length > 0).assertTrue();
    });

    it('rejects invalid density', 0, () => {
      const input: PumpHeadInput = {
        elevationDiff: 10,
        pressureDiff: 98.1,
        density: 0,
        frictionLoss: 2,
        localLoss: 1,
        inletVelocity: 0,
        outletVelocity: 2
      };
      const validation = validate(input);
      expect(validation.valid).assertFalse();
    });

    it('rejects negative losses', 0, () => {
      const input: PumpHeadInput = {
        elevationDiff: 10,
        pressureDiff: 98.1,
        density: 1000,
        frictionLoss: -1,
        localLoss: 1,
        inletVelocity: 0,
        outletVelocity: 2
      };
      const validation = validate(input);
      expect(validation.valid).assertFalse();
    });

    it('uses outlet minus inlet velocity head', 0, () => {
      const equalVelocity = calculate({
        elevationDiff: 0,
        pressureDiff: 0,
        density: 1000,
        frictionLoss: 2,
        localLoss: 1,
        inletVelocity: 3,
        outletVelocity: 3
      });
      expect(Number(equalVelocity.outputs.velocityHead.toFixed(6))).assertEqual(0);
      expect(Number(equalVelocity.outputs.totalHead.toFixed(3))).assertEqual(3);

      const decelerating = calculate({
        elevationDiff: 0,
        pressureDiff: 0,
        density: 1000,
        frictionLoss: 0,
        localLoss: 0,
        inletVelocity: 4,
        outletVelocity: 2
      });
      expect(Number(decelerating.outputs.velocityHead.toFixed(4))).assertEqual(-0.6116);
      expect(decelerating.warnings.some((warning) => warning.code === 'NON_POSITIVE_HEAD')).assertTrue();
    });

    it('rejects negative inlet velocity', 0, () => {
      const validation = validate({
        elevationDiff: 0,
        pressureDiff: 0,
        density: 1000,
        frictionLoss: 0,
        localLoss: 0,
        inletVelocity: -1,
        outletVelocity: 1
      });
      expect(validation.valid).assertFalse();
    });
  });
}
