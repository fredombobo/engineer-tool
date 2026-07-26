import { SourceStatus } from '../../core/Models';

export type GasPresetId =
  'air' |
  'nitrogen' |
  'oxygen' |
  'hydrogen' |
  'carbon_dioxide' |
  'chlorine' |
  'water_vapor' |
  'custom';

export interface GasPreset {
  id: GasPresetId;
  name: string;
  formula: string;
  molarMass: number;
  source: string;
  sourceStatus: SourceStatus;
}

export interface GasDensityInput {
  presetId: GasPresetId;
  molarMass: number;
  temperatureK: number;
  pressureKPa: number;
}

export interface GasDensityOutput {
  gasName: string;
  gasFormula: string;
  density: number;
  molarMass: number;
  temperatureK: number;
  temperatureC: number;
  pressureKPa: number;
  pressurePa: number;
  pressureAtm: number;
  gasConstant: number;
  sourceStatus: SourceStatus;
}
