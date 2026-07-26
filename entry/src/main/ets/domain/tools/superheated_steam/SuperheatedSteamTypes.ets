import { SourceStatus } from '../../core/Models';

export interface SuperheatedSteamInput {
  pressureKpa: number;
  temperatureC: number;
}

export interface SuperheatedSteamOutput {
  pressureKpa: number;
  pressureMpa: number;
  temperatureC: number;
  temperatureK: number;
  saturationTemperatureC: number;
  saturationTemperatureK: number;
  superheatK: number;
  isSuperheated: boolean;
  enthalpyKjKg: number;
  entropyKjKgK: number;
  specificVolumeM3Kg: number;
  densityKgM3: number;
  saturatedVaporEnthalpyKjKg: number;
  saturatedVaporEntropyKjKgK: number;
  saturatedVaporSpecificVolumeM3Kg: number;
  sourceStatus: SourceStatus;
}
