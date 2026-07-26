import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  validate
} from '../../../../../main/ets/domain/tools/orifice_meter/OrificeMeter';
import { OrificeMeterInput } from '../../../../../main/ets/domain/tools/orifice_meter/OrificeMeterTypes';

export default function orificeMeterTest() {
  describe('orificeMeter', () => {
    it('calculates liquid flow from a known orifice diameter', 0, () => {
      const input: OrificeMeterInput = {
        mode: 'diameter_to_flow',
        phase: 'liquid',
        pipeDiameter: 100,
        orificeDiameter: 50,
        deltaP: 10,
        upstreamPressure: 300,
        density: 1000,
        viscosity: 0.001,
        isentropicExp: 1.4,
        tapType: 'd_d2'
      };
      const result = calculate(input);
      expect(Number(result.outputs.beta.toFixed(4))).assertEqual(0.5);
      expect(Number(result.outputs.flowRate.toFixed(3))).assertEqual(19.82);
      expect(Number(result.outputs.dischargeCoefficient.toFixed(5))).assertEqual(0.60708);
      expect(Number(result.outputs.reynolds.toFixed(0))).assertEqual(70099);
      expect(Number(result.outputs.permanentPressureLoss.toFixed(3))).assertEqual(7.318);
      expect(result.outputs.converged).assertTrue();
    });

    it('calculates orifice diameter from a known liquid flow', 0, () => {
      const input: OrificeMeterInput = {
        mode: 'flow_to_diameter',
        phase: 'liquid',
        pipeDiameter: 100,
        flowRate: 40,
        deltaP: 10,
        upstreamPressure: 300,
        density: 1000,
        viscosity: 0.001,
        isentropicExp: 1.4,
        tapType: 'd_d2'
      };
      const result = calculate(input);
      expect(Number(result.outputs.orificeDiameter.toFixed(3))).assertEqual(67.659);
      expect(Number(result.outputs.beta.toFixed(4))).assertEqual(0.6766);
      expect(Number(result.outputs.dischargeCoefficient.toFixed(5))).assertEqual(0.61438);
      expect(Number(result.outputs.flowRate.toFixed(3))).assertEqual(40);
    });

    it('uses explicit upstream pressure for gas expansibility', 0, () => {
      const input: OrificeMeterInput = {
        mode: 'diameter_to_flow',
        phase: 'gas',
        pipeDiameter: 100,
        orificeDiameter: 50,
        deltaP: 50,
        upstreamPressure: 500,
        density: 5.8,
        viscosity: 0.000018,
        isentropicExp: 1.4,
        tapType: 'd_d2'
      };
      const result = calculate(input);
      expect(Number(result.outputs.pressureRatio.toFixed(4))).assertEqual(0.1);
      expect(Number(result.outputs.expansibilityFactor.toFixed(5))).assertEqual(0.97313);
      expect(Number(result.outputs.flowRate.toFixed(3))).assertEqual(562.953);
      expect(result.warnings.find((warning) => warning.code === 'UPSTREAM_DENSITY_BASIS') !== undefined).assertTrue();
    });

    it('applies tap correction even when beta is below 0.5', 0, () => {
      const input: OrificeMeterInput = {
        mode: 'diameter_to_flow',
        phase: 'liquid',
        pipeDiameter: 100,
        orificeDiameter: 40,
        deltaP: 10,
        upstreamPressure: 300,
        density: 1000,
        viscosity: 0.001,
        isentropicExp: 1.4,
        tapType: 'd_d2'
      };
      const result = calculate(input);
      expect(Number(result.outputs.beta.toFixed(4))).assertEqual(0.4);
      expect(Number(result.outputs.dischargeCoefficient.toFixed(5))).assertEqual(0.60338);
      expect(Number(result.outputs.flowRate.toFixed(3))).assertEqual(12.367);
    });

    it('warns when beta is outside the recommended range', 0, () => {
      const input: OrificeMeterInput = {
        mode: 'diameter_to_flow',
        phase: 'liquid',
        pipeDiameter: 100,
        orificeDiameter: 80,
        deltaP: 10,
        upstreamPressure: 300,
        density: 1000,
        viscosity: 0.001,
        isentropicExp: 1.4,
        tapType: 'd_d2'
      };
      const result = calculate(input);
      expect(result.warnings.find((warning) => warning.code === 'BETA_RANGE') !== undefined).assertTrue();
      expect(result.outputs.sourceStatus).assertEqual('source_required');
    });

    it('applies the ISO small-pipe discharge coefficient correction', 0, () => {
      const result = calculate({
        mode: 'diameter_to_flow', phase: 'liquid', pipeDiameter: 50, orificeDiameter: 25,
        deltaP: 10, upstreamPressure: 300, density: 1000, viscosity: 0.001,
        isentropicExp: 1.4, tapType: 'd_d2'
      });
      expect(Number(result.outputs.dischargeCoefficient.toFixed(5))).assertEqual(0.61171);
      expect(Number(result.outputs.flowRate.toFixed(3))).assertEqual(4.993);
    });

    it('round trips calculated diameter back to the requested flow', 0, () => {
      const reverse = calculate({
        mode: 'flow_to_diameter', phase: 'liquid', pipeDiameter: 100, flowRate: 40,
        deltaP: 10, upstreamPressure: 300, density: 1000, viscosity: 0.001,
        isentropicExp: 1.4, tapType: 'd_d2'
      });
      const forward = calculate({
        mode: 'diameter_to_flow', phase: 'liquid', pipeDiameter: 100,
        orificeDiameter: reverse.outputs.orificeDiameter, deltaP: 10, upstreamPressure: 300,
        density: 1000, viscosity: 0.001, isentropicExp: 1.4, tapType: 'd_d2'
      });
      expect(Number(forward.outputs.flowRate.toFixed(3))).assertEqual(40);
    });

    it('marks low Reynolds results outside the ISO scope', 0, () => {
      const result = calculate({
        mode: 'flow_to_diameter', phase: 'liquid', pipeDiameter: 100, flowRate: 0.1,
        deltaP: 10, upstreamPressure: 300, density: 1000, viscosity: 0.001,
        isentropicExp: 1.4, tapType: 'corner'
      });
      expect(result.outputs.reynolds < 5000).assertTrue();
      expect(result.outputs.sourceStatus).assertEqual('source_required');
      expect(result.warnings.find((warning) => warning.code === 'LOW_REYNOLDS') !== undefined).assertTrue();
    });

    it('rejects invalid upstream pressure and gas k inputs', 0, () => {
      const invalidPressure = validate({
        mode: 'diameter_to_flow',
        phase: 'liquid',
        pipeDiameter: 100,
        orificeDiameter: 50,
        deltaP: 10,
        upstreamPressure: 10,
        density: 1000,
        viscosity: 0.001,
        isentropicExp: 1.4,
        tapType: 'd_d2'
      });
      const invalidGasK = validate({
        mode: 'diameter_to_flow',
        phase: 'gas',
        pipeDiameter: 100,
        orificeDiameter: 50,
        deltaP: 10,
        upstreamPressure: 300,
        density: 5.8,
        viscosity: 0.000018,
        isentropicExp: 1,
        tapType: 'd_d2'
      });
      const invalidSmallPipe = validate({
        mode: 'diameter_to_flow', phase: 'liquid', pipeDiameter: 49, orificeDiameter: 25,
        deltaP: 10, upstreamPressure: 300, density: 1000, viscosity: 0.001,
        isentropicExp: 1.4, tapType: 'd_d2'
      });
      const invalidLargePipe = validate({
        mode: 'diameter_to_flow', phase: 'liquid', pipeDiameter: 1001, orificeDiameter: 500,
        deltaP: 10, upstreamPressure: 300, density: 1000, viscosity: 0.001,
        isentropicExp: 1.4, tapType: 'd_d2'
      });
      expect(invalidPressure.valid).assertFalse();
      expect(invalidPressure.errors.find((issue) => issue.code === 'DOWNSTREAM_PRESSURE_NON_POSITIVE') !== undefined).assertTrue();
      expect(invalidGasK.valid).assertFalse();
      expect(invalidGasK.errors.find((issue) => issue.code === 'INVALID_ISENTROPIC_EXP') !== undefined).assertTrue();
      expect(invalidSmallPipe.errors.find((issue) => issue.code === 'PIPE_DIAMETER_OUTSIDE_ISO_SCOPE') !== undefined).assertTrue();
      expect(invalidLargePipe.errors.find((issue) => issue.code === 'PIPE_DIAMETER_OUTSIDE_ISO_SCOPE') !== undefined).assertTrue();
    });
  });
}
