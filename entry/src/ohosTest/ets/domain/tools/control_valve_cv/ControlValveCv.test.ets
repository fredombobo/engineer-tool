import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  formatInputSummary,
  getMediaPresets,
  validate
} from '../../../../../main/ets/domain/tools/control_valve_cv/ControlValveCv';
import {
  ControlValveCvInput,
  ControlValveMediaPreset
} from '../../../../../main/ets/domain/tools/control_valve_cv/ControlValveCvTypes';
import { DryGasId } from '../../../../../main/ets/domain/shared/gas_condition/GasConditionTypes';

function gasInput(gasId: DryGasId = 'air'): ControlValveCvInput {
  return {
    phase: 'gas', gasId, flow: 100, p1: 500, p2: 450, t1: 293.15,
    temperatureC: 20, humidityMode: 'dry', xT: 0.72
  };
}

function calculationError(input: ControlValveCvInput): string {
  try {
    calculate(input);
  } catch (error) {
    return `${error}`;
  }
  return '';
}

export default function controlValveCvTest() {
  describe('controlValveCv', () => {
    it('exposes five fixed gas presets with Celsius wet-gas defaults', 0, () => {
      const gasPresets = getMediaPresets().filter((preset: ControlValveMediaPreset) => preset.phase === 'gas');
      expect(gasPresets.length).assertEqual(5);
      expect(gasPresets.find((preset: ControlValveMediaPreset) => preset.gasId === 'air') !== undefined).assertTrue();
      expect(gasPresets.find((preset: ControlValveMediaPreset) => preset.gasId === 'nitrogen') !== undefined).assertTrue();
      expect(gasPresets.find((preset: ControlValveMediaPreset) => preset.gasId === 'oxygen') !== undefined).assertTrue();
      expect(gasPresets.find((preset: ControlValveMediaPreset) => preset.gasId === 'hydrogen') !== undefined).assertTrue();
      expect(gasPresets.find((preset: ControlValveMediaPreset) => preset.gasId === 'chlorine') !== undefined).assertTrue();
      expect(gasPresets.every((preset: ControlValveMediaPreset) =>
        preset.temperatureC === 20 && preset.humidityMode === 'dry')).assertTrue();
    });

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

    it('calculates dry shared air properties and Cv with a Celsius trace', 0, () => {
      const input = gasInput();
      const result = calculate(input);
      const outputs = result.outputs;
      expect(Number(outputs.upstreamDensity.toFixed(3))).assertEqual(5.960);
      expect(Number(result.outputs.yExpansion.toFixed(4))).assertEqual(0.9537);
      expect(Number(outputs.cv.toFixed(3))).assertEqual(2.225);
      expect(outputs.totalMassFlowKgH).assertEqual(100);
      expect(outputs.waterMoleFraction).assertEqual(0);
      expect(result.formulaTrace.find((line: string) => line.indexOf('20 °C + 273.15 = 293.15 K') >= 0) !== undefined).assertTrue();
    });

    it('balances RH water, extra steam, and both humidity contributions', 0, () => {
      const dry = calculate(gasInput());
      const rhInput = gasInput();
      rhInput.humidityMode = 'saturated-rh';
      rhInput.relativeHumidityPercent = 50;
      const extraInput = gasInput();
      extraInput.humidityMode = 'extra-steam';
      extraInput.extraSteamKgH = 0.1;
      const bothInput = gasInput();
      bothInput.humidityMode = 'both';
      bothInput.relativeHumidityPercent = 50;
      bothInput.extraSteamKgH = 0.1;
      const rh = calculate(rhInput);
      const extra = calculate(extraInput);
      const both = calculate(bothInput);
      const rhOutputs = rh.outputs;
      const extraOutputs = extra.outputs;
      const bothOutputs = both.outputs;
      expect(rhOutputs.waterMoleFraction > 0).assertTrue();
      expect(extraOutputs.waterMoleFraction > 0).assertTrue();
      expect(bothOutputs.waterMoleFraction > 0).assertTrue();
      expect(rhOutputs.totalMassFlowKgH > 100).assertTrue();
      expect(extraOutputs.totalMassFlowKgH > 100).assertTrue();
      expect(bothOutputs.totalMassFlowKgH > rhOutputs.totalMassFlowKgH).assertTrue();
      expect(bothOutputs.totalMassFlowKgH > extraOutputs.totalMassFlowKgH).assertTrue();
      expect(Number((extraOutputs.totalMassFlowKgH - extraInput.flow).toFixed(3))).assertEqual(0.1);
      expect(Number((bothOutputs.totalMassFlowKgH - rhOutputs.totalMassFlowKgH).toFixed(3))).assertEqual(0.1);
      expect(Number(both.outputs.cv.toFixed(6)) === Number(dry.outputs.cv.toFixed(6))).assertFalse();
    });

    it('sizes nitrogen and warns for wet chlorine corrosion', 0, () => {
      const nitrogen = calculate(gasInput('nitrogen'));
      const chlorineInput = gasInput('chlorine');
      chlorineInput.humidityMode = 'saturated-rh';
      chlorineInput.relativeHumidityPercent = 20;
      const chlorine = calculate(chlorineInput);
      expect(nitrogen.outputs.cv > 0).assertTrue();
      expect(chlorine.warnings.find((warning) => warning.code === 'WET_CHLORINE_CORROSION') !== undefined).assertTrue();
    });

    it('does not warn for chlorine humidity modes that add zero water', 0, () => {
      const zeroRhInput = gasInput('chlorine');
      zeroRhInput.humidityMode = 'saturated-rh';
      zeroRhInput.relativeHumidityPercent = 0;
      const zeroExtraInput = gasInput('chlorine');
      zeroExtraInput.humidityMode = 'extra-steam';
      zeroExtraInput.extraSteamKgH = 0;
      const zeroRh = calculate(zeroRhInput);
      const zeroExtra = calculate(zeroExtraInput);
      expect(zeroRh.outputs.waterMoleFraction).assertEqual(0);
      expect(zeroExtra.outputs.waterMoleFraction).assertEqual(0);
      expect(zeroRh.warnings.find((warning) => warning.code === 'WET_CHLORINE_CORROSION') === undefined).assertTrue();
      expect(zeroExtra.warnings.find((warning) => warning.code === 'WET_CHLORINE_CORROSION') === undefined).assertTrue();
    });

    it('rejects finite gas inputs that overflow derived Cv outputs', 0, () => {
      const extreme = gasInput();
      extreme.flow = 1e250;
      extreme.p1 = 1e-100;
      extreme.p2 = 5e-101;
      expect(calculationError(extreme).indexOf('超出可计算范围') >= 0).assertTrue();
    });

    it('detects gas choked flow and applies critical pressure ratio', 0, () => {
      const input = gasInput();
      input.p2 = 100;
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
      const highXt = gasInput();
      highXt.p2 = 100;
      const lowXt = gasInput();
      lowXt.p2 = 100;
      lowXt.xT = 0.5;
      const high = calculate(highXt);
      const low = calculate(lowXt);
      expect(Number(high.outputs.xCalc.toFixed(2))).assertEqual(0.72);
      expect(Number(low.outputs.xCalc.toFixed(2))).assertEqual(0.5);
      expect(low.outputs.cv > high.outputs.cv).assertTrue();
    });

    it('retains chlorine danger warning after editing operating conditions', 0, () => {
      const input = gasInput('chlorine');
      input.flow = 125;
      input.p1 = 650;
      input.p2 = 520;
      const result = calculate(input);
      expect(result.warnings.find((warning) => warning.code === 'HAZARDOUS_MEDIUM') !== undefined).assertTrue();
      expect(result.warnings.find((warning) => warning.code === 'CUSTOM_MEDIUM_PROPERTIES') === undefined).assertTrue();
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
      const missingGasId = gasInput();
      missingGasId.gasId = undefined;
      const missingTemperature = gasInput();
      missingTemperature.temperatureC = undefined;
      const missingHumidityMode = gasInput();
      missingHumidityMode.humidityMode = undefined;
      expect(invalidPressure.valid).assertFalse();
      expect(invalidPressure.errors.find((issue) => issue.code === 'DOWNSTREAM_NOT_LOWER') !== undefined).assertTrue();
      expect(validate(missingGasId).errors.find((issue) => issue.field === 'gasId') !== undefined).assertTrue();
      expect(validate(missingTemperature).errors.find((issue) => issue.field === 'temperatureC') !== undefined).assertTrue();
      expect(validate(missingHumidityMode).errors.find((issue) => issue.field === 'humidityMode') !== undefined).assertTrue();
    });

    it('rejects invalid valve coefficients and non-finite optional properties', 0, () => {
      const invalidFl = validate({
        phase: 'liquid', flow: 10000, p1: 600, p2: 500, t1: 293.15,
        sg: 1, pv: Number.NaN, pc: 22064, fl: 1.1
      });
      const invalidXtInput = gasInput();
      invalidXtInput.xT = 0;
      const invalidXt = validate(invalidXtInput);
      expect(invalidFl.valid).assertFalse();
      expect(invalidFl.errors.find((issue) => issue.field === 'fl') !== undefined).assertTrue();
      expect(invalidFl.errors.find((issue) => issue.field === 'pv') !== undefined).assertTrue();
      expect(invalidXt.valid).assertFalse();
      expect(invalidXt.errors.find((issue) => issue.field === 'xT') !== undefined).assertTrue();
    });

    it('validates gas temperature and humidity fields and preserves condensation rejection', 0, () => {
      const invalidTemperature = gasInput();
      invalidTemperature.temperatureC = 101;
      const invalidRh = gasInput();
      invalidRh.humidityMode = 'saturated-rh';
      invalidRh.relativeHumidityPercent = 101;
      const condensing = gasInput();
      condensing.humidityMode = 'extra-steam';
      condensing.extraSteamKgH = 100;
      expect(validate(invalidTemperature).errors.find((issue) => issue.field === 'temperatureC') !== undefined).assertTrue();
      expect(validate(invalidRh).errors.find((issue) => issue.field === 'relativeHumidityPercent') !== undefined).assertTrue();
      expect(calculationError(condensing).indexOf('冷凝') >= 0).assertTrue();
    });

    it('summarizes gas identity, Celsius temperature, and humidity mode', 0, () => {
      const input = gasInput();
      input.humidityMode = 'both';
      input.relativeHumidityPercent = 50;
      input.extraSteamKgH = 0.1;
      const result = calculate(input);
      const summary = formatInputSummary(input);
      expect(summary.indexOf('air') >= 0).assertTrue();
      expect(summary.indexOf('20 °C') >= 0).assertTrue();
      expect(summary.indexOf('both') >= 0).assertTrue();
      expect(summary.indexOf('RH=50') >= 0).assertTrue();
      expect(summary.indexOf('0.1 kg/h') >= 0).assertTrue();
      expect(result.normalizedInputs.find((item) => item.key === 'temperatureC' && item.value.indexOf('°C') >= 0) !== undefined).assertTrue();
      expect(result.normalizedInputs.find((item) => item.key === 'gasId' && item.value.indexOf('air') >= 0) !== undefined).assertTrue();
      expect(result.normalizedInputs.find((item) => item.key === 'humidityMode' && item.value.indexOf('both') >= 0) !== undefined).assertTrue();
    });

    it('ignores optional gas MW and k in shared preset calculation', 0, () => {
      const shared = calculate(gasInput());
      const edited = gasInput();
      edited.mw = 2;
      edited.k = 5;
      const result = calculate(edited);
      expect(result.outputs.upstreamDensity).assertEqual(shared.outputs.upstreamDensity);
      expect(result.outputs.mixtureGamma).assertEqual(shared.outputs.mixtureGamma);
      expect(result.outputs.cv).assertEqual(shared.outputs.cv);
    });
  });
}
