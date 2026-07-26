import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  format,
  validate
} from '../../../../../main/ets/domain/tools/convection_ht/ConvectionHt';
import { ConvectionHtInput } from '../../../../../main/ets/domain/tools/convection_ht/ConvectionHtTypes';

export default function convectionHtTest() {
  describe('convectionHt', () => {
    it('calculates a manual forced-air reference case with traceable source status', 0, () => {
      const input: ConvectionHtInput = {
        heatTransferCoefficient: 50,
        area: 2,
        temperatureDifference: 80,
        coefficientSource: 'manual',
        presetId: 'forced_air'
      };
      const result = calculate(input);
      expect(Number(result.outputs.heatFlow.toFixed(3))).assertEqual(8000);
      expect(Number(result.outputs.heatFlux.toFixed(3))).assertEqual(4000);
      expect(Number(result.outputs.thermalResistance.toFixed(3))).assertEqual(0.01);
      expect(Number(result.outputs.conductance.toFixed(3))).assertEqual(100);
      expect(result.outputs.sourceStatus).assertEqual('source_required');
      expect(result.warnings.find((warning) => warning.code === 'MANUAL_H_SOURCE_REQUIRED') !== undefined).assertTrue();
    });

    it('calculates a natural-air preset typical case', 0, () => {
      const input: ConvectionHtInput = {
        heatTransferCoefficient: 10,
        area: 5,
        temperatureDifference: 20,
        coefficientSource: 'preset_typical',
        presetId: 'natural_air'
      };
      const result = calculate(input);
      expect(Number(result.outputs.heatFlow.toFixed(3))).assertEqual(1000);
      expect(Number(result.outputs.heatFlux.toFixed(3))).assertEqual(200);
      expect(Number(result.outputs.thermalResistance.toFixed(3))).assertEqual(0.02);
      expect(result.outputs.sourceStatus).assertEqual('partial');
      expect(result.warnings.find((warning) => warning.code === 'H_PRESET_RANGE') !== undefined).assertTrue();
    });

    it('preserves reverse heat-flow direction', 0, () => {
      const input: ConvectionHtInput = {
        heatTransferCoefficient: 25,
        area: 1,
        temperatureDifference: -10,
        coefficientSource: 'manual',
        presetId: 'forced_air'
      };
      const result = calculate(input);
      expect(Number(result.outputs.heatFlow.toFixed(3))).assertEqual(-250);
      expect(Number(result.outputs.heatFlux.toFixed(3))).assertEqual(-250);
      expect(result.outputs.directionLabel).assertEqual('流体向表面传热');
      expect(result.warnings.find((warning) => warning.code === 'NEGATIVE_TEMPERATURE_DIFFERENCE') !== undefined).assertTrue();
    });

    it('accepts zero temperature difference as a zero-duty state', 0, () => {
      const input: ConvectionHtInput = {
        heatTransferCoefficient: 80,
        area: 2,
        temperatureDifference: 0,
        coefficientSource: 'preset_typical',
        presetId: 'forced_air'
      };
      const validation = validate(input);
      const result = calculate(input);
      expect(validation.valid).assertTrue();
      expect(result.outputs.heatFlow).assertEqual(0);
      expect(result.outputs.directionLabel).assertEqual('无净对流换热');
      expect(result.warnings.find((warning) => warning.code === 'ZERO_HEAT_FLOW') !== undefined).assertTrue();
    });

    it('warns when manual h is outside the selected process range', 0, () => {
      const input: ConvectionHtInput = {
        heatTransferCoefficient: 1000,
        area: 1,
        temperatureDifference: 10,
        coefficientSource: 'manual',
        presetId: 'natural_air'
      };
      const result = calculate(input);
      expect(result.warnings.find((warning) => warning.code === 'H_OUTSIDE_PRESET_RANGE') !== undefined).assertTrue();
    });

    it('rejects false preset identity and unknown presets', 0, () => {
      const mismatch = validate({
        heatTransferCoefficient: 50,
        area: 1,
        temperatureDifference: 10,
        coefficientSource: 'preset_typical',
        presetId: 'forced_air'
      });
      const unknown = validate({
        heatTransferCoefficient: 50,
        area: 1,
        temperatureDifference: 10,
        coefficientSource: 'manual',
        presetId: 'not_a_preset'
      });
      expect(mismatch.errors.find((issue) => issue.code === 'PRESET_PROPERTY_MISMATCH') !== undefined).assertTrue();
      expect(unknown.errors.find((issue) => issue.code === 'UNKNOWN_PRESET') !== undefined).assertTrue();
    });

    it('requires dedicated review for phase-change presets', 0, () => {
      const result = calculate({
        heatTransferCoefficient: 10000,
        area: 1,
        temperatureDifference: 5,
        coefficientSource: 'preset_typical',
        presetId: 'boiling_water'
      });
      expect(result.warnings.find((warning) => warning.code === 'PHASE_CHANGE_CORRELATION_REQUIRED') !== undefined).assertTrue();
    });

    it('uses a strict high-heat-flux warning boundary', 0, () => {
      const atBoundary = calculate({
        heatTransferCoefficient: 5000,
        area: 1,
        temperatureDifference: 10,
        coefficientSource: 'manual',
        presetId: 'forced_water'
      });
      const aboveBoundary = calculate({
        heatTransferCoefficient: 5000,
        area: 1,
        temperatureDifference: 10.001,
        coefficientSource: 'manual',
        presetId: 'forced_water'
      });
      expect(atBoundary.warnings.find((warning) => warning.code === 'HIGH_HEAT_FLUX') === undefined).assertTrue();
      expect(aboveBoundary.warnings.find((warning) => warning.code === 'HIGH_HEAT_FLUX') !== undefined).assertTrue();
    });

    it('formats direction, process, and coefficient source', 0, () => {
      const result = calculate({
        heatTransferCoefficient: 10,
        area: 1,
        temperatureDifference: 20,
        coefficientSource: 'preset_typical',
        presetId: 'natural_air'
      });
      const formatted = format(result);
      expect(formatted.primary.statusText).assertEqual('表面向流体放热');
      expect(formatted.secondary.find((item) => item.label === 'h 来源') !== undefined).assertTrue();
    });

    it('rejects invalid positive inputs and non-finite temperature difference', 0, () => {
      const invalidH = validate({
        heatTransferCoefficient: 0,
        area: 1,
        temperatureDifference: 10,
        coefficientSource: 'manual'
      });
      const invalidArea = validate({
        heatTransferCoefficient: 10,
        area: 0,
        temperatureDifference: 10,
        coefficientSource: 'manual'
      });
      const invalidDeltaT = validate({
        heatTransferCoefficient: 10,
        area: 1,
        temperatureDifference: Number.NaN,
        coefficientSource: 'manual'
      });
      expect(invalidH.valid).assertFalse();
      expect(invalidArea.errors.find((issue) => issue.field === 'area') !== undefined).assertTrue();
      expect(invalidDeltaT.errors.find((issue) => issue.code === 'INVALID_TEMPERATURE_DIFFERENCE') !== undefined).assertTrue();
    });
  });
}
