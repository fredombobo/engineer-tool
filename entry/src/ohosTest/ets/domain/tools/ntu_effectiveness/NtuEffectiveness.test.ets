import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  validate
} from '../../../../../main/ets/domain/tools/ntu_effectiveness/NtuEffectiveness';
import { NtuEffectivenessInput, NtuExchangerType } from '../../../../../main/ets/domain/tools/ntu_effectiveness/NtuEffectivenessTypes';

export default function ntuEffectivenessTest() {
  describe('ntuEffectiveness', () => {
    it('calculates default counter-flow effectiveness', 0, () => {
      const input: NtuEffectivenessInput = {
        hotCapacityRate: 5000,
        coldCapacityRate: 8000,
        overallCoefficient: 500,
        area: 20,
        exchangerType: 'counter'
      };
      const result = calculate(input);
      expect(Number(result.outputs.cMin.toFixed(3))).assertEqual(5000);
      expect(Number(result.outputs.cMax.toFixed(3))).assertEqual(8000);
      expect(Number(result.outputs.capacityRatio.toFixed(3))).assertEqual(0.625);
      expect(Number(result.outputs.ntu.toFixed(3))).assertEqual(2);
      expect(Number(result.outputs.effectiveness.toFixed(6))).assertEqual(0.74866);
      expect(Number(result.outputs.actualHeatDutyPerKelvin.toFixed(3))).assertEqual(3743.298);
    });

    it('calculates parallel-flow effectiveness and emits flow warning', 0, () => {
      const result = calculate({
        hotCapacityRate: 5000,
        coldCapacityRate: 8000,
        overallCoefficient: 500,
        area: 20,
        exchangerType: 'parallel'
      });
      expect(Number(result.outputs.effectiveness.toFixed(6))).assertEqual(0.591524);
      expect(result.warnings.find((warning) => warning.code === 'PARALLEL_EFFECTIVENESS_LIMIT') !== undefined).assertTrue();
    });

    it('calculates shell-tube and cross-flow arrangements', 0, () => {
      const shellTube = calculate({
        hotCapacityRate: 5000,
        coldCapacityRate: 8000,
        overallCoefficient: 500,
        area: 20,
        exchangerType: 'shellTube1'
      });
      const crossFlow = calculate({
        hotCapacityRate: 5000,
        coldCapacityRate: 8000,
        overallCoefficient: 500,
        area: 20,
        exchangerType: 'crossFlowBothUnmixed'
      });
      expect(Number(shellTube.outputs.effectiveness.toFixed(6))).assertEqual(0.655616);
      expect(Number(crossFlow.outputs.effectiveness.toFixed(6))).assertEqual(0.706653);
      expect(shellTube.warnings.find((warning) => warning.code === 'ARRANGEMENT_CORRELATION_ASSUMPTION') !== undefined).assertTrue();
      expect(crossFlow.warnings.find((warning) => warning.code === 'ARRANGEMENT_CORRELATION_ASSUMPTION') !== undefined).assertTrue();
    });

    it('uses counter-flow Cr near 1 limit formula', 0, () => {
      const result = calculate({
        hotCapacityRate: 5000,
        coldCapacityRate: 5000,
        overallCoefficient: 500,
        area: 20,
        exchangerType: 'counter'
      });
      expect(Number(result.outputs.capacityRatio.toFixed(3))).assertEqual(1);
      expect(Number(result.outputs.effectiveness.toFixed(6))).assertEqual(0.666667);
      expect(result.warnings.find((warning) => warning.code === 'CAPACITY_RATIO_NEAR_ONE') !== undefined).assertTrue();
    });

    it('warns about low and high NTU ranges', 0, () => {
      const low = calculate({
        hotCapacityRate: 5000,
        coldCapacityRate: 8000,
        overallCoefficient: 20,
        area: 20,
        exchangerType: 'counter'
      });
      const high = calculate({
        hotCapacityRate: 5000,
        coldCapacityRate: 8000,
        overallCoefficient: 2000,
        area: 20,
        exchangerType: 'counter'
      });
      expect(low.warnings.find((warning) => warning.code === 'LOW_NTU') !== undefined).assertTrue();
      expect(high.warnings.find((warning) => warning.code === 'HIGH_NTU_PLATEAU') !== undefined).assertTrue();
    });

    it('rejects invalid inputs and exchanger types', 0, () => {
      const invalidCapacity = validate({
        hotCapacityRate: 0,
        coldCapacityRate: 8000,
        overallCoefficient: 500,
        area: 20,
        exchangerType: 'counter'
      });
      const invalidType = validate({
        hotCapacityRate: 5000,
        coldCapacityRate: 8000,
        overallCoefficient: 500,
        area: 20,
        exchangerType: 'bad' as NtuExchangerType
      });
      expect(invalidCapacity.valid).assertFalse();
      expect(invalidCapacity.errors.find((issue) => issue.field === 'hotCapacityRate') !== undefined).assertTrue();
      expect(invalidType.valid).assertFalse();
      expect(invalidType.errors.find((issue) => issue.code === 'INVALID_EXCHANGER_TYPE') !== undefined).assertTrue();
    });
  });
}
