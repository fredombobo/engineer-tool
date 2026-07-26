import { FluidPreset, PipeMaterialPreset } from './WaterHammerTypes';

export const WATER_HAMMER_SOURCE = 'Joukowsky equation and simplified elastic-pipe wave-speed formula; reference mini-program water-hammer';
export const WATER_HAMMER_SOURCE_STATUS = 'partial';

export const GRAVITY = 9.81;

export const FLUID_PRESETS: FluidPreset[] = [
  { id: 'water_20c', name: '水 20°C', density: 998.2, bulkModulus: 2.18, sourceStatus: 'partial' },
  { id: 'water_80c', name: '水 80°C', density: 971.8, bulkModulus: 2.21, sourceStatus: 'partial' },
  { id: 'crude_oil', name: '原油', density: 860, bulkModulus: 1.5, sourceStatus: 'partial' },
  { id: 'gasoline', name: '汽油', density: 740, bulkModulus: 1.3, sourceStatus: 'partial' },
  { id: 'custom', name: '自定义流体', density: 1000, bulkModulus: 2, sourceStatus: 'source_required' }
];

export const PIPE_MATERIAL_PRESETS: PipeMaterialPreset[] = [
  { id: 'steel', name: '钢管', elasticModulus: 210, sourceStatus: 'partial' },
  { id: 'cast_iron', name: '铸铁管', elasticModulus: 105, sourceStatus: 'partial' },
  { id: 'concrete', name: '混凝土管', elasticModulus: 30, sourceStatus: 'partial' },
  { id: 'pvc', name: 'PVC 管', elasticModulus: 3, sourceStatus: 'partial' },
  { id: 'pe', name: 'PE 管', elasticModulus: 1, sourceStatus: 'partial' },
  { id: 'custom', name: '自定义管材', elasticModulus: 200, sourceStatus: 'source_required' }
];

export function findFluidPreset(id: string): FluidPreset | undefined {
  return FLUID_PRESETS.find((item: FluidPreset) => item.id === id);
}

export function findPipeMaterialPreset(id: string): PipeMaterialPreset | undefined {
  return PIPE_MATERIAL_PRESETS.find((item: PipeMaterialPreset) => item.id === id);
}
