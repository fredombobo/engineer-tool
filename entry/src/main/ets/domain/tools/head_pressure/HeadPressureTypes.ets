export type HeadPressureMode = 'head_to_pressure' | 'pressure_to_head';

export interface HeadPressureInput {
  mode: HeadPressureMode;
  value: number;
  density: number;
}

export interface HeadPressureOutput {
  head: number;
  pressure: number;
  pressureBar: number;
  pressureMPa: number;
  density: number;
}
