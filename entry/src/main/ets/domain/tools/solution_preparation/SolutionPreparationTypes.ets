import { SourceStatus } from '../../core/Models';

export type SolutionPreparationMode = 'dilute' | 'mix';
export type DilutionSolveMode = 'target_concentration' | 'target_volume' | 'balance_check';

export interface SolutionPreparationInput {
  mode: SolutionPreparationMode;
  sourceConcentration?: number;
  sourceVolume?: number;
  targetConcentration?: number;
  targetVolume?: number;
  solutionAConcentration?: number;
  solutionAVolume?: number;
  solutionBConcentration?: number;
  solutionBVolume?: number;
}

export interface SolutionPreparationOutput {
  mode: SolutionPreparationMode;
  solveMode: DilutionSolveMode | 'mix';
  diluentVolume?: number;
  finalVolume?: number;
  finalConcentration?: number;
  dilutionFactor?: number;
  sourceSoluteAmount?: number;
  targetSoluteAmount?: number;
  balanceRelativeError?: number;
  mixConcentration?: number;
  mixVolume?: number;
  solutionAContribution?: number;
  solutionBContribution?: number;
  concentrationUnitNote: string;
  volumeUnitNote: string;
  sourceStatus: SourceStatus;
}
