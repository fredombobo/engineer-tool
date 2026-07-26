import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  validate
} from '../../../../../main/ets/domain/tools/head_pressure/HeadPressure';
import { HeadPressureInput } from '../../../../../main/ets/domain/tools/head_pressure/HeadPressureTypes';

export default function headPressureTest() {
  describe('headPressure', () => {
    it('converts 10 m water head to 98.1 kPa', 0, () => {
      const input: HeadPressureInput = {
        mode: 'head_to_pressure',
        value: 10,
        density: 1000
      };
      const result = calculate(input);
      expect(Number(result.outputs.pressure.toFixed(3))).assertEqual(98.1);
      expect(Number(result.outputs.pressureBar.toFixed(3))).assertEqual(0.981);
      expect(Number(result.outputs.pressureMPa.toFixed(4))).assertEqual(0.0981);
    });

    it('converts 98.1 kPa water pressure to 10 m head', 0, () => {
      const input: HeadPressureInput = {
        mode: 'pressure_to_head',
        value: 98.1,
        density: 1000
      };
      const result = calculate(input);
      expect(Number(result.outputs.head.toFixed(3))).assertEqual(10);
    });

    it('uses density in both directions', 0, () => {
      const input: HeadPressureInput = {
        mode: 'head_to_pressure',
        value: 10,
        density: 998.2
      };
      const result = calculate(input);
      expect(Number(result.outputs.pressure.toFixed(3))).assertEqual(97.923);
    });

    it('rejects invalid value', 0, () => {
      const input: HeadPressureInput = {
        mode: 'head_to_pressure',
        value: -1,
        density: 1000
      };
      const validation = validate(input);
      expect(validation.valid).assertFalse();
    });

    it('accepts zero and round trips both directions', 0, () => {
      const zero = calculate({ mode: 'head_to_pressure', value: 0, density: 1000 });
      expect(zero.outputs.pressure).assertEqual(0);
      const pressure = calculate({ mode: 'head_to_pressure', value: 12.345, density: 850 });
      const head = calculate({ mode: 'pressure_to_head', value: pressure.outputs.pressure, density: 850 });
      expect(Number(head.outputs.head.toFixed(6))).assertEqual(12.345);
    });

    it('warns for density outside common liquid range', 0, () => {
      const result = calculate({ mode: 'head_to_pressure', value: 10, density: 100 });
      expect(result.warnings.some((warning) => warning.code === 'DENSITY_OUTSIDE_COMMON_LIQUID_RANGE')).assertTrue();
    });

    it('rejects unsupported mode and invalid density', 0, () => {
      const invalidMode = validate({ mode: 'invalid' as 'head_to_pressure', value: 10, density: 1000 });
      const invalidDensity = validate({ mode: 'head_to_pressure', value: 10, density: Number.NaN });
      expect(invalidMode.valid).assertFalse();
      expect(invalidDensity.valid).assertFalse();
    });
  });
}
