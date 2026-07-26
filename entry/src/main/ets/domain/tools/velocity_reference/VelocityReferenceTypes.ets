import { VelocityRange } from '../standard_dn/StandardPipeData';

export interface VelocityReferenceInput {
  mediaType: string;
  condition: string;
}

export interface VelocityReferenceOutput {
  recommendations: VelocityRange[];
  total: number;
  sourceStatus: string;
}

