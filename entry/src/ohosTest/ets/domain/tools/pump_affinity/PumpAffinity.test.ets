import { describe, expect, it } from '@ohos/hypium';
import { calculate, validate } from '../../../../../main/ets/domain/tools/pump_affinity/PumpAffinity';
import { PumpAffinityInput, PumpAffinityTargetMode } from '../../../../../main/ets/domain/tools/pump_affinity/PumpAffinityTypes';

export default function pumpAffinityTest() {
  describe('pumpAffinity', () => {
    it('calculates target condition from target speed', 0, () => {
      const input: PumpAffinityInput = {
        flow1: 100, head1: 50, power1: 22, speed1: 2950,
        targetMode: 'speed', targetValue: 1480
      };
      const result = calculate(input);
      expect(Number(result.outputs.speedRatio.toFixed(4))).assertEqual(0.5017);
      expect(Number(result.outputs.speed2.toFixed(2))).assertEqual(1480);
      expect(Number(result.outputs.flow2.toFixed(3))).assertEqual(50.169);
      expect(Number(result.outputs.head2.toFixed(3))).assertEqual(12.585);
      expect(Number(result.outputs.power2.toFixed(3))).assertEqual(2.778);
      expect(result.warnings.some((warning) => warning.code === 'LARGE_SPEED_CHANGE')).assertTrue();
    });

    it('solves speed from target flow', 0, () => {
      const input: PumpAffinityInput = {
        flow1: 100, head1: 50, power1: 22, speed1: 1000,
        targetMode: 'flow', targetValue: 120
      };
      const result = calculate(input);
      expect(Number(result.outputs.speed2.toFixed(3))).assertEqual(1200);
      expect(Number(result.outputs.flow2.toFixed(3))).assertEqual(120);
      expect(Number(result.outputs.head2.toFixed(3))).assertEqual(72);
      expect(Number(result.outputs.power2.toFixed(3))).assertEqual(38.016);
    });

    it('solves speed from target head', 0, () => {
      const input: PumpAffinityInput = {
        flow1: 100, head1: 50, power1: 22, speed1: 1000,
        targetMode: 'head', targetValue: 72
      };
      const result = calculate(input);
      expect(Number(result.outputs.speedRatio.toFixed(4))).assertEqual(1.2);
      expect(Number(result.outputs.speed2.toFixed(3))).assertEqual(1200);
      expect(Number(result.outputs.flow2.toFixed(3))).assertEqual(120);
      expect(Number(result.outputs.power2.toFixed(3))).assertEqual(38.016);
    });

    it('solves speed from target shaft power', 0, () => {
      const input: PumpAffinityInput = {
        flow1: 100, head1: 50, power1: 22, speed1: 1000,
        targetMode: 'power', targetValue: 38.016
      };
      const result = calculate(input);
      expect(Number(result.outputs.speedRatio.toFixed(4))).assertEqual(1.2);
      expect(Number(result.outputs.speed2.toFixed(3))).assertEqual(1200);
      expect(Number(result.outputs.flow2.toFixed(3))).assertEqual(120);
      expect(Number(result.outputs.head2.toFixed(3))).assertEqual(72);
    });

    it('keeps exact unchanged and 20 percent boundaries out of large-change warning', 0, () => {
      const unchanged: PumpAffinityInput = {
        flow1: 100, head1: 50, power1: 22, speed1: 1000,
        targetMode: 'speed', targetValue: 1000
      };
      const lowerBoundary: PumpAffinityInput = {
        flow1: 100, head1: 50, power1: 22, speed1: 1000,
        targetMode: 'speed', targetValue: 800
      };
      const unchangedResult = calculate(unchanged);
      const boundaryResult = calculate(lowerBoundary);
      expect(unchangedResult.outputs.flow2).assertEqual(100);
      expect(unchangedResult.warnings.some((warning) => warning.code === 'LARGE_SPEED_CHANGE')).assertFalse();
      expect(boundaryResult.warnings.some((warning) => warning.code === 'LARGE_SPEED_CHANGE')).assertFalse();
    });

    it('warns for any speed increase and for changes beyond 20 percent', 0, () => {
      const input: PumpAffinityInput = {
        flow1: 100, head1: 50, power1: 22, speed1: 1000,
        targetMode: 'speed', targetValue: 1201
      };
      const result = calculate(input);
      expect(result.warnings.some((warning) => warning.code === 'OVERSPEED_REVIEW')).assertTrue();
      expect(result.warnings.some((warning) => warning.code === 'LARGE_SPEED_CHANGE')).assertTrue();
      expect(result.warnings.some((warning) => warning.code === 'AFFINITY_ESTIMATE')).assertTrue();
    });

    it('rejects invalid source or target values and unsupported mode', 0, () => {
      const invalidSource: PumpAffinityInput = {
        flow1: 100, head1: 50, power1: 22, speed1: 0,
        targetMode: 'speed', targetValue: 1480
      };
      const invalidTarget: PumpAffinityInput = {
        flow1: 100, head1: 50, power1: 22, speed1: 1000,
        targetMode: 'flow', targetValue: 0
      };
      const invalidMode: PumpAffinityInput = {
        flow1: 100, head1: 50, power1: 22, speed1: 1000,
        targetMode: 'bad' as PumpAffinityTargetMode, targetValue: 1000
      };
      expect(validate(invalidSource).valid).assertFalse();
      expect(validate(invalidTarget).valid).assertFalse();
      expect(validate(invalidMode).valid).assertFalse();
    });
  });
}
