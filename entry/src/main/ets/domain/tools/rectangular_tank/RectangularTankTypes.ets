import { SourceStatus } from '../../core/Models';

export interface RectangularTankInput {
  length: number;
  width: number;
  totalHeight: number;
  liquidHeight: number;
  density: number;
}

export interface RectangularTankOutput {
  baseArea: number;
  totalVolume: number;
  liquidVolume: number;
  emptyVolume: number;
  freeboardHeight: number;
  fillRatio: number;
  inventoryMass: number;
  sourceStatus: SourceStatus;
}
