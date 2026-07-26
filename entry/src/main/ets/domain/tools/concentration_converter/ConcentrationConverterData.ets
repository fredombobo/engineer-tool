import {
  CommonConcentrationPreset,
  ConcentrationMediumId,
  ConcentrationMediumPreset,
  ConcentrationUnitDefinition
} from './ConcentrationConverterTypes';

export const CONCENTRATION_SOURCE = "Perry's Chemical Engineers' Handbook, 9th Ed. plus reference engineering review corrections";
export const CONCENTRATION_SOURCE_STATUS = 'partial';

export const CONCENTRATION_UNITS: ConcentrationUnitDefinition[] = [
  { symbol: 'wt%', name: '质量分数', precision: 4 },
  { symbol: 'vol%', name: '体积分数', precision: 4 },
  { symbol: 'mol/L', name: '摩尔浓度', precision: 6 },
  { symbol: 'g/L', name: '质量浓度', precision: 4 },
  { symbol: 'ppm', name: '百万分之一', precision: 2 },
  { symbol: 'Be', name: '波美度', precision: 3 }
];

export const CONCENTRATION_MEDIA: ConcentrationMediumPreset[] = [
  { id: 'water', name: '水', density: 998.2, molarMass: 18.02, source: 'IAPWS water at 20 degC', sourceStatus: 'verified' },
  { id: 'hcl_31', name: '盐酸 31%', density: 1153, molarMass: 36.46, source: 'CRC/Perry HCl 31% at 20 degC', sourceStatus: 'verified' },
  { id: 'h2so4_98', name: '硫酸 98%', density: 1837, molarMass: 98.08, source: 'Perry H2SO4 98% at 20 degC', sourceStatus: 'verified' },
  { id: 'naoh_32', name: '液碱 32%', density: 1342, molarMass: 40.00, source: 'CRC/Perry NaOH 32% at 20 degC', sourceStatus: 'verified' },
  { id: 'nacl_sat', name: 'NaCl 高浓度溶液', density: 1200, molarMass: 58.44, source: 'CRC NaCl high-concentration reference', sourceStatus: 'partial' },
  { id: 'custom', name: '自定义', density: 1000, molarMass: 18.02, source: 'User supplied density and molar mass', sourceStatus: 'source_required' }
];

export const COMMON_CONCENTRATIONS: CommonConcentrationPreset[] = [
  { name: '浓硫酸', mediumId: 'h2so4_98', wtPct: 98, density: 1837, molarMass: 98.08 },
  { name: '工业盐酸', mediumId: 'hcl_31', wtPct: 31, density: 1153, molarMass: 36.46 },
  { name: '浓盐酸', mediumId: 'hcl_31', wtPct: 37, density: 1180, molarMass: 36.46 },
  { name: '工业液碱', mediumId: 'naoh_32', wtPct: 32, density: 1342, molarMass: 40.00 },
  { name: '片碱液', mediumId: 'naoh_32', wtPct: 50, density: 1525, molarMass: 40.00 },
  { name: 'NaCl 高浓度', mediumId: 'nacl_sat', wtPct: 26, density: 1200, molarMass: 58.44 }
];

export function getMediumPreset(id: ConcentrationMediumId): ConcentrationMediumPreset {
  const found = CONCENTRATION_MEDIA.find((item: ConcentrationMediumPreset) => item.id === id);
  return found ? found : CONCENTRATION_MEDIA[0];
}
