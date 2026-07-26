export interface NpshMarginInput {
  npsha: number;
  npshr: number;
  speed: number;
  flow: number;
  doubleSuction: boolean;
}

export type NpshMarginStatus = 'unsafe' | 'critical' | 'monitor' | 'safe';

export interface NpshMarginOutput {
  margin: number;
  marginPercent: number;
  npshaRatio: number;
  absoluteMarginMet: boolean;
  ratioMarginMet: boolean;
  effectiveFlow: number;
  suctionSpecificSpeed: number;
  status: NpshMarginStatus;
  safe: boolean;
}
