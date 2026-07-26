import { SourceStatus } from '../../core/Models';
import { RadiationGeometryPreset } from './RadiationHtTypes';

export const STEFAN_BOLTZMANN = 5.670374419e-8;
export const RADIATION_HT_SOURCE = 'Stefan-Boltzmann radiation heat-transfer law with effective-emissivity geometry modes migrated from the reference mini-program.';
export const RADIATION_HT_SOURCE_STATUS: SourceStatus = 'partial';

export const RADIATION_GEOMETRY_PRESETS: RadiationGeometryPreset[] = [
  {
    id: 'parallel',
    name: '平行平板',
    note: '两无限大平行灰体平板，默认角系数 F12=1。',
    sourceStatus: 'partial'
  },
  {
    id: 'enclosure',
    name: '小物体在大腔体内',
    note: '小物体对大封闭腔体辐射，等效发射率取热面发射率。',
    sourceStatus: 'partial'
  },
  {
    id: 'general',
    name: '通用角系数',
    note: '按输入角系数 F12 估算等面积灰体表面辐射交换。',
    sourceStatus: 'partial'
  }
];

export function getRadiationGeometryPresets(): RadiationGeometryPreset[] {
  return RADIATION_GEOMETRY_PRESETS.slice();
}

export function findRadiationGeometryPreset(id: string): RadiationGeometryPreset | undefined {
  return RADIATION_GEOMETRY_PRESETS.find((item: RadiationGeometryPreset) => item.id === id);
}
