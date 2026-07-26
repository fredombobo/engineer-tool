import { SourceStatus } from '../../core/Models';

export interface PumpSystemCurveInput {
  pumpShutoffHead: number;
  referenceFlow: number;
  pumpHeadAtReference: number;
  staticHead: number;
  systemHeadAtReference: number;
  density: number;
  efficiency: number;
}

export interface PumpSystemCurveOutput {
  pumpCoefficient: number;
  systemCoefficient: number;
  operatingFlow: number;
  operatingHead: number;
  hydraulicPower: number;
  shaftPower: number;
  flowRatio: number;
  staticHeadFraction: number;
  sourceStatus: SourceStatus;
}
