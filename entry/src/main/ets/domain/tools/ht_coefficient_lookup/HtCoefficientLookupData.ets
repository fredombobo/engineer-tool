import { SourceStatus } from '../../core/Models';
import { HtCoefficientRange } from './HtCoefficientLookupTypes';

export const HT_COEFFICIENT_LOOKUP_SOURCE = 'Typical overall heat-transfer coefficient U ranges adapted from Incropera & DeWitt style engineering reference values in the imported heat-transfer config.';
export const HT_COEFFICIENT_LOOKUP_SOURCE_STATUS: SourceStatus = 'partial';

export const HT_COEFFICIENT_RANGES: HtCoefficientRange[] = [
  {
    id: 'water_water',
    name: '水-水',
    min: 800,
    max: 1700,
    typical: 1200,
    note: '液-液换热器的常用总传热系数参考范围。'
  },
  {
    id: 'water_oil',
    name: '水-油',
    min: 100,
    max: 350,
    typical: 200,
    note: '油侧热阻通常较大，U 值显著低于水-水工况。'
  },
  {
    id: 'water_air_finned',
    name: '水-空气(翅片)',
    min: 30,
    max: 80,
    typical: 50,
    note: '空气侧常为控制热阻，通常需要结合翅片效率复核。'
  },
  {
    id: 'steam_water',
    name: '蒸汽-水',
    min: 1000,
    max: 3500,
    typical: 2000,
    note: '蒸汽冷凝侧传热系数较高，水侧和污垢热阻通常决定实际 U 值。'
  },
  {
    id: 'steam_oil',
    name: '蒸汽-油',
    min: 100,
    max: 400,
    typical: 250,
    note: '油侧粘度和流态会显著影响实际 U 值。'
  },
  {
    id: 'steam_air_finned',
    name: '蒸汽-空气(翅片)',
    min: 25,
    max: 250,
    typical: 80,
    note: '空气加热器估算范围，需结合翅片效率、风速和结垢复核。'
  },
  {
    id: 'gas_gas',
    name: '气体-气体',
    min: 10,
    max: 40,
    typical: 20,
    note: '气-气换热总传热系数较低，受流速、翅片和换热器型式影响很大。'
  }
];

export function getCoefficientRanges(): HtCoefficientRange[] {
  return HT_COEFFICIENT_RANGES.slice();
}

export function findCoefficientRange(rangeId: string | undefined): HtCoefficientRange | undefined {
  if (rangeId === undefined) {
    return undefined;
  }
  return HT_COEFFICIENT_RANGES.find((item: HtCoefficientRange) => item.id === rangeId);
}
