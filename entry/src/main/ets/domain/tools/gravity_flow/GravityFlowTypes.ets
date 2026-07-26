export type GravityFlowMediumId = 'water' | 'sulfuric_acid' | 'hydrochloric_acid' | 'nacl_solution' | 'naoh_solution';

export interface GravityFlowInput {
  medium: GravityFlowMediumId;
  concentration: number;
  temperature: number;
  head: number;
  innerDiameter: number;
  pipeLength: number;
  roughness: number;
  localK: number;
}

export interface GravityFlowOutput {
  flow: number;
  velocity: number;
  reynolds: number;
  frictionFactor: number;
  frictionLoss: number;
  localLoss: number;
  totalLoss: number;
  density: number;
  viscosity: number;
  iterations: number;
  converged: boolean;
}

export interface GravityFlowMedium {
  id: GravityFlowMediumId;
  name: string;
  source: string;
  tempRange: number[];
  concentrationRange?: number[];
  concentrationUnit: string;
  sourceStatus: 'verified' | 'partial';
}

export interface GravityFlowPropertyPoint {
  medium: GravityFlowMediumId;
  temperature: number;
  concentration: number;
  density: number;
  viscosity: number;
}
