import { SourceStatus } from '../../core/Models';

export type ReliefMode = 'gas' | 'liquid' | 'fire';

export interface SafetyValveReliefInput {
  mode: ReliefMode;
  massFlow?: number;
  molecularWeight?: number;
  temperature?: number;
  compressibility?: number;
  heatCapacityRatio?: number;
  upstreamPressure?: number;
  liquidFlowRate?: number;
  liquidDensity?: number;
  downstreamPressure?: number;
  wettedArea?: number;
  environmentalFactor?: number;
  latentHeat?: number;
  dischargeCoefficient?: number;
  backPressureFactor?: number;
  combinationFactor?: number;
  viscosityFactor?: number;
}

export interface SafetyValveReliefOutput {
  area: number;
  reliefDescription: string;
  gasCoefficient: number;
  fireHeatInput: number;
  fireMassFlow: number;
  deltaP: number;
  specificGravity: number;
  criticalPressureRatio: number;
  actualPressureRatio: number;
  isCriticalFlow: boolean;
  combinationFactor: number;
  viscosityFactor: number;
  modeLabel: string;
  sourceStatus: SourceStatus;
}

export interface ReliefModePreset {
  id: ReliefMode;
  name: string;
  note: string;
  sourceStatus: SourceStatus;
}
