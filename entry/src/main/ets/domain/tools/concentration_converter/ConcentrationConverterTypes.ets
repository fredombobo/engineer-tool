import { SourceStatus } from '../../core/Models';

export type ConcentrationUnit = 'wt%' | 'vol%' | 'mol/L' | 'g/L' | 'ppm' | 'Be';
export type ConcentrationMediumId = 'water' | 'hcl_31' | 'h2so4_98' | 'naoh_32' | 'nacl_sat' | 'custom';

export interface ConcentrationUnitDefinition {
  symbol: ConcentrationUnit;
  name: string;
  precision: number;
}

export interface ConcentrationMediumPreset {
  id: ConcentrationMediumId;
  name: string;
  density: number;
  molarMass: number;
  source: string;
  sourceStatus: SourceStatus;
}

export interface CommonConcentrationPreset {
  name: string;
  mediumId: ConcentrationMediumId;
  wtPct: number;
  density: number;
  molarMass: number;
}

export interface ConcentrationConverterInput {
  value: number;
  fromUnit: ConcentrationUnit;
  toUnit: ConcentrationUnit;
  density: number;
  molarMass: number;
  mediumId: ConcentrationMediumId;
}

export interface ConcentrationConverterOutput {
  value: number;
  unit: ConcentrationUnit;
  wtPct: number;
  density: number;
  molarMass: number;
  sourceStatus: SourceStatus;
  conversionMode: string;
}
