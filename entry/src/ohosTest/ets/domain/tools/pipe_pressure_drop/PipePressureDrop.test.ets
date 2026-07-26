import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  validate
} from '../../../../../main/ets/domain/tools/pipe_pressure_drop/PipePressureDrop';
import { PipePressureDropInput } from '../../../../../main/ets/domain/tools/pipe_pressure_drop/PipePressureDropTypes';

export default function pipePressureDropTest() {
  describe('pipePressureDrop', () => {
    it('calculates Darcy-Weisbach pressure drop for water', 0, () => {
      const input: PipePressureDropInput = {
        flow: 10,
        innerDiameter: 100,
        length: 100,
        density: 998.2,
        viscosity: 0.001002,
        roughness: 0.046,
        kSum: 0,
        elevationChange: 0
      };
      const result = calculate(input);
      expect(Number(result.outputs.velocity.toFixed(3))).assertEqual(0.354);
      expect(Math.round(result.outputs.reynolds)).assertEqual(35234);
      expect(Number(result.outputs.totalDeltaP.toFixed(3))).assertEqual(1.493);
    });

    it('adds local and elevation pressure drop', 0, () => {
      const input: PipePressureDropInput = {
        flow: 10,
        innerDiameter: 100,
        length: 100,
        density: 998.2,
        viscosity: 0.001002,
        roughness: 0.046,
        kSum: 3,
        elevationChange: 5
      };
      const result = calculate(input);
      expect(result.outputs.localDeltaP > 0).assertTrue();
      expect(Number(result.outputs.elevationDeltaP.toFixed(2))).assertEqual(48.96);
      expect(result.outputs.totalDeltaP > result.outputs.frictionDeltaP).assertTrue();
    });

    it('uses laminar friction factor', 0, () => {
      const input: PipePressureDropInput = {
        flow: 0.1,
        innerDiameter: 50,
        length: 10,
        density: 850,
        viscosity: 0.05,
        roughness: 0.02,
        kSum: 0,
        elevationChange: 0
      };
      const result = calculate(input);
      expect(result.outputs.reynolds < 2300).assertTrue();
      expect(Number(result.outputs.frictionFactor.toFixed(6))).assertEqual(Number((64 / result.outputs.reynolds).toFixed(6)));
    });

    it('warns for transitional flow', 0, () => {
      const input: PipePressureDropInput = {
        flow: 4.24,
        innerDiameter: 100,
        length: 10,
        density: 1000,
        viscosity: 0.005,
        roughness: 0.02,
        kSum: 0,
        elevationChange: 0
      };
      const result = calculate(input);
      expect(result.outputs.reynolds >= 2300 && result.outputs.reynolds < 4000).assertTrue();
      expect(result.warnings.find((warning) => warning.code === 'TRANSITIONAL_FLOW') !== undefined).assertTrue();
    });

    it('reports net pressure gain for a descending line', 0, () => {
      const input: PipePressureDropInput = {
        flow: 10,
        innerDiameter: 100,
        length: 100,
        density: 998.2,
        viscosity: 0.001002,
        roughness: 0.046,
        kSum: 0,
        elevationChange: -5
      };
      const result = calculate(input);
      expect(result.outputs.totalDeltaP < 0).assertTrue();
      expect(result.warnings.find((warning) => warning.code === 'NET_PRESSURE_GAIN') !== undefined).assertTrue();
    });

    it('rejects invalid viscosity', 0, () => {
      const input: PipePressureDropInput = {
        flow: 10,
        innerDiameter: 100,
        length: 100,
        density: 998.2,
        viscosity: 0,
        roughness: 0.046,
        kSum: 0,
        elevationChange: 0
      };
      const validation = validate(input);
      expect(validation.valid).assertFalse();
    });
  });
}
