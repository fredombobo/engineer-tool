export type ChannelShape = 'rectangular' | 'trapezoidal' | 'circular';
export type HydraulicGradientTarget = 'flow' | 'slope';

export interface ChannelPreset {
  id: string;
  name: string;
  shape: ChannelShape;
  roughnessN: number;
  sourceStatus: 'partial';
}

export interface HydraulicGradientInput {
  shape: ChannelShape;
  roughnessN: number;
  waterDepth: number;
  bottomWidth?: number;
  sideSlope?: number;
  diameter?: number;
  slope?: number;
  flow?: number;
  target: HydraulicGradientTarget;
}

export interface HydraulicGradientOutput {
  area: number;
  wettedPerimeter: number;
  hydraulicRadius: number;
  velocity: number;
  flow: number;
  slope: number;
  topWidth: number;
  target: HydraulicGradientTarget;
}
