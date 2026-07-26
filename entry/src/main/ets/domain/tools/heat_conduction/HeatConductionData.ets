import { SourceStatus } from '../../core/Models';
import { HeatConductionMaterial } from './HeatConductionTypes';

export const HEAT_CONDUCTION_SOURCE = 'Fourier law for one-dimensional steady-state plane-wall conduction; material k presets adapted from the reference heat-transfer config and common engineering ranges.';
export const HEAT_CONDUCTION_SOURCE_STATUS: SourceStatus = 'partial';

export const HEAT_CONDUCTION_MATERIALS: HeatConductionMaterial[] = [
  {
    id: 'carbon_steel',
    name: '碳钢',
    thermalConductivity: 45,
    maxTemperature: 400,
    note: '常温附近典型值，合金和温度会显著改变 k。',
    sourceStatus: 'partial'
  },
  {
    id: 'stainless_steel',
    name: '不锈钢',
    thermalConductivity: 16,
    maxTemperature: 400,
    note: '奥氏体不锈钢常温典型值。',
    sourceStatus: 'partial'
  },
  {
    id: 'rock_wool',
    name: '岩棉',
    thermalConductivity: 0.044,
    maxTemperature: 600,
    note: '来自参考热传递配置的保温材料预设。',
    sourceStatus: 'partial'
  },
  {
    id: 'glass_wool',
    name: '玻璃棉',
    thermalConductivity: 0.04,
    maxTemperature: 300,
    note: '来自参考热传递配置的保温材料预设。',
    sourceStatus: 'partial'
  },
  {
    id: 'polyurethane',
    name: '聚氨酯泡沫',
    thermalConductivity: 0.024,
    maxTemperature: 120,
    note: '来自参考热传递配置的保温材料预设。',
    sourceStatus: 'partial'
  },
  {
    id: 'firebrick',
    name: '耐火砖',
    thermalConductivity: 1.0,
    maxTemperature: 1000,
    note: '耐火材料范围变化较大，正式设计需查材料牌号数据。',
    sourceStatus: 'partial'
  }
];

export function getHeatConductionMaterials(): HeatConductionMaterial[] {
  return HEAT_CONDUCTION_MATERIALS.slice();
}

export function findHeatConductionMaterial(id: string | undefined): HeatConductionMaterial | undefined {
  if (id === undefined) {
    return undefined;
  }
  return HEAT_CONDUCTION_MATERIALS.find((item: HeatConductionMaterial) => item.id === id);
}
