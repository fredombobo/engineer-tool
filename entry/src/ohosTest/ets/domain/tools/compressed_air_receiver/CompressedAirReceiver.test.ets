import { describe, expect, it } from '@ohos/hypium';
import { calculate, defaultInput, validate } from '../../../../../main/ets/domain/tools/compressed_air_receiver/CompressedAirReceiver';

export default function compressedAirReceiverTest() {
  describe('compressedAirReceiver', () => {
    it('calculates available standard storage', 0, () => {
      const result = calculate(defaultInput());
      expect(Number(result.outputs.pressureDifference.toFixed(3))).assertEqual(200);
      expect(Number(result.outputs.standardVolume.toFixed(6))).assertEqual(1.973847);
    });
    it('sizes a receiver from standard demand and duration', 0, () => {
      const input = defaultInput(); input.mode = 'receiver_size'; input.standardFlow = 2; input.duration = 60;
      const result = calculate(input);
      expect(Number(result.outputs.standardVolume.toFixed(3))).assertEqual(2);
      expect(Number(result.outputs.receiverVolume.toFixed(6))).assertEqual(1.01325);
    });
    it('estimates isolated pressure-decay leakage', 0, () => {
      const input = defaultInput(); input.mode = 'pressure_decay_leak'; input.duration = 120;
      const result = calculate(input);
      expect(Number(result.outputs.standardFlow.toFixed(6))).assertEqual(0.986923);
    });
    it('applies explicit standard and gas temperatures', 0, () => {
      const base = calculate(defaultInput());
      const input = defaultInput(); input.gasTemperature = 40;
      const hot = calculate(input);
      expect(hot.outputs.standardVolume < base.outputs.standardVolume).assertTrue();
      input.standardTemperature = 0;
      const custom = calculate(input);
      expect(custom.warnings.find((warning) => warning.code === 'CUSTOM_STANDARD_STATE') !== undefined).assertTrue();
    });
    it('rejects pressure order and mode-specific missing inputs', 0, () => {
      const invalid = defaultInput(); invalid.highPressure = 500; invalid.lowPressure = 600; invalid.receiverVolume = 0;
      const invalidResult = validate(invalid);
      const sizing = defaultInput(); sizing.mode = 'receiver_size'; sizing.standardFlow = 0; sizing.duration = 0;
      const sizingResult = validate(sizing);
      expect(invalidResult.valid).assertFalse();
      expect(invalidResult.errors.find((issue) => issue.code === 'PRESSURE_ORDER_INVALID') !== undefined).assertTrue();
      expect(sizingResult.errors.length >= 2).assertTrue();
    });
  });
}
