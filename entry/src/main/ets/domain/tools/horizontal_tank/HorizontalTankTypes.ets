import { SourceStatus } from '../../core/Models';

export type HorizontalTankHeadType = 'ellipsoidal' | 'dished' | 'none';

export interface HorizontalTankInput {
  diameter: number;
  cylinderLength: number;
  liquidHeight: number;
  headType: HorizontalTankHeadType;
  density: number;
}

export interface HorizontalTankOutput {
  cylinderSegmentArea: number;
  cylinderVolume: number;
  singleHeadVolume: number;
  totalHeadVolume: number;
  totalVolume: number;
  liquidVolume: number;
  freeboardVolume: number;
  fillRatio: number;
  inventoryMass: number;
  headDepth: number;
  sourceStatus: SourceStatus;
}
