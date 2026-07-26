import { SourceStatus } from '../../core/Models';

export type RadiationGeometryMode = 'parallel' | 'enclosure' | 'general';

export interface RadiationHtInput {
  hotSurfaceTemperature: number;
  coldSurfaceTemperature: number;
  hotEmissivity: number;
  coldEmissivity: number;
  area: number;
  geometryMode: RadiationGeometryMode;
  viewFactor?: number;
}

export interface RadiationHtOutput {
  heatTransfer: number;
  heatTransferKw: number;
  heatFlux: number;
  radiationCoefficient: number;
  effectiveEmissivity: number;
  hotTemperatureK: number;
  coldTemperatureK: number;
  temperatureDifference: number;
  viewFactor: number;
  modeName: string;
  sourceStatus: SourceStatus;
}

export interface RadiationGeometryPreset {
  id: RadiationGeometryMode;
  name: string;
  note: string;
  sourceStatus: SourceStatus;
}
