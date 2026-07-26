export type PumpAffinityTargetMode = 'speed' | 'flow' | 'head' | 'power';

export interface PumpAffinityInput {
  flow1: number;
  head1: number;
  power1: number;
  speed1: number;
  targetMode: PumpAffinityTargetMode;
  targetValue: number;
}

export interface PumpAffinityOutput {
  speedRatio: number;
  speed2: number;
  flow2: number;
  head2: number;
  power2: number;
  flowRatio: number;
  headRatio: number;
  powerRatio: number;
}
