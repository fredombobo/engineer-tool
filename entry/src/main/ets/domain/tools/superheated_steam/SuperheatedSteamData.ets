import { SourceStatus } from '../../core/Models';

export const SUPERHEATED_STEAM_CP_KJ_KG_K = 2.08;
export const WATER_VAPOR_GAS_CONSTANT_KJ_KG_K = 0.4615;
export const SUPERHEATED_STEAM_MAX_TEMPERATURE_C = 800;
export const SUPERHEATED_STEAM_SOURCE = 'Saturation point from the bundled IAPWS/IF97 saturated steam table subset; superheated properties use constant-Cp and ideal-gas engineering approximation.';
export const SUPERHEATED_STEAM_SOURCE_STATUS: SourceStatus = 'partial';

export function saturatedVaporEntropyEstimate(temperatureK: number): number {
  return 7.36 + 1.86 * Math.log(temperatureK / 373.15);
}
