import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  getConditionOptions,
  getMediaOptions,
  validate
} from '../../../../../main/ets/domain/tools/velocity_reference/VelocityReference';
import { VelocityReferenceInput } from '../../../../../main/ets/domain/tools/velocity_reference/VelocityReferenceTypes';

export default function velocityReferenceTest() {
  describe('velocityReference', () => {
    it('returns all 18 velocity references by default', 0, () => {
      const input: VelocityReferenceInput = {
        mediaType: '全部',
        condition: '全部'
      };
      const result = calculate(input);
      expect(result.outputs.total).assertEqual(18);
    });

    it('filters water references', 0, () => {
      const input: VelocityReferenceInput = {
        mediaType: '水',
        condition: '全部'
      };
      const result = calculate(input);
      expect(result.outputs.total).assertEqual(5);
    });

    it('filters single condition references', 0, () => {
      const input: VelocityReferenceInput = {
        mediaType: '全部',
        condition: 'DN≤50'
      };
      const result = calculate(input);
      expect(result.outputs.total).assertEqual(2);
    });

    it('exposes selector options', 0, () => {
      expect(getMediaOptions().includes('水')).assertTrue();
      expect(getConditionOptions().includes('所有')).assertTrue();
    });

    it('rejects an unknown selector value', 0, () => {
      const input: VelocityReferenceInput = {
        mediaType: 'unknown',
        condition: '全部'
      };
      expect(validate(input).valid).assertFalse();
    });

    it('warns when valid filters have no combined match', 0, () => {
      const input: VelocityReferenceInput = {
        mediaType: '油品',
        condition: 'DN≤50'
      };
      const result = calculate(input);
      expect(result.outputs.total).assertEqual(0);
      expect(result.warnings.find((warning) => warning.code === 'NO_MATCH') !== undefined).assertTrue();
    });
  });
}
