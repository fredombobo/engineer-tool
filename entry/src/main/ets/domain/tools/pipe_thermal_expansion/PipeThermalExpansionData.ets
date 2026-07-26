import { PipeThermalMaterial } from './PipeThermalExpansionTypes';

export const PIPE_THERMAL_EXPANSION_SOURCE: string =
  'NASA thermal expansion relations; DOE-HDBK-1017/2-93; NIST Technical Note 965';
export const PIPE_THERMAL_EXPANSION_SOURCE_STATUS = 'partial';

const MATERIALS: PipeThermalMaterial[] = [
  {
    id: 'carbon_steel',
    name: '碳钢（参考）',
    expansionCoefficient: 12,
    youngModulus: 200,
    referenceTemperatureMin: 0,
    referenceTemperatureMax: 200,
    sourceStatus: 'partial'
  },
  {
    id: 'stainless_steel',
    name: '奥氏体不锈钢（参考）',
    expansionCoefficient: 17,
    youngModulus: 193,
    referenceTemperatureMin: 0,
    referenceTemperatureMax: 200,
    sourceStatus: 'partial'
  },
  {
    id: 'aluminum',
    name: '铝合金（参考）',
    expansionCoefficient: 23.2,
    youngModulus: 69,
    referenceTemperatureMin: 0,
    referenceTemperatureMax: 200,
    sourceStatus: 'partial'
  },
  {
    id: 'copper',
    name: '铜（参考）',
    expansionCoefficient: 17,
    youngModulus: 117,
    referenceTemperatureMin: 0,
    referenceTemperatureMax: 200,
    sourceStatus: 'partial'
  }
];

export function getPipeThermalMaterials(): PipeThermalMaterial[] {
  return MATERIALS;
}

export function findPipeThermalMaterial(materialId: string | undefined): PipeThermalMaterial | undefined {
  if (materialId === undefined) {
    return undefined;
  }
  return MATERIALS.find((item: PipeThermalMaterial) => item.id === materialId);
}
