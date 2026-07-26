import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  validate
} from '../../../../../main/ets/domain/tools/media_property_query/MediaPropertyQuery';
import { MediaPropertyInput } from '../../../../../main/ets/domain/tools/media_property_query/MediaPropertyTypes';

export default function mediaPropertyQueryTest() {
  describe('mediaPropertyQuery', () => {
    it('looks up water density at 20 degC', 0, () => {
      const input: MediaPropertyInput = {
        mediaId: 'water',
        temperature: 20,
        property: 'density'
      };
      const result = calculate(input);
      expect(Number(result.outputs.value.toFixed(1))).assertEqual(998.2);
      expect(result.outputs.unit).assertEqual('kg/m3');
    });

    it('interpolates water density at 22.5 degC', 0, () => {
      const input: MediaPropertyInput = {
        mediaId: 'water',
        temperature: 22.5,
        property: 'density'
      };
      const result = calculate(input);
      expect(Number(result.outputs.value.toFixed(1))).assertEqual(997.6);
    });

    it('looks up NaCl solution review point', 0, () => {
      const input: MediaPropertyInput = {
        mediaId: 'nacl_solution',
        temperature: 20,
        concentration: 300,
        property: 'viscosity'
      };
      const result = calculate(input);
      expect(Number(result.outputs.value.toFixed(2))).assertEqual(1.76);
    });

    it('looks up NaOH solution review point', 0, () => {
      const input: MediaPropertyInput = {
        mediaId: 'naoh_solution',
        temperature: 20,
        concentration: 32,
        property: 'density'
      };
      const result = calculate(input);
      expect(result.outputs.value).assertEqual(1342);
      expect(result.warnings.length > 0).assertTrue();
    });

    it('looks up hydrochloric acid review point', 0, () => {
      const input: MediaPropertyInput = {
        mediaId: 'hydrochloric_acid',
        temperature: 20,
        concentration: 31,
        property: 'viscosity'
      };
      const result = calculate(input);
      expect(Number(result.outputs.value.toFixed(2))).assertEqual(2.18);
    });

    it('looks up gas data at 1 atm and warns about pressure basis', 0, () => {
      const input: MediaPropertyInput = {
        mediaId: 'chlorine',
        temperature: 20,
        property: 'density'
      };
      const result = calculate(input);
      expect(Number(result.outputs.value.toFixed(3))).assertEqual(2.988);
      expect(result.warnings.find((warning) => warning.code === 'PRESSURE_BASIS') !== undefined).assertTrue();
    });

    it('looks up saturated steam density at 100 degC', 0, () => {
      const input: MediaPropertyInput = {
        mediaId: 'steam',
        temperature: 100,
        property: 'density'
      };
      const result = calculate(input);
      expect(Number(result.outputs.value.toFixed(4))).assertEqual(0.5977);
    });

    it('requires concentration for solution media', 0, () => {
      const input: MediaPropertyInput = {
        mediaId: 'sulfuric_acid',
        temperature: 20,
        property: 'density'
      };
      const validation = validate(input);
      expect(validation.valid).assertFalse();
    });

    it('interpolates a two-dimensional solution grid without substituting a nearest point', 0, () => {
      const input: MediaPropertyInput = {
        mediaId: 'naoh_solution',
        temperature: 25,
        concentration: 28,
        property: 'density'
      };
      const result = calculate(input);
      expect(Number(result.outputs.value.toFixed(1))).assertEqual(1300);
      expect(result.outputs.interpolationMode).assertEqual('二维双线性插值');
    });

    it('rejects unsupported property for saturated steam', 0, () => {
      const input: MediaPropertyInput = {
        mediaId: 'steam',
        temperature: 100,
        property: 'viscosity'
      };
      const validation = validate(input);
      expect(validation.valid).assertFalse();
    });
  });
}
