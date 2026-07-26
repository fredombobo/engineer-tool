import { SourceStatus } from '../../core/Models';
import { NpshaPreset } from './NpshaTypes';

export const NPSHA_FORMULA_SOURCE = 'ANSI/HI 9.6.1 / Hydraulic Institute Standards';
export const NPSHA_FORMULA_SOURCE_STATUS: SourceStatus = 'verified';
export const VAPOR_PRESSURE_SOURCE = '参考项目常用介质 20°C 饱和蒸汽压预设';
export const VAPOR_PRESSURE_SOURCE_STATUS: SourceStatus = 'partial';

export const NPSHA_PRESETS: NpshaPreset[] = [
  { key: 'water', name: '水 20°C', density: 998.2, vaporPressure: 2.34, referenceTemperature: 20, sourceStatus: 'partial' },
  { key: 'ethanol', name: '乙醇 20°C', density: 789, vaporPressure: 5.85, referenceTemperature: 20, sourceStatus: 'partial' },
  { key: 'methanol', name: '甲醇 20°C', density: 791, vaporPressure: 12.8, referenceTemperature: 20, sourceStatus: 'partial' },
  { key: 'acetone', name: '丙酮 20°C', density: 790, vaporPressure: 24.6, referenceTemperature: 20, sourceStatus: 'partial' },
  { key: 'ammonia', name: '液氨 20°C', density: 610, vaporPressure: 857, referenceTemperature: 20, sourceStatus: 'partial' },
  { key: 'custom', name: '自定义', density: 1000, vaporPressure: 0, referenceTemperature: 20, sourceStatus: 'source_required' }
];

export function findNpshaPreset(key: string): NpshaPreset | undefined {
  return NPSHA_PRESETS.find((item: NpshaPreset) => item.key === key);
}
