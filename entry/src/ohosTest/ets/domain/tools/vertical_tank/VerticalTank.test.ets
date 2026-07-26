import { describe, expect, it } from '@ohos/hypium';
import { calculate, format, validate } from '../../../../../main/ets/domain/tools/vertical_tank/VerticalTank';
import { VerticalTankInput } from '../../../../../main/ets/domain/tools/vertical_tank/VerticalTankTypes';

export default function verticalTankTest() {
  describe('verticalTank', () => {
    it('calculates cylindrical volume, freeboard, inventory, and explicit active mass', 0, () => {
      const input: VerticalTankInput = {
        diameter: 4, totalHeight: 10, liquidHeight: 6, density: 1000, concentration: 50
      };
      const result = calculate(input);
      expect(Number(result.outputs.crossSectionArea.toFixed(3))).assertEqual(12.566);
      expect(Number(result.outputs.totalVolume.toFixed(3))).assertEqual(125.664);
      expect(Number(result.outputs.liquidVolume.toFixed(3))).assertEqual(75.398);
      expect(Number(result.outputs.freeboardHeight.toFixed(3))).assertEqual(4);
      expect(Number(result.outputs.freeboardVolume.toFixed(3))).assertEqual(50.265);
      expect(Number((result.outputs.fillRatio * 100).toFixed(1))).assertEqual(60);
      expect(Number((result.outputs.inventoryMass / 1000).toFixed(3))).assertEqual(75.398);
      expect(Number(((result.outputs.activeMass as number) / 1000).toFixed(3))).assertEqual(37.699);
    });

    it('does not invent active mass when concentration is omitted', 0, () => {
      const input: VerticalTankInput = {
        diameter: 2, totalHeight: 5, liquidHeight: 1, density: 800
      };
      const result = calculate(input);
      const formatted = format(result);
      expect(result.outputs.concentration === undefined).assertTrue();
      expect(result.outputs.activeMass === undefined).assertTrue();
      expect(formatted.secondary.some((item) => item.label === '有效成分' && item.value === '--')).assertTrue();
      expect(result.warnings.some((warning) => warning.code === 'ACTIVE_MASS_NOT_CALCULATED')).assertTrue();
    });

    it('supports empty, full, and zero-concentration boundaries', 0, () => {
      const empty: VerticalTankInput = {
        diameter: 2, totalHeight: 5, liquidHeight: 0, density: 1000, concentration: 0
      };
      const full: VerticalTankInput = {
        diameter: 2, totalHeight: 5, liquidHeight: 5, density: 1000, concentration: 100
      };
      const emptyResult = calculate(empty);
      const fullResult = calculate(full);
      expect(emptyResult.outputs.liquidVolume).assertEqual(0);
      expect(emptyResult.outputs.inventoryMass).assertEqual(0);
      expect(emptyResult.outputs.activeMass).assertEqual(0);
      expect(emptyResult.warnings.some((warning) => warning.code === 'ZERO_ACTIVE_COMPONENT')).assertTrue();
      expect(fullResult.outputs.freeboardHeight).assertEqual(0);
      expect(fullResult.outputs.freeboardVolume).assertEqual(0);
      expect(fullResult.outputs.fillRatio).assertEqual(1);
    });

    it('applies high and low warnings outside inclusive 10 and 90 percent boundaries', 0, () => {
      const atLow: VerticalTankInput = {
        diameter: 2, totalHeight: 10, liquidHeight: 1, density: 1000, concentration: 100
      };
      const belowLow: VerticalTankInput = {
        diameter: 2, totalHeight: 10, liquidHeight: 0.99, density: 1000, concentration: 100
      };
      const atHigh: VerticalTankInput = {
        diameter: 2, totalHeight: 10, liquidHeight: 9, density: 1000, concentration: 100
      };
      const aboveHigh: VerticalTankInput = {
        diameter: 2, totalHeight: 10, liquidHeight: 9.01, density: 1000, concentration: 100
      };
      expect(calculate(atLow).warnings.some((warning) => warning.code === 'LOW_LEVEL')).assertFalse();
      expect(calculate(belowLow).warnings.some((warning) => warning.code === 'LOW_LEVEL')).assertTrue();
      expect(calculate(atHigh).warnings.some((warning) => warning.code === 'HIGH_LEVEL')).assertFalse();
      expect(calculate(aboveHigh).warnings.some((warning) => warning.code === 'HIGH_LEVEL')).assertTrue();
    });

    it('rejects level above straight shell and invalid geometry, density, or concentration', 0, () => {
      const input: VerticalTankInput = {
        diameter: 0, totalHeight: -1, liquidHeight: 6, density: 0, concentration: 120
      };
      const validation = validate(input);
      expect(validation.valid).assertFalse();
      expect(validation.errors.some((issue) => issue.code === 'LEVEL_ABOVE_TANK')).assertTrue();
      expect(validation.errors.length).assertEqual(5);
    });
  });
}
