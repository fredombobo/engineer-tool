import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  format,
  validate
} from '../../../../../main/ets/domain/tools/saturated_steam/SaturatedSteam';
import { SaturatedSteamInput, SteamQueryMode } from '../../../../../main/ets/domain/tools/saturated_steam/SaturatedSteamTypes';

export default function saturatedSteamTest() {
  describe('saturatedSteam', () => {
    it('looks up saturated properties at 0.1 MPa', 0, () => {
      const result = calculate({
        mode: 'pressure',
        value: 0.1
      });
      expect(Number(result.outputs.temperatureC.toFixed(1))).assertEqual(99.6);
      expect(Number(result.outputs.latentHeatKjKg.toFixed(1))).assertEqual(2257.5);
      expect(Number(result.outputs.densityVaporKgM3.toFixed(3))).assertEqual(0.59);
    });

    it('interpolates a decimal pressure entry between table points', 0, () => {
      const result = calculate({
        mode: 'pressure',
        value: 0.15
      });
      expect(Number(result.outputs.temperatureC.toFixed(1))).assertEqual(109.9);
      expect(Number(result.outputs.enthalpyLiquidKjKg.toFixed(1))).assertEqual(461.1);
      expect(Number(result.outputs.enthalpyVaporKjKg.toFixed(1))).assertEqual(2691);
      expect(Number(result.outputs.latentHeatKjKg.toFixed(1))).assertEqual(2229.9);
      expect(result.warnings.find((warning) => warning.code === 'LINEAR_INTERPOLATION') !== undefined).assertTrue();
    });

    it('interpolates pressure from saturated temperature', 0, () => {
      const result = calculate({
        mode: 'temperature',
        value: 100
      });
      expect(Number(result.outputs.pressureMpa.toFixed(4))).assertEqual(0.1019);
      expect(Number(result.outputs.latentHeatKjKg.toFixed(1))).assertEqual(2256.4);
      expect(result.warnings.find((warning) => warning.code === 'LINEAR_INTERPOLATION') !== undefined).assertTrue();
    });

    it('warns near the critical point', 0, () => {
      const result = calculate({
        mode: 'pressure',
        value: 22
      });
      expect(Number(result.outputs.temperatureC.toFixed(2))).assertEqual(373.71);
      expect(result.warnings.find((warning) => warning.code === 'NEAR_CRITICAL') !== undefined).assertTrue();
      expect(result.warnings.find((warning) => warning.code === 'LOW_LATENT_HEAT_NEAR_CRITICAL') !== undefined).assertTrue();
    });

    it('formats the reverse query with pressure as primary result', 0, () => {
      const result = calculate({
        mode: 'temperature',
        value: 100
      });
      const formatted = format(result);
      expect(formatted.primary.label).assertEqual('饱和压力 Ps');
      expect(formatted.primary.unit).assertEqual('MPa');
      expect(formatted.secondary.find((item) => item.label === '汽化潜热 r') !== undefined).assertTrue();
    });

    it('rejects invalid mode and out-of-range values', 0, () => {
      const invalidMode = validate({
        mode: 'bad-mode' as SteamQueryMode,
        value: 1
      });
      const lowPressure = validate({
        mode: 'pressure',
        value: 0.0005
      });
      const highTemperature = validate({
        mode: 'temperature',
        value: 374
      });
      expect(invalidMode.valid).assertFalse();
      expect(invalidMode.errors.find((issue) => issue.code === 'INVALID_QUERY_MODE') !== undefined).assertTrue();
      expect(lowPressure.valid).assertFalse();
      expect(lowPressure.errors.find((issue) => issue.code === 'PRESSURE_OUT_OF_RANGE') !== undefined).assertTrue();
      expect(highTemperature.valid).assertFalse();
      expect(highTemperature.errors.find((issue) => issue.code === 'TEMPERATURE_OUT_OF_RANGE') !== undefined).assertTrue();
    });
  });
}
