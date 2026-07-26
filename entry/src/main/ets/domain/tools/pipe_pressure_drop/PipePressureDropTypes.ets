export interface PipePressureDropInput {
  flow: number;
  innerDiameter: number;
  length: number;
  density: number;
  viscosity: number;
  roughness: number;
  kSum: number;
  elevationChange: number;
}

export interface PipePressureDropOutput {
  velocity: number;
  reynolds: number;
  frictionFactor: number;
  frictionDeltaP: number;
  localDeltaP: number;
  elevationDeltaP: number;
  totalDeltaP: number;
  pressureGrade: number;
  pressureGradeText: string;
}

export interface RoughnessPreset {
  material: string;
  roughness: number;
  condition: string;
}

