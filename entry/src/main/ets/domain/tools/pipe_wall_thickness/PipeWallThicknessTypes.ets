export type PipeWallStandard = 'ASME_B31_3' | 'GB_T_20801_1_2025';

export interface PipeWallStandardOption {
  id: PipeWallStandard;
  label: string;
  reference: string;
  sourceStatus: 'partial';
}

export interface PipeWallThicknessInput {
  standard: PipeWallStandard;
  designPressure: number;
  outerDiameter: number;
  allowableStress: number;
  weldJointEfficiency: number;
  weldStrengthReduction: number;
  coefficientY: number;
  corrosionAllowance: number;
  additionalAllowance: number;
  millTolerance: number;
}

export interface PipeWallThicknessOutput {
  calculationThickness: number;
  minimumThickness: number;
  nominalThickness: number;
  unroundedNominalThickness: number;
  millAllowance: number;
  corrosionAllowance: number;
  additionalAllowance: number;
  thicknessRatio: number;
  standardLabel: string;
}
