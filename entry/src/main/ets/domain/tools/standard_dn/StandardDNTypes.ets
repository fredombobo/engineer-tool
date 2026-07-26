import { PipeSpecRecord, PipeStandardId, VelocityRange } from './StandardPipeData';

export interface StandardDNInput {
  calculatedId: number;
  flow?: number;
  mediaType?: string;
  standard: PipeStandardId;
  schedule?: string;
}

export interface DNRecommendation extends PipeSpecRecord {
  idMargin: number;
  velocityActual: number;
  velocityRange: string;
  isRecommended: boolean;
}

export interface StandardDNOutput {
  calculatedId: number;
  recommendations: DNRecommendation[];
  bestMatch?: DNRecommendation;
  velocityRefs: VelocityRange[];
  standardName: string;
  sourceStatus: string;
}

