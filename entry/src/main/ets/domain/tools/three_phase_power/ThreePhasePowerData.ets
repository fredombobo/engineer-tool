export const THREE_PHASE_POWER_SOURCE: string =
  'DOE-HDBK-1011/3-92 three-phase AC power; ABB Electrical Installation Handbook voltage-drop equation';
export const THREE_PHASE_POWER_SOURCE_STATUS = 'partial';

export interface ThreePhaseModeOption {
  id: string;
  name: string;
}

const MODES: ThreePhaseModeOption[] = [
  { id: 'current_to_power', name: '电流 -> 功率' },
  { id: 'output_power_to_current', name: '输出功率 -> 电流' }
];

export function getThreePhaseModes(): ThreePhaseModeOption[] {
  return MODES;
}
