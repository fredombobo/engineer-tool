import { SourceStatus } from '../../core/Models';
import { HorizontalTankHeadType } from './HorizontalTankTypes';

export const HORIZONTAL_TANK_SOURCE = 'GB/T 25198-2023 head geometry reference; horizontal circular-segment and 2:1 half-ellipsoid analytic fill integration';

export function headTypeSourceStatus(headType: HorizontalTankHeadType): SourceStatus {
  return headType === 'dished' ? 'partial' : 'verified';
}

export function headTypeName(headType: HorizontalTankHeadType): string {
  if (headType === 'ellipsoidal') return '标准 2:1 椭圆封头';
  if (headType === 'dished') return '碟形封头近似';
  return '无封头';
}
