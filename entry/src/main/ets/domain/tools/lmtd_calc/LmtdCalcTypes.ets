import { SourceStatus } from '../../core/Models';

export type LmtdFlowType = 'parallel' | 'counter';

export interface LmtdCalcInput {
  hotInlet: number;
  hotOutlet: number;
  coldInlet: number;
  coldOutlet: number;
  flowType: LmtdFlowType;
}

export interface LmtdCalcOutput {
  terminalDifference1: number;
  terminalDifference2: number;
  lmtd: number;
  arithmeticMean: number;
  terminalRatio: number;
  amtdErrorPercent: number;
  usedArithmeticLimit: boolean;
  flowLabel: string;
  sourceStatus: SourceStatus;
}

export interface LmtdFlowPreset {
  id: LmtdFlowType;
  name: string;
  note: string;
}
