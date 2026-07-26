import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  effectiveEmissivityFor,
  format,
  validate
} from '../../../../../main/ets/domain/tools/radiation_ht/RadiationHt';
import { RadiationGeometryMode, RadiationHtInput } from '../../../../../main/ets/domain/tools/radiation_ht/RadiationHtTypes';

export default function radiationHtTest() {
  describe('radiationHt', () => {
    it('calculates default parallel-plate radiation heat transfer', 0, () => {
      const input: RadiationHtInput = {
        hotSurfaceTemperature: 300,
        coldSurfaceTemperature: 50,
        hotEmissivity: 0.9,
        coldEmissivity: 0.9,
        area: 2,
        geometryMode: 'parallel',
        viewFactor: 1
      };
      const result = calculate(input);
      expect(Number(result.outputs.effectiveEmissivity.toFixed(4))).assertEqual(0.8182);
      expect(Number(result.outputs.heatFlux.toFixed(3))).assertEqual(4500.59);
      expect(Number(result.outputs.heatTransfer.toFixed(3))).assertEqual(9001.181);
      expect(Number(result.outputs.radiationCoefficient.toFixed(3))).assertEqual(18.002);
      expect(result.warnings.find((warning) => warning.code === 'HIGH_SURFACE_TEMPERATURE') !== undefined).assertTrue();
    });

    it('calculates enclosure mode using hot-surface emissivity', 0, () => {
      const result = calculate({
        hotSurfaceTemperature: 300,
        coldSurfaceTemperature: 50,
        hotEmissivity: 0.9,
        coldEmissivity: 0.5,
        area: 2,
        geometryMode: 'enclosure',
        viewFactor: 1
      });
      expect(Number(result.outputs.effectiveEmissivity.toFixed(4))).assertEqual(0.9);
      expect(Number(result.outputs.heatTransfer.toFixed(3))).assertEqual(9901.299);
      expect(result.warnings.find((warning) => warning.code === 'ENCLOSURE_COLD_EMISSIVITY_IGNORED') !== undefined).assertTrue();
    });

    it('calculates general view-factor approximation', 0, () => {
      const input: RadiationHtInput = {
        hotSurfaceTemperature: 300,
        coldSurfaceTemperature: 50,
        hotEmissivity: 0.8,
        coldEmissivity: 0.7,
        area: 3,
        geometryMode: 'general',
        viewFactor: 0.6
      };
      const result = calculate(input);
      expect(Number(result.outputs.effectiveEmissivity.toFixed(4))).assertEqual(0.4264);
      expect(Number(result.outputs.heatTransfer.toFixed(3))).assertEqual(7036.456);
      expect(Number(result.outputs.radiationCoefficient.toFixed(3))).assertEqual(9.382);
      expect(result.warnings.find((warning) => warning.code === 'GENERAL_VIEW_FACTOR_APPROXIMATION') !== undefined).assertTrue();
    });

    it('warns for low emissivity and low view factor', 0, () => {
      const result = calculate({
        hotSurfaceTemperature: 150,
        coldSurfaceTemperature: 30,
        hotEmissivity: 0.18,
        coldEmissivity: 0.7,
        area: 5,
        geometryMode: 'general',
        viewFactor: 0.2
      });
      expect(result.outputs.effectiveEmissivity < 0.2).assertTrue();
      expect(result.warnings.find((warning) => warning.code === 'LOW_EMISSIVITY') !== undefined).assertTrue();
      expect(result.warnings.find((warning) => warning.code === 'LOW_VIEW_FACTOR') !== undefined).assertTrue();
    });

    it('formats heat transfer as the primary result', 0, () => {
      const result = calculate({
        hotSurfaceTemperature: 300,
        coldSurfaceTemperature: 50,
        hotEmissivity: 0.9,
        coldEmissivity: 0.9,
        area: 2,
        geometryMode: 'parallel',
        viewFactor: 1
      });
      const formatted = format(result);
      expect(formatted.primary.value).assertEqual('9001.2');
      expect(formatted.primary.unit).assertEqual('W');
      expect(formatted.secondary.find((item) => item.label === '有效发射率') !== undefined).assertTrue();
    });

    it('keeps effective-emissivity helper deterministic', 0, () => {
      const input: RadiationHtInput = {
        hotSurfaceTemperature: 80,
        coldSurfaceTemperature: 20,
        hotEmissivity: 0.9,
        coldEmissivity: 0.9,
        area: 1,
        geometryMode: 'parallel',
        viewFactor: 1
      };
      expect(Number(effectiveEmissivityFor(input).toFixed(4))).assertEqual(0.8182);
    });

    it('rejects invalid temperatures, emissivity, area, mode, and view factor', 0, () => {
      const coldHotter = validate({
        hotSurfaceTemperature: 50,
        coldSurfaceTemperature: 80,
        hotEmissivity: 0.9,
        coldEmissivity: 0.9,
        area: 1,
        geometryMode: 'parallel',
        viewFactor: 1
      });
      const invalidEmissivity = validate({
        hotSurfaceTemperature: 100,
        coldSurfaceTemperature: 20,
        hotEmissivity: 0,
        coldEmissivity: 0.9,
        area: 1,
        geometryMode: 'parallel',
        viewFactor: 1
      });
      const invalidViewFactor = validate({
        hotSurfaceTemperature: 100,
        coldSurfaceTemperature: 20,
        hotEmissivity: 0.9,
        coldEmissivity: 0.9,
        area: 1,
        geometryMode: 'general',
        viewFactor: 0
      });
      const invalidMode = validate({
        hotSurfaceTemperature: 100,
        coldSurfaceTemperature: 20,
        hotEmissivity: 0.9,
        coldEmissivity: 0.9,
        area: 1,
        geometryMode: 'bad-mode' as RadiationGeometryMode,
        viewFactor: 1
      });
      const belowAbsoluteZero = validate({
        hotSurfaceTemperature: -274,
        coldSurfaceTemperature: -280,
        hotEmissivity: 0.9,
        coldEmissivity: 0.9,
        area: 1,
        geometryMode: 'parallel',
        viewFactor: 1
      });
      expect(coldHotter.valid).assertFalse();
      expect(coldHotter.errors.find((issue) => issue.code === 'HOT_NOT_ABOVE_COLD') !== undefined).assertTrue();
      expect(invalidEmissivity.valid).assertFalse();
      expect(invalidEmissivity.errors.find((issue) => issue.code === 'INVALID_FRACTION') !== undefined).assertTrue();
      expect(invalidViewFactor.valid).assertFalse();
      expect(invalidViewFactor.errors.find((issue) => issue.field === 'viewFactor') !== undefined).assertTrue();
      expect(invalidMode.valid).assertFalse();
      expect(invalidMode.errors.find((issue) => issue.code === 'INVALID_GEOMETRY_MODE') !== undefined).assertTrue();
      expect(belowAbsoluteZero.valid).assertFalse();
      expect(belowAbsoluteZero.errors.find((issue) => issue.code === 'HOT_TEMPERATURE_BELOW_ABSOLUTE_ZERO') !== undefined).assertTrue();
    });
  });
}
