import { SourceStatus } from '../../core/Models';

export type ConvectionHtCoefficientSource = 'preset_typical' | 'manual';

export interface ConvectionHtInput {
  heatTransferCoefficient: number;
  area: number;
  temperatureDifference: number;
  coefficientSource: ConvectionHtCoefficientSource;
  presetId?: string;
}

export interface ConvectionHtOutput {
  heatFlow: number;
  heatFlux: number;
  thermalResistance: number;
  conductance: number;
  presetName: string;
  coefficientSourceLabel: string;
  directionLabel: string;
  sourceStatus: SourceStatus;
}

export interface ConvectionHtPreset {
  id: string;
  name: string;
  min: number;
  max: number;
  typical: number;
  note: string;
  requiresDedicatedCorrelation: boolean;
  sourceStatus: SourceStatus;
}
