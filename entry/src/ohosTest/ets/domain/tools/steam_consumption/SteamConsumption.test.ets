import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  format,
  validate
} from '../../../../../main/ets/domain/tools/steam_consumption/SteamConsumption';

export default function steamConsumptionTest() {
  describe('steamConsumption', () => {
    it('calculates theoretical and actual steam consumption', 0, () => {
      const result = calculate({
        heatLoadKw: 100,
        steamEnthalpyKjKg: 2746,
        condensateEnthalpyKjKg: 419,
        thermalEfficiencyPercent: 90
      });
      expect(Number(result.outputs.enthalpyDropKjKg.toFixed(1))).assertEqual(2327);
      expect(Number(result.outputs.theoreticalConsumptionKgH.toFixed(1))).assertEqual(154.7);
      expect(Number(result.outputs.actualConsumptionKgH.toFixed(1))).assertEqual(171.9);
      expect(Number(result.outputs.actualConsumptionTH.toFixed(4))).assertEqual(0.1719);
    });

    it('uses theory value when efficiency is 100 percent', 0, () => {
      const result = calculate({
        heatLoadKw: 100,
        steamEnthalpyKjKg: 2746,
        condensateEnthalpyKjKg: 419,
        thermalEfficiencyPercent: 100
      });
      expect(Number(result.outputs.actualConsumptionKgH.toFixed(1))).assertEqual(154.7);
    });

    it('warns for low enthalpy drop and low efficiency', 0, () => {
      const result = calculate({
        heatLoadKw: 100,
        steamEnthalpyKjKg: 900,
        condensateEnthalpyKjKg: 500,
        thermalEfficiencyPercent: 60
      });
      expect(result.warnings.find((warning) => warning.code === 'LOW_ENTHALPY_DROP') !== undefined).assertTrue();
      expect(result.warnings.find((warning) => warning.code === 'LOW_THERMAL_EFFICIENCY') !== undefined).assertTrue();
    });

    it('formats actual consumption as primary result', 0, () => {
      const result = calculate({
        heatLoadKw: 100,
        steamEnthalpyKjKg: 2746,
        condensateEnthalpyKjKg: 419,
        thermalEfficiencyPercent: 90
      });
      const formatted = format(result);
      expect(formatted.primary.label).assertEqual('实际蒸汽耗量');
      expect(formatted.primary.unit).assertEqual('kg/h');
      expect(formatted.secondary.find((item) => item.label === '焓差 deltaH') !== undefined).assertTrue();
    });

    it('rejects invalid heat load, enthalpy drop, and efficiency', 0, () => {
      const invalidLoad = validate({
        heatLoadKw: 0,
        steamEnthalpyKjKg: 2746,
        condensateEnthalpyKjKg: 419,
        thermalEfficiencyPercent: 90
      });
      const invalidDrop = validate({
        heatLoadKw: 100,
        steamEnthalpyKjKg: 419,
        condensateEnthalpyKjKg: 419,
        thermalEfficiencyPercent: 90
      });
      const invalidEfficiency = validate({
        heatLoadKw: 100,
        steamEnthalpyKjKg: 2746,
        condensateEnthalpyKjKg: 419,
        thermalEfficiencyPercent: 120
      });
      expect(invalidLoad.valid).assertFalse();
      expect(invalidLoad.errors.find((issue) => issue.field === 'heatLoadKw') !== undefined).assertTrue();
      expect(invalidDrop.valid).assertFalse();
      expect(invalidDrop.errors.find((issue) => issue.code === 'NON_POSITIVE_ENTHALPY_DROP') !== undefined).assertTrue();
      expect(invalidEfficiency.valid).assertFalse();
      expect(invalidEfficiency.errors.find((issue) => issue.code === 'EFFICIENCY_ABOVE_100') !== undefined).assertTrue();
    });
  });
}
