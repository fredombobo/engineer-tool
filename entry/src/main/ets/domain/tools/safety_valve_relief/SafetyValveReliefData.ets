import { SourceStatus } from '../../core/Models';
import { ReliefModePreset } from './SafetyValveReliefTypes';

export const SAFETY_VALVE_RELIEF_SOURCE = 'API Standard 520 Part I, 10th Edition / API Standard 521, 7th Edition preliminary critical-gas, liquid, and fire formulas. API lists 521 8th Edition as in development.';
export const SAFETY_VALVE_RELIEF_SOURCE_STATUS: SourceStatus = 'partial';

export const DEFAULT_GAS_KD = 0.975;
export const DEFAULT_LIQUID_KD = 0.62;
export const DEFAULT_BACK_PRESSURE_FACTOR = 1.0;
export const DEFAULT_COMPRESSIBILITY = 1.0;
export const DEFAULT_HEAT_CAPACITY_RATIO = 1.4;
export const DEFAULT_ENVIRONMENTAL_FACTOR = 1.0;
export const DEFAULT_COMBINATION_FACTOR = 1.0;
export const DEFAULT_VISCOSITY_FACTOR = 1.0;

export const RELIEF_MODE_PRESETS: ReliefModePreset[] = [
  {
    id: 'gas',
    name: '气体/蒸汽',
    note: '按API 520气体临界流初步估算最小泄放面积。',
    sourceStatus: 'partial'
  },
  {
    id: 'liquid',
    name: '液体',
    note: '按API 520液体泄放面积估算，显式输入黏度与组合修正。',
    sourceStatus: 'partial'
  },
  {
    id: 'fire',
    name: '火灾工况',
    note: '按API 521有适当排液设施的火灾热输入近似估算。',
    sourceStatus: 'partial'
  }
];

export function getReliefModePresets(): ReliefModePreset[] {
  return RELIEF_MODE_PRESETS.slice();
}
