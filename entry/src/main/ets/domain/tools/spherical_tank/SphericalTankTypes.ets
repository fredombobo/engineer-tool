import { SourceStatus } from '../../core/Models';

export interface SphericalTankInput {
  diameter: number;
  liquidHeight: number;
  density: number;
}

export interface SphericalTankOutput {
  radius: number;
  totalVolume: number;
  liquidVolume: number;
  emptyVolume: number;
  fillRatio: number;
  inventoryMass: number;
  surfaceArea: number;
  wettedSurfaceArea: number;
  drySurfaceArea: number;
  sourceStatus: SourceStatus;
}
