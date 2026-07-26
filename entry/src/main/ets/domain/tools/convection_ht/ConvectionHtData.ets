import { SourceStatus } from '../../core/Models';
import { ConvectionHtPreset } from './ConvectionHtTypes';

export const CONVECTION_HT_SOURCE = 'Newton cooling law Q=h*A*dT; broad h ranges are carried from the reference heat-transfer config, which attributes them to Incropera & DeWitt but does not provide an edition or page.';
export const CONVECTION_HT_SOURCE_STATUS: SourceStatus = 'partial';

export const CONVECTION_HT_PRESETS: ConvectionHtPreset[] = [
  {
    id: 'natural_air',
    name: '自然对流-空气',
    min: 5,
    max: 25,
    typical: 10,
    note: '静止空气自然对流宽范围参考，几何、姿态和温差会改变 h。',
    requiresDedicatedCorrelation: false,
    sourceStatus: 'partial'
  },
  {
    id: 'forced_air',
    name: '强制对流-空气',
    min: 25,
    max: 250,
    typical: 80,
    note: '强制空气对流宽范围参考，正式计算需按 Re/Pr/Nu 和几何求 h。',
    requiresDedicatedCorrelation: false,
    sourceStatus: 'partial'
  },
  {
    id: 'natural_water',
    name: '自然对流-水',
    min: 100,
    max: 1000,
    typical: 500,
    note: '水侧自然对流宽范围参考，正式计算需按物性、几何和浮升流动求 h。',
    requiresDedicatedCorrelation: false,
    sourceStatus: 'partial'
  },
  {
    id: 'forced_water',
    name: '强制对流-水',
    min: 500,
    max: 15000,
    typical: 3000,
    note: '强制水对流宽范围参考，正式计算需按 Re/Pr/Nu 和流道几何求 h。',
    requiresDedicatedCorrelation: false,
    sourceStatus: 'partial'
  },
  {
    id: 'boiling_water',
    name: '沸腾-水',
    min: 2500,
    max: 50000,
    typical: 10000,
    note: '沸腾换热强依赖沸腾区间、压力、壁面过热度和临界热流密度。',
    requiresDedicatedCorrelation: true,
    sourceStatus: 'partial'
  },
  {
    id: 'condensing_steam',
    name: '冷凝-蒸汽',
    min: 5000,
    max: 100000,
    typical: 15000,
    note: '蒸汽凝结换热强依赖膜状/滴状状态、姿态、不凝气和凝液排放。',
    requiresDedicatedCorrelation: true,
    sourceStatus: 'partial'
  }
];

export function getConvectionHtPresets(): ConvectionHtPreset[] {
  return CONVECTION_HT_PRESETS.slice();
}

export function findConvectionHtPreset(id: string | undefined): ConvectionHtPreset | undefined {
  if (id === undefined) {
    return undefined;
  }
  return CONVECTION_HT_PRESETS.find((item: ConvectionHtPreset) => item.id === id);
}
