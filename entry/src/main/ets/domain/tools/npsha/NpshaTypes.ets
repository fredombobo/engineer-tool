export interface NpshaInput {
  presetKey: string;
  fluidTemperature: number;
  suctionPressure: number;
  density: number;
  vaporPressure: number;
  staticHead: number;
  frictionLoss: number;
  npshr?: number;
}

export interface NpshaOutput {
  npsha: number;
  pressureHead: number;
  vaporHead: number;
  staticHead: number;
  frictionLoss: number;
  safetyMargin: number;
  marginRatio: number;
  npshaRatio: number;
  absoluteMarginMet: boolean;
  ratioMarginMet: boolean;
  isSafe: boolean;
}

export interface NpshaPreset {
  key: string;
  name: string;
  density: number;
  vaporPressure: number;
  referenceTemperature: number;
  sourceStatus: 'partial' | 'source_required';
}
