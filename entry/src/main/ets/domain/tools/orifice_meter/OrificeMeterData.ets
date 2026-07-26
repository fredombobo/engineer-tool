import { SourceStatus } from '../../core/Models';
import { OrificeTapPreset } from './OrificeMeterTypes';

export const ORIFICE_METER_SOURCE = 'ISO 5167-1:2022 and ISO 5167-2:2022 / Reader-Harris-Gallagher discharge coefficient. ISO lists the 2003 edition as withdrawn.';
export const ORIFICE_METER_SOURCE_STATUS: SourceStatus = 'partial';

export const ORIFICE_TAP_PRESETS: OrificeTapPreset[] = [
  {
    id: 'd_d2',
    name: 'D-D/2取压',
    note: '上游取压口距孔板1D，下游约0.47D；参考实现默认方式。',
    sourceStatus: 'partial'
  },
  {
    id: 'corner',
    name: '角接取压',
    note: '取压口位于孔板前后端面附近，L1=L2=0。',
    sourceStatus: 'partial'
  },
  {
    id: 'flange',
    name: '法兰取压',
    note: '按25.4mm法兰取压距离折算为L1=L2=25.4mm/D。',
    sourceStatus: 'partial'
  }
];

export function getOrificeTapPresets(): OrificeTapPreset[] {
  return ORIFICE_TAP_PRESETS.slice();
}

export function findOrificeTapPreset(id: string): OrificeTapPreset | undefined {
  return ORIFICE_TAP_PRESETS.find((item: OrificeTapPreset) => item.id === id);
}
