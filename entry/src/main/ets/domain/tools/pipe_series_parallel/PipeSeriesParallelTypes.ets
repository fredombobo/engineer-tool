export type PipeNetworkMode = 'series' | 'parallel';

export interface PipeSegmentInput {
  diameter: number;
  length: number;
  roughness: number;
  localK: number;
}

export interface PipeSeriesParallelInput {
  mode: PipeNetworkMode;
  segments: PipeSegmentInput[];
  density: number;
  viscosity: number;
  totalFlow: number;
}

export interface PipeSegmentResult {
  index: number;
  diameter: number;
  length: number;
  roughness: number;
  localK: number;
  area: number;
  flow: number;
  flowFraction: number;
  velocity: number;
  reynolds: number;
  relativeRoughness: number;
  frictionFactor: number;
  frictionHeadLoss: number;
  localHeadLoss: number;
  headLoss: number;
  resistanceCoefficient: number;
}

export interface PipeSeriesParallelOutput {
  mode: PipeNetworkMode;
  segments: PipeSegmentResult[];
  totalHeadLoss: number;
  equivalentK: number;
  equivalentResistance: number;
  baseVelocity: number;
  iterations: number;
  converged: boolean;
  maxHeadLossSpread: number;
  headLossSpreadRatio: number;
  flowBalanceError: number;
  description: string;
}
