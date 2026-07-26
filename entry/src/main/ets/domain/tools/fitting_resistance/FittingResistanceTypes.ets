export interface FittingItemInput {
  typeId: string;
  quantity: number;
}

export interface FittingResistanceInput {
  fittings: FittingItemInput[];
  pipeInnerDiameter?: number;
  density?: number;
  velocity?: number;
}

export interface FittingOption {
  id: string;
  name: string;
  size: string;
  kValue: number;
  leOverD: number;
  sourceStatus: 'verified' | 'partial';
  note: string;
}

export interface FittingResult {
  typeId: string;
  name: string;
  size: string;
  kValue: number;
  leOverD: number;
  quantity: number;
  totalK: number;
  totalLeOverD: number;
  sourceStatus: 'verified' | 'partial';
}

export interface FittingResistanceOutput {
  results: FittingResult[];
  totalK: number;
  totalLeOverD: number;
  equivalentLength: number;
  dynamicPressure: number;
  localDeltaP: number;
  hydraulicCalculated: boolean;
}
