import { SourceStatus } from '../../core/Models';

export interface HeatConductionInput {
  thermalConductivity: number;
  area: number;
  temperatureDifference: number;
  thickness: number;
  meanTemperature: number;
  materialId?: string;
}

export interface HeatConductionOutput {
  heatFlow: number;
  heatFlux: number;
  thermalResistance: number;
  conductance: number;
  materialName: string;
  directionLabel: string;
  sourceStatus: SourceStatus;
}

export interface HeatConductionMaterial {
  id: string;
  name: string;
  thermalConductivity: number;
  maxTemperature: number;
  note: string;
  sourceStatus: SourceStatus;
}
