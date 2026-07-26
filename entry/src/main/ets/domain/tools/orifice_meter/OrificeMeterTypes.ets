import { SourceStatus } from '../../core/Models';

export type OrificeMeterMode = 'diameter_to_flow' | 'flow_to_diameter';
export type OrificeFluidPhase = 'liquid' | 'gas';
export type OrificeTapType = 'corner' | 'flange' | 'd_d2';

export interface OrificeMeterInput {
  mode: OrificeMeterMode;
  phase: OrificeFluidPhase;
  pipeDiameter: number;
  orificeDiameter?: number;
  flowRate?: number;
  deltaP: number;
  upstreamPressure: number;
  density: number;
  viscosity: number;
  isentropicExp: number;
  tapType: OrificeTapType;
}

export interface OrificeMeterOutput {
  beta: number;
  dischargeCoefficient: number;
  expansibilityFactor: number;
  reynolds: number;
  flowRate: number;
  orificeDiameter: number;
  permanentPressureLoss: number;
  pressureRatio: number;
  iterations: number;
  converged: boolean;
  phaseLabel: string;
  tapLabel: string;
  sourceStatus: SourceStatus;
}

export interface OrificeTapPreset {
  id: OrificeTapType;
  name: string;
  note: string;
  sourceStatus: SourceStatus;
}
