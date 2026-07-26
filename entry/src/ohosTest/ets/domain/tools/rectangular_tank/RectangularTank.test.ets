import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  validate
} from '../../../../../main/ets/domain/tools/rectangular_tank/RectangularTank';
import { RectangularTankInput } from '../../../../../main/ets/domain/tools/rectangular_tank/RectangularTankTypes';

export default function rectangularTankTest() {
  describe('rectangularTank', () => {
    it('calculates rectangular tank volume and inventory', 0, () => {
      const input: RectangularTankInput = {
        length: 5,
        width: 3,
        totalHeight: 4,
        liquidHeight: 2,
        density: 1000
      };
      const result = calculate(input);
      expect(Number(result.outputs.baseArea.toFixed(3))).assertEqual(15);
      expect(Number(result.outputs.totalVolume.toFixed(3))).assertEqual(60);
      expect(Number(result.outputs.liquidVolume.toFixed(3))).assertEqual(30);
      expect(Number(result.outputs.emptyVolume.toFixed(3))).assertEqual(30);
      expect(Number(result.outputs.freeboardHeight.toFixed(3))).assertEqual(2);
      expect(Number((result.outputs.fillRatio * 100).toFixed(1))).assertEqual(50);
      expect(Number((result.outputs.inventoryMass / 1000).toFixed(3))).assertEqual(30);
    });

    it('calculates empty and full boundaries', 0, () => {
      const emptyInput: RectangularTankInput = {
        length: 5,
        width: 3,
        totalHeight: 4,
        liquidHeight: 0,
        density: 1000
      };
      const fullInput: RectangularTankInput = {
        length: 5,
        width: 3,
        totalHeight: 4,
        liquidHeight: 4,
        density: 1000
      };
      const emptyResult = calculate(emptyInput);
      const fullResult = calculate(fullInput);
      expect(Number(emptyResult.outputs.liquidVolume.toFixed(3))).assertEqual(0);
      expect(Number(fullResult.outputs.liquidVolume.toFixed(3))).assertEqual(60);
      expect(Number((fullResult.outputs.fillRatio * 100).toFixed(1))).assertEqual(100);
      expect(emptyResult.outputs.freeboardHeight).assertEqual(4);
      expect(fullResult.outputs.freeboardHeight).assertEqual(0);
    });

    it('keeps exact 10 and 90 percent warning boundaries inclusive', 0, () => {
      const atLow: RectangularTankInput = {
        length: 5, width: 3, totalHeight: 4, liquidHeight: 0.4, density: 1000
      };
      const belowLow: RectangularTankInput = {
        length: 5, width: 3, totalHeight: 4, liquidHeight: 0.39, density: 1000
      };
      const atHigh: RectangularTankInput = {
        length: 5, width: 3, totalHeight: 4, liquidHeight: 3.6, density: 1000
      };
      const aboveHigh: RectangularTankInput = {
        length: 5, width: 3, totalHeight: 4, liquidHeight: 3.61, density: 1000
      };
      expect(calculate(atLow).warnings.some((warning) => warning.code === 'LOW_LEVEL')).assertFalse();
      expect(calculate(belowLow).warnings.some((warning) => warning.code === 'LOW_LEVEL')).assertTrue();
      expect(calculate(atHigh).warnings.some((warning) => warning.code === 'HIGH_LEVEL')).assertFalse();
      expect(calculate(aboveHigh).warnings.some((warning) => warning.code === 'HIGH_LEVEL')).assertTrue();
    });

    it('warns for high fill ratio', 0, () => {
      const input: RectangularTankInput = {
        length: 5,
        width: 3,
        totalHeight: 4,
        liquidHeight: 3.8,
        density: 1000
      };
      const result = calculate(input);
      expect(result.warnings.find((warning) => warning.code === 'HIGH_LEVEL') !== undefined).assertTrue();
    });

    it('warns for low fill ratio', 0, () => {
      const input: RectangularTankInput = {
        length: 5,
        width: 3,
        totalHeight: 4,
        liquidHeight: 0.2,
        density: 1000
      };
      const result = calculate(input);
      expect(result.warnings.find((warning) => warning.code === 'LOW_LEVEL') !== undefined).assertTrue();
    });

    it('rejects liquid level above total height', 0, () => {
      const input: RectangularTankInput = {
        length: 5,
        width: 3,
        totalHeight: 4,
        liquidHeight: 5,
        density: 1000
      };
      const validation = validate(input);
      expect(validation.valid).assertFalse();
    });

    it('rejects invalid dimensions and density', 0, () => {
      const input: RectangularTankInput = {
        length: 0,
        width: 3,
        totalHeight: 4,
        liquidHeight: 2,
        density: 0
      };
      const validation = validate(input);
      expect(validation.valid).assertFalse();
      expect(validation.errors.length > 1).assertTrue();
    });
  });
}
