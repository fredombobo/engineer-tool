import { SourceStatus } from '../../core/Models';

export interface InsulationThicknessInput {
  thermalConductivity: number;
  innerTemperature: number;
  ambientTemperature: number;
  outerConvectionCoefficient: number;
  maxHeatLoss: number;
  pipeOuterDiameter?: number;
  materialId?: string;
}

export interface InsulationThicknessOutput {
  thicknessM: number;
  thicknessMm: number;
  actualHeatLoss: number;
  surfaceTemperature: number;
  temperatureDifference: number;
  requiredTotalResistance: number;
  convectionResistance: number;
  insulationResistance: number;
  totalThermalResistance: number;
  materialName: string;
  sourceStatus: SourceStatus;
}

export interface InsulationMaterial {
  id: string;
  name: string;
  thermalConductivity: number;
  maxTemperature: number;
  note: string;
}
