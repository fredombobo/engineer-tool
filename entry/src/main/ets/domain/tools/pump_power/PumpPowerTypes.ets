export type PumpPowerValueSource = 'input' | 'estimated';

export interface PumpPowerInput {
  density: number;
  flow: number;
  head: number;
  efficiencyPercent?: number;
  safetyFactor?: number;
}

export interface PumpPowerOutput {
  hydraulicPower: number;
  shaftPower: number;
  requiredMotorPower: number;
  recommendedMotorPower: number;
  recommendedMotorGrade: string;
  powerMarginPercent: number;
  efficiencyPercent: number;
  efficiencySource: PumpPowerValueSource;
  safetyFactor: number;
  safetyFactorSource: PumpPowerValueSource;
}
