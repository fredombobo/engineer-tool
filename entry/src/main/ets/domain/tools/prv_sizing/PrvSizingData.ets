import { SourceStatus } from '../../core/Models';
import { PrvPhasePreset } from './PrvSizingTypes';

export const PRV_SIZING_SOURCE = 'ANSI/ISA-75.01.01-2012 (IEC 60534-2-1 MOD), currently listed by ISA; preliminary pressure-reducing control-valve Cv sizing, not a pressure-relief-device standard.';
export const PRV_SIZING_SOURCE_STATUS: SourceStatus = 'partial';

export const LIQUID_CV_SI_FACTOR = 11.56;
export const GAS_STEAM_N6 = 2.73;
export const GAS_CONSTANT = 8.314;
export const DEFAULT_LIQUID_FL = 0.9;
export const DEFAULT_LIQUID_SG = 1.0;
export const DEFAULT_VAPOR_PRESSURE = 0;
export const DEFAULT_CRITICAL_PRESSURE = 22100;
export const DEFAULT_GAS_XT = 0.72;
export const DEFAULT_STEAM_XT = 0.70;
export const DEFAULT_GAS_MOLECULAR_WEIGHT = 29;
export const DEFAULT_STEAM_MOLECULAR_WEIGHT = 18.015;
export const DEFAULT_GAS_K = 1.4;
export const DEFAULT_STEAM_K = 1.33;
export const DEFAULT_COMPRESSIBILITY = 1.0;

export const PRV_PHASE_PRESETS: PrvPhasePreset[] = [
  {
    id: 'gas',
    name: '气体',
    note: '按可压缩气体减压调节阀 Cv 初算，空气参数仅作起始值。',
    sourceStatus: 'partial'
  },
  {
    id: 'liquid',
    name: '液体',
    note: '按液体减压调节阀 Cv 初算，包含 FL 与 Pv/Pc 阻塞修正。',
    sourceStatus: 'partial'
  },
  {
    id: 'steam',
    name: '蒸汽',
    note: '按可压缩蒸汽减压调节阀 Cv 初算，密度为理想气体近似。',
    sourceStatus: 'partial'
  }
];

export function getPrvPhasePresets(): PrvPhasePreset[] {
  return PRV_PHASE_PRESETS.slice();
}
