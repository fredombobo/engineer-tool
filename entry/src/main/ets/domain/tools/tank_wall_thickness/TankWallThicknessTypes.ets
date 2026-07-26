import { SourceStatus } from '../../core/Models';

export interface TankWallThicknessInput {
  pressure: number;
  diameter: number;
  designTemperature: number;
  allowableStress: number;
  weldEfficiency: number;
  corrosionAllowance: number;
  negativeToleranceAllowance: number;
  material: string;
}

export interface TankWallThicknessOutput {
  denominator: number;
  calculatedThickness: number;
  designThickness: number;
  requiredNominalThickness: number;
  nominalThickness: number;
  corrosionAllowance: number;
  negativeToleranceAllowance: number;
  pressureStressRatio: number;
  standardThicknessMatched: boolean;
  material: string;
  sourceStatus: SourceStatus;
}
