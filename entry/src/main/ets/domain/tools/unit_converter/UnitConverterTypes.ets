import { UnitValue } from '../../core/Models';

export interface UnitConverterInput {
  category: string;
  value: number;
  fromUnit: string;
  toUnit: string;
  isGauge: boolean;
  targetIsGauge: boolean;
  atmPressure: number;
  displayPrecision: number;
}

export interface UnitEquivalent {
  unit: string;
  value: number;
}

export interface UnitConverterOutput {
  convertedValue: number;
  convertedUnit: string;
  siValue: number;
  siUnit: string;
  equivalents: UnitEquivalent[];
}

export interface UnitConverterViewState {
  inputValueText: string;
  selectedCategory: string;
  fromUnit: string;
  toUnit: string;
  pressureModeGauge: boolean;
}

export function toUnitValue(value: number, unit: string): UnitValue {
  return { value, unit };
}
