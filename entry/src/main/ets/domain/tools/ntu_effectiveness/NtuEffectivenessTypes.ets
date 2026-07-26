import { SourceStatus } from '../../core/Models';

export type NtuExchangerType = 'parallel' | 'counter' | 'shellTube1' | 'crossFlowBothUnmixed';

export interface NtuEffectivenessInput {
  hotCapacityRate: number;
  coldCapacityRate: number;
  overallCoefficient: number;
  area: number;
  exchangerType: NtuExchangerType;
}

export interface NtuEffectivenessOutput {
  cMin: number;
  cMax: number;
  capacityRatio: number;
  ntu: number;
  effectiveness: number;
  effectivenessPercent: number;
  maxHeatDutyPerKelvin: number;
  actualHeatDutyPerKelvin: number;
  exchangerLabel: string;
  sourceStatus: SourceStatus;
}

export interface NtuExchangerPreset {
  id: NtuExchangerType;
  name: string;
  note: string;
}
