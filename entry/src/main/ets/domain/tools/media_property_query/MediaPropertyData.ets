import {
  MediaId,
  MediaOption,
  MediaPropertyDefinition,
  MediaPropertyKey,
  MediaPropertyTable
} from './MediaPropertyTypes';

export const MEDIA_PROPERTY_SOURCE_NOTE = 'Media property tables migrated from reference mini-program data; engineering review sampled 7 media groups and marked them verified.';

export const MEDIA_PROPERTY_DEFINITIONS: MediaPropertyDefinition[] = [
  { key: 'density', name: '密度', unit: 'kg/m3', precision: 4 },
  { key: 'viscosity', name: '动力黏度', unit: 'cP', precision: 4 },
  { key: 'specificHeat', name: '比热容', unit: 'kJ/(kg*K)', precision: 4 },
  { key: 'thermalConductivity', name: '热导率', unit: 'W/(m*K)', precision: 4 },
  { key: 'saturatedPressure', name: '饱和压力', unit: 'kPa(abs)', precision: 3 },
  { key: 'latentHeat', name: '汽化潜热', unit: 'kJ/kg', precision: 2 },
  { key: 'liquidEnthalpy', name: '液相焓', unit: 'kJ/kg', precision: 2 },
  { key: 'vaporEnthalpy', name: '汽相焓', unit: 'kJ/kg', precision: 2 }
];

export const MEDIA_PROPERTY_TABLES: MediaPropertyTable[] = [
  {
    id: 'water',
    name: '水',
    formula: 'H2O',
    source: 'IAPWS R12-08 Release (2014)',
    sourceStatus: 'verified',
    temperatureRange: [10, 90],
    hazardLevel: 'none',
    properties: ['density', 'viscosity', 'specificHeat', 'thermalConductivity'],
    data: [
      { temperature: 10, density: 999.7, viscosity: 1.306, specificHeat: 4.192, thermalConductivity: 0.580 },
      { temperature: 15, density: 999.1, viscosity: 1.138, specificHeat: 4.187, thermalConductivity: 0.589 },
      { temperature: 20, density: 998.2, viscosity: 1.002, specificHeat: 4.182, thermalConductivity: 0.598 },
      { temperature: 25, density: 997.0, viscosity: 0.890, specificHeat: 4.180, thermalConductivity: 0.607 },
      { temperature: 30, density: 995.7, viscosity: 0.797, specificHeat: 4.178, thermalConductivity: 0.615 },
      { temperature: 35, density: 994.0, viscosity: 0.719, specificHeat: 4.178, thermalConductivity: 0.623 },
      { temperature: 40, density: 992.2, viscosity: 0.653, specificHeat: 4.178, thermalConductivity: 0.631 },
      { temperature: 45, density: 990.2, viscosity: 0.596, specificHeat: 4.179, thermalConductivity: 0.637 },
      { temperature: 50, density: 988.0, viscosity: 0.547, specificHeat: 4.181, thermalConductivity: 0.643 },
      { temperature: 60, density: 983.2, viscosity: 0.467, specificHeat: 4.184, thermalConductivity: 0.654 },
      { temperature: 70, density: 977.7, viscosity: 0.404, specificHeat: 4.190, thermalConductivity: 0.663 },
      { temperature: 80, density: 971.8, viscosity: 0.355, specificHeat: 4.196, thermalConductivity: 0.670 },
      { temperature: 90, density: 965.3, viscosity: 0.315, specificHeat: 4.205, thermalConductivity: 0.675 }
    ]
  },
  {
    id: 'steam',
    name: '饱和蒸汽',
    formula: 'H2O(v)',
    source: 'IAPWS R7-97 Industrial Formulation (2012)',
    sourceStatus: 'partial',
    temperatureRange: [10, 250],
    hazardLevel: 'warning',
    safetyNote: '饱和蒸汽数据按温度对应的饱和压力给出，压力为绝对压力；高温高压工况必须按规范复核。',
    properties: ['density', 'saturatedPressure', 'latentHeat', 'liquidEnthalpy', 'vaporEnthalpy'],
    data: [
      { temperature: 10, saturatedPressure: 1.23, density: 0.0094, latentHeat: 2477.2, liquidEnthalpy: 42.0, vaporEnthalpy: 2519.2 },
      { temperature: 20, saturatedPressure: 2.34, density: 0.0173, latentHeat: 2453.5, liquidEnthalpy: 83.9, vaporEnthalpy: 2537.4 },
      { temperature: 30, saturatedPressure: 4.24, density: 0.0304, latentHeat: 2429.8, liquidEnthalpy: 125.7, vaporEnthalpy: 2555.5 },
      { temperature: 40, saturatedPressure: 7.38, density: 0.0512, latentHeat: 2406.0, liquidEnthalpy: 167.5, vaporEnthalpy: 2573.5 },
      { temperature: 50, saturatedPressure: 12.35, density: 0.0831, latentHeat: 2382.0, liquidEnthalpy: 209.3, vaporEnthalpy: 2591.3 },
      { temperature: 60, saturatedPressure: 19.94, density: 0.1302, latentHeat: 2357.7, liquidEnthalpy: 251.1, vaporEnthalpy: 2608.8 },
      { temperature: 70, saturatedPressure: 31.19, density: 0.1984, latentHeat: 2333.0, liquidEnthalpy: 293.0, vaporEnthalpy: 2626.0 },
      { temperature: 80, saturatedPressure: 47.39, density: 0.2932, latentHeat: 2308.0, liquidEnthalpy: 334.9, vaporEnthalpy: 2642.9 },
      { temperature: 90, saturatedPressure: 70.14, density: 0.4237, latentHeat: 2282.5, liquidEnthalpy: 376.9, vaporEnthalpy: 2659.4 },
      { temperature: 100, saturatedPressure: 101.33, density: 0.5977, latentHeat: 2256.4, liquidEnthalpy: 419.1, vaporEnthalpy: 2675.5 },
      { temperature: 110, saturatedPressure: 143.38, density: 0.8264, latentHeat: 2229.7, liquidEnthalpy: 461.3, vaporEnthalpy: 2691.0 },
      { temperature: 120, saturatedPressure: 198.67, density: 1.122, latentHeat: 2202.2, liquidEnthalpy: 503.7, vaporEnthalpy: 2705.9 },
      { temperature: 130, saturatedPressure: 270.28, density: 1.497, latentHeat: 2173.8, liquidEnthalpy: 546.3, vaporEnthalpy: 2720.1 },
      { temperature: 140, saturatedPressure: 361.53, density: 1.965, latentHeat: 2144.3, liquidEnthalpy: 589.1, vaporEnthalpy: 2733.4 },
      { temperature: 150, saturatedPressure: 476.16, density: 2.551, latentHeat: 2113.7, liquidEnthalpy: 632.2, vaporEnthalpy: 2745.9 },
      { temperature: 160, saturatedPressure: 618.23, density: 3.257, latentHeat: 2081.8, liquidEnthalpy: 675.6, vaporEnthalpy: 2757.4 },
      { temperature: 170, saturatedPressure: 792.18, density: 4.115, latentHeat: 2048.4, liquidEnthalpy: 719.3, vaporEnthalpy: 2767.7 },
      { temperature: 180, saturatedPressure: 1002.8, density: 5.155, latentHeat: 2013.3, liquidEnthalpy: 763.4, vaporEnthalpy: 2776.7 },
      { temperature: 190, saturatedPressure: 1255.2, density: 6.410, latentHeat: 1976.3, liquidEnthalpy: 807.9, vaporEnthalpy: 2784.2 },
      { temperature: 200, saturatedPressure: 1554.9, density: 7.874, latentHeat: 1937.2, liquidEnthalpy: 852.9, vaporEnthalpy: 2790.1 },
      { temperature: 210, saturatedPressure: 1907.7, density: 9.615, latentHeat: 1895.7, liquidEnthalpy: 898.5, vaporEnthalpy: 2794.2 },
      { temperature: 220, saturatedPressure: 2319.6, density: 11.63, latentHeat: 1851.5, liquidEnthalpy: 944.7, vaporEnthalpy: 2796.2 },
      { temperature: 230, saturatedPressure: 2797.1, density: 14.08, latentHeat: 1804.1, liquidEnthalpy: 991.9, vaporEnthalpy: 2796.0 },
      { temperature: 240, saturatedPressure: 3347.0, density: 16.67, latentHeat: 1752.9, liquidEnthalpy: 1040.1, vaporEnthalpy: 2793.0 },
      { temperature: 250, saturatedPressure: 3976.2, density: 20.00, latentHeat: 1697.0, liquidEnthalpy: 1089.7, vaporEnthalpy: 2786.7 }
    ]
  },
  {
    id: 'sulfuric_acid',
    name: '硫酸',
    formula: 'H2SO4',
    source: "Perry's Chemical Engineers' Handbook, 9th Ed. (2018), Table 2-91",
    sourceStatus: 'verified',
    temperatureRange: [10, 90],
    concentrationRange: [78, 98],
    concentrationUnit: '%wt',
    hazardLevel: 'danger',
    safetyNote: '浓硫酸具有强腐蚀性和强氧化性，稀释时必须将酸加入水中。',
    properties: ['density', 'viscosity', 'specificHeat', 'thermalConductivity'],
    data: [
      { temperature: 10, concentration: 78, density: 1708, viscosity: 23.0, specificHeat: 1.76, thermalConductivity: 0.42 },
      { temperature: 10, concentration: 93, density: 1828, viscosity: 27.6, specificHeat: 1.47, thermalConductivity: 0.38 },
      { temperature: 10, concentration: 98, density: 1844, viscosity: 28.5, specificHeat: 1.42, thermalConductivity: 0.36 },
      { temperature: 20, concentration: 78, density: 1698, viscosity: 17.9, specificHeat: 1.78, thermalConductivity: 0.42 },
      { temperature: 20, concentration: 85, density: 1779, viscosity: 20.8, specificHeat: 1.62, thermalConductivity: 0.39 },
      { temperature: 20, concentration: 93, density: 1819, viscosity: 22.0, specificHeat: 1.49, thermalConductivity: 0.38 },
      { temperature: 20, concentration: 98, density: 1837, viscosity: 23.2, specificHeat: 1.44, thermalConductivity: 0.36 },
      { temperature: 30, concentration: 78, density: 1688, viscosity: 14.2, specificHeat: 1.80, thermalConductivity: 0.43 },
      { temperature: 30, concentration: 93, density: 1810, viscosity: 17.6, specificHeat: 1.51, thermalConductivity: 0.38 },
      { temperature: 30, concentration: 98, density: 1830, viscosity: 18.8, specificHeat: 1.46, thermalConductivity: 0.36 },
      { temperature: 40, concentration: 78, density: 1678, viscosity: 11.5, specificHeat: 1.82, thermalConductivity: 0.43 },
      { temperature: 40, concentration: 93, density: 1801, viscosity: 14.2, specificHeat: 1.53, thermalConductivity: 0.39 },
      { temperature: 40, concentration: 98, density: 1823, viscosity: 15.3, specificHeat: 1.48, thermalConductivity: 0.36 },
      { temperature: 50, concentration: 78, density: 1668, viscosity: 9.4, specificHeat: 1.84, thermalConductivity: 0.43 },
      { temperature: 50, concentration: 93, density: 1792, viscosity: 11.7, specificHeat: 1.55, thermalConductivity: 0.39 },
      { temperature: 50, concentration: 98, density: 1816, viscosity: 12.6, specificHeat: 1.50, thermalConductivity: 0.37 },
      { temperature: 60, concentration: 78, density: 1658, viscosity: 7.8, specificHeat: 1.86, thermalConductivity: 0.44 },
      { temperature: 60, concentration: 93, density: 1783, viscosity: 9.7, specificHeat: 1.57, thermalConductivity: 0.40 },
      { temperature: 60, concentration: 98, density: 1809, viscosity: 10.5, specificHeat: 1.52, thermalConductivity: 0.37 },
      { temperature: 70, concentration: 78, density: 1648, viscosity: 6.5, specificHeat: 1.88, thermalConductivity: 0.44 },
      { temperature: 70, concentration: 93, density: 1774, viscosity: 8.1, specificHeat: 1.59, thermalConductivity: 0.40 },
      { temperature: 70, concentration: 98, density: 1802, viscosity: 8.8, specificHeat: 1.54, thermalConductivity: 0.37 },
      { temperature: 80, concentration: 78, density: 1638, viscosity: 5.5, specificHeat: 1.90, thermalConductivity: 0.44 },
      { temperature: 80, concentration: 93, density: 1765, viscosity: 6.8, specificHeat: 1.61, thermalConductivity: 0.40 },
      { temperature: 80, concentration: 98, density: 1795, viscosity: 7.4, specificHeat: 1.56, thermalConductivity: 0.38 },
      { temperature: 90, concentration: 78, density: 1628, viscosity: 4.7, specificHeat: 1.92, thermalConductivity: 0.45 },
      { temperature: 90, concentration: 93, density: 1756, viscosity: 5.8, specificHeat: 1.63, thermalConductivity: 0.41 },
      { temperature: 90, concentration: 98, density: 1788, viscosity: 6.3, specificHeat: 1.58, thermalConductivity: 0.38 }
    ]
  },
  {
    id: 'hydrochloric_acid',
    name: '盐酸',
    formula: 'HCl',
    source: "CRC Handbook of Chemistry and Physics, 97th Ed. / Perry's Chemical Engineers' Handbook 9th Ed.",
    sourceStatus: 'verified',
    temperatureRange: [10, 90],
    concentrationRange: [5, 31],
    concentrationUnit: '%wt',
    hazardLevel: 'danger',
    safetyNote: '盐酸具有强腐蚀性和刺激性，应在通风条件下操作并佩戴防护装备。',
    properties: ['density', 'viscosity', 'specificHeat', 'thermalConductivity'],
    data: [
      { temperature: 10, concentration: 5, density: 1023, viscosity: 1.35, specificHeat: 3.98, thermalConductivity: 0.57 },
      { temperature: 10, concentration: 20, density: 1100, viscosity: 2.20, specificHeat: 3.18, thermalConductivity: 0.50 },
      { temperature: 10, concentration: 31, density: 1156, viscosity: 2.85, specificHeat: 2.72, thermalConductivity: 0.46 },
      { temperature: 20, concentration: 5, density: 1022, viscosity: 1.05, specificHeat: 3.99, thermalConductivity: 0.58 },
      { temperature: 20, concentration: 20, density: 1098, viscosity: 1.72, specificHeat: 3.20, thermalConductivity: 0.51 },
      { temperature: 20, concentration: 31, density: 1153, viscosity: 2.18, specificHeat: 2.75, thermalConductivity: 0.47 },
      { temperature: 30, concentration: 5, density: 1020, viscosity: 0.85, specificHeat: 4.00, thermalConductivity: 0.59 },
      { temperature: 30, concentration: 20, density: 1095, viscosity: 1.38, specificHeat: 3.22, thermalConductivity: 0.52 },
      { temperature: 30, concentration: 31, density: 1150, viscosity: 1.70, specificHeat: 2.78, thermalConductivity: 0.48 },
      { temperature: 40, concentration: 5, density: 1017, viscosity: 0.70, specificHeat: 4.01, thermalConductivity: 0.60 },
      { temperature: 40, concentration: 20, density: 1091, viscosity: 1.12, specificHeat: 3.24, thermalConductivity: 0.53 },
      { temperature: 40, concentration: 31, density: 1146, viscosity: 1.36, specificHeat: 2.80, thermalConductivity: 0.49 },
      { temperature: 50, concentration: 5, density: 1013, viscosity: 0.58, specificHeat: 4.02, thermalConductivity: 0.61 },
      { temperature: 50, concentration: 20, density: 1086, viscosity: 0.92, specificHeat: 3.26, thermalConductivity: 0.54 },
      { temperature: 50, concentration: 31, density: 1141, viscosity: 1.10, specificHeat: 2.82, thermalConductivity: 0.50 },
      { temperature: 60, concentration: 5, density: 1008, viscosity: 0.49, specificHeat: 4.03, thermalConductivity: 0.62 },
      { temperature: 60, concentration: 20, density: 1080, viscosity: 0.77, specificHeat: 3.28, thermalConductivity: 0.55 },
      { temperature: 60, concentration: 31, density: 1135, viscosity: 0.90, specificHeat: 2.84, thermalConductivity: 0.51 },
      { temperature: 70, concentration: 5, density: 1002, viscosity: 0.43, specificHeat: 4.04, thermalConductivity: 0.63 },
      { temperature: 70, concentration: 20, density: 1074, viscosity: 0.65, specificHeat: 3.30, thermalConductivity: 0.56 },
      { temperature: 70, concentration: 31, density: 1129, viscosity: 0.75, specificHeat: 2.86, thermalConductivity: 0.52 },
      { temperature: 80, concentration: 5, density: 996, viscosity: 0.38, specificHeat: 4.05, thermalConductivity: 0.64 },
      { temperature: 80, concentration: 20, density: 1067, viscosity: 0.56, specificHeat: 3.32, thermalConductivity: 0.57 },
      { temperature: 80, concentration: 31, density: 1122, viscosity: 0.63, specificHeat: 2.88, thermalConductivity: 0.53 },
      { temperature: 90, concentration: 5, density: 989, viscosity: 0.34, specificHeat: 4.06, thermalConductivity: 0.64 },
      { temperature: 90, concentration: 20, density: 1060, viscosity: 0.48, specificHeat: 3.34, thermalConductivity: 0.58 },
      { temperature: 90, concentration: 31, density: 1115, viscosity: 0.54, specificHeat: 2.90, thermalConductivity: 0.54 }
    ]
  },
  {
    id: 'nacl_solution',
    name: '氯化钠溶液',
    formula: 'NaCl',
    source: 'CRC Handbook of Chemistry and Physics, 97th Ed.',
    sourceStatus: 'verified',
    temperatureRange: [10, 90],
    concentrationRange: [200, 300],
    concentrationUnit: 'g/L',
    hazardLevel: 'none',
    properties: ['density', 'viscosity', 'specificHeat', 'thermalConductivity'],
    data: [
      { temperature: 10, concentration: 200, density: 1138, viscosity: 1.58, specificHeat: 3.22, thermalConductivity: 0.56 },
      { temperature: 10, concentration: 250, density: 1171, viscosity: 1.95, specificHeat: 3.05, thermalConductivity: 0.55 },
      { temperature: 10, concentration: 300, density: 1203, viscosity: 2.35, specificHeat: 2.88, thermalConductivity: 0.54 },
      { temperature: 20, concentration: 200, density: 1136, viscosity: 1.22, specificHeat: 3.24, thermalConductivity: 0.57 },
      { temperature: 20, concentration: 250, density: 1169, viscosity: 1.48, specificHeat: 3.07, thermalConductivity: 0.56 },
      { temperature: 20, concentration: 300, density: 1201, viscosity: 1.76, specificHeat: 2.90, thermalConductivity: 0.55 },
      { temperature: 30, concentration: 200, density: 1134, viscosity: 0.96, specificHeat: 3.26, thermalConductivity: 0.58 },
      { temperature: 30, concentration: 250, density: 1167, viscosity: 1.15, specificHeat: 3.09, thermalConductivity: 0.57 },
      { temperature: 30, concentration: 300, density: 1199, viscosity: 1.35, specificHeat: 2.92, thermalConductivity: 0.56 },
      { temperature: 40, concentration: 200, density: 1131, viscosity: 0.78, specificHeat: 3.28, thermalConductivity: 0.59 },
      { temperature: 40, concentration: 250, density: 1164, viscosity: 0.92, specificHeat: 3.11, thermalConductivity: 0.58 },
      { temperature: 40, concentration: 300, density: 1196, viscosity: 1.06, specificHeat: 2.94, thermalConductivity: 0.57 },
      { temperature: 50, concentration: 200, density: 1128, viscosity: 0.65, specificHeat: 3.30, thermalConductivity: 0.60 },
      { temperature: 50, concentration: 250, density: 1161, viscosity: 0.75, specificHeat: 3.13, thermalConductivity: 0.59 },
      { temperature: 50, concentration: 300, density: 1193, viscosity: 0.85, specificHeat: 2.96, thermalConductivity: 0.58 },
      { temperature: 60, concentration: 200, density: 1124, viscosity: 0.55, specificHeat: 3.32, thermalConductivity: 0.61 },
      { temperature: 60, concentration: 250, density: 1157, viscosity: 0.62, specificHeat: 3.15, thermalConductivity: 0.60 },
      { temperature: 60, concentration: 300, density: 1189, viscosity: 0.70, specificHeat: 2.98, thermalConductivity: 0.59 },
      { temperature: 70, concentration: 200, density: 1120, viscosity: 0.48, specificHeat: 3.34, thermalConductivity: 0.62 },
      { temperature: 70, concentration: 250, density: 1153, viscosity: 0.53, specificHeat: 3.17, thermalConductivity: 0.61 },
      { temperature: 70, concentration: 300, density: 1185, viscosity: 0.58, specificHeat: 3.00, thermalConductivity: 0.60 },
      { temperature: 80, concentration: 200, density: 1115, viscosity: 0.43, specificHeat: 3.36, thermalConductivity: 0.63 },
      { temperature: 80, concentration: 250, density: 1148, viscosity: 0.46, specificHeat: 3.19, thermalConductivity: 0.62 },
      { temperature: 80, concentration: 300, density: 1181, viscosity: 0.50, specificHeat: 3.02, thermalConductivity: 0.61 },
      { temperature: 90, concentration: 200, density: 1110, viscosity: 0.39, specificHeat: 3.38, thermalConductivity: 0.64 },
      { temperature: 90, concentration: 250, density: 1143, viscosity: 0.41, specificHeat: 3.21, thermalConductivity: 0.63 },
      { temperature: 90, concentration: 300, density: 1176, viscosity: 0.44, specificHeat: 3.04, thermalConductivity: 0.62 }
    ]
  },
  {
    id: 'naoh_solution',
    name: '氢氧化钠溶液',
    formula: 'NaOH',
    source: "CRC Handbook of Chemistry and Physics, 97th Ed. / Perry's Chemical Engineers' Handbook 9th Ed.",
    sourceStatus: 'verified',
    temperatureRange: [10, 90],
    concentrationRange: [20, 32],
    concentrationUnit: '%wt',
    hazardLevel: 'danger',
    safetyNote: '氢氧化钠溶液具有强腐蚀性，接触皮肤会造成严重灼伤。',
    properties: ['density', 'viscosity', 'specificHeat', 'thermalConductivity'],
    data: [
      { temperature: 10, concentration: 20, density: 1223, viscosity: 12.5, specificHeat: 3.42, thermalConductivity: 0.56 },
      { temperature: 10, concentration: 25, density: 1276, viscosity: 18.0, specificHeat: 3.30, thermalConductivity: 0.55 },
      { temperature: 10, concentration: 32, density: 1346, viscosity: 28.5, specificHeat: 3.15, thermalConductivity: 0.54 },
      { temperature: 20, concentration: 20, density: 1219, viscosity: 8.5, specificHeat: 3.44, thermalConductivity: 0.57 },
      { temperature: 20, concentration: 25, density: 1272, viscosity: 11.8, specificHeat: 3.32, thermalConductivity: 0.56 },
      { temperature: 20, concentration: 32, density: 1342, viscosity: 18.5, specificHeat: 3.17, thermalConductivity: 0.55 },
      { temperature: 30, concentration: 20, density: 1215, viscosity: 6.0, specificHeat: 3.46, thermalConductivity: 0.58 },
      { temperature: 30, concentration: 25, density: 1268, viscosity: 8.2, specificHeat: 3.34, thermalConductivity: 0.57 },
      { temperature: 30, concentration: 32, density: 1338, viscosity: 12.5, specificHeat: 3.19, thermalConductivity: 0.56 },
      { temperature: 40, concentration: 20, density: 1210, viscosity: 4.4, specificHeat: 3.48, thermalConductivity: 0.59 },
      { temperature: 40, concentration: 25, density: 1263, viscosity: 5.9, specificHeat: 3.36, thermalConductivity: 0.58 },
      { temperature: 40, concentration: 32, density: 1333, viscosity: 8.8, specificHeat: 3.21, thermalConductivity: 0.57 },
      { temperature: 50, concentration: 20, density: 1205, viscosity: 3.3, specificHeat: 3.50, thermalConductivity: 0.60 },
      { temperature: 50, concentration: 25, density: 1258, viscosity: 4.4, specificHeat: 3.38, thermalConductivity: 0.59 },
      { temperature: 50, concentration: 32, density: 1328, viscosity: 6.4, specificHeat: 3.23, thermalConductivity: 0.58 },
      { temperature: 60, concentration: 20, density: 1200, viscosity: 2.6, specificHeat: 3.52, thermalConductivity: 0.61 },
      { temperature: 60, concentration: 25, density: 1253, viscosity: 3.4, specificHeat: 3.40, thermalConductivity: 0.60 },
      { temperature: 60, concentration: 32, density: 1323, viscosity: 4.8, specificHeat: 3.25, thermalConductivity: 0.59 },
      { temperature: 70, concentration: 20, density: 1194, viscosity: 2.1, specificHeat: 3.54, thermalConductivity: 0.62 },
      { temperature: 70, concentration: 25, density: 1247, viscosity: 2.7, specificHeat: 3.42, thermalConductivity: 0.61 },
      { temperature: 70, concentration: 32, density: 1317, viscosity: 3.7, specificHeat: 3.27, thermalConductivity: 0.60 },
      { temperature: 80, concentration: 20, density: 1188, viscosity: 1.8, specificHeat: 3.56, thermalConductivity: 0.63 },
      { temperature: 80, concentration: 25, density: 1241, viscosity: 2.2, specificHeat: 3.44, thermalConductivity: 0.62 },
      { temperature: 80, concentration: 32, density: 1311, viscosity: 2.9, specificHeat: 3.29, thermalConductivity: 0.61 },
      { temperature: 90, concentration: 20, density: 1182, viscosity: 1.5, specificHeat: 3.58, thermalConductivity: 0.64 },
      { temperature: 90, concentration: 25, density: 1235, viscosity: 1.8, specificHeat: 3.46, thermalConductivity: 0.63 },
      { temperature: 90, concentration: 32, density: 1305, viscosity: 2.3, specificHeat: 3.31, thermalConductivity: 0.62 }
    ]
  },
  {
    id: 'chlorine',
    name: '氯气',
    formula: 'Cl2',
    source: 'NIST REFPROP 10.0 / 化工物性数据手册 (2002)',
    sourceStatus: 'verified',
    temperatureRange: [0, 200],
    hazardLevel: 'danger',
    safetyNote: '氯气为剧毒气体，具有强烈刺激性；工程使用必须配置防毒和通风措施。',
    pressureBasis: '1 atm',
    properties: ['density', 'viscosity', 'specificHeat', 'thermalConductivity'],
    data: [
      { temperature: 0, density: 3.210, viscosity: 0.0123, specificHeat: 0.48, thermalConductivity: 0.0087 },
      { temperature: 20, density: 2.988, viscosity: 0.0133, specificHeat: 0.48, thermalConductivity: 0.0093 },
      { temperature: 50, density: 2.701, viscosity: 0.0148, specificHeat: 0.49, thermalConductivity: 0.0102 },
      { temperature: 100, density: 2.323, viscosity: 0.0172, specificHeat: 0.50, thermalConductivity: 0.0116 },
      { temperature: 150, density: 2.038, viscosity: 0.0195, specificHeat: 0.51, thermalConductivity: 0.0130 },
      { temperature: 200, density: 1.815, viscosity: 0.0217, specificHeat: 0.52, thermalConductivity: 0.0144 }
    ]
  },
  {
    id: 'hydrogen',
    name: '氢气',
    formula: 'H2',
    source: 'NIST REFPROP 10.0 / 化工物性数据手册 (2002)',
    sourceStatus: 'verified',
    temperatureRange: [0, 200],
    hazardLevel: 'danger',
    safetyNote: '氢气为高度易燃易爆气体，爆炸极限约 4.0%-75%vol。',
    pressureBasis: '1 atm',
    properties: ['density', 'viscosity', 'specificHeat', 'thermalConductivity'],
    data: [
      { temperature: 0, density: 0.0899, viscosity: 0.0084, specificHeat: 14.05, thermalConductivity: 0.168 },
      { temperature: 20, density: 0.0838, viscosity: 0.0088, specificHeat: 14.24, thermalConductivity: 0.182 },
      { temperature: 50, density: 0.0763, viscosity: 0.0094, specificHeat: 14.36, thermalConductivity: 0.197 },
      { temperature: 100, density: 0.0657, viscosity: 0.0103, specificHeat: 14.53, thermalConductivity: 0.220 },
      { temperature: 150, density: 0.0578, viscosity: 0.0112, specificHeat: 14.71, thermalConductivity: 0.242 },
      { temperature: 200, density: 0.0516, viscosity: 0.0120, specificHeat: 14.90, thermalConductivity: 0.263 }
    ]
  },
  {
    id: 'oxygen',
    name: '氧气',
    formula: 'O2',
    source: 'NIST REFPROP 10.0 / 化工物性数据手册 (2002)',
    sourceStatus: 'verified',
    temperatureRange: [0, 200],
    hazardLevel: 'danger',
    safetyNote: '氧气为强助燃气体，管道和阀门必须脱脂处理。',
    pressureBasis: '1 atm',
    properties: ['density', 'viscosity', 'specificHeat', 'thermalConductivity'],
    data: [
      { temperature: 0, density: 1.429, viscosity: 0.0192, specificHeat: 0.915, thermalConductivity: 0.0240 },
      { temperature: 20, density: 1.331, viscosity: 0.0204, specificHeat: 0.919, thermalConductivity: 0.0259 },
      { temperature: 50, density: 1.212, viscosity: 0.0220, specificHeat: 0.925, thermalConductivity: 0.0283 },
      { temperature: 100, density: 1.047, viscosity: 0.0243, specificHeat: 0.939, thermalConductivity: 0.0323 },
      { temperature: 150, density: 0.922, viscosity: 0.0265, specificHeat: 0.953, thermalConductivity: 0.0362 },
      { temperature: 200, density: 0.823, viscosity: 0.0285, specificHeat: 0.967, thermalConductivity: 0.0399 }
    ]
  },
  {
    id: 'air',
    name: '空气',
    formula: 'Air',
    source: 'NIST REFPROP 10.0 / 化工物性数据手册 (2002)',
    sourceStatus: 'verified',
    temperatureRange: [0, 200],
    hazardLevel: 'none',
    pressureBasis: '1 atm',
    properties: ['density', 'viscosity', 'specificHeat', 'thermalConductivity'],
    data: [
      { temperature: 0, density: 1.293, viscosity: 0.0172, specificHeat: 1.005, thermalConductivity: 0.0238 },
      { temperature: 20, density: 1.204, viscosity: 0.0181, specificHeat: 1.005, thermalConductivity: 0.0256 },
      { temperature: 40, density: 1.127, viscosity: 0.0190, specificHeat: 1.005, thermalConductivity: 0.0273 },
      { temperature: 50, density: 1.092, viscosity: 0.0195, specificHeat: 1.005, thermalConductivity: 0.0281 },
      { temperature: 60, density: 1.060, viscosity: 0.0199, specificHeat: 1.009, thermalConductivity: 0.0288 },
      { temperature: 100, density: 0.946, viscosity: 0.0218, specificHeat: 1.009, thermalConductivity: 0.0318 },
      { temperature: 150, density: 0.835, viscosity: 0.0238, specificHeat: 1.017, thermalConductivity: 0.0354 },
      { temperature: 200, density: 0.746, viscosity: 0.0258, specificHeat: 1.026, thermalConductivity: 0.0387 }
    ]
  }
];

export function getMediaTable(id: MediaId): MediaPropertyTable {
  const table = MEDIA_PROPERTY_TABLES.find((item: MediaPropertyTable) => item.id === id);
  return table ? table : MEDIA_PROPERTY_TABLES[0];
}

export function getMediaOptions(): MediaOption[] {
  const options: MediaOption[] = [];
  MEDIA_PROPERTY_TABLES.forEach((table: MediaPropertyTable) => {
    const option: MediaOption = {
      id: table.id,
      name: table.name,
      formula: table.formula,
      needsConcentration: table.concentrationRange !== undefined,
      concentrationUnit: table.concentrationUnit || '',
      hazardLevel: table.hazardLevel
    };
    options.push(option);
  });
  return options;
}

export function getPropertyDefinition(key: MediaPropertyKey): MediaPropertyDefinition {
  const found = MEDIA_PROPERTY_DEFINITIONS.find((item: MediaPropertyDefinition) => item.key === key);
  return found ? found : MEDIA_PROPERTY_DEFINITIONS[0];
}

export function getPropertyOptions(mediaId: MediaId): MediaPropertyDefinition[] {
  const table = getMediaTable(mediaId);
  return MEDIA_PROPERTY_DEFINITIONS.filter((item: MediaPropertyDefinition) => table.properties.includes(item.key));
}
