import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  validate
} from '../../../../../main/ets/domain/tools/control_valve_cv/ControlValveCv';
import { ControlValveCvInput } from '../../../../../main/ets/domain/tools/control_valve_cv/ControlValveCvTypes';

export default function controlValveCvTest() {
  describe('controlValveCv', () => {
    it('calculates liquid Cv with reviewed SI factor 11.56', 0, () => {
      const input: ControlValveCvInput = {
        phase: 'liquid',
        flow: 10000,
        p1: 600,
        p2: 500,
        t1: 293.15,
        sg: 1,
        pv: 2.34,
        pc: 22064,
        fl: 0.9,
        mediumId: 'water_20c'
      };
      const result = calculate(input);
      expect(Number(result.outputs.cv.toFixed(3))).assertEqual(11.56);
      expect(Number(result.outputs.deltaP.toFixed(1))).assertEqual(100);
      expect(result.outputs.isChoked).assertFalse();
    });

    it('calculates gas Cv with N6 equals 2.73', 0, () => {
      const input: ControlValveCvInput = {
        phase: 'gas',
        flow: 100,
        p1: 500,
        p2: 450,
        t1: 300,
        mw: 29,
        k: 1.4,
        xT: 0.72,
        mediumId: 'air_20c'
      };
      const result = calculate(input);
      expect(Number(result.outputs.upstreamDensity.toFixed(3))).assertEqual(5.813);
      expect(Number(result.outputs.yExpansion.toFixed(4))).assertEqual(0.9537);
      expect(Number(result.outputs.cv.toFixed(3))).assertEqual(2.253);
    });

    it('detects gas choked flow and applies critical pressure ratio', 0, () => {
      const input: ControlValveCvInput = {
        phase: 'gas',
        flow: 100,
        p1: 500,
        p2: 100,
        t1: 300,
        mw: 29,
        k: 1.4,
        xT: 0.72,
        mediumId: 'air_20c'
      };
      const result = calculate(input);
      expect(result.outputs.isChoked).assertTrue();
      expect(Number(result.outputs.xCalc.toFixed(3))).assertEqual(0.72);
      expect(Number(result.outputs.yExpansion.toFixed(3))).assertEqual(0.667);
      expect(result.warnings.find((warning) => warning.code === 'CHOKED_FLOW') !== undefined).assertTrue();
    });

    it('calculates steam Cv using compressible branch', 0, () => {
      const input: ControlValveCvInput = {
        phase: 'steam',
        flow: 1000,
        p1: 1000,
        p2: 800,
        t1: 453.15,
        mw: 18.015,
        k: 1.33,
        superheat: 0,
        xT: 0.70,
        mediumId: 'saturated_steam'
      };
      const result = calculate(input);
      expect(Number(result.outputs.upstreamDensity.toFixed(3))).assertEqual(4.782);
      expect(Number(result.outputs.yExpansion.toFixed(4))).assertEqual(0.8997);
      expect(Number(result.outputs.cv.toFixed(3))).assertEqual(13.165);
      expect(result.warnings.find((warning) => warning.code === 'STEAM_DENSITY_APPROXIMATION') !== undefined).assertTrue();
    });

    it('uses the entered FL for liquid choked-flow sizing', 0, () => {
      const base: ControlValveCvInput = {
        phase: 'liquid', flow: 10000, p1: 600, p2: 0, t1: 293.15,
        sg: 1, pv: 2.34, pc: 22064, fl: 0.9
      };
      const lowFl: ControlValveCvInput = {
        phase: 'liquid', flow: 10000, p1: 600, p2: 0, t1: 293.15,
        sg: 1, pv: 2.34, pc: 22064, fl: 0.5
      };
      const normal = calculate(base);
      const restrictive = calculate(lowFl);
      expect(normal.outputs.isChoked).assertTrue();
      expect(restrictive.outputs.isChoked).assertTrue();
      expect(Number(normal.outputs.fl.toFixed(1))).assertEqual(0.9);
      expect(restrictive.outputs.cv > normal.outputs.cv).assertTrue();
    });

    it('uses the entered xT for compressible choked-flow sizing', 0, () => {
      const highXt: ControlValveCvInput = {
        phase: 'gas', flow: 100, p1: 500, p2: 100, t1: 300,
        mw: 29, k: 1.4, xT: 0.72
      };
      const lowXt: ControlValveCvInput = {
        phase: 'gas', flow: 100, p1: 500, p2: 100, t1: 300,
        mw: 29, k: 1.4, xT: 0.5
      };
      const high = calculate(highXt);
      const low = calculate(lowXt);
      expect(Number(high.outputs.xCalc.toFixed(2))).assertEqual(0.72);
      expect(Number(low.outputs.xCalc.toFixed(2))).assertEqual(0.5);
      expect(low.outputs.cv > high.outputs.cv).assertTrue();
    });

    it('separates edited custom properties from hazardous presets', 0, () => {
      const presetResult = calculate({
        phase: 'gas', flow: 100, p1: 500, p2: 450, t1: 293.15,
        mw: 70.9, k: 1.33, xT: 0.72, mediumId: 'chlorine_20c'
      });
      const customResult = calculate({
        phase: 'gas', flow: 100, p1: 500, p2: 450, t1: 293.15,
        mw: 70.9, k: 1.33, xT: 0.72
      });
      expect(presetResult.warnings.find((warning) => warning.code === 'HAZARDOUS_MEDIUM') !== undefined).assertTrue();
      expect(customResult.warnings.find((warning) => warning.code === 'HAZARDOUS_MEDIUM') === undefined).assertTrue();
      expect(customResult.warnings.find((warning) => warning.code === 'CUSTOM_MEDIUM_PROPERTIES') !== undefined).assertTrue();
    });

    it('rejects invalid pressures and missing phase-specific parameters', 0, () => {
      const invalidPressure = validate({
        phase: 'liquid',
        flow: 10000,
        p1: 500,
        p2: 600,
        t1: 293.15,
        sg: 1,
        fl: 0.9
      });
      const missingGasMw = validate({
        phase: 'gas',
        flow: 100,
        p1: 500,
        p2: 450,
        t1: 300,
        xT: 0.72
      });
      expect(invalidPressure.valid).assertFalse();
      expect(invalidPressure.errors.find((issue) => issue.code === 'DOWNSTREAM_NOT_LOWER') !== undefined).assertTrue();
      expect(missingGasMw.valid).assertFalse();
      expect(missingGasMw.errors.find((issue) => issue.field === 'mw') !== undefined).assertTrue();
    });

    it('rejects invalid valve coefficients and non-finite optional properties', 0, () => {
      const invalidFl = validate({
        phase: 'liquid', flow: 10000, p1: 600, p2: 500, t1: 293.15,
        sg: 1, pv: Number.NaN, pc: 22064, fl: 1.1
      });
      const invalidXt = validate({
        phase: 'gas', flow: 100, p1: 500, p2: 450, t1: 300,
        mw: 29, k: Number.NaN, xT: 0
      });
      expect(invalidFl.valid).assertFalse();
      expect(invalidFl.errors.find((issue) => issue.field === 'fl') !== undefined).assertTrue();
      expect(invalidFl.errors.find((issue) => issue.field === 'pv') !== undefined).assertTrue();
      expect(invalidXt.valid).assertFalse();
      expect(invalidXt.errors.find((issue) => issue.field === 'xT') !== undefined).assertTrue();
      expect(invalidXt.errors.find((issue) => issue.field === 'k') !== undefined).assertTrue();
    });
  });
}
