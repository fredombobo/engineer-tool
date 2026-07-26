import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  validate
} from '../../../../../main/ets/domain/tools/lmtd_calc/LmtdCalc';
import { LmtdCalcInput } from '../../../../../main/ets/domain/tools/lmtd_calc/LmtdCalcTypes';

export default function lmtdCalcTest() {
  describe('lmtdCalc', () => {
    it('calculates default counter-flow LMTD', 0, () => {
      const input: LmtdCalcInput = {
        hotInlet: 150,
        hotOutlet: 90,
        coldInlet: 30,
        coldOutlet: 70,
        flowType: 'counter'
      };
      const result = calculate(input);
      expect(Number(result.outputs.terminalDifference1.toFixed(3))).assertEqual(80);
      expect(Number(result.outputs.terminalDifference2.toFixed(3))).assertEqual(60);
      expect(Number(result.outputs.lmtd.toFixed(3))).assertEqual(69.521);
      expect(Number(result.outputs.arithmeticMean.toFixed(3))).assertEqual(70);
      expect(Number(result.outputs.amtdErrorPercent.toFixed(3))).assertEqual(0.689);
      expect(result.warnings.find((warning) => warning.code === 'AMTD_APPROXIMATION_SMALL') !== undefined).assertTrue();
    });

    it('calculates parallel-flow LMTD and warns about AMTD error', 0, () => {
      const input: LmtdCalcInput = {
        hotInlet: 150,
        hotOutlet: 90,
        coldInlet: 30,
        coldOutlet: 70,
        flowType: 'parallel'
      };
      const result = calculate(input);
      expect(Number(result.outputs.terminalDifference1.toFixed(3))).assertEqual(120);
      expect(Number(result.outputs.terminalDifference2.toFixed(3))).assertEqual(20);
      expect(Number(result.outputs.lmtd.toFixed(3))).assertEqual(55.811);
      expect(Number(result.outputs.terminalRatio.toFixed(3))).assertEqual(6);
      expect(result.warnings.find((warning) => warning.code === 'AMTD_APPROXIMATION_ERROR') !== undefined).assertTrue();
      expect(result.warnings.find((warning) => warning.code === 'PARALLEL_FLOW_SELECTED') !== undefined).assertTrue();
    });

    it('uses arithmetic limit when terminal differences are equal', 0, () => {
      const input: LmtdCalcInput = {
        hotInlet: 120,
        hotOutlet: 80,
        coldInlet: 20,
        coldOutlet: 60,
        flowType: 'counter'
      };
      const result = calculate(input);
      expect(Number(result.outputs.lmtd.toFixed(3))).assertEqual(60);
      expect(result.outputs.usedArithmeticLimit).assertTrue();
      expect(Number(result.outputs.amtdErrorPercent.toFixed(3))).assertEqual(0);
    });

    it('uses arithmetic limit when terminal differences are nearly equal', 0, () => {
      const input: LmtdCalcInput = {
        hotInlet: 120,
        hotOutlet: 80,
        coldInlet: 19.995,
        coldOutlet: 60,
        flowType: 'counter'
      };
      const result = calculate(input);
      expect(result.outputs.usedArithmeticLimit).assertTrue();
      expect(Number(result.outputs.lmtd.toFixed(3))).assertEqual(60.002);
      expect(Number(result.outputs.amtdErrorPercent.toFixed(3))).assertEqual(0);
    });

    it('warns about small terminal difference', 0, () => {
      const input: LmtdCalcInput = {
        hotInlet: 100,
        hotOutlet: 70,
        coldInlet: 66,
        coldOutlet: 90,
        flowType: 'counter'
      };
      const result = calculate(input);
      expect(Number(result.outputs.terminalDifference2.toFixed(3))).assertEqual(4);
      expect(result.warnings.find((warning) => warning.code === 'SMALL_TERMINAL_DIFFERENCE') !== undefined).assertTrue();
    });

    it('rejects invalid temperature profiles', 0, () => {
      const hotNotCooling = validate({
        hotInlet: 90,
        hotOutlet: 100,
        coldInlet: 30,
        coldOutlet: 70,
        flowType: 'counter'
      });
      const coldNotHeating = validate({
        hotInlet: 150,
        hotOutlet: 90,
        coldInlet: 70,
        coldOutlet: 30,
        flowType: 'counter'
      });
      const crossed = validate({
        hotInlet: 100,
        hotOutlet: 80,
        coldInlet: 30,
        coldOutlet: 120,
        flowType: 'counter'
      });
      expect(hotNotCooling.valid).assertFalse();
      expect(hotNotCooling.errors.find((issue) => issue.code === 'HOT_SIDE_NOT_COOLING') !== undefined).assertTrue();
      expect(coldNotHeating.valid).assertFalse();
      expect(crossed.valid).assertFalse();
      expect(crossed.errors.find((issue) => issue.code === 'NON_POSITIVE_TERMINAL_DIFFERENCE') !== undefined).assertTrue();
    });
  });
}
