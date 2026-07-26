import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  format,
  validate
} from '../../../../../main/ets/domain/tools/heat_loss/HeatLoss';
import { HeatLossInput } from '../../../../../main/ets/domain/tools/heat_loss/HeatLossTypes';

export default function heatLossTest() {
  describe('heatLoss', () => {
    it('calculates reference rock wool heat loss', 0, () => {
      const input: HeatLossInput = {
        innerTemperature: 150,
        ambientTemperature: 25,
        thermalConductivity: 0.044,
        insulationThickness: 0.05,
        outerConvectionCoefficient: 10,
        area: 10,
        materialId: 'rock_wool'
      };
      const result = calculate(input);
      expect(Number(result.outputs.temperatureDifference.toFixed(3))).assertEqual(125);
      expect(Number(result.outputs.conductionResistance.toFixed(6))).assertEqual(1.136364);
      expect(Number(result.outputs.convectionResistance.toFixed(6))).assertEqual(0.1);
      expect(Number(result.outputs.totalResistance.toFixed(6))).assertEqual(1.236364);
      expect(Number(result.outputs.heatFlux.toFixed(3))).assertEqual(101.103);
      expect(Number(result.outputs.heatLoss.toFixed(1))).assertEqual(1011);
      expect(Number(result.outputs.heatLossKw.toFixed(3))).assertEqual(1.011);
      expect(Number(result.outputs.surfaceTemperature.toFixed(2))).assertEqual(35.11);
      expect(result.warnings.find((warning) => warning.code === 'PLANE_WALL_APPROXIMATION') !== undefined).assertTrue();
    });

    it('calculates low-conductivity aerogel case', 0, () => {
      const result = calculate({
        innerTemperature: 150,
        ambientTemperature: 25,
        thermalConductivity: 0.018,
        insulationThickness: 0.05,
        outerConvectionCoefficient: 10,
        area: 10,
        materialId: 'aerogel_blanket'
      });
      expect(Number(result.outputs.heatFlux.toFixed(3))).assertEqual(43.436);
      expect(Number(result.outputs.heatLoss.toFixed(1))).assertEqual(434.4);
      expect(Number(result.outputs.surfaceTemperature.toFixed(2))).assertEqual(29.34);
    });

    it('warns about hot surface and high heat flux', 0, () => {
      const result = calculate({
        innerTemperature: 300,
        ambientTemperature: 25,
        thermalConductivity: 0.2,
        insulationThickness: 0.02,
        outerConvectionCoefficient: 20,
        area: 20
      });
      expect(Number(result.outputs.surfaceTemperature.toFixed(1))).assertEqual(116.7);
      expect(result.warnings.find((warning) => warning.code === 'HOT_SURFACE_TEMPERATURE') !== undefined).assertTrue();
      expect(result.warnings.find((warning) => warning.code === 'HIGH_HEAT_FLUX') !== undefined).assertTrue();
    });

    it('warns about material temperature limit', 0, () => {
      const result = calculate({
        innerTemperature: 180,
        ambientTemperature: 25,
        thermalConductivity: 0.024,
        insulationThickness: 0.05,
        outerConvectionCoefficient: 10,
        area: 10,
        materialId: 'polyurethane_foam'
      });
      expect(result.warnings.find((warning) => warning.code === 'MATERIAL_TEMPERATURE_LIMIT') !== undefined).assertTrue();
    });

    it('formats primary and source fields', 0, () => {
      const formatted = format(calculate({
        innerTemperature: 150,
        ambientTemperature: 25,
        thermalConductivity: 0.044,
        insulationThickness: 0.05,
        outerConvectionCoefficient: 10,
        area: 10,
        materialId: 'rock_wool'
      }));
      expect(formatted.primary.value).assertEqual('1011');
      expect(formatted.primary.unit).assertEqual('W');
      expect(formatted.source.indexOf('status=partial') >= 0).assertTrue();
    });

    it('rejects invalid inputs', 0, () => {
      const invalidTemperature = validate({
        innerTemperature: 20,
        ambientTemperature: 25,
        thermalConductivity: 0.044,
        insulationThickness: 0.05,
        outerConvectionCoefficient: 10,
        area: 10
      });
      const invalidConductivity = validate({
        innerTemperature: 150,
        ambientTemperature: 25,
        thermalConductivity: 0,
        insulationThickness: 0.05,
        outerConvectionCoefficient: 10,
        area: 10
      });
      const invalidArea = validate({
        innerTemperature: 150,
        ambientTemperature: 25,
        thermalConductivity: 0.044,
        insulationThickness: 0.05,
        outerConvectionCoefficient: 10,
        area: 0
      });
      expect(invalidTemperature.valid).assertFalse();
      expect(invalidTemperature.errors.find((issue) => issue.code === 'INNER_NOT_HOTTER_THAN_AMBIENT') !== undefined).assertTrue();
      expect(invalidConductivity.valid).assertFalse();
      expect(invalidConductivity.errors.find((issue) => issue.field === 'thermalConductivity') !== undefined).assertTrue();
      expect(invalidArea.valid).assertFalse();
      expect(invalidArea.errors.find((issue) => issue.field === 'area') !== undefined).assertTrue();
    });
  });
}
