import { SourceStatus } from '../../core/Models';

export type PhCalculationMode = 'strong-acid' | 'strong-base' | 'weak-acid' | 'weak-base' | 'buffer';

export interface PhModeOption {
  id: PhCalculationMode;
  name: string;
  description: string;
}

export interface PhCalculatorInput {
  mode: PhCalculationMode;
  concentration: number;
  ka?: number;
  pKa?: number;
  kb?: number;
  pKb?: number;
  acidConcentration?: number;
  baseConcentration?: number;
}

export interface PhCalculatorOutput {
  mode: PhCalculationMode;
  pH: number;
  pOH: number;
  hPlus: number;
  ohMinus: number;
  method: string;
  conditionNotes: string[];
  temperatureC: number;
  kw: number;
  sourceStatus: SourceStatus;
}
