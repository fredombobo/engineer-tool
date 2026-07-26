export interface PumpHeadInput {
  elevationDiff: number;
  pressureDiff: number;
  density: number;
  frictionLoss: number;
  localLoss: number;
  inletVelocity: number;
  outletVelocity: number;
}

export interface PumpHeadOutput {
  elevationHead: number;
  pressureHead: number;
  frictionHead: number;
  localHead: number;
  velocityHead: number;
  totalHead: number;
}
