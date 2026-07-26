import { SourceStatus } from '../../core/Models';

export interface HeatLossInput {
  innerTemperature: number;
  ambientTemperature: number;
  thermalConductivity: number;
  insulationThickness: number;
  outerConvectionCoefficient: number;
  area: number;
  materialId?: string;
}

export interface HeatLossOutput {
  heatLoss: number;
  heatLossKw: number;
  heatFlux: number;
  surfaceTemperature: number;
  temperatureDifference: number;
  conductionResistance: number;
  convectionResistance: number;
  totalResistance: number;
  materialName: string;
  sourceStatus: SourceStatus;
}

export interface HeatLossMaterial {
  id: string;
  name: string;
  thermalConductivity: number;
  maxTemperature: number;
  note: string;
}
