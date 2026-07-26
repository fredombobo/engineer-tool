import { describe, expect, it } from '@ohos/hypium';
import { calculate, validate } from '../../../../../main/ets/domain/tools/horizontal_tank/HorizontalTank';
import { HorizontalTankHeadType, HorizontalTankInput } from '../../../../../main/ets/domain/tools/horizontal_tank/HorizontalTankTypes';

export default function horizontalTankTest() {
  describe('horizontalTank', () => {
    it('calculates half-full 2 to 1 ellipsoidal-head volume', 0, () => {
      const input: HorizontalTankInput = {
        diameter: 2000, cylinderLength: 5000, liquidHeight: 1000,
        headType: 'ellipsoidal', density: 1000
      };
      const result = calculate(input);
      expect(Number(result.outputs.cylinderVolume.toFixed(3))).assertEqual(7.854);
      expect(Number(result.outputs.singleHeadVolume.toFixed(3))).assertEqual(0.524);
      expect(Number(result.outputs.liquidVolume.toFixed(3))).assertEqual(8.901);
      expect(Number(result.outputs.totalVolume.toFixed(3))).assertEqual(17.802);
      expect(Number((result.outputs.fillRatio * 100).toFixed(1))).assertEqual(50);
      expect(result.outputs.sourceStatus).assertEqual('verified');
    });

    it('uses analytic half-ellipsoid integration at quarter diameter', 0, () => {
      const input: HorizontalTankInput = {
        diameter: 2000, cylinderLength: 5000, liquidHeight: 500,
        headType: 'ellipsoidal', density: 1000
      };
      const result = calculate(input);
      expect(Number(result.outputs.cylinderSegmentArea.toFixed(6))).assertEqual(0.614185);
      expect(Number(result.outputs.singleHeadVolume.toFixed(6))).assertEqual(0.163625);
      expect(Number(result.outputs.liquidVolume.toFixed(6))).assertEqual(3.398173);
      expect(Number((result.outputs.fillRatio * 100).toFixed(3))).assertEqual(19.088);
    });

    it('preserves complementary liquid volumes for ellipsoidal heads', 0, () => {
      const low: HorizontalTankInput = {
        diameter: 2000, cylinderLength: 5000, liquidHeight: 500,
        headType: 'ellipsoidal', density: 1000
      };
      const high: HorizontalTankInput = {
        diameter: 2000, cylinderLength: 5000, liquidHeight: 1500,
        headType: 'ellipsoidal', density: 1000
      };
      const lowResult = calculate(low);
      const highResult = calculate(high);
      expect(Number((lowResult.outputs.liquidVolume + highResult.outputs.liquidVolume).toFixed(6)))
        .assertEqual(Number(lowResult.outputs.totalVolume.toFixed(6)));
    });

    it('keeps dished heads explicitly approximate and source-partial', 0, () => {
      const input: HorizontalTankInput = {
        diameter: 2000, cylinderLength: 5000, liquidHeight: 1000,
        headType: 'dished', density: 1000
      };
      const result = calculate(input);
      expect(Number(result.outputs.singleHeadVolume.toFixed(3))).assertEqual(0.576);
      expect(Number(result.outputs.totalVolume.toFixed(3))).assertEqual(18.012);
      expect(result.outputs.sourceStatus).assertEqual('partial');
      expect(result.warnings.some((warning) => warning.code === 'DISHED_HEAD_APPROXIMATION')).assertTrue();
    });

    it('calculates no-head cylinder and empty/full boundaries', 0, () => {
      const half: HorizontalTankInput = {
        diameter: 2000, cylinderLength: 5000, liquidHeight: 1000,
        headType: 'none', density: 1000
      };
      const empty: HorizontalTankInput = {
        diameter: 2000, cylinderLength: 5000, liquidHeight: 0,
        headType: 'ellipsoidal', density: 1000
      };
      const full: HorizontalTankInput = {
        diameter: 2000, cylinderLength: 5000, liquidHeight: 2000,
        headType: 'ellipsoidal', density: 1000
      };
      const halfResult = calculate(half);
      const emptyResult = calculate(empty);
      const fullResult = calculate(full);
      expect(Number(halfResult.outputs.liquidVolume.toFixed(3))).assertEqual(7.854);
      expect(Number(halfResult.outputs.totalVolume.toFixed(3))).assertEqual(15.708);
      expect(emptyResult.outputs.liquidVolume).assertEqual(0);
      expect(fullResult.outputs.freeboardVolume).assertEqual(0);
      expect(fullResult.outputs.fillRatio).assertEqual(1);
    });

    it('rejects level above diameter, invalid density, and unsupported head type', 0, () => {
      const input: HorizontalTankInput = {
        diameter: 2000, cylinderLength: 5000, liquidHeight: 2200,
        headType: 'bad' as HorizontalTankHeadType, density: 0
      };
      const validation = validate(input);
      expect(validation.valid).assertFalse();
      expect(validation.errors.some((issue) => issue.code === 'LEVEL_ABOVE_TANK')).assertTrue();
      expect(validation.errors.some((issue) => issue.code === 'INVALID_HEAD_TYPE')).assertTrue();
      expect(validation.errors.some((issue) => issue.code === 'INVALID_DENSITY')).assertTrue();
    });
  });
}
