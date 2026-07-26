import { describe, expect, it } from '@ohos/hypium';
import { calculate, format, selectMotorPower, validate } from '../../../../../main/ets/domain/tools/fan_power/FanPower';
import { FanPowerInput } from '../../../../../main/ets/domain/tools/fan_power/FanPowerTypes';

export default function fanPowerTest() {
  describe('fanPower', () => {
    it('calculates the separated fan and transmission power chain', 0, () => {
      const input: FanPowerInput = {
        flow: 5000,
        totalPressure: 1200,
        fanTotalEfficiencyPercent: 75,
        transmissionEfficiencyPercent: 98,
        safetyFactor: 1.15
      };
      const result = calculate(input);
      expect(Number(result.outputs.airPower.toFixed(3))).assertEqual(1.667);
      expect(Number(result.outputs.fanShaftPower.toFixed(3))).assertEqual(2.222);
      expect(Number(result.outputs.transmissionInputPower.toFixed(3))).assertEqual(2.268);
      expect(Number(result.outputs.calculatedMotorPower.toFixed(3))).assertEqual(2.608);
      expect(result.outputs.recommendedMotorPower).assertEqual(3);
      expect(result.outputs.motorGradeAvailable).assertTrue();
    });

    it('uses and identifies defaults when optional selection factors are omitted', 0, () => {
      const input: FanPowerInput = {
        flow: 5000,
        totalPressure: 1200,
        fanTotalEfficiencyPercent: 75
      };
      const result = calculate(input);
      expect(result.outputs.transmissionEfficiencyPercent).assertEqual(98);
      expect(result.outputs.safetyFactor).assertEqual(1.15);
      expect(result.warnings.some((warning) => warning.code === 'DEFAULT_TRANSMISSION_EFFICIENCY')).assertTrue();
      expect(result.warnings.some((warning) => warning.code === 'DEFAULT_SAFETY_FACTOR')).assertTrue();
    });

    it('selects only an adequate listed motor grade', 0, () => {
      expect(selectMotorPower(0.36)).assertEqual(0.37);
      expect(selectMotorPower(2.61)).assertEqual(3);
      expect(selectMotorPower(1000)).assertEqual(1000);
      expect(selectMotorPower(1000.01)).assertEqual(0);
    });

    it('does not present a fabricated standard grade above the table ceiling', 0, () => {
      const input: FanPowerInput = {
        flow: 5000000,
        totalPressure: 1200,
        fanTotalEfficiencyPercent: 75,
        transmissionEfficiencyPercent: 98,
        safetyFactor: 1.15
      };
      const result = calculate(input);
      const formatted = format(result);
      expect(result.outputs.calculatedMotorPower > 1000).assertTrue();
      expect(result.outputs.recommendedMotorPower).assertEqual(0);
      expect(result.outputs.motorGradeAvailable).assertFalse();
      expect(formatted.primary.label).assertEqual('电机需求输出');
      expect(result.warnings.some((warning) => warning.code === 'MOTOR_POWER_OUT_OF_RANGE')).assertTrue();
    });

    it('warns for low and unusually high total efficiency', 0, () => {
      const low: FanPowerInput = {
        flow: 5000, totalPressure: 1200, fanTotalEfficiencyPercent: 45
      };
      const high: FanPowerInput = {
        flow: 5000, totalPressure: 1200, fanTotalEfficiencyPercent: 91
      };
      expect(calculate(low).warnings.some((warning) => warning.code === 'LOW_FAN_EFFICIENCY')).assertTrue();
      expect(calculate(high).warnings.some((warning) => warning.code === 'HIGH_FAN_EFFICIENCY')).assertTrue();
    });

    it('rejects invalid pressure, efficiency, transmission, and safety factor', 0, () => {
      const badPressure: FanPowerInput = {
        flow: 5000, totalPressure: 0, fanTotalEfficiencyPercent: 75
      };
      const badFanEfficiency: FanPowerInput = {
        flow: 5000, totalPressure: 1200, fanTotalEfficiencyPercent: 0
      };
      const badTransmission: FanPowerInput = {
        flow: 5000, totalPressure: 1200, fanTotalEfficiencyPercent: 75,
        transmissionEfficiencyPercent: 101
      };
      const badFactor: FanPowerInput = {
        flow: 5000, totalPressure: 1200, fanTotalEfficiencyPercent: 75,
        safetyFactor: 0.99
      };
      expect(validate(badPressure).valid).assertFalse();
      expect(validate(badFanEfficiency).valid).assertFalse();
      expect(validate(badTransmission).valid).assertFalse();
      expect(validate(badFactor).valid).assertFalse();
    });
  });
}
