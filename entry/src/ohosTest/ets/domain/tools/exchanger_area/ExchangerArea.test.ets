import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  validate
} from '../../../../../main/ets/domain/tools/exchanger_area/ExchangerArea';
import { ExchangerAreaInput } from '../../../../../main/ets/domain/tools/exchanger_area/ExchangerAreaTypes';

export default function exchangerAreaTest() {
  describe('exchangerArea', () => {
    it('calculates default kW heat duty case', 0, () => {
      const input: ExchangerAreaInput = {
        heatDuty: 100,
        heatDutyUnit: 'kW',
        overallCoefficient: 500,
        lmtd: 30,
        correctionFactor: 1,
        presetId: 'water_oil'
      };
      const result = calculate(input);
      expect(Number(result.outputs.heatDutyW.toFixed(0))).assertEqual(100000);
      expect(Number(result.outputs.area.toFixed(3))).assertEqual(6.667);
      expect(Number(result.outputs.effectiveTemperatureDifference.toFixed(3))).assertEqual(30);
    });

    it('calculates W heat duty case with correction factor', 0, () => {
      const input: ExchangerAreaInput = {
        heatDuty: 60000,
        heatDutyUnit: 'W',
        overallCoefficient: 1000,
        lmtd: 20,
        correctionFactor: 0.8,
        presetId: 'steam_water'
      };
      const result = calculate(input);
      expect(Number(result.outputs.heatDutyW.toFixed(0))).assertEqual(60000);
      expect(Number(result.outputs.effectiveTemperatureDifference.toFixed(3))).assertEqual(16);
      expect(Number(result.outputs.area.toFixed(3))).assertEqual(3.75);
    });

    it('warns when U is outside selected preset range', 0, () => {
      const input: ExchangerAreaInput = {
        heatDuty: 100,
        heatDutyUnit: 'kW',
        overallCoefficient: 100,
        lmtd: 30,
        correctionFactor: 1,
        presetId: 'gas_gas'
      };
      const result = calculate(input);
      expect(result.warnings.find((warning) => warning.code === 'U_OUTSIDE_PRESET_RANGE') !== undefined).assertTrue();
    });

    it('warns when correction factor is low', 0, () => {
      const input: ExchangerAreaInput = {
        heatDuty: 100,
        heatDutyUnit: 'kW',
        overallCoefficient: 500,
        lmtd: 30,
        correctionFactor: 0.7,
        presetId: 'water_oil'
      };
      const result = calculate(input);
      expect(result.warnings.find((warning) => warning.code === 'LOW_LMTD_CORRECTION_FACTOR') !== undefined).assertTrue();
    });

    it('rejects invalid inputs', 0, () => {
      const invalidQ = validate({
        heatDuty: 0,
        heatDutyUnit: 'kW',
        overallCoefficient: 500,
        lmtd: 30,
        correctionFactor: 1
      });
      const invalidU = validate({
        heatDuty: 100,
        heatDutyUnit: 'kW',
        overallCoefficient: 0,
        lmtd: 30,
        correctionFactor: 1
      });
      const invalidFt = validate({
        heatDuty: 100,
        heatDutyUnit: 'kW',
        overallCoefficient: 500,
        lmtd: 30,
        correctionFactor: 1.2
      });
      expect(invalidQ.valid).assertFalse();
      expect(invalidU.errors.find((issue) => issue.field === 'overallCoefficient') !== undefined).assertTrue();
      expect(invalidFt.errors.find((issue) => issue.code === 'INVALID_CORRECTION_FACTOR') !== undefined).assertTrue();
    });
  });
}
