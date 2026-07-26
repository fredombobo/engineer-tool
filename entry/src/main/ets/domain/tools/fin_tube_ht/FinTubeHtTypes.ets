import { SourceStatus } from '../../core/Models';

export interface FinTubeHtInput {
  outerConvectionCoefficient: number;
  innerConvectionCoefficient: number;
  finEfficiency: number;
  areaRatio: number;
  wallResistance: number;
}

export interface FinTubeHtOutput {
  effectiveOuterCoefficient: number;
  innerResistance: number;
  wallResistance: number;
  outerResistanceOnInnerArea: number;
  totalResistanceOnInnerArea: number;
  overallCoefficientInnerArea: number;
  overallCoefficientOuterArea: number;
  sourceStatus: SourceStatus;
}
