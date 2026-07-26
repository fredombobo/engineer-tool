export type FlowRegime = 'laminar' | 'transitional' | 'turbulent';
export type ViscosityBasis = 'dynamic' | 'kinematic';

export interface ReynoldsNumberInput {
  density: number;
  velocity: number;
  diameter: number;
  viscosity: number;
  viscosityBasis?: ViscosityBasis;
  kinematicViscosity?: number;
}

export interface ReynoldsNumberOutput {
  re: number;
  flowRegime: FlowRegime;
  flowRegimeCN: string;
  viscosityBasis?: ViscosityBasis;
}

export interface MediumPreset {
  key: string;
  name: string;
  density: number;
  viscosity: number;
}
