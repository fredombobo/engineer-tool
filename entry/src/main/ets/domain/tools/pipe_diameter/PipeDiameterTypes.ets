import { UnitValue } from '../../core/Models';

export type PipeDiameterMode = 'diameter' | 'flow' | 'velocity';

export interface PipeDiameterInput {
  mode: PipeDiameterMode;
  flow?: number;
  diameter?: number;
  velocity?: number;
}

export interface PipeDiameterOutput {
  flow: UnitValue;
  diameter: UnitValue;
  velocity: UnitValue;
  area: UnitValue;
  mode: PipeDiameterMode;
}

