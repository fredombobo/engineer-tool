import { describe, expect, it } from '@ohos/hypium';
import { calculate, validate } from '../../../../../main/ets/domain/tools/npsh_margin/NpshMargin';
import { NpshMarginInput } from '../../../../../main/ets/domain/tools/npsh_margin/NpshMarginTypes';

export default function npshMarginTest() {
  describe('npshMargin', () => {
    it('calculates the default margin, ratio, and SI screening value', 0, () => {
      const input: NpshMarginInput = {
        npsha: 5, npshr: 3, speed: 2950, flow: 0.05, doubleSuction: false
      };
      const result = calculate(input);
      expect(Number(result.outputs.margin.toFixed(3))).assertEqual(2);
      expect(Number(result.outputs.marginPercent.toFixed(3))).assertEqual(66.667);
      expect(Number(result.outputs.npshaRatio.toFixed(3))).assertEqual(1.667);
      expect(Number(result.outputs.suctionSpecificSpeed.toFixed(3))).assertEqual(289.378);
      expect(result.outputs.absoluteMarginMet).assertTrue();
      expect(result.outputs.ratioMarginMet).assertTrue();
      expect(result.outputs.safe).assertTrue();
      expect(result.warnings.some((warning) => warning.code === 'HIGH_SUCTION_SPECIFIC_SPEED')).assertTrue();
    });

    it('uses half flow only for double-suction specific-speed screening', 0, () => {
      const single: NpshMarginInput = {
        npsha: 5, npshr: 3, speed: 2950, flow: 0.05, doubleSuction: false
      };
      const double: NpshMarginInput = {
        npsha: 5, npshr: 3, speed: 2950, flow: 0.05, doubleSuction: true
      };
      const singleResult = calculate(single);
      const doubleResult = calculate(double);
      expect(Number(doubleResult.outputs.effectiveFlow.toFixed(3))).assertEqual(0.025);
      expect(Number(doubleResult.outputs.suctionSpecificSpeed.toFixed(3))).assertEqual(204.621);
      expect(Number((doubleResult.outputs.suctionSpecificSpeed / singleResult.outputs.suctionSpecificSpeed).toFixed(4))).assertEqual(0.7071);
      expect(doubleResult.outputs.margin).assertEqual(singleResult.outputs.margin);
      expect(doubleResult.outputs.safe).assertEqual(singleResult.outputs.safe);
    });

    it('requires both absolute margin and ratio criteria', 0, () => {
      const absoluteOnly: NpshMarginInput = {
        npsha: 11.5, npshr: 10, speed: 1450, flow: 0.01, doubleSuction: false
      };
      const ratioOnly: NpshMarginInput = {
        npsha: 2.8, npshr: 2, speed: 1450, flow: 0.01, doubleSuction: false
      };
      const absoluteOnlyResult = calculate(absoluteOnly);
      const ratioOnlyResult = calculate(ratioOnly);
      expect(absoluteOnlyResult.outputs.absoluteMarginMet).assertTrue();
      expect(absoluteOnlyResult.outputs.ratioMarginMet).assertFalse();
      expect(absoluteOnlyResult.outputs.safe).assertFalse();
      expect(absoluteOnlyResult.warnings.some((warning) => warning.code === 'LOW_NPSH_RATIO')).assertTrue();
      expect(ratioOnlyResult.outputs.absoluteMarginMet).assertFalse();
      expect(ratioOnlyResult.outputs.ratioMarginMet).assertTrue();
      expect(ratioOnlyResult.outputs.safe).assertFalse();
      expect(ratioOnlyResult.warnings.some((warning) => warning.code === 'LOW_ABSOLUTE_NPSH_MARGIN')).assertTrue();
    });

    it('accepts the conservative criteria at their inclusive boundaries', 0, () => {
      const input: NpshMarginInput = {
        npsha: 5.2, npshr: 4, speed: 1450, flow: 0.01, doubleSuction: false
      };
      const result = calculate(input);
      expect(Number(result.outputs.margin.toFixed(3))).assertEqual(1.2);
      expect(Number(result.outputs.npshaRatio.toFixed(3))).assertEqual(1.3);
      expect(result.outputs.absoluteMarginMet).assertTrue();
      expect(result.outputs.ratioMarginMet).assertTrue();
      expect(result.outputs.safe).assertTrue();
    });

    it('accepts zero NPSHa as an unsafe physical input', 0, () => {
      const input: NpshMarginInput = {
        npsha: 0, npshr: 3, speed: 1450, flow: 0.01, doubleSuction: false
      };
      expect(validate(input).valid).assertTrue();
      const result = calculate(input);
      expect(result.outputs.margin).assertEqual(-3);
      expect(result.outputs.status).assertEqual('unsafe');
      expect(result.outputs.safe).assertFalse();
      expect(result.warnings.some((warning) => warning.code === 'NPSHA_BELOW_NPSHR')).assertTrue();
    });

    it('keeps the specific-speed threshold explicitly partial', 0, () => {
      const input: NpshMarginInput = {
        npsha: 5, npshr: 3, speed: 1000, flow: 0.01, doubleSuction: false
      };
      const result = calculate(input);
      expect(result.warnings.some((warning) => warning.code === 'SUCTION_SPECIFIC_SPEED_SOURCE_PARTIAL')).assertTrue();
    });

    it('rejects non-positive NPSHr, speed, flow, and negative NPSHa', 0, () => {
      const input: NpshMarginInput = {
        npsha: -1, npshr: 0, speed: 0, flow: -0.05, doubleSuction: false
      };
      const validation = validate(input);
      expect(validation.valid).assertFalse();
      expect(validation.errors.length).assertEqual(4);
    });
  });
}
