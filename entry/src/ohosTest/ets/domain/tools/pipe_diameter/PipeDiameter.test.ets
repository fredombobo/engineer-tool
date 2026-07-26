import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  format,
  validate
} from '../../../../../main/ets/domain/tools/pipe_diameter/PipeDiameter';
import { PipeDiameterInput } from '../../../../../main/ets/domain/tools/pipe_diameter/PipeDiameterTypes';

export default function pipeDiameterTest() {
  describe('pipeDiameter', () => {
    it('calculates diameter from flow and velocity', 0, () => {
      const input: PipeDiameterInput = {
        mode: 'diameter',
        flow: 10 / 3600,
        velocity: 1.5
      };
      const result = calculate(input);
      expect(Math.round(result.outputs.diameter.value * 1000)).assertEqual(49);
      expect(result.outputs.mode).assertEqual('diameter');
    });

    it('calculates flow from diameter and velocity', 0, () => {
      const input: PipeDiameterInput = {
        mode: 'flow',
        diameter: 0.1,
        velocity: 1.5
      };
      const result = calculate(input);
      expect(Number((result.outputs.flow.value * 3600).toFixed(3))).assertEqual(42.412);
    });

    it('calculates velocity from flow and diameter', 0, () => {
      const input: PipeDiameterInput = {
        mode: 'velocity',
        flow: 10 / 3600,
        diameter: 0.1
      };
      const result = calculate(input);
      expect(Number(result.outputs.velocity.value.toFixed(3))).assertEqual(0.354);
    });

    it('warns when the velocity reverse calculation is high', 0, () => {
      const input: PipeDiameterInput = {
        mode: 'velocity',
        flow: 10 / 3600,
        diameter: 0.02
      };
      const result = calculate(input);
      expect(Number(result.outputs.velocity.value.toFixed(3))).assertEqual(8.842);
      expect(result.warnings.find((warning) => warning.code === 'HIGH_VELOCITY') !== undefined).assertTrue();
    });

    it('formats all reverse-calculation outputs with engineering display units', 0, () => {
      const result = calculate({
        mode: 'flow',
        diameter: 0.1,
        velocity: 1.5
      });
      const formatted = format(result);
      expect(formatted.primary.value).assertEqual('42.41');
      expect(formatted.secondary.length).assertEqual(4);
      expect(formatted.trace.length > 0).assertTrue();
    });

    it('rejects missing positive values', 0, () => {
      const input: PipeDiameterInput = {
        mode: 'diameter',
        flow: 0,
        velocity: 1.5
      };
      const validation = validate(input);
      expect(validation.valid).assertFalse();
    });

    it('rejects invalid values for each reverse mode', 0, () => {
      const invalidFlow = validate({ mode: 'flow', diameter: 0, velocity: 1.5 });
      const invalidVelocity = validate({ mode: 'velocity', flow: 10 / 3600, diameter: 0 });
      expect(invalidFlow.valid).assertFalse();
      expect(invalidVelocity.valid).assertFalse();
    });
  });
}
