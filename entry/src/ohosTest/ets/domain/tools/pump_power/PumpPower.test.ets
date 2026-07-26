import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  estimateEfficiency,
  estimateSafetyFactor,
  format,
  selectMotorPower,
  validate
} from '../../../../../main/ets/domain/tools/pump_power/PumpPower';
import { PumpPowerInput } from '../../../../../main/ets/domain/tools/pump_power/PumpPowerTypes';

export default function pumpPowerTest() {
  describe('pumpPower', () => {
    it('calculates hydraulic, shaft, required, and standard motor power', 0, () => {
      const input: PumpPowerInput = {
        density: 1000,
        flow: 100,
        head: 50
      };
      const result = calculate(input);
      expect(Number(result.outputs.hydraulicPower.toFixed(3))).assertEqual(13.625);
      expect(Number(result.outputs.shaftPower.toFixed(3))).assertEqual(20.037);
      expect(Number(result.outputs.requiredMotorPower.toFixed(3))).assertEqual(25.046);
      expect(result.outputs.recommendedMotorPower).assertEqual(30);
      expect(result.outputs.efficiencyPercent).assertEqual(68);
      expect(result.outputs.safetyFactor).assertEqual(1.25);
      expect(result.warnings.some((warning) => warning.code === 'ESTIMATED_EFFICIENCY')).assertTrue();
      expect(result.warnings.some((warning) => warning.code === 'ESTIMATED_SAFETY_FACTOR')).assertTrue();
    });

    it('uses explicit efficiency and safety factor', 0, () => {
      const input: PumpPowerInput = {
        density: 1000,
        flow: 36,
        head: 20,
        efficiencyPercent: 60,
        safetyFactor: 1.2
      };
      const result = calculate(input);
      expect(Number(result.outputs.hydraulicPower.toFixed(3))).assertEqual(1.962);
      expect(Number(result.outputs.shaftPower.toFixed(3))).assertEqual(3.27);
      expect(Number(result.outputs.requiredMotorPower.toFixed(3))).assertEqual(3.924);
      expect(result.outputs.recommendedMotorPower).assertEqual(4);
    });

    it('selects efficiency, safety factor, and motor grade from tables', 0, () => {
      expect(estimateEfficiency(200)).assertEqual(0.74);
      expect(estimateEfficiency(2000)).assertEqual(0.85);
      expect(estimateSafetyFactor(3.7)).assertEqual(1.5);
      expect(estimateSafetyFactor(7.5)).assertEqual(1.35);
      expect(estimateSafetyFactor(22)).assertEqual(1.25);
      expect(estimateSafetyFactor(30)).assertEqual(1.15);
      expect(estimateSafetyFactor(56)).assertEqual(1.1);
      expect(selectMotorPower(18.6)).assertEqual(22);
      expect(selectMotorPower(1001)).assertEqual(0);
    });

    it('does not recommend an undersized motor above the grade table', 0, () => {
      const result = calculate({
        density: 1000,
        flow: 5000,
        head: 100,
        efficiencyPercent: 50,
        safetyFactor: 1.1
      });
      const formatted = format(result);
      expect(result.outputs.requiredMotorPower > 1000).assertTrue();
      expect(result.outputs.recommendedMotorPower).assertEqual(0);
      expect(result.outputs.recommendedMotorGrade).assertEqual('超出 1000 kW 档位表');
      expect(formatted.primary.label).assertEqual('计算所需电机功率');
      expect(result.warnings.some((warning) => warning.code === 'MOTOR_POWER_OUT_OF_RANGE')).assertTrue();
    });

    it('rejects invalid density', 0, () => {
      const input: PumpPowerInput = {
        density: 0,
        flow: 100,
        head: 50
      };
      const validation = validate(input);
      expect(validation.valid).assertFalse();
    });

    it('rejects invalid optional inputs', 0, () => {
      const input: PumpPowerInput = {
        density: 1000,
        flow: 100,
        head: 50,
        efficiencyPercent: 120,
        safetyFactor: 0.9
      };
      const validation = validate(input);
      expect(validation.valid).assertFalse();
    });
  });
}
