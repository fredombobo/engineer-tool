import { GravityFlowMedium, GravityFlowMediumId, GravityFlowPropertyPoint } from './GravityFlowTypes';

export const GRAVITY_FLOW_FORMULA_SOURCE = 'Bernoulli + Darcy-Weisbach + Colebrook 重力流迭代';
export const GRAVITY_FLOW_REVIEW_NOTE = '参考工程评审指出原 gravity-flow 忽略局部阻力；ArkTS 版本已加入 localK 输入并纳入能量方程';

export const GRAVITY_FLOW_MEDIA: GravityFlowMedium[] = [
  { id: 'water', name: '水', source: 'IAPWS R12-08 Release (2014)', tempRange: [10, 90], concentrationUnit: '', sourceStatus: 'partial' },
  { id: 'sulfuric_acid', name: '硫酸', source: "Perry's Chemical Engineers' Handbook, 9th Ed.", tempRange: [20, 80], concentrationRange: [78, 98], concentrationUnit: '%wt', sourceStatus: 'partial' },
  { id: 'hydrochloric_acid', name: '盐酸', source: 'CRC Handbook / Perry 9th Ed.', tempRange: [20, 80], concentrationRange: [5, 31], concentrationUnit: '%wt', sourceStatus: 'partial' },
  { id: 'nacl_solution', name: '氯化钠溶液', source: 'CRC Handbook of Chemistry and Physics, 97th Ed.', tempRange: [20, 80], concentrationRange: [200, 300], concentrationUnit: 'g/L', sourceStatus: 'partial' },
  { id: 'naoh_solution', name: '氢氧化钠溶液', source: 'CRC Handbook / Perry 9th Ed.', tempRange: [20, 80], concentrationRange: [20, 32], concentrationUnit: '%wt', sourceStatus: 'partial' }
];

export const GRAVITY_FLOW_PROPERTIES: GravityFlowPropertyPoint[] = [
  { medium: 'water', temperature: 10, concentration: 0, density: 999.7, viscosity: 1.306 },
  { medium: 'water', temperature: 20, concentration: 0, density: 998.2, viscosity: 1.002 },
  { medium: 'water', temperature: 30, concentration: 0, density: 995.7, viscosity: 0.797 },
  { medium: 'water', temperature: 40, concentration: 0, density: 992.2, viscosity: 0.653 },
  { medium: 'water', temperature: 50, concentration: 0, density: 988.0, viscosity: 0.547 },
  { medium: 'water', temperature: 60, concentration: 0, density: 983.2, viscosity: 0.467 },
  { medium: 'water', temperature: 70, concentration: 0, density: 977.7, viscosity: 0.404 },
  { medium: 'water', temperature: 80, concentration: 0, density: 971.8, viscosity: 0.355 },
  { medium: 'water', temperature: 90, concentration: 0, density: 965.3, viscosity: 0.315 },

  { medium: 'sulfuric_acid', temperature: 20, concentration: 78, density: 1698, viscosity: 17.9 },
  { medium: 'sulfuric_acid', temperature: 20, concentration: 93, density: 1819, viscosity: 22.0 },
  { medium: 'sulfuric_acid', temperature: 20, concentration: 98, density: 1837, viscosity: 23.2 },
  { medium: 'sulfuric_acid', temperature: 40, concentration: 78, density: 1678, viscosity: 11.5 },
  { medium: 'sulfuric_acid', temperature: 40, concentration: 93, density: 1801, viscosity: 14.2 },
  { medium: 'sulfuric_acid', temperature: 40, concentration: 98, density: 1823, viscosity: 15.3 },
  { medium: 'sulfuric_acid', temperature: 60, concentration: 78, density: 1658, viscosity: 7.8 },
  { medium: 'sulfuric_acid', temperature: 60, concentration: 93, density: 1783, viscosity: 9.7 },
  { medium: 'sulfuric_acid', temperature: 60, concentration: 98, density: 1809, viscosity: 10.5 },
  { medium: 'sulfuric_acid', temperature: 80, concentration: 78, density: 1638, viscosity: 5.5 },
  { medium: 'sulfuric_acid', temperature: 80, concentration: 93, density: 1765, viscosity: 6.8 },
  { medium: 'sulfuric_acid', temperature: 80, concentration: 98, density: 1795, viscosity: 7.4 },

  { medium: 'hydrochloric_acid', temperature: 20, concentration: 5, density: 1022, viscosity: 1.05 },
  { medium: 'hydrochloric_acid', temperature: 20, concentration: 20, density: 1098, viscosity: 1.72 },
  { medium: 'hydrochloric_acid', temperature: 20, concentration: 31, density: 1153, viscosity: 2.18 },
  { medium: 'hydrochloric_acid', temperature: 40, concentration: 5, density: 1017, viscosity: 0.70 },
  { medium: 'hydrochloric_acid', temperature: 40, concentration: 20, density: 1091, viscosity: 1.12 },
  { medium: 'hydrochloric_acid', temperature: 40, concentration: 31, density: 1146, viscosity: 1.36 },
  { medium: 'hydrochloric_acid', temperature: 60, concentration: 5, density: 1008, viscosity: 0.49 },
  { medium: 'hydrochloric_acid', temperature: 60, concentration: 20, density: 1080, viscosity: 0.77 },
  { medium: 'hydrochloric_acid', temperature: 60, concentration: 31, density: 1135, viscosity: 0.90 },
  { medium: 'hydrochloric_acid', temperature: 80, concentration: 5, density: 996, viscosity: 0.38 },
  { medium: 'hydrochloric_acid', temperature: 80, concentration: 20, density: 1067, viscosity: 0.56 },
  { medium: 'hydrochloric_acid', temperature: 80, concentration: 31, density: 1122, viscosity: 0.63 },

  { medium: 'nacl_solution', temperature: 20, concentration: 200, density: 1136, viscosity: 1.22 },
  { medium: 'nacl_solution', temperature: 20, concentration: 250, density: 1169, viscosity: 1.48 },
  { medium: 'nacl_solution', temperature: 20, concentration: 300, density: 1201, viscosity: 1.76 },
  { medium: 'nacl_solution', temperature: 40, concentration: 200, density: 1131, viscosity: 0.78 },
  { medium: 'nacl_solution', temperature: 40, concentration: 250, density: 1164, viscosity: 0.92 },
  { medium: 'nacl_solution', temperature: 40, concentration: 300, density: 1196, viscosity: 1.06 },
  { medium: 'nacl_solution', temperature: 60, concentration: 200, density: 1124, viscosity: 0.55 },
  { medium: 'nacl_solution', temperature: 60, concentration: 250, density: 1157, viscosity: 0.62 },
  { medium: 'nacl_solution', temperature: 60, concentration: 300, density: 1189, viscosity: 0.70 },
  { medium: 'nacl_solution', temperature: 80, concentration: 200, density: 1115, viscosity: 0.43 },
  { medium: 'nacl_solution', temperature: 80, concentration: 250, density: 1148, viscosity: 0.46 },
  { medium: 'nacl_solution', temperature: 80, concentration: 300, density: 1181, viscosity: 0.50 },

  { medium: 'naoh_solution', temperature: 20, concentration: 20, density: 1219, viscosity: 8.5 },
  { medium: 'naoh_solution', temperature: 20, concentration: 25, density: 1272, viscosity: 11.8 },
  { medium: 'naoh_solution', temperature: 20, concentration: 32, density: 1342, viscosity: 18.5 },
  { medium: 'naoh_solution', temperature: 40, concentration: 20, density: 1210, viscosity: 4.4 },
  { medium: 'naoh_solution', temperature: 40, concentration: 25, density: 1263, viscosity: 5.9 },
  { medium: 'naoh_solution', temperature: 40, concentration: 32, density: 1333, viscosity: 8.8 },
  { medium: 'naoh_solution', temperature: 60, concentration: 20, density: 1200, viscosity: 2.6 },
  { medium: 'naoh_solution', temperature: 60, concentration: 25, density: 1253, viscosity: 3.4 },
  { medium: 'naoh_solution', temperature: 60, concentration: 32, density: 1323, viscosity: 4.8 },
  { medium: 'naoh_solution', temperature: 80, concentration: 20, density: 1188, viscosity: 1.8 },
  { medium: 'naoh_solution', temperature: 80, concentration: 25, density: 1241, viscosity: 2.2 },
  { medium: 'naoh_solution', temperature: 80, concentration: 32, density: 1311, viscosity: 2.9 }
];

export function findGravityFlowMedium(id: GravityFlowMediumId): GravityFlowMedium | undefined {
  return GRAVITY_FLOW_MEDIA.find((item: GravityFlowMedium) => item.id === id);
}
