import { SourceStatus } from '../../core/Models';
import { InsulationMaterial } from './InsulationThicknessTypes';

export const INSULATION_THICKNESS_SOURCE = 'Plane-wall insulation thickness estimate delta=k*(dT/qmax-1/h), adapted from the reference insulation-thickness calculator and heat-transfer config.';
export const INSULATION_THICKNESS_SOURCE_STATUS: SourceStatus = 'partial';

export const INSULATION_MATERIALS: InsulationMaterial[] = [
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
    id: 'polyethylene_foam',
    name: '聚苯乙烯泡沫',
    thermalConductivity: 0.035,
    maxTemperature: 80,
    note: '低温保温材料，温度上限较低。'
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
  },
  {
    id: 'foam_glass',
    name: '泡沫玻璃',
    thermalConductivity: 0.052,
    maxTemperature: 400,
    note: '参考热传递配置中的常用保温材料。'
  }
];

export function getInsulationMaterials(): InsulationMaterial[] {
  return INSULATION_MATERIALS.slice();
}

export function findInsulationMaterial(id: string | undefined): InsulationMaterial | undefined {
  if (id === undefined) {
    return undefined;
  }
  return INSULATION_MATERIALS.find((item: InsulationMaterial) => item.id === id);
}
