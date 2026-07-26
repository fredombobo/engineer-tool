import { SourceStatus } from '../../core/Models';

export interface MotorPowerGrade {
  power: number;
}

export interface EfficiencyPoint {
  maxFlow: number;
  efficiency: number;
}

export interface SafetyFactorPoint {
  maxPower: number;
  factor: number;
}

export const MOTOR_POWER_SOURCE = 'IEC 60072-1:2022 dimensions and output series';
export const MOTOR_POWER_SOURCE_STATUS: SourceStatus = 'verified';
export const PUMP_POWER_CONFIG_SOURCE = '化工工艺设计手册 / API 610；参考项目工程评审要求统一使用 config 表';
export const PUMP_POWER_CONFIG_SOURCE_STATUS: SourceStatus = 'partial';

export const MOTOR_POWER_GRADES: MotorPowerGrade[] = [
  { power: 0.37 },
  { power: 0.55 },
  { power: 0.75 },
  { power: 1.1 },
  { power: 1.5 },
  { power: 2.2 },
  { power: 3.0 },
  { power: 4.0 },
  { power: 5.5 },
  { power: 7.5 },
  { power: 11 },
  { power: 15 },
  { power: 18.5 },
  { power: 22 },
  { power: 30 },
  { power: 37 },
  { power: 45 },
  { power: 55 },
  { power: 75 },
  { power: 90 },
  { power: 110 },
  { power: 132 },
  { power: 160 },
  { power: 200 },
  { power: 250 },
  { power: 315 },
  { power: 400 },
  { power: 500 },
  { power: 630 },
  { power: 800 },
  { power: 1000 }
];

export const EFFICIENCY_TABLE: EfficiencyPoint[] = [
  { maxFlow: 10, efficiency: 0.40 },
  { maxFlow: 20, efficiency: 0.50 },
  { maxFlow: 50, efficiency: 0.60 },
  { maxFlow: 100, efficiency: 0.68 },
  { maxFlow: 200, efficiency: 0.74 },
  { maxFlow: 500, efficiency: 0.78 },
  { maxFlow: 1000, efficiency: 0.82 },
  { maxFlow: 2000, efficiency: 0.85 }
];

export const SAFETY_FACTOR_TABLE: SafetyFactorPoint[] = [
  { maxPower: 3.7, factor: 1.50 },
  { maxPower: 7.5, factor: 1.35 },
  { maxPower: 22, factor: 1.25 },
  { maxPower: 55, factor: 1.15 }
];

export const DEFAULT_HIGH_POWER_SAFETY_FACTOR = 1.10;
