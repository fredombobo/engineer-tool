import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  getFluidPresets,
  getPipeMaterialPresets,
  validate
} from '../../../../../main/ets/domain/tools/water_hammer/WaterHammer';
import { WaterHammerInput } from '../../../../../main/ets/domain/tools/water_hammer/WaterHammerTypes';

export default function waterHammerTest() {
  describe('waterHammer', () => {
    it('calculates automatic wave speed and direct Joukowsky pressure', 0, () => {
      const input: WaterHammerInput = {
        fluidPresetId: 'water_20c',
        pipeMaterialId: 'steel',
        waveMode: 'auto',
        density: 998.2,
        bulkModulus: 2.18,
        pipeDiameter: 0.5,
        wallThickness: 0.008,
        pipeElasticModulus: 210,
        supportCoefficient: 1,
        velocityChange: 2,
        pipeLength: 100,
        closureTime: 0,
        initialPressure: 0,
        manualWaveSpeed: 1200
      };
      const result = calculate(input);
      expect(Number(result.outputs.waveSpeed.toFixed(1))).assertEqual(1150.9);
      expect(Number(result.outputs.directDeltaPressure.toFixed(4))).assertEqual(2.2976);
      expect(Number(result.outputs.effectiveDeltaPressure.toFixed(4))).assertEqual(2.2976);
      expect(Number(result.outputs.directHeadRise.toFixed(1))).assertEqual(234.6);
      expect(Number(result.outputs.criticalClosureTime.toFixed(4))).assertEqual(0.1738);
      expect(result.outputs.directWaterHammer).assertTrue();
    });

    it('estimates slow-closure effective pressure', 0, () => {
      const input: WaterHammerInput = {
        fluidPresetId: 'water_20c',
        pipeMaterialId: 'steel',
        waveMode: 'auto',
        density: 998.2,
        bulkModulus: 2.18,
        pipeDiameter: 0.5,
        wallThickness: 0.008,
        pipeElasticModulus: 210,
        supportCoefficient: 1,
        velocityChange: 2,
        pipeLength: 100,
        closureTime: 1,
        initialPressure: 0.4,
        manualWaveSpeed: 1200
      };
      const result = calculate(input);
      expect(result.outputs.directWaterHammer).assertFalse();
      expect(Number(result.outputs.closureRatio.toFixed(4))).assertEqual(0.1738);
      expect(Number(result.outputs.effectiveDeltaPressure.toFixed(4))).assertEqual(0.3993);
      expect(Number(result.outputs.maxPressure.toFixed(4))).assertEqual(0.7993);
    });

    it('uses manual wave speed', 0, () => {
      const input: WaterHammerInput = {
        fluidPresetId: 'water_20c',
        pipeMaterialId: 'steel',
        waveMode: 'manual',
        density: 998.2,
        bulkModulus: 2.18,
        pipeDiameter: 0.5,
        wallThickness: 0.008,
        pipeElasticModulus: 210,
        supportCoefficient: 1,
        velocityChange: 2,
        pipeLength: 100,
        closureTime: 0,
        initialPressure: 0,
        manualWaveSpeed: 1200
      };
      const result = calculate(input);
      expect(Number(result.outputs.waveSpeed.toFixed(0))).assertEqual(1200);
      expect(Number(result.outputs.directDeltaPressure.toFixed(5))).assertEqual(2.39568);
      expect(Number(result.outputs.criticalClosureTime.toFixed(4))).assertEqual(0.1667);
    });

    it('manual mode ignores auto-only pipe properties', 0, () => {
      const input: WaterHammerInput = {
        fluidPresetId: 'custom',
        pipeMaterialId: 'custom',
        waveMode: 'manual',
        density: 1000,
        bulkModulus: 0,
        pipeDiameter: 0,
        wallThickness: 0,
        pipeElasticModulus: 0,
        supportCoefficient: 0,
        velocityChange: 1.5,
        pipeLength: 200,
        closureTime: 0,
        initialPressure: 0.5,
        manualWaveSpeed: 1000
      };
      expect(validate(input).valid).assertTrue();
      const result = calculate(input);
      expect(Number(result.outputs.directDeltaPressure.toFixed(3))).assertEqual(1.5);
      expect(Number(result.outputs.maxPressure.toFixed(3))).assertEqual(2);
      expect(result.warnings.some((warning) => warning.code === 'CUSTOM_PROPERTY_SOURCE_REQUIRED')).assertTrue();
    });

    it('built-in presets own their physical properties', 0, () => {
      const input: WaterHammerInput = {
        fluidPresetId: 'water_20c',
        pipeMaterialId: 'steel',
        waveMode: 'auto',
        density: 1,
        bulkModulus: 1,
        pipeDiameter: 0.5,
        wallThickness: 0.008,
        pipeElasticModulus: 1,
        supportCoefficient: 1,
        velocityChange: 2,
        pipeLength: 100,
        closureTime: 0,
        initialPressure: 0,
        manualWaveSpeed: 1200
      };
      const result = calculate(input);
      expect(Number(result.inputs.density.toFixed(1))).assertEqual(998.2);
      expect(Number(result.inputs.bulkModulus.toFixed(2))).assertEqual(2.18);
      expect(Number(result.inputs.pipeElasticModulus.toFixed(0))).assertEqual(210);
      expect(Number(result.outputs.waveSpeed.toFixed(1))).assertEqual(1150.9);
    });

    it('rejects negative velocity reduction', 0, () => {
      const validation = validate({
        fluidPresetId: 'water_20c',
        pipeMaterialId: 'steel',
        waveMode: 'manual',
        density: 998.2,
        bulkModulus: 0,
        pipeDiameter: 0,
        wallThickness: 0,
        pipeElasticModulus: 0,
        supportCoefficient: 0,
        velocityChange: -2,
        pipeLength: 100,
        closureTime: 0,
        initialPressure: 0,
        manualWaveSpeed: 1200
      });
      expect(validation.valid).assertFalse();
    });

    it('rejects invalid support coefficient', 0, () => {
      const input: WaterHammerInput = {
        fluidPresetId: 'water_20c',
        pipeMaterialId: 'steel',
        waveMode: 'auto',
        density: 998.2,
        bulkModulus: 2.18,
        pipeDiameter: 0.5,
        wallThickness: 0.008,
        pipeElasticModulus: 210,
        supportCoefficient: 2,
        velocityChange: 2,
        pipeLength: 100,
        closureTime: 0,
        initialPressure: 0,
        manualWaveSpeed: 1200
      };
      const validation = validate(input);
      expect(validation.valid).assertFalse();
    });

    it('exposes migrated presets', 0, () => {
      expect(getFluidPresets().length).assertEqual(5);
      expect(getPipeMaterialPresets().length).assertEqual(6);
    });
  });
}
