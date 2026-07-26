import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  validate
} from '../../../../../main/ets/domain/tools/heat_conduction/HeatConduction';
import { HeatConductionInput } from '../../../../../main/ets/domain/tools/heat_conduction/HeatConductionTypes';

export default function heatConductionTest() {
  describe('heatConduction', () => {
    it('calculates reference plane-wall conduction case', 0, () => {
      const input: HeatConductionInput = {
        thermalConductivity: 45,
        area: 2,
        temperatureDifference: 100,
        thickness: 0.01,
        meanTemperature: 20,
        materialId: 'carbon_steel'
      };
      const result = calculate(input);
      expect(Number(result.outputs.heatFlow.toFixed(0))).assertEqual(900000);
      expect(Number(result.outputs.heatFlux.toFixed(0))).assertEqual(450000);
      expect(Number(result.outputs.thermalResistance.toFixed(6))).assertEqual(0.000111);
      expect(result.warnings.find((warning) => warning.code === 'HIGH_HEAT_FLUX') !== undefined).assertTrue();
    });

    it('calculates insulation case with low heat flux', 0, () => {
      const input: HeatConductionInput = {
        thermalConductivity: 0.04,
        area: 10,
        temperatureDifference: 50,
        thickness: 0.1,
        meanTemperature: 20,
        materialId: 'glass_wool'
      };
      const result = calculate(input);
      expect(Number(result.outputs.heatFlow.toFixed(3))).assertEqual(200);
      expect(Number(result.outputs.heatFlux.toFixed(3))).assertEqual(20);
      expect(Number(result.outputs.thermalResistance.toFixed(3))).assertEqual(0.25);
      expect(Number(result.outputs.conductance.toFixed(3))).assertEqual(4);
    });

    it('preserves negative heat-flow direction', 0, () => {
      const input: HeatConductionInput = {
        thermalConductivity: 1,
        area: 1,
        temperatureDifference: -10,
        thickness: 0.2,
        meanTemperature: 20
      };
      const result = calculate(input);
      expect(Number(result.outputs.heatFlow.toFixed(3))).assertEqual(-50);
      expect(Number(result.outputs.heatFlux.toFixed(3))).assertEqual(-50);
      expect(result.warnings.find((warning) => warning.code === 'NEGATIVE_TEMPERATURE_DIFFERENCE') !== undefined).assertTrue();
    });

    it('accepts zero temperature difference as zero heat flow', 0, () => {
      const result = calculate({
        thermalConductivity: 1, area: 1, temperatureDifference: 0,
        thickness: 0.1, meanTemperature: 20
      });
      expect(Number(result.outputs.heatFlow.toFixed(1))).assertEqual(0);
      expect(result.outputs.directionLabel).assertEqual('无净导热');
      expect(result.warnings.find((warning) => warning.code === 'ZERO_HEAT_FLOW') !== undefined).assertTrue();
    });

    it('rejects mismatched material identity and warns above preset temperature', 0, () => {
      const mismatch = validate({
        thermalConductivity: 40, area: 1, temperatureDifference: 10,
        thickness: 0.1, meanTemperature: 20, materialId: 'carbon_steel'
      });
      const highTemperature = calculate({
        thermalConductivity: 0.024, area: 1, temperatureDifference: 10,
        thickness: 0.1, meanTemperature: 121, materialId: 'polyurethane'
      });
      expect(mismatch.valid).assertFalse();
      expect(mismatch.errors.find((issue) => issue.code === 'MATERIAL_PROPERTY_MISMATCH') !== undefined).assertTrue();
      expect(highTemperature.warnings.find((warning) => warning.code === 'MATERIAL_TEMPERATURE_EXCEEDED') !== undefined).assertTrue();
    });

    it('uses a strict high-heat-flux warning boundary', 0, () => {
      const atBoundary = calculate({
        thermalConductivity: 1, area: 1, temperatureDifference: 2000,
        thickness: 0.1, meanTemperature: 20
      });
      const aboveBoundary = calculate({
        thermalConductivity: 1, area: 1, temperatureDifference: 2000.01,
        thickness: 0.1, meanTemperature: 20
      });
      expect(atBoundary.warnings.find((warning) => warning.code === 'HIGH_HEAT_FLUX') === undefined).assertTrue();
      expect(aboveBoundary.warnings.find((warning) => warning.code === 'HIGH_HEAT_FLUX') !== undefined).assertTrue();
    });

    it('rejects invalid inputs', 0, () => {
      const invalidK = validate({
        thermalConductivity: 0,
        area: 1,
        temperatureDifference: 10,
        thickness: 0.1,
        meanTemperature: 20
      });
      const invalidArea = validate({
        thermalConductivity: 1,
        area: 0,
        temperatureDifference: 10,
        thickness: 0.1,
        meanTemperature: 20
      });
      const invalidMeanTemperature = validate({
        thermalConductivity: 1,
        area: 1,
        temperatureDifference: 10,
        thickness: 0.1,
        meanTemperature: -274
      });
      const invalidThickness = validate({
        thermalConductivity: 1,
        area: 1,
        temperatureDifference: 10,
        thickness: 0,
        meanTemperature: 20
      });
      expect(invalidK.valid).assertFalse();
      expect(invalidArea.errors.find((issue) => issue.field === 'area') !== undefined).assertTrue();
      expect(invalidMeanTemperature.errors.find((issue) => issue.code === 'INVALID_MEAN_TEMPERATURE') !== undefined).assertTrue();
      expect(invalidThickness.errors.find((issue) => issue.field === 'thickness') !== undefined).assertTrue();
    });
  });
}
