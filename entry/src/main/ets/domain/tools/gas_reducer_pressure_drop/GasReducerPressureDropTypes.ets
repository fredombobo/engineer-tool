import {
  GasMixtureComponent,
  GasMixtureProperty,
  GasProperty
} from '../../shared/gas_condition/GasConditionTypes';

export type GasReducerGasId = 'chlorine' | 'hydrogen' | 'oxygen';
export type GasReducerFlowBasis = 'mass-kg-h' | 'Nm3h-dry' | 'actual-m3h';
export type GasReducerPressureBand = 'low' | 'high';
export type GasReducerPressureUnit = 'kPag' | 'barg';
export type GasReducerHumidityMode = 'dry' | 'saturated-rh' | 'extra-steam' | 'both';
export type GasReducerMode = 'gb' | 'cone' | 'sudden';
export type GasReducerDirection = 'reduction' | 'expansion';

export interface GasReducerStageInput {
  mode: GasReducerMode;
  inletDn?: number;
  outletDn?: number;
  inletDiameterMm?: number;
  outletDiameterMm?: number;
  lengthMm?: number;
  halfAngleDeg?: number;
}

export interface GasReducerInput {
  gas: GasReducerGasId;
  pressureBand: GasReducerPressureBand;
  pressureUnit: GasReducerPressureUnit;
  inletPressure: number;
  temperatureC: number;
  localAtmosphericPressureKPa?: number;
  flow: number;
  flowBasis: GasReducerFlowBasis;
  standardTemperatureC?: number;
  humidityMode: GasReducerHumidityMode;
  relativeHumidity?: number;
  extraSteamKgH?: number;
  stages: GasReducerStageInput[];
  direction?: GasReducerDirection;
}

export interface GasReducerGeometry {
  inletDiameterMm: number;
  outletDiameterMm: number;
  lengthMm: number;
  halfAngleDeg: number;
  mode: GasReducerMode;
  direction: GasReducerDirection;
  sourceVersion: string;
  sourceNote: string;
}

export type GasReducerGasProperty = GasProperty;
export type GasReducerMixtureComponent = GasMixtureComponent;
export type GasReducerMixtureProperty = GasMixtureProperty;

export interface GasReducerModelAResult {
  deltaP: number;
  kValue: number;
}

export interface GasReducerModelBResult {
  deltaP: number;
  iterations: number;
  converged: boolean;
  choked: boolean;
}

export interface GasReducerStageOutput {
  stage: number;
  inletPressureKPaAbs: number;
  outletPressureKPaAbs: number;
  deltaP: number;
  geometry: GasReducerGeometry;
  velocityInlet: number;
  machNumber: number;
  modelA: GasReducerModelAResult;
  modelB: GasReducerModelBResult;
}

export type GasReducerCrossCheckStatus = 'consistent' | 'review' | 'reject';

export interface GasReducerCrossCheckResult {
  status: GasReducerCrossCheckStatus;
  relativeDeviation: number;
  message: string;
}

export interface GasReducerTotalModelAResult {
  deltaP: number;
}

export interface GasReducerTotalModelBResult {
  deltaP: number;
  converged: boolean;
  choked: boolean;
}

export interface GasReducerOutput {
  totalDeltaP: number;
  outletPressureKPaAbs: number;
  massFlowKgH: number;
  mixture: GasReducerMixtureProperty;
  stageResults: GasReducerStageOutput[];
  modelA: GasReducerTotalModelAResult;
  modelB: GasReducerTotalModelBResult;
  crossCheck: GasReducerCrossCheckResult;
}

export interface GasReducerValidationIssue {
  field: string;
  message: string;
}

export interface GasReducerValidationResult {
  valid: boolean;
  errors: GasReducerValidationIssue[];
}
