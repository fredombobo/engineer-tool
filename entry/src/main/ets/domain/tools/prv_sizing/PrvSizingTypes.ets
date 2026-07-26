import { SourceStatus } from '../../core/Models';

export type PrvPhase = 'liquid' | 'gas' | 'steam';

export interface PrvSizingInput {
  phase: PrvPhase;
  massFlow: number;
  p1: number;
  p2: number;
  temperature: number;
  sg?: number;
  molecularWeight?: number;
  heatCapacityRatio?: number;
  compressibility?: number;
  vaporPressure?: number;
  criticalPressure?: number;
  fl?: number;
  xT?: number;
}

export interface PrvSizingOutput {
  cv: number;
  deltaP: number;
  isChoked: boolean;
  pressureDropRatio: number;
  criticalRatio: number;
  expansionFactor: number;
  xCalc: number;
  fk: number;
  upstreamDensity: number;
  volumetricFlow: number;
  dpMax: number;
  ff: number;
  criticalDownstreamPressure: number;
  chokeReachable: boolean;
  phaseLabel: string;
  sourceStatus: SourceStatus;
}

export interface PrvPhasePreset {
  id: PrvPhase;
  name: string;
  note: string;
  sourceStatus: SourceStatus;
}
