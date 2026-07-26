import { SourceStatus } from '../../core/Models';

export type LmtdCorrectionType = 'shellTube1' | 'shellTube2' | 'crossFlowBothMixed' | 'crossFlowOneMixed';

export interface LmtdCorrectionInput {
  hotInlet: number;
  hotOutlet: number;
  coldInlet: number;
  coldOutlet: number;
  correctionType: LmtdCorrectionType;
}

export interface LmtdCorrectionOutput {
  temperatureEffectiveness: number;
  heatCapacityRatio: number;
  correctionFactor: number;
  lmtd: number;
  correctedLmtd: number;
  terminalDifference1: number;
  terminalDifference2: number;
  usedArithmeticLimit: boolean;
  typeName: string;
  sourceStatus: SourceStatus;
}

export interface LmtdCorrectionPreset {
  id: LmtdCorrectionType;
  name: string;
  note: string;
  sourceStatus: SourceStatus;
}
