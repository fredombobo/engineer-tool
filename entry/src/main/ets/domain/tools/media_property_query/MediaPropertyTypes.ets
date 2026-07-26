import { SourceStatus, WarningLevel } from '../../core/Models';

export type MediaId =
  'water' |
  'steam' |
  'sulfuric_acid' |
  'hydrochloric_acid' |
  'nacl_solution' |
  'naoh_solution' |
  'chlorine' |
  'hydrogen' |
  'oxygen' |
  'air';

export type MediaPropertyKey =
  'density' |
  'viscosity' |
  'specificHeat' |
  'thermalConductivity' |
  'saturatedPressure' |
  'latentHeat' |
  'liquidEnthalpy' |
  'vaporEnthalpy';

export interface MediaPropertyDefinition {
  key: MediaPropertyKey;
  name: string;
  unit: string;
  precision: number;
}

export interface MediaPropertyPoint {
  temperature: number;
  concentration?: number;
  density?: number;
  viscosity?: number;
  specificHeat?: number;
  thermalConductivity?: number;
  saturatedPressure?: number;
  latentHeat?: number;
  liquidEnthalpy?: number;
  vaporEnthalpy?: number;
}

export interface MediaPropertyTable {
  id: MediaId;
  name: string;
  formula: string;
  source: string;
  sourceStatus: SourceStatus;
  temperatureRange: number[];
  concentrationRange?: number[];
  concentrationUnit?: string;
  hazardLevel: WarningLevel | 'none';
  safetyNote?: string;
  pressureBasis?: string;
  properties: MediaPropertyKey[];
  data: MediaPropertyPoint[];
}

export interface MediaOption {
  id: MediaId;
  name: string;
  formula: string;
  needsConcentration: boolean;
  concentrationUnit: string;
  hazardLevel: WarningLevel | 'none';
}

export interface MediaPropertyInput {
  mediaId: MediaId;
  temperature: number;
  concentration?: number;
  property: MediaPropertyKey;
}

export interface MediaPropertyOutput {
  value: number;
  unit: string;
  propertyName: string;
  mediaName: string;
  formula: string;
  temperature: number;
  concentration?: number;
  concentrationUnit?: string;
  interpolationMode: string;
  source: string;
  sourceStatus: SourceStatus;
  pressureBasis?: string;
}
