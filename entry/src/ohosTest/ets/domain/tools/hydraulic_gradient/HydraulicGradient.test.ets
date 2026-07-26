import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  getChannelPresets,
  validate
} from '../../../../../main/ets/domain/tools/hydraulic_gradient/HydraulicGradient';
import { HydraulicGradientInput } from '../../../../../main/ets/domain/tools/hydraulic_gradient/HydraulicGradientTypes';

export default function hydraulicGradientTest() {
  describe('hydraulicGradient', () => {
    it('calculates trapezoidal channel flow from slope', 0, () => {
      const input: HydraulicGradientInput = {
        shape: 'trapezoidal',
        roughnessN: 0.013,
        bottomWidth: 2,
        waterDepth: 1,
        sideSlope: 1.5,
        slope: 0.001,
        target: 'flow'
      };
      const result = calculate(input);
      expect(Number(result.outputs.area.toFixed(4))).assertEqual(3.5);
      expect(Number(result.outputs.wettedPerimeter.toFixed(4))).assertEqual(5.6056);
      expect(Number(result.outputs.hydraulicRadius.toFixed(4))).assertEqual(0.6244);
      expect(Number(result.outputs.velocity.toFixed(3))).assertEqual(1.777);
      expect(Number(result.outputs.flow.toFixed(4))).assertEqual(6.2195);
    });

    it('calculates rectangular channel slope from flow', 0, () => {
      const input: HydraulicGradientInput = {
        shape: 'rectangular',
        roughnessN: 0.013,
        bottomWidth: 2,
        waterDepth: 1,
        flow: 5,
        target: 'slope'
      };
      const result = calculate(input);
      expect(Number(result.outputs.area.toFixed(4))).assertEqual(2);
      expect(Number(result.outputs.velocity.toFixed(3))).assertEqual(2.5);
      expect(Number(result.outputs.slope.toFixed(6))).assertEqual(0.002662);
    });

    it('calculates half-full circular section', 0, () => {
      const input: HydraulicGradientInput = {
        shape: 'circular',
        roughnessN: 0.013,
        waterDepth: 0.5,
        diameter: 1,
        slope: 0.001,
        target: 'flow'
      };
      const result = calculate(input);
      expect(Number(result.outputs.area.toFixed(4))).assertEqual(0.3927);
      expect(Number(result.outputs.wettedPerimeter.toFixed(4))).assertEqual(1.5708);
      expect(Number(result.outputs.hydraulicRadius.toFixed(4))).assertEqual(0.25);
      expect(Number(result.outputs.flow.toFixed(4))).assertEqual(0.3791);
      expect(Number(result.outputs.topWidth.toFixed(4))).assertEqual(1);
    });

    it('calculates full circular section boundary', 0, () => {
      const result = calculate({
        shape: 'circular',
        roughnessN: 0.013,
        waterDepth: 1,
        diameter: 1,
        slope: 0.001,
        target: 'flow'
      });
      expect(Number(result.outputs.area.toFixed(4))).assertEqual(0.7854);
      expect(Number(result.outputs.wettedPerimeter.toFixed(4))).assertEqual(3.1416);
      expect(Number(result.outputs.hydraulicRadius.toFixed(4))).assertEqual(0.25);
      expect(Number(result.outputs.topWidth.toFixed(4))).assertEqual(0);
    });

    it('round trips flow and slope for the same geometry', 0, () => {
      const flowInput: HydraulicGradientInput = {
        shape: 'rectangular',
        roughnessN: 0.013,
        bottomWidth: 2.5,
        waterDepth: 0.8,
        slope: 0.0015,
        target: 'flow'
      };
      const flowResult = calculate(flowInput);
      const slopeResult = calculate({
        shape: flowInput.shape,
        roughnessN: flowInput.roughnessN,
        bottomWidth: flowInput.bottomWidth,
        waterDepth: flowInput.waterDepth,
        flow: flowResult.outputs.flow,
        target: 'slope'
      });
      expect(Number(slopeResult.outputs.slope.toFixed(10))).assertEqual(0.0015);
    });

    it('rejects circular water depth greater than diameter', 0, () => {
      const input: HydraulicGradientInput = {
        shape: 'circular',
        roughnessN: 0.013,
        waterDepth: 1.1,
        diameter: 1,
        slope: 0.001,
        target: 'flow'
      };
      const validation = validate(input);
      expect(validation.valid).assertFalse();
    });

    it('rejects non-finite inputs and invalid modes', 0, () => {
      const invalidNumber = validate({
        shape: 'rectangular',
        roughnessN: Number.NaN,
        bottomWidth: 2,
        waterDepth: 1,
        slope: 0.001,
        target: 'flow'
      });
      expect(invalidNumber.valid).assertFalse();

      const invalidShape = validate({
        shape: 'invalid' as 'rectangular',
        roughnessN: 0.013,
        waterDepth: 1,
        slope: 0.001,
        target: 'flow'
      });
      expect(invalidShape.valid).assertFalse();

      const invalidTarget = validate({
        shape: 'rectangular',
        roughnessN: 0.013,
        bottomWidth: 2,
        waterDepth: 1,
        flow: 5,
        target: 'invalid' as 'flow'
      });
      expect(invalidTarget.valid).assertFalse();
    });

    it('emits low velocity and steep slope warnings', 0, () => {
      const lowVelocity = calculate({
        shape: 'rectangular',
        roughnessN: 0.03,
        bottomWidth: 5,
        waterDepth: 0.5,
        slope: 0.00001,
        target: 'flow'
      });
      expect(lowVelocity.warnings.some((warning) => warning.code === 'LOW_VELOCITY')).assertTrue();

      const steepSlope = calculate({
        shape: 'rectangular',
        roughnessN: 0.013,
        bottomWidth: 1,
        waterDepth: 0.5,
        slope: 0.03,
        target: 'flow'
      });
      expect(steepSlope.warnings.some((warning) => warning.code === 'STEEP_SLOPE')).assertTrue();
    });

    it('exposes migrated channel presets', 0, () => {
      expect(getChannelPresets().length).assertEqual(8);
    });
  });
}
