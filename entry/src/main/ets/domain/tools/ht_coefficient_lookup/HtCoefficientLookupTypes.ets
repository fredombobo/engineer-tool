import { SourceStatus } from '../../core/Models';

export interface HtCoefficientLookupInput {
  rangeId: string;
}

export interface HtCoefficientLookupOutput {
  rangeId: string;
  rangeName: string;
  minCoefficient: number;
  maxCoefficient: number;
  typicalCoefficient: number;
  note: string;
  sourceStatus: SourceStatus;
}

export interface HtCoefficientRange {
  id: string;
  name: string;
  min: number;
  max: number;
  typical: number;
  note: string;
}
