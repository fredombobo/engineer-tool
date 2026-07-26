import { SourceStatus } from '../../core/Models';
import { ExchangerUPreset } from './ExchangerAreaTypes';

export const EXCHANGER_AREA_SOURCE = 'Heat exchanger area sizing formula A=Q/(U*LMTD*Ft); U ranges adapted from the reference heat-transfer config.';
export const EXCHANGER_AREA_SOURCE_STATUS: SourceStatus = 'partial';

export const EXCHANGER_U_PRESETS: ExchangerUPreset[] = [
  {
    id: 'water_water',
    name: '水-水',
    min: 800,
    max: 1700,
    typical: 1200,
    note: '清洁水-水换热器典型总传热系数范围。'
  },
  {
    id: 'water_oil',
    name: '水-油',
    min: 100,
    max: 350,
    typical: 200,
    note: '油侧控制时 U 通常较低。'
  },
  {
    id: 'water_air_finned',
    name: '水-空气(翅片)',
    min: 30,
    max: 80,
    typical: 50,
    note: '翅片换热器工程估算范围。'
  },
  {
    id: 'steam_water',
    name: '蒸汽-水',
    min: 1000,
    max: 3500,
    typical: 2000,
    note: '蒸汽冷凝加热水典型范围。'
  },
  {
    id: 'steam_oil',
    name: '蒸汽-油',
    min: 100,
    max: 400,
    typical: 250,
    note: '蒸汽加热油品估算范围。'
  },
  {
    id: 'gas_gas',
    name: '气体-气体',
    min: 10,
    max: 40,
    typical: 20,
    note: '气体-气体换热 U 通常较低。'
  }
];

export function getExchangerUPresets(): ExchangerUPreset[] {
  return EXCHANGER_U_PRESETS.slice();
}

export function findExchangerUPreset(id: string | undefined): ExchangerUPreset | undefined {
  if (id === undefined) {
    return undefined;
  }
  return EXCHANGER_U_PRESETS.find((item: ExchangerUPreset) => item.id === id);
}
