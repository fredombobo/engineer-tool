import { describe, expect, it } from '@ohos/hypium';
import { calculate, defaultInput, validate } from '../../../../../main/ets/domain/tools/pump_system_curve/PumpSystemCurve';

export default function pumpSystemCurveTest() {
  describe('pumpSystemCurve', () => {
    it('solves the quadratic pump and system curve intersection', 0, () => {
      const result = calculate(defaultInput());
      expect(Number(result.outputs.pumpCoefficient.toFixed(6))).assertEqual(0.0015);
      expect(Number(result.outputs.systemCoefficient.toFixed(6))).assertEqual(0.0025);
      expect(Number(result.outputs.operatingFlow.toFixed(3))).assertEqual(111.803);
      expect(Number(result.outputs.operatingHead.toFixed(3))).assertEqual(41.25);
      expect(Number(result.outputs.hydraulicPower.toFixed(3))).assertEqual(12.538);
      expect(Number(result.outputs.shaftPower.toFixed(3))).assertEqual(16.717);
    });

    it('returns the shared reference point when both curves meet there', 0, () => {
      const input = defaultInput();
      input.systemHeadAtReference = input.pumpHeadAtReference;
      const result = calculate(input);
      expect(Number(result.outputs.operatingFlow.toFixed(6))).assertEqual(input.referenceFlow);
      expect(Number(result.outputs.operatingHead.toFixed(6))).assertEqual(input.pumpHeadAtReference);
    });

    it('warns when extrapolating far from the reference point', 0, () => {
      const input = defaultInput();
      input.staticHead = 58;
      input.systemHeadAtReference = 59;
      const result = calculate(input);
      expect(result.warnings.find((warning) => warning.code === 'OPERATING_POINT_FAR_FROM_REFERENCE') !== undefined).assertTrue();
      expect(result.warnings.find((warning) => warning.code === 'HIGH_STATIC_HEAD_FRACTION') !== undefined).assertTrue();
    });

    it('keeps density and efficiency in the power chain only', 0, () => {
      const base = calculate(defaultInput());
      const input = defaultInput();
      input.density = 500;
      input.efficiency = 50;
      const changed = calculate(input);
      expect(Number(changed.outputs.operatingFlow.toFixed(6))).assertEqual(Number(base.outputs.operatingFlow.toFixed(6)));
      expect(changed.outputs.hydraulicPower < base.outputs.hydraulicPower).assertTrue();
      expect(changed.warnings.find((warning) => warning.code === 'LOW_ASSUMED_EFFICIENCY') !== undefined).assertTrue();
    });

    it('rejects nonphysical curves and missing positive inputs', 0, () => {
      const invalid = defaultInput();
      invalid.pumpShutoffHead = 0;
      invalid.referenceFlow = 0;
      invalid.pumpHeadAtReference = 70;
      invalid.systemHeadAtReference = 5;
      invalid.density = 0;
      invalid.efficiency = 101;
      const invalidResult = validate(invalid);
      const noPoint = defaultInput();
      noPoint.staticHead = 60;
      const noPointResult = validate(noPoint);
      expect(invalidResult.valid).assertFalse();
      expect(invalidResult.errors.length >= 6).assertTrue();
      expect(noPointResult.errors.find((issue) => issue.code === 'NO_POSITIVE_OPERATING_POINT') !== undefined).assertTrue();
    });
  });
}
