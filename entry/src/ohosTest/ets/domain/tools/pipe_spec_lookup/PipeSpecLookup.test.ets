import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  validate
} from '../../../../../main/ets/domain/tools/pipe_spec_lookup/PipeSpecLookup';
import { PipeSpecLookupInput } from '../../../../../main/ets/domain/tools/pipe_spec_lookup/PipeSpecLookupTypes';

export default function pipeSpecLookupTest() {
  describe('pipeSpecLookup', () => {
    it('finds all GB DN50 records', 0, () => {
      const input: PipeSpecLookupInput = {
        standard: 'GB',
        searchType: 'dn',
        searchValue: '50',
        schedule: 'ALL'
      };
      const result = calculate(input);
      expect(result.outputs.count).assertEqual(3);
      const sch40 = result.outputs.records.find((record) => record.schedule === 'Sch40');
      expect(sch40 ? Number(sch40.od.toFixed(2)) : 0).assertEqual(60.3);
      expect(sch40 ? Number(sch40.wallThickness.toFixed(2)) : 0).assertEqual(3.91);
      expect(sch40 ? Number(sch40.id.toFixed(2)) : 0).assertEqual(52.48);
    });

    it('finds ASME NPS 2 inch Sch40', 0, () => {
      const input: PipeSpecLookupInput = {
        standard: 'ASME',
        searchType: 'nps',
        searchValue: '2',
        schedule: 'Sch40'
      };
      const result = calculate(input);
      expect(result.outputs.count).assertEqual(1);
      const record = result.outputs.records[0];
      expect(record.dn).assertEqual(50);
      expect(Number(record.od.toFixed(2))).assertEqual(60.33);
      expect(Number(record.wallThickness.toFixed(2))).assertEqual(3.91);
    });

    it('normalizes a common NPS inch input before lookup', 0, () => {
      const input: PipeSpecLookupInput = {
        standard: 'ASME',
        searchType: 'nps',
        searchValue: 'nPs 2 inch',
        schedule: 'Sch40'
      };
      const result = calculate(input);
      expect(result.outputs.count).assertEqual(1);
      expect(result.outputs.records[0].nps).assertEqual('2"');
    });

    it('normalizes a fractional NPS input before lookup', 0, () => {
      const input: PipeSpecLookupInput = {
        standard: 'GB',
        searchType: 'nps',
        searchValue: 'NPS 1 1/2 in',
        schedule: 'Sch40'
      };
      const result = calculate(input);
      expect(result.outputs.count).assertEqual(1);
      expect(result.outputs.records[0].dn).assertEqual(40);
    });

    it('finds HG DN100 Sch40', 0, () => {
      const input: PipeSpecLookupInput = {
        standard: 'HG',
        searchType: 'dn',
        searchValue: '100',
        schedule: 'Sch40'
      };
      const result = calculate(input);
      const record = result.outputs.records[0];
      expect(result.outputs.count).assertEqual(1);
      expect(record.od).assertEqual(108);
      expect(record.wallThickness).assertEqual(4);
      expect(record.id).assertEqual(100);
    });

    it('rejects an unsupported schedule', 0, () => {
      const input: PipeSpecLookupInput = {
        standard: 'HG',
        searchType: 'dn',
        searchValue: '100',
        schedule: 'Sch80'
      };
      const validation = validate(input);
      expect(validation.valid).assertFalse();
    });

    it('rejects non-positive and fractional DN values', 0, () => {
      const zeroInput: PipeSpecLookupInput = {
        standard: 'GB',
        searchType: 'dn',
        searchValue: '0',
        schedule: 'ALL'
      };
      const fractionalInput: PipeSpecLookupInput = {
        standard: 'GB',
        searchType: 'dn',
        searchValue: '50.5',
        schedule: 'ALL'
      };
      expect(validate(zeroInput).valid).assertFalse();
      expect(validate(fractionalInput).valid).assertFalse();
    });

    it('warns when no pipe spec matches', 0, () => {
      const input: PipeSpecLookupInput = {
        standard: 'GB',
        searchType: 'dn',
        searchValue: '999',
        schedule: 'ALL'
      };
      const result = calculate(input);
      expect(result.outputs.count).assertEqual(0);
      expect(result.warnings.length > 0).assertTrue();
    });
  });
}
