import { describe, expect, it } from '@ohos/hypium';
import { calculate, defaultInput, validate } from '../../../../../main/ets/domain/tools/three_phase_power/ThreePhasePower';
import { ThreePhasePowerMode } from '../../../../../main/ets/domain/tools/three_phase_power/ThreePhasePowerTypes';

export default function threePhasePowerTest() {
  describe('threePhasePower', () => {
    it('calculates power and voltage drop from current', 0, () => {
      const result = calculate(defaultInput());
      expect(Number(result.outputs.apparentPower.toFixed(3))).assertEqual(69.282);
      expect(Number(result.outputs.inputActivePower.toFixed(3))).assertEqual(62.354);
      expect(Number(result.outputs.usefulOutputPower.toFixed(3))).assertEqual(57.366);
      expect(Number(result.outputs.voltageDrop.toFixed(3))).assertEqual(3.42);
      expect(Number(result.outputs.lineLoss.toFixed(3))).assertEqual(0.6);
    });

    it('round trips useful output power back to current', 0, () => {
      const forward = calculate(defaultInput());
      const inverseInput = defaultInput();
      inverseInput.mode = 'output_power_to_current';
      inverseInput.outputPower = forward.outputs.usefulOutputPower;
      const inverse = calculate(inverseInput);
      expect(Number(inverse.outputs.current.toFixed(6))).assertEqual(100);
      expect(Number(inverse.outputs.inputActivePower.toFixed(3))).assertEqual(62.354);
    });

    it('calculates the power triangle at unity power factor', 0, () => {
      const input = defaultInput();
      input.powerFactor = 1;
      const result = calculate(input);
      expect(Number(result.outputs.reactivePower.toFixed(6))).assertEqual(0);
      expect(Number(result.outputs.phaseAngle.toFixed(6))).assertEqual(0);
    });

    it('warns for low power factor and excessive voltage drop', 0, () => {
      const input = defaultInput();
      input.powerFactor = 0.7;
      input.lineLength = 500;
      input.maxVoltageDrop = 5;
      const result = calculate(input);
      expect(result.warnings.find((warning) => warning.code === 'LOW_POWER_FACTOR') !== undefined).assertTrue();
      expect(result.warnings.find((warning) => warning.code === 'VOLTAGE_DROP_LIMIT_EXCEEDED') !== undefined).assertTrue();
    });

    it('reports when voltage drop is not modeled', 0, () => {
      const input = defaultInput();
      input.lineLength = 0;
      const result = calculate(input);
      expect(Number(result.outputs.voltageDrop.toFixed(3))).assertEqual(0);
      expect(result.warnings.find((warning) => warning.code === 'VOLTAGE_DROP_NOT_MODELED') !== undefined).assertTrue();
    });

    it('rejects invalid mode, ranges and impossible voltage drop', 0, () => {
      const invalidInput = defaultInput();
      invalidInput.mode = 'bad' as ThreePhasePowerMode;
      invalidInput.lineVoltage = 0;
      invalidInput.powerFactor = 0;
      invalidInput.efficiency = 101;
      invalidInput.lineLength = -1;
      invalidInput.resistance = -1;
      invalidInput.reactance = 101;
      invalidInput.maxVoltageDrop = 0;
      const invalid = validate(invalidInput);
      const impossibleInput = defaultInput();
      impossibleInput.lineLength = 10000;
      impossibleInput.resistance = 10;
      const impossible = validate(impossibleInput);
      expect(invalid.valid).assertFalse();
      expect(invalid.errors.length >= 8).assertTrue();
      expect(impossible.errors.find((issue) => issue.code === 'VOLTAGE_DROP_EXCEEDS_SOURCE') !== undefined).assertTrue();
    });
  });
}
