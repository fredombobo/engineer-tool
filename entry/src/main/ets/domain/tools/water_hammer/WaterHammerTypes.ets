export type WaterHammerWaveMode = 'auto' | 'manual';

export interface FluidPreset {
  id: string;
  name: string;
  density: number;
  bulkModulus: number;
  sourceStatus: 'partial' | 'source_required';
}

export interface PipeMaterialPreset {
  id: string;
  name: string;
  elasticModulus: number;
  sourceStatus: 'partial' | 'source_required';
}

export interface WaterHammerInput {
  fluidPresetId: string;
  pipeMaterialId: string;
  waveMode: WaterHammerWaveMode;
  density: number;
  bulkModulus: number;
  pipeDiameter: number;
  wallThickness: number;
  pipeElasticModulus: number;
  supportCoefficient: number;
  velocityChange: number;
  pipeLength: number;
  closureTime?: number;
  initialPressure?: number;
  manualWaveSpeed?: number;
}

export interface WaterHammerOutput {
  waveSpeed: number;
  directDeltaPressure: number;
  effectiveDeltaPressure: number;
  directHeadRise: number;
  effectiveHeadRise: number;
  wavePeriod: number;
  criticalClosureTime: number;
  closureTime: number;
  directWaterHammer: boolean;
  closureRatio: number;
  initialPressure: number;
  maxPressure: number;
  waveMode: WaterHammerWaveMode;
  condition: string;
}
