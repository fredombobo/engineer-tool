import { SourceStatus } from '../../core/Models';

export type SteamQueryMode = 'pressure' | 'temperature';

export interface SaturatedSteamInput {
  mode: SteamQueryMode;
  value: number;
}

export interface SteamTableRecord {
  pressureMpa: number;
  temperatureC: number;
  enthalpyLiquidKjKg: number;
  enthalpyVaporKjKg: number;
  latentHeatKjKg: number;
  densityLiquidKgM3: number;
  densityVaporKgM3: number;
}

export interface SaturatedSteamOutput {
  pressureMpa: number;
  temperatureC: number;
  enthalpyLiquidKjKg: number;
  enthalpyVaporKjKg: number;
  latentHeatKjKg: number;
  densityLiquidKgM3: number;
  densityVaporKgM3: number;
  specificVolumeLiquidM3Kg: number;
  specificVolumeVaporM3Kg: number;
  interpolationField: string;
  interpolationFrom: number;
  interpolationTo: number;
  sourceStatus: SourceStatus;
}

export interface SteamQueryModeOption {
  mode: SteamQueryMode;
  name: string;
  valueLabel: string;
  unit: string;
  defaultValue: number;
  note: string;
}
