import { SourceStatus } from '../../core/Models';

export type ThreePhasePowerMode = 'current_to_power' | 'output_power_to_current';

export interface ThreePhasePowerInput {
  mode: ThreePhasePowerMode;
  lineVoltage: number;
  current: number;
  outputPower: number;
  powerFactor: number;
  efficiency: number;
  lineLength: number;
  resistance: number;
  reactance: number;
  maxVoltageDrop: number;
}

export interface ThreePhasePowerOutput {
  current: number;
  apparentPower: number;
  inputActivePower: number;
  usefulOutputPower: number;
  reactivePower: number;
  phaseAngle: number;
  voltageDrop: number;
  voltageDropPercent: number;
  receivingVoltage: number;
  lineLoss: number;
  sourceStatus: SourceStatus;
}
