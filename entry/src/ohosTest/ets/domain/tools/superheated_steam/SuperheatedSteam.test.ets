import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  format,
  validate
} from '../../../../../main/ets/domain/tools/superheated_steam/SuperheatedSteam';

export default function superheatedSteamTest() {
  describe('superheatedSteam', () => {
    it('calculates superheated properties at 500 kPa and 200 degC', 0, () => {
      const result = calculate({
        pressureKpa: 500,
        temperatureC: 200
      });
      expect(Number(result.outputs.saturationTemperatureC.toFixed(1))).assertEqual(151.8);
      expect(Number(result.outputs.superheatK.toFixed(1))).assertEqual(48.2);
      expect(Number(result.outputs.enthalpyKjKg.toFixed(1))).assertEqual(2849.3);
      expect(Number(result.outputs.specificVolumeM3Kg.toFixed(6))).assertEqual(0.436717);
      expect(result.outputs.isSuperheated).assertTrue();
    });

    it('uses saturated boundary values when temperature equals saturation temperature', 0, () => {
      const result = calculate({
        pressureKpa: 500,
        temperatureC: 151.8
      });
      expect(result.outputs.isSuperheated).assertFalse();
      expect(Number(result.outputs.superheatK.toFixed(1))).assertEqual(0);
      expect(Number(result.outputs.specificVolumeM3Kg.toFixed(6))).assertEqual(0.374532);
      expect(result.warnings.find((warning) => warning.code === 'LOW_SUPERHEAT') !== undefined).assertTrue();
    });

    it('warns when high pressure makes ideal gas approximation weak', 0, () => {
      const result = calculate({
        pressureKpa: 5000,
        temperatureC: 350
      });
      expect(Number(result.outputs.saturationTemperatureC.toFixed(1))).assertEqual(263.9);
      expect(Number(result.outputs.enthalpyKjKg.toFixed(1))).assertEqual(2973.1);
      expect(result.warnings.find((warning) => warning.code === 'HIGH_PRESSURE_IDEAL_GAS') !== undefined).assertTrue();
    });

    it('formats enthalpy as primary result', 0, () => {
      const result = calculate({
        pressureKpa: 500,
        temperatureC: 200
      });
      const formatted = format(result);
      expect(formatted.primary.label).assertEqual('比焓 h');
      expect(formatted.primary.unit).assertEqual('kJ/kg');
      expect(formatted.secondary.find((item) => item.label === '饱和温度 Tsat') !== undefined).assertTrue();
    });

    it('rejects pressure outside table range and temperature below saturation', 0, () => {
      const lowPressure = validate({
        pressureKpa: 0.5,
        temperatureC: 200
      });
      const belowSaturation = validate({
        pressureKpa: 500,
        temperatureC: 100
      });
      const tooHot = validate({
        pressureKpa: 500,
        temperatureC: 900
      });
      expect(lowPressure.valid).assertFalse();
      expect(lowPressure.errors.find((issue) => issue.code === 'PRESSURE_OUT_OF_RANGE') !== undefined).assertTrue();
      expect(belowSaturation.valid).assertFalse();
      expect(belowSaturation.errors.find((issue) => issue.code === 'TEMPERATURE_BELOW_SATURATION') !== undefined).assertTrue();
      expect(tooHot.valid).assertFalse();
      expect(tooHot.errors.find((issue) => issue.code === 'TEMPERATURE_TOO_HIGH') !== undefined).assertTrue();
    });
  });
}
