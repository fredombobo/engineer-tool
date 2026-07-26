import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  format,
  validate
} from '../../../../../main/ets/domain/tools/ht_coefficient_lookup/HtCoefficientLookup';
import { HtCoefficientLookupInput } from '../../../../../main/ets/domain/tools/ht_coefficient_lookup/HtCoefficientLookupTypes';

export default function htCoefficientLookupTest() {
  describe('htCoefficientLookup', () => {
    it('looks up water-water overall heat-transfer coefficient range', 0, () => {
      const input: HtCoefficientLookupInput = {
        rangeId: 'water_water'
      };
      const result = calculate(input);
      expect(result.outputs.rangeName).assertEqual('水-水');
      expect(Number(result.outputs.minCoefficient.toFixed(3))).assertEqual(800);
      expect(Number(result.outputs.maxCoefficient.toFixed(3))).assertEqual(1700);
      expect(Number(result.outputs.typicalCoefficient.toFixed(3))).assertEqual(1200);
      expect(result.outputs.sourceStatus).assertEqual('partial');
      expect(result.warnings.find((warning) => warning.code === 'REFERENCE_RANGE_ONLY') !== undefined).assertTrue();
    });

    it('looks up steam-water condensing reference range', 0, () => {
      const result = calculate({
        rangeId: 'steam_water'
      });
      expect(result.outputs.rangeName).assertEqual('蒸汽-水');
      expect(result.outputs.typicalCoefficient).assertEqual(2000);
      expect(result.warnings.find((warning) => warning.code === 'CONDENSING_ASSUMPTION') !== undefined).assertTrue();
    });

    it('warns about gas-side limiting heat transfer', 0, () => {
      const result = calculate({
        rangeId: 'water_air_finned'
      });
      expect(result.outputs.typicalCoefficient).assertEqual(50);
      expect(result.warnings.find((warning) => warning.code === 'GAS_SIDE_LIMITING') !== undefined).assertTrue();
    });

    it('formats primary and source fields', 0, () => {
      const formatted = format(calculate({
        rangeId: 'gas_gas'
      }));
      expect(formatted.primary.value).assertEqual('20');
      expect(formatted.primary.unit).assertEqual('W/(m2*K)');
      expect(formatted.source.indexOf('status=partial') >= 0).assertTrue();
    });

    it('rejects missing or unknown range id', 0, () => {
      const missing = validate({
        rangeId: ''
      });
      const unknown = validate({
        rangeId: 'unknown'
      });
      expect(missing.valid).assertFalse();
      expect(missing.errors.find((issue) => issue.code === 'MISSING_RANGE') !== undefined).assertTrue();
      expect(unknown.valid).assertFalse();
      expect(unknown.errors.find((issue) => issue.code === 'UNKNOWN_RANGE') !== undefined).assertTrue();
    });
  });
}
