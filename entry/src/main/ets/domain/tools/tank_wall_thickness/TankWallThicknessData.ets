import { SourceStatus } from '../../core/Models';

export const TANK_WALL_THICKNESS_SOURCE = 'GB/T 150.3-2024 internal-diameter cylindrical-shell preliminary formula: delta=Pc*Di/(2*[sigma]t*phi-Pc). Material and plate tables require certified project review.';
export const TANK_WALL_THICKNESS_SOURCE_STATUS: SourceStatus = 'partial';

export const STANDARD_PLATE_THICKNESSES: number[] = [
  3,
  4,
  5,
  6,
  8,
  10,
  12,
  14,
  16,
  18,
  20,
  22,
  24,
  26,
  28,
  30,
  32,
  34,
  36,
  38,
  40,
  42,
  46,
  50,
  55,
  60,
  65,
  70,
  75,
  80,
  90,
  100
];
