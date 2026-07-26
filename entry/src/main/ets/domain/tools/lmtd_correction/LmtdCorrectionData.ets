import { SourceStatus } from '../../core/Models';
import { LmtdCorrectionPreset } from './LmtdCorrectionTypes';

export const LMTD_CORRECTION_SOURCE = 'Bowman shell-and-tube LMTD correction-factor equation and simplified cross-flow approximations migrated from the reference mini-program.';
export const LMTD_CORRECTION_SOURCE_STATUS: SourceStatus = 'partial';

export const LMTD_CORRECTION_PRESETS: LmtdCorrectionPreset[] = [
  {
    id: 'shellTube1',
    name: '1 shell / 2 tube passes',
    note: 'Bowman equation for one shell pass and two tube passes.',
    sourceStatus: 'partial'
  },
  {
    id: 'shellTube2',
    name: '2 shell / 4 tube passes',
    note: 'Reference approximation using sqrt(F1) from the one-shell-pass result.',
    sourceStatus: 'partial'
  },
  {
    id: 'crossFlowBothMixed',
    name: 'Cross-flow, both mixed',
    note: 'Reference approximation for both-fluid-mixed cross-flow.',
    sourceStatus: 'partial'
  },
  {
    id: 'crossFlowOneMixed',
    name: 'Cross-flow, one mixed',
    note: 'Reference approximation for one-fluid-mixed cross-flow.',
    sourceStatus: 'partial'
  }
];

export function getLmtdCorrectionPresets(): LmtdCorrectionPreset[] {
  return LMTD_CORRECTION_PRESETS.slice();
}

export function findLmtdCorrectionPreset(id: string): LmtdCorrectionPreset | undefined {
  return LMTD_CORRECTION_PRESETS.find((item: LmtdCorrectionPreset) => item.id === id);
}
