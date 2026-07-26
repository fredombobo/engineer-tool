import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  validate
} from '../../../../../main/ets/domain/tools/safety_valve_relief/SafetyValveRelief';
import { SafetyValveReliefInput } from '../../../../../main/ets/domain/tools/safety_valve_relief/SafetyValveReliefTypes';

export default function safetyValveReliefTest() {
  describe('safetyValveRelief', () => {
    it('calculates gas relief area with API 520 reference formula', 0, () => {
      const input: SafetyValveReliefInput = {
        mode: 'gas',
        massFlow: 500,
        molecularWeight: 29,
        temperature: 323,
        compressibility: 1,
        heatCapacityRatio: 1.4,
        upstreamPressure: 1000,
        downstreamPressure: 200,
        dischargeCoefficient: 0.975,
        backPressureFactor: 1,
        combinationFactor: 1
      };
      const result = calculate(input);
      expect(Number(result.outputs.gasCoefficient.toFixed(5))).assertEqual(0.02703);
      expect(Number(result.outputs.area.toFixed(3))).assertEqual(63.31);
      expect(Number(result.outputs.criticalPressureRatio.toFixed(4))).assertEqual(0.5283);
      expect(Number(result.outputs.actualPressureRatio.toFixed(1))).assertEqual(0.2);
      expect(result.outputs.isCriticalFlow).assertTrue();
      expect(result.warnings.find((warning) => warning.code === 'CERTIFIED_PSV_DESIGN_REQUIRED') !== undefined).assertTrue();
    });

    it('calculates liquid relief area from flow and pressure drop', 0, () => {
      const input: SafetyValveReliefInput = {
        mode: 'liquid',
        liquidFlowRate: 10,
        liquidDensity: 1000,
        upstreamPressure: 1000,
        downstreamPressure: 200,
        dischargeCoefficient: 0.62,
        viscosityFactor: 1,
        combinationFactor: 1
      };
      const result = calculate(input);
      expect(Number(result.outputs.specificGravity.toFixed(4))).assertEqual(1);
      expect(Number(result.outputs.deltaP.toFixed(1))).assertEqual(800);
      expect(Number(result.outputs.area.toFixed(3))).assertEqual(111.94);
      expect(result.warnings.find((warning) => warning.code === 'LIQUID_CORRECTIONS_NOT_MODELED') !== undefined).assertTrue();
    });

    it('calculates fire case heat input, mass flow, and relief area', 0, () => {
      const input: SafetyValveReliefInput = {
        mode: 'fire',
        wettedArea: 50,
        environmentalFactor: 1,
        latentHeat: 2257,
        molecularWeight: 29,
        temperature: 323,
        compressibility: 1,
        heatCapacityRatio: 1.4,
        upstreamPressure: 1000,
        downstreamPressure: 200,
        dischargeCoefficient: 0.975,
        backPressureFactor: 1,
        combinationFactor: 1
      };
      const result = calculate(input);
      expect(Number(result.outputs.fireHeatInput.toFixed(0))).assertEqual(1068);
      expect(Number(result.outputs.fireMassFlow.toFixed(1))).assertEqual(1703.8);
      expect(Number(result.outputs.area.toFixed(3))).assertEqual(215.73);
      expect(result.warnings.find((warning) => warning.code === 'FIRE_SCENARIO_PRELIMINARY') !== undefined).assertTrue();
    });

    it('applies back pressure correction to gas area', 0, () => {
      const input: SafetyValveReliefInput = {
        mode: 'gas',
        massFlow: 500,
        molecularWeight: 29,
        temperature: 323,
        compressibility: 1,
        heatCapacityRatio: 1.4,
        upstreamPressure: 1000,
        downstreamPressure: 200,
        dischargeCoefficient: 0.975,
        backPressureFactor: 0.8,
        combinationFactor: 1
      };
      const result = calculate(input);
      expect(Number(result.outputs.area.toFixed(3))).assertEqual(79.137);
      expect(result.warnings.find((warning) => warning.code === 'BACK_PRESSURE_CORRECTION') !== undefined).assertTrue();
    });

    it('applies liquid viscosity and combination factors', 0, () => {
      const result = calculate({
        mode: 'liquid', liquidFlowRate: 10, liquidDensity: 1000,
        upstreamPressure: 1000, downstreamPressure: 200,
        dischargeCoefficient: 0.62, viscosityFactor: 0.8, combinationFactor: 0.8
      });
      expect(Number(result.outputs.area.toFixed(3))).assertEqual(174.906);
      expect(Number(result.outputs.viscosityFactor.toFixed(1))).assertEqual(0.8);
      expect(Number(result.outputs.combinationFactor.toFixed(1))).assertEqual(0.8);
    });

    it('rejects noncritical gas instead of applying the critical formula', 0, () => {
      const validation = validate({
        mode: 'gas', massFlow: 500, molecularWeight: 29, temperature: 323,
        compressibility: 1, heatCapacityRatio: 1.4, upstreamPressure: 1000,
        downstreamPressure: 600, dischargeCoefficient: 0.975,
        backPressureFactor: 1, combinationFactor: 1
      });
      expect(validation.valid).assertFalse();
      expect(validation.errors.find((issue) => issue.code === 'NONCRITICAL_GAS_UNSUPPORTED') !== undefined).assertTrue();
    });

    it('accepts the exact gas critical pressure ratio boundary', 0, () => {
      const criticalRatio = Math.pow(2 / 2.4, 1.4 / 0.4);
      const validation = validate({
        mode: 'gas', massFlow: 500, molecularWeight: 29, temperature: 323,
        compressibility: 1, heatCapacityRatio: 1.4, upstreamPressure: 1000,
        downstreamPressure: 1000 * criticalRatio, dischargeCoefficient: 0.975,
        backPressureFactor: 1, combinationFactor: 1
      });
      expect(validation.valid).assertTrue();
    });

    it('rejects invalid pressure and coefficient inputs', 0, () => {
      const invalidLiquidPressure = validate({
        mode: 'liquid',
        liquidFlowRate: 10,
        liquidDensity: 1000,
        upstreamPressure: 200,
        downstreamPressure: 200,
        dischargeCoefficient: 0.62
      });
      const invalidCoefficient = validate({
        mode: 'gas',
        massFlow: 500,
        molecularWeight: 29,
        temperature: 323,
        compressibility: 1,
        heatCapacityRatio: 1.4,
        upstreamPressure: 1000,
        downstreamPressure: 200,
        dischargeCoefficient: 1.2,
        backPressureFactor: 1,
        combinationFactor: 1
      });
      const invalidK = validate({
        mode: 'fire',
        wettedArea: 50,
        environmentalFactor: 1,
        latentHeat: 2257,
        molecularWeight: 29,
        temperature: 323,
        compressibility: 1,
        heatCapacityRatio: 1,
        upstreamPressure: 1000,
        downstreamPressure: 200,
        dischargeCoefficient: 0.975,
        backPressureFactor: 1,
        combinationFactor: 1
      });
      expect(invalidLiquidPressure.valid).assertFalse();
      expect(invalidLiquidPressure.errors.find((issue) => issue.code === 'DOWNSTREAM_NOT_LOWER') !== undefined).assertTrue();
      expect(invalidCoefficient.valid).assertFalse();
      expect(invalidCoefficient.errors.find((issue) => issue.code === 'INVALID_COEFFICIENT') !== undefined).assertTrue();
      expect(invalidK.valid).assertFalse();
      expect(invalidK.errors.find((issue) => issue.code === 'INVALID_HEAT_CAPACITY_RATIO') !== undefined).assertTrue();
    });
  });
}
