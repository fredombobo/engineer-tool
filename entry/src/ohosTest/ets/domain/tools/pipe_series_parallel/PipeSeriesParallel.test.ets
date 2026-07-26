import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  format,
  validate
} from '../../../../../main/ets/domain/tools/pipe_series_parallel/PipeSeriesParallel';
import { PipeSeriesParallelInput } from '../../../../../main/ets/domain/tools/pipe_series_parallel/PipeSeriesParallelTypes';

export default function pipeSeriesParallelTest() {
  describe('pipeSeriesParallel', () => {
    it('calculates series pipe head loss', 0, () => {
      const input: PipeSeriesParallelInput = {
        mode: 'series',
        density: 1000,
        viscosity: 1,
        totalFlow: 0.05,
        segments: [
          { diameter: 0.2, length: 100, roughness: 0.05, localK: 0 },
          { diameter: 0.15, length: 80, roughness: 0.05, localK: 0 }
        ]
      };
      const result = calculate(input);
      expect(Number(result.outputs.totalHeadLoss.toFixed(4))).assertEqual(4.7048);
      expect(Number(result.outputs.segments[0].velocity.toFixed(3))).assertEqual(1.592);
      expect(Number(result.outputs.segments[1].headLoss.toFixed(3))).assertEqual(3.638);
      expect(result.outputs.converged).assertTrue();
    });

    it('allocates parallel pipe flow by equal head loss', 0, () => {
      const input: PipeSeriesParallelInput = {
        mode: 'parallel',
        density: 1000,
        viscosity: 1,
        totalFlow: 0.05,
        segments: [
          { diameter: 0.2, length: 100, roughness: 0.05, localK: 0 },
          { diameter: 0.15, length: 80, roughness: 0.05, localK: 0 }
        ]
      };
      const result = calculate(input);
      expect(result.outputs.converged).assertTrue();
      expect(Number(result.outputs.totalHeadLoss.toFixed(4))).assertEqual(0.4805);
      expect(Number(result.outputs.segments[0].flow.toFixed(5))).assertEqual(0.03277);
      expect(Number(result.outputs.segments[1].flowFraction.toFixed(4))).assertEqual(0.3445);
      expect(Number(result.outputs.maxHeadLossSpread.toFixed(6))).assertEqual(0);
      expect(result.outputs.headLossSpreadRatio < 0.000001).assertTrue();
      expect(result.outputs.flowBalanceError < 0.0000000001).assertTrue();
      const formatted = format(result);
      expect(formatted.secondary.some((item) => item.label === '首段基准等效 K')).assertFalse();
    });

    it('includes per-segment local losses in series', 0, () => {
      const result = calculate({
        mode: 'series',
        density: 1000,
        viscosity: 1,
        totalFlow: 0.05,
        segments: [
          { diameter: 0.2, length: 100, roughness: 0.05, localK: 2 },
          { diameter: 0.15, length: 80, roughness: 0.05, localK: 1 }
        ]
      });
      expect(Number(result.outputs.segments[0].localHeadLoss.toFixed(4))).assertEqual(0.2582);
      expect(Number(result.outputs.segments[1].localHeadLoss.toFixed(4))).assertEqual(0.408);
      expect(Number(result.outputs.totalHeadLoss.toFixed(4))).assertEqual(5.3711);
    });

    it('conserves flow and equalizes head across three parallel branches', 0, () => {
      const result = calculate({
        mode: 'parallel',
        density: 998.2,
        viscosity: 1.002,
        totalFlow: 0.03,
        segments: [
          { diameter: 0.12, length: 40, roughness: 0.02, localK: 1.5 },
          { diameter: 0.1, length: 30, roughness: 0.02, localK: 0.5 },
          { diameter: 0.08, length: 20, roughness: 0.02, localK: 2 }
        ]
      });
      const flowSum = result.outputs.segments.reduce((sum, segment) => sum + segment.flow, 0);
      expect(result.outputs.converged).assertTrue();
      expect(Number(flowSum.toFixed(10))).assertEqual(0.03);
      expect(result.outputs.headLossSpreadRatio < 0.000001).assertTrue();
      expect(result.outputs.segments.every((segment) => segment.flow > 0)).assertTrue();
    });

    it('uses laminar friction factor and reports omitted local losses', 0, () => {
      const result = calculate({
        mode: 'series',
        density: 1000,
        viscosity: 100,
        totalFlow: 0.00001,
        segments: [
          { diameter: 0.1, length: 10, roughness: 0, localK: 0 },
          { diameter: 0.1, length: 20, roughness: 0, localK: 0 }
        ]
      });
      const first = result.outputs.segments[0];
      expect(first.reynolds < 2300).assertTrue();
      expect(Number(first.frictionFactor.toFixed(8))).assertEqual(Number((64 / first.reynolds).toFixed(8)));
      expect(result.warnings.some((warning) => warning.code === 'NO_LOCAL_LOSS')).assertTrue();
    });

    it('rejects fewer than two segments', 0, () => {
      const input: PipeSeriesParallelInput = {
        mode: 'series',
        density: 1000,
        viscosity: 1,
        totalFlow: 0.05,
        segments: [
          { diameter: 0.2, length: 100, roughness: 0.05, localK: 0 }
        ]
      };
      const validation = validate(input);
      expect(validation.valid).assertFalse();
    });

    it('rejects zero viscosity', 0, () => {
      const input: PipeSeriesParallelInput = {
        mode: 'series',
        density: 1000,
        viscosity: 0,
        totalFlow: 0.05,
        segments: [
          { diameter: 0.2, length: 100, roughness: 0.05, localK: 0 },
          { diameter: 0.15, length: 80, roughness: 0.05, localK: 0 }
        ]
      };
      const validation = validate(input);
      expect(validation.valid).assertFalse();
    });

    it('rejects negative roughness', 0, () => {
      const input: PipeSeriesParallelInput = {
        mode: 'parallel',
        density: 1000,
        viscosity: 1,
        totalFlow: 0.05,
        segments: [
          { diameter: 0.2, length: 100, roughness: -0.05, localK: 0 },
          { diameter: 0.15, length: 80, roughness: 0.05, localK: 0 }
        ]
      };
      const validation = validate(input);
      expect(validation.valid).assertFalse();
    });

    it('rejects negative local K', 0, () => {
      const validation = validate({
        mode: 'parallel',
        density: 1000,
        viscosity: 1,
        totalFlow: 0.05,
        segments: [
          { diameter: 0.2, length: 100, roughness: 0.05, localK: -0.1 },
          { diameter: 0.15, length: 80, roughness: 0.05, localK: 0 }
        ]
      });
      expect(validation.valid).assertFalse();
    });
  });
}
