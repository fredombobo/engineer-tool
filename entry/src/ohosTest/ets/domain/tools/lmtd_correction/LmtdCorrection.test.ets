import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  format,
  validate
} from '../../../../../main/ets/domain/tools/lmtd_correction/LmtdCorrection';
import { LmtdCorrectionInput, LmtdCorrectionType } from '../../../../../main/ets/domain/tools/lmtd_correction/LmtdCorrectionTypes';

export default function lmtdCorrectionTest() {
  describe('lmtdCorrection', () => {
    it('calculates default one-shell correction factor', 0, () => {
      const input: LmtdCorrectionInput = {
        hotInlet: 150,
        hotOutlet: 90,
        coldInlet: 30,
        coldOutlet: 70,
        correctionType: 'shellTube1'
      };
      const result = calculate(input);
      expect(Number(result.outputs.temperatureEffectiveness.toFixed(4))).assertEqual(0.3333);
      expect(Number(result.outputs.heatCapacityRatio.toFixed(4))).assertEqual(1.5);
      expect(Number(result.outputs.correctionFactor.toFixed(4))).assertEqual(0.9105);
      expect(Number(result.outputs.lmtd.toFixed(3))).assertEqual(69.521);
      expect(Number(result.outputs.correctedLmtd.toFixed(3))).assertEqual(63.298);
    });

    it('handles the R equals one shell-tube limit', 0, () => {
      const input: LmtdCorrectionInput = {
        hotInlet: 120,
        hotOutlet: 80,
        coldInlet: 20,
        coldOutlet: 60,
        correctionType: 'shellTube1'
      };
      const result = calculate(input);
      expect(Number(result.outputs.heatCapacityRatio.toFixed(4))).assertEqual(1);
      expect(Number(result.outputs.correctionFactor.toFixed(4))).assertEqual(0.9209);
      expect(Number(result.outputs.lmtd.toFixed(3))).assertEqual(60);
      expect(Number(result.outputs.correctedLmtd.toFixed(3))).assertEqual(55.256);
    });

    it('calculates two-shell-pass approximation from one-shell result', 0, () => {
      const input: LmtdCorrectionInput = {
        hotInlet: 150,
        hotOutlet: 90,
        coldInlet: 30,
        coldOutlet: 70,
        correctionType: 'shellTube2'
      };
      const result = calculate(input);
      expect(Number(result.outputs.correctionFactor.toFixed(4))).assertEqual(0.9542);
      expect(Number(result.outputs.correctedLmtd.toFixed(3))).assertEqual(66.336);
      expect(result.warnings.find((warning) => warning.code === 'SHELL_TUBE_TWO_PASS_APPROXIMATION') !== undefined).assertTrue();
    });

    it('calculates cross-flow approximations with warnings', 0, () => {
      const bothMixed = calculate({
        hotInlet: 150,
        hotOutlet: 90,
        coldInlet: 30,
        coldOutlet: 70,
        correctionType: 'crossFlowBothMixed'
      });
      const oneMixed = calculate({
        hotInlet: 150,
        hotOutlet: 90,
        coldInlet: 30,
        coldOutlet: 70,
        correctionType: 'crossFlowOneMixed'
      });
      expect(Number(bothMixed.outputs.correctionFactor.toFixed(4))).assertEqual(0.9167);
      expect(Number(oneMixed.outputs.correctionFactor.toFixed(4))).assertEqual(0.96);
      expect(bothMixed.warnings.find((warning) => warning.code === 'CROSS_FLOW_APPROXIMATION') !== undefined).assertTrue();
    });

    it('warns when correction factor is low and R is near chart edge', 0, () => {
      const result = calculate({
        hotInlet: 200,
        hotOutlet: 33.5,
        coldInlet: 20,
        coldOutlet: 38,
        correctionType: 'shellTube1'
      });
      expect(Number(result.outputs.correctionFactor.toFixed(4))).assertEqual(0.7464);
      expect(result.warnings.find((warning) => warning.code === 'LOW_CORRECTION_FACTOR') !== undefined).assertTrue();
      expect(result.warnings.find((warning) => warning.code === 'EXTREME_HEAT_CAPACITY_RATIO') !== undefined).assertTrue();
    });

    it('formats the corrected LMTD as primary result', 0, () => {
      const result = calculate({
        hotInlet: 150,
        hotOutlet: 90,
        coldInlet: 30,
        coldOutlet: 70,
        correctionType: 'shellTube1'
      });
      const formatted = format(result);
      expect(formatted.primary.value).assertEqual('63.3');
      expect(formatted.primary.unit).assertEqual('K');
      expect(formatted.secondary.find((item) => item.label === '修正系数 Ft') !== undefined).assertTrue();
    });

    it('rejects invalid temperature profiles and unsupported types', 0, () => {
      const hotNotCooling = validate({
        hotInlet: 90,
        hotOutlet: 100,
        coldInlet: 30,
        coldOutlet: 70,
        correctionType: 'shellTube1'
      });
      const crossed = validate({
        hotInlet: 100,
        hotOutlet: 80,
        coldInlet: 30,
        coldOutlet: 120,
        correctionType: 'shellTube1'
      });
      const unsupported = validate({
        hotInlet: 150,
        hotOutlet: 90,
        coldInlet: 30,
        coldOutlet: 70,
        correctionType: 'bad-type' as LmtdCorrectionType
      });
      expect(hotNotCooling.valid).assertFalse();
      expect(hotNotCooling.errors.find((issue) => issue.code === 'HOT_SIDE_NOT_COOLING') !== undefined).assertTrue();
      expect(crossed.valid).assertFalse();
      expect(crossed.errors.find((issue) => issue.code === 'NON_POSITIVE_COUNTERFLOW_TERMINAL_DIFFERENCE') !== undefined).assertTrue();
      expect(unsupported.valid).assertFalse();
      expect(unsupported.errors.find((issue) => issue.code === 'INVALID_CORRECTION_TYPE') !== undefined).assertTrue();
    });
  });
}
