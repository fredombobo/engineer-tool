import { SourceStatus } from '../../core/Models';

export interface VerticalTankInput {
  diameter: number;
  totalHeight: number;
  liquidHeight: number;
  density: number;
  concentration?: number;
}

export interface VerticalTankOutput {
  crossSectionArea: number;
  totalVolume: number;
  liquidVolume: number;
  fillRatio: number;
  freeboardHeight: number;
  freeboardVolume: number;
  inventoryMass: number;
  activeMass?: number;
  concentration?: number;
  sourceStatus: SourceStatus;
}
