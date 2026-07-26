import { SourceStatus } from '../../core/Models';

export interface CondensateLoadInput {
  heatLoadKw: number;
  latentHeatKjKg: number;
  loadFactor: number;
}

export interface CondensateLoadOutput {
  heatLoadKw: number;
  latentHeatKjKg: number;
  operatingCondensateKgH: number;
  designCondensateKgH: number;
  designCondensateTH: number;
  loadFactor: number;
  sourceStatus: SourceStatus;
}
