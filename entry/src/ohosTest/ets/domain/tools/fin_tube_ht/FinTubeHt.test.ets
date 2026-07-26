import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  format,
  validate
} from '../../../../../main/ets/domain/tools/fin_tube_ht/FinTubeHt';
import { FinTubeHtInput } from '../../../../../main/ets/domain/tools/fin_tube_ht/FinTubeHtTypes';

export default function finTubeHtTest() {
  describe('finTubeHt', () => {
    it('calculates default fin-tube U values with corrected area basis', 0, () => {
      const input: FinTubeHtInput = {
        outerConvectionCoefficient: 80,
        innerConvectionCoefficient: 3000,
        finEfficiency: 0.85,
        areaRatio: 15,
        wallResistance: 0.0002
      };
      const result = calculate(input);
      expect(Number(result.outputs.effectiveOuterCoefficient.toFixed(3))).assertEqual(68);
      expect(Number(result.outputs.innerResistance.toFixed(6))).assertEqual(0.000333);
      expect(Number(result.outputs.outerResistanceOnInnerArea.toFixed(6))).assertEqual(0.00098);
      expect(Number(result.outputs.totalResistanceOnInnerArea.toFixed(6))).assertEqual(0.001514);
      expect(Number(result.outputs.overallCoefficientInnerArea.toFixed(3))).assertEqual(660.622);
      expect(Number(result.outputs.overallCoefficientOuterArea.toFixed(3))).assertEqual(44.041);
      expect(result.warnings.find((warning) => warning.code === 'AREA_BASIS_CONVERSION') !== undefined).assertTrue();
    });

    it('calculates zero wall-resistance case', 0, () => {
      const result = calculate({
        outerConvectionCoefficient: 100,
        innerConvectionCoefficient: 1000,
        finEfficiency: 0.8,
        areaRatio: 10,
        wallResistance: 0
      });
      expect(Number(result.outputs.effectiveOuterCoefficient.toFixed(3))).assertEqual(80);
      expect(Number(result.outputs.totalResistanceOnInnerArea.toFixed(5))).assertEqual(0.00225);
      expect(Number(result.outputs.overallCoefficientInnerArea.toFixed(3))).assertEqual(444.444);
      expect(Number(result.outputs.overallCoefficientOuterArea.toFixed(3))).assertEqual(44.444);
    });

    it('warns for low fin efficiency and high area ratio', 0, () => {
      const result = calculate({
        outerConvectionCoefficient: 60,
        innerConvectionCoefficient: 2000,
        finEfficiency: 0.45,
        areaRatio: 45,
        wallResistance: 0.0001
      });
      expect(result.warnings.find((warning) => warning.code === 'LOW_FIN_EFFICIENCY') !== undefined).assertTrue();
      expect(result.warnings.find((warning) => warning.code === 'HIGH_AREA_RATIO') !== undefined).assertTrue();
    });

    it('formats primary and source fields', 0, () => {
      const formatted = format(calculate({
        outerConvectionCoefficient: 80,
        innerConvectionCoefficient: 3000,
        finEfficiency: 0.85,
        areaRatio: 15,
        wallResistance: 0.0002
      }));
      expect(formatted.primary.value).assertEqual('660.6');
      expect(formatted.primary.unit).assertEqual('W/(m2*K)');
      expect(formatted.source.indexOf('status=partial') >= 0).assertTrue();
    });

    it('rejects invalid inputs', 0, () => {
      const invalidOuter = validate({
        outerConvectionCoefficient: 0,
        innerConvectionCoefficient: 3000,
        finEfficiency: 0.85,
        areaRatio: 15,
        wallResistance: 0.0002
      });
      const invalidFin = validate({
        outerConvectionCoefficient: 80,
        innerConvectionCoefficient: 3000,
        finEfficiency: 1.2,
        areaRatio: 15,
        wallResistance: 0.0002
      });
      const invalidWall = validate({
        outerConvectionCoefficient: 80,
        innerConvectionCoefficient: 3000,
        finEfficiency: 0.85,
        areaRatio: 15,
        wallResistance: -0.1
      });
      expect(invalidOuter.valid).assertFalse();
      expect(invalidOuter.errors.find((issue) => issue.field === 'outerConvectionCoefficient') !== undefined).assertTrue();
      expect(invalidFin.valid).assertFalse();
      expect(invalidFin.errors.find((issue) => issue.code === 'INVALID_FIN_EFFICIENCY') !== undefined).assertTrue();
      expect(invalidWall.valid).assertFalse();
      expect(invalidWall.errors.find((issue) => issue.field === 'wallResistance') !== undefined).assertTrue();
    });
  });
}
