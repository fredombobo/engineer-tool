export interface FanPowerInput {
  flow: number;
  totalPressure: number;
  fanTotalEfficiencyPercent: number;
  transmissionEfficiencyPercent?: number;
  safetyFactor?: number;
}

export interface FanPowerOutput {
  airPower: number;
  fanShaftPower: number;
  transmissionInputPower: number;
  calculatedMotorPower: number;
  recommendedMotorPower: number;
  motorGradeAvailable: boolean;
  powerMarginPercent: number;
  transmissionEfficiencyPercent: number;
  safetyFactor: number;
}
