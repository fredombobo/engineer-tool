import { GasPreset } from './GasDensityTypes';

export const GAS_DENSITY_SOURCE = 'Ideal gas equation rho=P*M/(R*T); molar-mass presets migrated from the reference mini-program gas-density tool; engineering review notes gas density at non-1 atm should be corrected with the ideal-gas equation.';

export const GAS_CONSTANT = 8.314462618;
export const STANDARD_ATM_KPA = 101.325;

export const GAS_PRESETS: GasPreset[] = [
  {
    id: 'air',
    name: '空气',
    formula: 'Air',
    molarMass: 28.97,
    source: 'Reference mini-program preset, adjusted to common dry-air molar mass',
    sourceStatus: 'partial'
  },
  {
    id: 'nitrogen',
    name: '氮气',
    formula: 'N2',
    molarMass: 28.01,
    source: 'Reference mini-program preset',
    sourceStatus: 'partial'
  },
  {
    id: 'oxygen',
    name: '氧气',
    formula: 'O2',
    molarMass: 32,
    source: 'Reference mini-program preset',
    sourceStatus: 'partial'
  },
  {
    id: 'hydrogen',
    name: '氢气',
    formula: 'H2',
    molarMass: 2.016,
    source: 'Reference mini-program preset',
    sourceStatus: 'partial'
  },
  {
    id: 'carbon_dioxide',
    name: '二氧化碳',
    formula: 'CO2',
    molarMass: 44.01,
    source: 'Reference mini-program preset',
    sourceStatus: 'partial'
  },
  {
    id: 'chlorine',
    name: '氯气',
    formula: 'Cl2',
    molarMass: 70.9,
    source: 'Reference mini-program preset',
    sourceStatus: 'partial'
  },
  {
    id: 'water_vapor',
    name: '水蒸气',
    formula: 'H2O',
    molarMass: 18.015,
    source: 'Reference mini-program preset',
    sourceStatus: 'partial'
  },
  {
    id: 'custom',
    name: '自定义',
    formula: 'Custom',
    molarMass: 28.97,
    source: 'User input',
    sourceStatus: 'source_required'
  }
];

export function getGasPreset(id: string): GasPreset {
  const found = GAS_PRESETS.find((item: GasPreset) => item.id === id);
  return found ? found : GAS_PRESETS[0];
}

export function getGasPresetOptions(): GasPreset[] {
  return GAS_PRESETS.slice();
}
