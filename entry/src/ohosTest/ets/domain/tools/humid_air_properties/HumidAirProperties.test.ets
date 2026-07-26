import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  validate
} from '../../../../../main/ets/domain/tools/humid_air_properties/HumidAirProperties';

export default function humidAirPropertiesTest() {
  describe('humidAirProperties', () => {
    it('calculates the standard reference state', 0, () => {
      const result = calculate({ dryBulbTemperature: 25, relativeHumidity: 50, pressure: 101.325 });
      expect(Number(result.outputs.saturationVaporPressure.toFixed(4))).assertEqual(3.1692);
      expect(Number(result.outputs.humidityRatio.toFixed(6))).assertEqual(0.009881);
      expect(Number(result.outputs.moistureContent.toFixed(3))).assertEqual(9.881);
      expect(Number(result.outputs.dewPointTemperature.toFixed(3))).assertEqual(13.864);
      expect(Number(result.outputs.enthalpy.toFixed(3))).assertEqual(50.322);
      expect(Number(result.outputs.specificVolume.toFixed(4))).assertEqual(0.858);
      expect(Number(result.outputs.moistAirDensity.toFixed(3))).assertEqual(1.177);
    });

    it('returns the dry bulb as dew point at saturation', 0, () => {
      const result = calculate({ dryBulbTemperature: 25, relativeHumidity: 100, pressure: 101.325 });
      expect(Number(result.outputs.dewPointTemperature.toFixed(6))).assertEqual(25);
      expect(Number(result.outputs.degreeOfSaturation.toFixed(6))).assertEqual(1);
      expect(result.warnings.find((warning) => warning.code === 'NEAR_SATURATION') !== undefined).assertTrue();
    });

    it('reflects absolute pressure in humidity ratio and specific volume', 0, () => {
      const standard = calculate({ dryBulbTemperature: 25, relativeHumidity: 50, pressure: 101.325 });
      const lowPressure = calculate({ dryBulbTemperature: 25, relativeHumidity: 50, pressure: 80 });
      expect(lowPressure.outputs.humidityRatio > standard.outputs.humidityRatio).assertTrue();
      expect(lowPressure.outputs.specificVolume > standard.outputs.specificVolume).assertTrue();
      expect(lowPressure.warnings.find((warning) => warning.code === 'NONSTANDARD_PRESSURE') !== undefined).assertTrue();
    });

    it('uses the ice branch for subzero frost-point states', 0, () => {
      const result = calculate({ dryBulbTemperature: -10, relativeHumidity: 50, pressure: 101.325 });
      expect(result.outputs.dewPointTemperature < -10).assertTrue();
      expect(Number.isFinite(result.outputs.dewPointTemperature)).assertTrue();
      expect(result.warnings.find((warning) => warning.code === 'FROST_POINT_REGION') !== undefined).assertTrue();
    });

    it('emits deterministic dry-air and high-temperature warnings', 0, () => {
      const dry = calculate({ dryBulbTemperature: 25, relativeHumidity: 20, pressure: 101.325 });
      const hot = calculate({ dryBulbTemperature: 60, relativeHumidity: 20, pressure: 101.325 });
      expect(dry.warnings.find((warning) => warning.code === 'LOW_RELATIVE_HUMIDITY') !== undefined).assertTrue();
      expect(hot.warnings.find((warning) => warning.code === 'HIGH_DRY_BULB_TEMPERATURE') !== undefined).assertTrue();
    });

    it('rejects invalid and pressure-incompatible states', 0, () => {
      const invalid = validate({
        dryBulbTemperature: Number.NaN,
        relativeHumidity: 0,
        pressure: 201
      });
      const incompatible = validate({ dryBulbTemperature: 80, relativeHumidity: 10, pressure: 20 });
      expect(invalid.valid).assertFalse();
      expect(invalid.errors.length).assertEqual(3);
      expect(incompatible.errors.find((issue) => issue.code === 'SATURATION_PRESSURE_NOT_BELOW_TOTAL') !== undefined).assertTrue();
    });
  });
}
