import { SourceStatus } from '../../core/Models';

export type HeatDutyUnit = 'W' | 'kW';

export interface ExchangerAreaInput {
  heatDuty: number;
  heatDutyUnit: HeatDutyUnit;
  overallCoefficient: number;
  lmtd: number;
  correctionFactor?: number;
  presetId?: string;
}

export interface ExchangerAreaOutput {
  area: number;
  heatDutyW: number;
  overallCoefficient: number;
  lmtd: number;
  correctionFactor: number;
  effectiveTemperatureDifference: number;
  presetName: string;
  sourceStatus: SourceStatus;
}

export interface ExchangerUPreset {
  id: string;
  name: string;
  min: number;
  max: number;
  typical: number;
  note: string;
}
