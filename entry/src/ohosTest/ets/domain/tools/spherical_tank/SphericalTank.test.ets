import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  validate
} from '../../../../../main/ets/domain/tools/spherical_tank/SphericalTank';
import { SphericalTankInput } from '../../../../../main/ets/domain/tools/spherical_tank/SphericalTankTypes';

export default function sphericalTankTest() {
  describe('sphericalTank', () => {
    it('calculates half-full spherical tank volume', 0, () => {
      const input: SphericalTankInput = {
        diameter: 10,
        liquidHeight: 5,
        density: 800
      };
      const result = calculate(input);
      expect(Number(result.outputs.radius.toFixed(3))).assertEqual(5);
      expect(Number(result.outputs.totalVolume.toFixed(3))).assertEqual(523.599);
      expect(Number(result.outputs.liquidVolume.toFixed(3))).assertEqual(261.799);
      expect(Number(result.outputs.emptyVolume.toFixed(3))).assertEqual(261.799);
      expect(Number((result.outputs.fillRatio * 100).toFixed(1))).assertEqual(50);
      expect(Number((result.outputs.inventoryMass / 1000).toFixed(3))).assertEqual(209.44);
      expect(Number(result.outputs.surfaceArea.toFixed(2))).assertEqual(314.16);
      expect(Number(result.outputs.wettedSurfaceArea.toFixed(2))).assertEqual(157.08);
      expect(Number(result.outputs.drySurfaceArea.toFixed(2))).assertEqual(157.08);
    });

    it('calculates empty and full boundaries', 0, () => {
      const emptyInput: SphericalTankInput = {
        diameter: 10,
        liquidHeight: 0,
        density: 800
      };
      const fullInput: SphericalTankInput = {
        diameter: 10,
        liquidHeight: 10,
        density: 800
      };
      const emptyResult = calculate(emptyInput);
      const fullResult = calculate(fullInput);
      expect(Number(emptyResult.outputs.liquidVolume.toFixed(3))).assertEqual(0);
      expect(Number(fullResult.outputs.liquidVolume.toFixed(3))).assertEqual(523.599);
      expect(Number((fullResult.outputs.fillRatio * 100).toFixed(1))).assertEqual(100);
      expect(emptyResult.outputs.wettedSurfaceArea).assertEqual(0);
      expect(Number(emptyResult.outputs.drySurfaceArea.toFixed(2))).assertEqual(314.16);
      expect(Number(fullResult.outputs.wettedSurfaceArea.toFixed(2))).assertEqual(314.16);
      expect(fullResult.outputs.drySurfaceArea).assertEqual(0);
    });

    it('preserves complementary volume and inner-area relationships', 0, () => {
      const lowInput: SphericalTankInput = {
        diameter: 10,
        liquidHeight: 2.5,
        density: 800
      };
      const highInput: SphericalTankInput = {
        diameter: 10,
        liquidHeight: 7.5,
        density: 800
      };
      const low = calculate(lowInput);
      const high = calculate(highInput);
      expect(Number((low.outputs.liquidVolume + high.outputs.liquidVolume).toFixed(6)))
        .assertEqual(Number(low.outputs.totalVolume.toFixed(6)));
      expect(Number((low.outputs.wettedSurfaceArea + high.outputs.wettedSurfaceArea).toFixed(6)))
        .assertEqual(Number(low.outputs.surfaceArea.toFixed(6)));
      expect(Number(low.outputs.wettedSurfaceArea.toFixed(6)))
        .assertEqual(Number(high.outputs.drySurfaceArea.toFixed(6)));
    });

    it('warns for high fill ratio', 0, () => {
      const input: SphericalTankInput = {
        diameter: 10,
        liquidHeight: 9.5,
        density: 800
      };
      const result = calculate(input);
      expect(result.warnings.find((warning) => warning.code === 'HIGH_LEVEL') !== undefined).assertTrue();
    });

    it('warns for low fill ratio', 0, () => {
      const input: SphericalTankInput = {
        diameter: 10,
        liquidHeight: 0.5,
        density: 800
      };
      const result = calculate(input);
      expect(result.warnings.find((warning) => warning.code === 'LOW_LEVEL') !== undefined).assertTrue();
    });

    it('rejects liquid level above tank diameter', 0, () => {
      const input: SphericalTankInput = {
        diameter: 10,
        liquidHeight: 11,
        density: 800
      };
      const validation = validate(input);
      expect(validation.valid).assertFalse();
    });

    it('rejects invalid density', 0, () => {
      const input: SphericalTankInput = {
        diameter: 10,
        liquidHeight: 5,
        density: 0
      };
      const validation = validate(input);
      expect(validation.valid).assertFalse();
    });

    it('rejects non-finite geometry and negative level', 0, () => {
      const input: SphericalTankInput = {
        diameter: Number.NaN,
        liquidHeight: -1,
        density: 800
      };
      const validation = validate(input);
      expect(validation.valid).assertFalse();
      expect(validation.errors.length).assertEqual(2);
    });
  });
}
