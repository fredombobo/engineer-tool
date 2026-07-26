import { SourceStatus } from '../../core/Models';

export interface PipeThermalMaterial {
  id: string;
  name: string;
  expansionCoefficient: number;
  youngModulus: number;
  referenceTemperatureMin: number;
  referenceTemperatureMax: number;
  sourceStatus: SourceStatus;
}

export interface PipeThermalExpansionInput {
  length: number;
  installationTemperature: number;
  operatingTemperature: number;
  expansionCoefficient: number;
  youngModulus: number;
  restraintFactor: number;
  allowableStress?: number;
  materialId?: string;
}

export interface PipeThermalExpansionOutput {
  temperatureDifference: number;
  thermalStrain: number;
  freeExpansion: number;
  fullyRestrainedStress: number;
  screenedStress: number;
  stressRatio?: number;
  materialName: string;
  sourceStatus: SourceStatus;
}
