import { SourceStatus } from '../../core/Models';
import { LmtdFlowPreset } from './LmtdCalcTypes';

export const LMTD_CALC_SOURCE = 'Log mean temperature difference formula dTm=(dT1-dT2)/ln(dT1/dT2), migrated from the reference mini-program.';
export const LMTD_CALC_SOURCE_STATUS: SourceStatus = 'partial';

export const LMTD_FLOW_PRESETS: LmtdFlowPreset[] = [
  {
    id: 'counter',
    name: '逆流',
    note: 'dT1=热入口-冷出口，dT2=热出口-冷入口。'
  },
  {
    id: 'parallel',
    name: '顺流',
    note: 'dT1=热入口-冷入口，dT2=热出口-冷出口。'
  }
];

export function getLmtdFlowPresets(): LmtdFlowPreset[] {
  return LMTD_FLOW_PRESETS.slice();
}
