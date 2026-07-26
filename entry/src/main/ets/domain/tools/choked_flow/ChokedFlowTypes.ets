import { SourceStatus } from '../../core/Models';

export interface ChokedFlowInput {
  p1: number;
  p2: number;
  xT: number;
  k: number;
  gasId: string;
}

export interface ChokedFlowOutput {
  pressureDropRatio: number;
  fk: number;
  criticalRatio: number;
  criticalDownstreamPressure: number;
  isChoked: boolean;
  chokeReachable: boolean;
  margin: number;
  gasName: string;
  sourceStatus: SourceStatus;
}

export interface ChokedFlowGasPreset {
  id: string;
  name: string;
  k: number;
  note: string;
  sourceStatus: SourceStatus;
}
