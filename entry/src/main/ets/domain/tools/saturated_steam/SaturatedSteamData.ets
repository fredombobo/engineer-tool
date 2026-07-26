import { SourceStatus } from '../../core/Models';
import { SteamQueryModeOption, SteamTableRecord } from './SaturatedSteamTypes';

export const SATURATED_STEAM_SOURCE = 'IAPWS R7-97 / IF97 saturated water and steam table subset, kept as interpolated engineering reference data.';
export const SATURATED_STEAM_SOURCE_STATUS: SourceStatus = 'partial';

export const MIN_PRESSURE_MPA = 0.001;
export const MAX_PRESSURE_MPA = 22.064;
export const MIN_TEMPERATURE_C = 6.97;
export const MAX_TEMPERATURE_C = 373.95;

export const SATURATED_STEAM_TABLE: SteamTableRecord[] = [
  { pressureMpa: 0.001, temperatureC: 6.97, enthalpyLiquidKjKg: 29.3, enthalpyVaporKjKg: 2514, latentHeatKjKg: 2484.7, densityLiquidKgM3: 999.9, densityVaporKgM3: 0.0077 },
  { pressureMpa: 0.003, temperatureC: 24.1, enthalpyLiquidKjKg: 101.0, enthalpyVaporKjKg: 2545, latentHeatKjKg: 2444, densityLiquidKgM3: 997.4, densityVaporKgM3: 0.0210 },
  { pressureMpa: 0.005, temperatureC: 32.9, enthalpyLiquidKjKg: 137.8, enthalpyVaporKjKg: 2561, latentHeatKjKg: 2423, densityLiquidKgM3: 995.1, densityVaporKgM3: 0.0340 },
  { pressureMpa: 0.01, temperatureC: 45.8, enthalpyLiquidKjKg: 191.8, enthalpyVaporKjKg: 2584, latentHeatKjKg: 2392, densityLiquidKgM3: 989.8, densityVaporKgM3: 0.0680 },
  { pressureMpa: 0.02, temperatureC: 60.1, enthalpyLiquidKjKg: 251.5, enthalpyVaporKjKg: 2610, latentHeatKjKg: 2358, densityLiquidKgM3: 983.3, densityVaporKgM3: 0.130 },
  { pressureMpa: 0.05, temperatureC: 81.3, enthalpyLiquidKjKg: 340.6, enthalpyVaporKjKg: 2646, latentHeatKjKg: 2305, densityLiquidKgM3: 970.8, densityVaporKgM3: 0.315 },
  { pressureMpa: 0.1, temperatureC: 99.6, enthalpyLiquidKjKg: 417.5, enthalpyVaporKjKg: 2675, latentHeatKjKg: 2258, densityLiquidKgM3: 958.5, densityVaporKgM3: 0.590 },
  { pressureMpa: 0.2, temperatureC: 120.2, enthalpyLiquidKjKg: 504.7, enthalpyVaporKjKg: 2707, latentHeatKjKg: 2202, densityLiquidKgM3: 942.9, densityVaporKgM3: 1.130 },
  { pressureMpa: 0.3, temperatureC: 133.5, enthalpyLiquidKjKg: 561.5, enthalpyVaporKjKg: 2725, latentHeatKjKg: 2164, densityLiquidKgM3: 931.8, densityVaporKgM3: 1.650 },
  { pressureMpa: 0.5, temperatureC: 151.8, enthalpyLiquidKjKg: 640.2, enthalpyVaporKjKg: 2749, latentHeatKjKg: 2108, densityLiquidKgM3: 915.3, densityVaporKgM3: 2.670 },
  { pressureMpa: 0.7, temperatureC: 165.0, enthalpyLiquidKjKg: 697.2, enthalpyVaporKjKg: 2764, latentHeatKjKg: 2067, densityLiquidKgM3: 902.0, densityVaporKgM3: 3.670 },
  { pressureMpa: 1.0, temperatureC: 179.9, enthalpyLiquidKjKg: 762.8, enthalpyVaporKjKg: 2778, latentHeatKjKg: 2015, densityLiquidKgM3: 887.1, densityVaporKgM3: 5.150 },
  { pressureMpa: 1.5, temperatureC: 198.3, enthalpyLiquidKjKg: 844.7, enthalpyVaporKjKg: 2792, latentHeatKjKg: 1947, densityLiquidKgM3: 866.7, densityVaporKgM3: 7.590 },
  { pressureMpa: 2.0, temperatureC: 212.4, enthalpyLiquidKjKg: 908.6, enthalpyVaporKjKg: 2800, latentHeatKjKg: 1891, densityLiquidKgM3: 849.9, densityVaporKgM3: 10.04 },
  { pressureMpa: 3.0, temperatureC: 233.8, enthalpyLiquidKjKg: 1008.4, enthalpyVaporKjKg: 2804, latentHeatKjKg: 1795, densityLiquidKgM3: 821.8, densityVaporKgM3: 15.00 },
  { pressureMpa: 4.0, temperatureC: 250.3, enthalpyLiquidKjKg: 1087.4, enthalpyVaporKjKg: 2801, latentHeatKjKg: 1714, densityLiquidKgM3: 798.6, densityVaporKgM3: 20.09 },
  { pressureMpa: 5.0, temperatureC: 263.9, enthalpyLiquidKjKg: 1154.6, enthalpyVaporKjKg: 2794, latentHeatKjKg: 1640, densityLiquidKgM3: 777.6, densityVaporKgM3: 25.35 },
  { pressureMpa: 6.0, temperatureC: 275.6, enthalpyLiquidKjKg: 1213.8, enthalpyVaporKjKg: 2785, latentHeatKjKg: 1571, densityLiquidKgM3: 758.7, densityVaporKgM3: 30.82 },
  { pressureMpa: 8.0, temperatureC: 295.0, enthalpyLiquidKjKg: 1317.0, enthalpyVaporKjKg: 2758, latentHeatKjKg: 1441, densityLiquidKgM3: 724.3, densityVaporKgM3: 42.51 },
  { pressureMpa: 10.0, temperatureC: 311.0, enthalpyLiquidKjKg: 1407.8, enthalpyVaporKjKg: 2725, latentHeatKjKg: 1317, densityLiquidKgM3: 691.3, densityVaporKgM3: 55.44 },
  { pressureMpa: 12.0, temperatureC: 324.6, enthalpyLiquidKjKg: 1491.5, enthalpyVaporKjKg: 2685, latentHeatKjKg: 1194, densityLiquidKgM3: 657.9, densityVaporKgM3: 70.01 },
  { pressureMpa: 15.0, temperatureC: 342.16, enthalpyLiquidKjKg: 1610.5, enthalpyVaporKjKg: 2610.5, latentHeatKjKg: 1000.0, densityLiquidKgM3: 603.0, densityVaporKgM3: 96.62 },
  { pressureMpa: 16.0, temperatureC: 347.36, enthalpyLiquidKjKg: 1650.0, enthalpyVaporKjKg: 2576.3, latentHeatKjKg: 926.3, densityLiquidKgM3: 589.5, densityVaporKgM3: 107.2 },
  { pressureMpa: 17.0, temperatureC: 352.26, enthalpyLiquidKjKg: 1691.4, enthalpyVaporKjKg: 2533.6, latentHeatKjKg: 842.2, densityLiquidKgM3: 576.0, densityVaporKgM3: 119.2 },
  { pressureMpa: 18.0, temperatureC: 356.96, enthalpyLiquidKjKg: 1733.4, enthalpyVaporKjKg: 2486.0, latentHeatKjKg: 752.6, densityLiquidKgM3: 562.0, densityVaporKgM3: 132.5 },
  { pressureMpa: 19.0, temperatureC: 361.44, enthalpyLiquidKjKg: 1776.9, enthalpyVaporKjKg: 2433.0, latentHeatKjKg: 656.1, densityLiquidKgM3: 547.0, densityVaporKgM3: 147.3 },
  { pressureMpa: 20.0, temperatureC: 365.75, enthalpyLiquidKjKg: 1827.0, enthalpyVaporKjKg: 2413.8, latentHeatKjKg: 586.8, densityLiquidKgM3: 532.0, densityVaporKgM3: 177.4 },
  { pressureMpa: 21.0, temperatureC: 369.81, enthalpyLiquidKjKg: 1935.2, enthalpyVaporKjKg: 2243.2, latentHeatKjKg: 308.0, densityLiquidKgM3: 510.0, densityVaporKgM3: 204.6 },
  { pressureMpa: 22.0, temperatureC: 373.71, enthalpyLiquidKjKg: 2014.0, enthalpyVaporKjKg: 2085.9, latentHeatKjKg: 71.9, densityLiquidKgM3: 422.5, densityVaporKgM3: 274.3 },
  { pressureMpa: 22.064, temperatureC: 373.95, enthalpyLiquidKjKg: 2084.3, enthalpyVaporKjKg: 2084.3, latentHeatKjKg: 0, densityLiquidKgM3: 322.0, densityVaporKgM3: 322.0 }
];

export const STEAM_QUERY_MODE_OPTIONS: SteamQueryModeOption[] = [
  {
    mode: 'pressure',
    name: '按压力查询',
    valueLabel: '绝对压力',
    unit: 'MPa',
    defaultValue: 0.1,
    note: '输入饱和蒸汽绝对压力，查询对应饱和温度和热力性质。'
  },
  {
    mode: 'temperature',
    name: '按温度查询',
    valueLabel: '饱和温度',
    unit: 'degC',
    defaultValue: 100,
    note: '输入饱和温度，查询对应饱和压力和热力性质。'
  }
];

export function getSteamQueryModeOptions(): SteamQueryModeOption[] {
  return STEAM_QUERY_MODE_OPTIONS.slice();
}

export function getSaturatedSteamTable(): SteamTableRecord[] {
  return SATURATED_STEAM_TABLE.slice();
}
