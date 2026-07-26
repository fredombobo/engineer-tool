import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  validate
} from '../../../../../main/ets/domain/tools/standard_dn/StandardDN';
import { StandardDNInput } from '../../../../../main/ets/domain/tools/standard_dn/StandardDNTypes';

export default function standardDNTest() {
  describe('standardDN', () => {
    it('recommends DN50 for a 48.56 mm GB calculated ID', 0, () => {
      const input: StandardDNInput = {
        calculatedId: 48.56,
        flow: 10,
        mediaType: '水',
        standard: 'GB',
        schedule: 'ALL'
      };
      const result = calculate(input);
      const best = result.outputs.bestMatch;
      expect(best ? best.dn : 0).assertEqual(50);
      expect(best ? best.schedule : '').assertEqual('Sch80');
      expect(best ? Number(best.id.toFixed(2)) : 0).assertEqual(49.22);
    });

    it('respects schedule filtering', 0, () => {
      const input: StandardDNInput = {
        calculatedId: 48.56,
        flow: 10,
        mediaType: '水',
        standard: 'GB',
        schedule: 'Sch40'
      };
      const result = calculate(input);
      const best = result.outputs.bestMatch;
      expect(best ? best.dn : 0).assertEqual(50);
      expect(best ? best.schedule : '').assertEqual('Sch40');
      expect(best ? Number(best.id.toFixed(2)) : 0).assertEqual(52.48);
    });

    it('warns when the selected standard size causes excessive velocity', 0, () => {
      const input: StandardDNInput = {
        calculatedId: 48.56,
        flow: 100,
        mediaType: '水',
        standard: 'GB',
        schedule: 'Sch40'
      };
      const result = calculate(input);
      expect(result.warnings.find((warning) => warning.code === 'VELOCITY_OUT_OF_RANGE') !== undefined).assertTrue();
    });

    it('warns when the next standard size has more than twenty percent ID margin', 0, () => {
      const input: StandardDNInput = {
        calculatedId: 11,
        standard: 'GB',
        schedule: 'Sch40'
      };
      const result = calculate(input);
      expect(result.warnings.find((warning) => warning.code === 'HIGH_ID_MARGIN') !== undefined).assertTrue();
    });

    it('reports no match for oversized calculated ID', 0, () => {
      const input: StandardDNInput = {
        calculatedId: 900,
        standard: 'GB',
        schedule: 'ALL'
      };
      const result = calculate(input);
      expect(result.outputs.bestMatch === undefined).assertTrue();
      expect(result.warnings.length > 0).assertTrue();
    });

    it('rejects invalid calculated ID', 0, () => {
      const input: StandardDNInput = {
        calculatedId: 0,
        standard: 'GB',
        schedule: 'ALL'
      };
      const validation = validate(input);
      expect(validation.valid).assertFalse();
    });

    it('rejects non-positive optional flow when it is supplied', 0, () => {
      const input: StandardDNInput = {
        calculatedId: 48.56,
        flow: -1,
        standard: 'GB',
        schedule: 'ALL'
      };
      expect(validate(input).valid).assertFalse();
    });
  });
}
