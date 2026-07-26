import { SourceStatus } from '../../core/Models';

export interface SteamConsumptionInput {
  heatLoadKw: number;
  steamEnthalpyKjKg: number;
  condensateEnthalpyKjKg: number;
  thermalEfficiencyPercent: number;
}

export interface SteamConsumptionOutput {
  heatLoadKw: number;
  enthalpyDropKjKg: number;
  theoreticalConsumptionKgH: number;
  actualConsumptionKgH: number;
  actualConsumptionTH: number;
  thermalEfficiency: number;
  sourceStatus: SourceStatus;
}
