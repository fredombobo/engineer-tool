import { SourceStatus } from '../../core/Models';
import { DryGasId, GasHumidityMode } from '../../shared/gas_condition/GasConditionTypes';

export type FluidPhase = 'liquid' | 'gas' | 'steam';

export interface ControlValveCvInput {
  phase: FluidPhase;
  flow: number;
  p1: number;
  p2: number;
  t1: number;
  temperatureC?: number;
  gasId?: DryGasId;
  humidityMode?: GasHumidityMode;
  relativeHumidityPercent?: number;
  extraSteamKgH?: number;
  sg?: number;
  mw?: number;
  k?: number;
  superheat?: number;
  pc?: number;
  pv?: number;
  fl?: number;
  xT?: number;
  mediumId?: string;
}

export interface ControlValveCvOutput {
  cv: number;
  deltaP: number;
  isChoked: boolean;
  fl: number;
  xT: number;
  xRatio: number;
  xCalc: number;
  yExpansion: number;
  fk: number;
  upstreamDensity: number;
  volumetricFlow: number;
  totalMassFlowKgH: number;
  mixtureMolarMassGPerMol: number;
  waterMoleFraction: number;
  compressibilityFactor: number;
  mixtureGamma: number;
  phaseLabel: string;
  sourceStatus: SourceStatus;
}

export interface ControlValveMediaPreset {
  id: string;
  name: string;
  phase: FluidPhase;
  flow: number;
  p1: number;
  p2: number;
  t1: number;
  temperatureC?: number;
  gasId?: DryGasId;
  humidityMode?: GasHumidityMode;
  sg?: number;
  mw?: number;
  k?: number;
  superheat?: number;
  pc?: number;
  pv?: number;
  fl?: number;
  xT?: number;
  safetyNote?: string;
  sourceStatus: SourceStatus;
}
