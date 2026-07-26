import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  format,
  validate
} from '../../../../../main/ets/domain/tools/condensate_load/CondensateLoad';

export default function condensateLoadTest() {
  describe('condensateLoad', () => {
    it('calculates operating and design condensate load', 0, () => {
      const result = calculate({
        heatLoadKw: 100,
        latentHeatKjKg: 2257,
        loadFactor: 1.5
      });
      expect(Number(result.outputs.operatingCondensateKgH.toFixed(1))).assertEqual(159.5);
      expect(Number(result.outputs.designCondensateKgH.toFixed(1))).assertEqual(239.3);
      expect(Number(result.outputs.designCondensateTH.toFixed(4))).assertEqual(0.2393);
    });

    it('uses operating load when factor is one', 0, () => {
      const result = calculate({
        heatLoadKw: 100,
        latentHeatKjKg: 2257,
        loadFactor: 1
      });
      expect(Number(result.outputs.designCondensateKgH.toFixed(1))).assertEqual(159.5);
    });

    it('warns for unusual latent heat and high load factor', 0, () => {
      const result = calculate({
        heatLoadKw: 100,
        latentHeatKjKg: 900,
        loadFactor: 2.5
      });
      expect(result.warnings.find((warning) => warning.code === 'UNUSUAL_LATENT_HEAT') !== undefined).assertTrue();
      expect(result.warnings.find((warning) => warning.code === 'HIGH_LOAD_FACTOR') !== undefined).assertTrue();
    });

    it('formats design condensate load as primary result', 0, () => {
      const result = calculate({
        heatLoadKw: 100,
        latentHeatKjKg: 2257,
        loadFactor: 1.5
      });
      const formatted = format(result);
      expect(formatted.primary.label).assertEqual('设计冷凝水量');
      expect(formatted.primary.unit).assertEqual('kg/h');
      expect(formatted.secondary.find((item) => item.label === '运行冷凝水量') !== undefined).assertTrue();
    });

    it('rejects invalid heat load, latent heat, and load factor', 0, () => {
      const invalidLoad = validate({
        heatLoadKw: 0,
        latentHeatKjKg: 2257,
        loadFactor: 1.5
      });
      const invalidLatentHeat = validate({
        heatLoadKw: 100,
        latentHeatKjKg: 0,
        loadFactor: 1.5
      });
      const invalidFactor = validate({
        heatLoadKw: 100,
        latentHeatKjKg: 2257,
        loadFactor: 3.5
      });
      expect(invalidLoad.valid).assertFalse();
      expect(invalidLoad.errors.find((issue) => issue.field === 'heatLoadKw') !== undefined).assertTrue();
      expect(invalidLatentHeat.valid).assertFalse();
      expect(invalidLatentHeat.errors.find((issue) => issue.field === 'latentHeatKjKg') !== undefined).assertTrue();
      expect(invalidFactor.valid).assertFalse();
      expect(invalidFactor.errors.find((issue) => issue.code === 'LOAD_FACTOR_TOO_HIGH') !== undefined).assertTrue();
    });
  });
}
