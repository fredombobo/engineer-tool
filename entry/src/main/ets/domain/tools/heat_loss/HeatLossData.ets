import { SourceStatus } from '../../core/Models';
import { HeatLossMaterial } from './HeatLossTypes';

export const HEAT_LOSS_SOURCE = 'Plane-wall steady heat-loss model q=(T_inner-T_ambient)/(delta/k+1/h), adapted from the reference heat-loss calculator and heat-transfer config.';
export const HEAT_LOSS_SOURCE_STATUS: SourceStatus = 'partial';

export const HEAT_LOSS_MATERIALS: HeatLossMaterial[] = [
  {
    id: 'rock_wool',
    name: '岩棉',
    thermalConductivity: 0.044,
    maxTemperature: 600,
    note: '参考热传递配置中的常用保温材料。'
  },
  {
    id: 'glass_wool',
    name: '玻璃棉',
    thermalConductivity: 0.04,
    maxTemperature: 300,
    note: '参考热传递配置中的常用保温材料。'
  },
  {
    id: 'aluminium_silicate_fiber',
    name: '硅酸铝纤维',
    thermalConductivity: 0.06,
    maxTemperature: 1000,
    note: '高温保温材料，正式设计应按平均温度修正 k。'
  },
  {
    id: 'polyurethane_foam',
    name: '聚氨酯泡沫',
    thermalConductivity: 0.024,
    maxTemperature: 120,
    note: '低温和中低温保温常用材料，温度上限需复核。'
  },
  {
    id: 'calcium_silicate',
    name: '硅酸钙',
    thermalConductivity: 0.056,
    maxTemperature: 650,
    note: '高温管道保温常用材料。'
  },
  {
    id: 'aerogel_blanket',
    name: '气凝胶毡',
    thermalConductivity: 0.018,
    maxTemperature: 650,
    note: '低导热高性能保温材料，需按产品牌号取值。'
  }
];

export function getHeatLossMaterials(): HeatLossMaterial[] {
  return HEAT_LOSS_MATERIALS.slice();
}

export function findHeatLossMaterial(id: string | undefined): HeatLossMaterial | undefined {
  if (id === undefined) {
    return undefined;
  }
  return HEAT_LOSS_MATERIALS.find((item: HeatLossMaterial) => item.id === id);
}
