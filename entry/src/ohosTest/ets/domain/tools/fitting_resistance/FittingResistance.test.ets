import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  getFittingOptions,
  validate
} from '../../../../../main/ets/domain/tools/fitting_resistance/FittingResistance';
import { FittingResistanceInput } from '../../../../../main/ets/domain/tools/fitting_resistance/FittingResistanceTypes';

export default function fittingResistanceTest() {
  describe('fittingResistance', () => {
    it('accumulates K and Le/D for common fittings', 0, () => {
      const input: FittingResistanceInput = {
        fittings: [
          { typeId: 'elbow_90_long', quantity: 2 },
          { typeId: 'gate_valve_open', quantity: 1 }
        ]
      };
      const result = calculate(input);
      expect(Number(result.outputs.totalK.toFixed(3))).assertEqual(0.65);
      expect(Number(result.outputs.totalLeOverD.toFixed(0))).assertEqual(36);
      expect(result.outputs.hydraulicCalculated).assertFalse();
    });

    it('calculates local pressure drop with hydraulic inputs', 0, () => {
      const input: FittingResistanceInput = {
        fittings: [
          { typeId: 'elbow_90_long', quantity: 2 },
          { typeId: 'gate_valve_open', quantity: 1 }
        ],
        pipeInnerDiameter: 100,
        density: 1000,
        velocity: 2
      };
      const result = calculate(input);
      expect(Number(result.outputs.equivalentLength.toFixed(3))).assertEqual(3.6);
      expect(Number(result.outputs.dynamicPressure.toFixed(0))).assertEqual(2000);
      expect(Number(result.outputs.localDeltaP.toFixed(3))).assertEqual(1.3);
      expect(result.outputs.hydraulicCalculated).assertTrue();
    });

    it('uses corrected conservative globe valve K value', 0, () => {
      const input: FittingResistanceInput = {
        fittings: [
          { typeId: 'globe_valve_open', quantity: 1 }
        ]
      };
      const result = calculate(input);
      expect(Number(result.outputs.totalK.toFixed(1))).assertEqual(8);
      expect(Number(result.outputs.totalLeOverD.toFixed(0))).assertEqual(340);
      expect(result.warnings.length > 0).assertTrue();
    });

    it('uses corrected conservative lift-check valve K value', 0, () => {
      const input: FittingResistanceInput = {
        fittings: [{ typeId: 'lift_check_valve', quantity: 1 }]
      };
      const result = calculate(input);
      expect(result.outputs.totalK).assertEqual(8);
      expect(result.outputs.totalLeOverD).assertEqual(400);
      expect(result.warnings.find((warning) => warning.code === 'CORRECTED_FITTING_DATA') !== undefined).assertTrue();
    });

    it('warns for high local resistance and high velocity', 0, () => {
      const input: FittingResistanceInput = {
        fittings: [{ typeId: 'globe_valve_open', quantity: 2 }],
        pipeInnerDiameter: 100,
        density: 1000,
        velocity: 6
      };
      const result = calculate(input);
      expect(result.warnings.find((warning) => warning.code === 'HIGH_LOCAL_RESISTANCE') !== undefined).assertTrue();
      expect(result.warnings.find((warning) => warning.code === 'HIGH_VELOCITY') !== undefined).assertTrue();
    });

    it('rejects unknown fitting type', 0, () => {
      const input: FittingResistanceInput = {
        fittings: [
          { typeId: 'unknown', quantity: 1 }
        ]
      };
      const validation = validate(input);
      expect(validation.valid).assertFalse();
    });

    it('requires complete hydraulic inputs when one hydraulic field is provided', 0, () => {
      const input: FittingResistanceInput = {
        fittings: [
          { typeId: 'elbow_90_long', quantity: 1 }
        ],
        pipeInnerDiameter: 100
      };
      const validation = validate(input);
      expect(validation.valid).assertFalse();
    });

    it('rejects zero or fractional fitting quantities', 0, () => {
      const zeroInput: FittingResistanceInput = { fittings: [{ typeId: 'elbow_90_long', quantity: 0 }] };
      const fractionalInput: FittingResistanceInput = { fittings: [{ typeId: 'elbow_90_long', quantity: 1.5 }] };
      expect(validate(zeroInput).valid).assertFalse();
      expect(validate(fractionalInput).valid).assertFalse();
    });

    it('exposes the migrated fitting catalog', 0, () => {
      expect(getFittingOptions().length).assertEqual(21);
    });
  });
}
