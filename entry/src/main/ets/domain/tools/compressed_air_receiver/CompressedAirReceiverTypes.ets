import { SourceStatus } from '../../core/Models';

export type CompressedAirMode = 'available_storage' | 'receiver_size' | 'pressure_decay_leak';

export interface CompressedAirReceiverInput {
  mode: CompressedAirMode;
  receiverVolume: number;
  highPressure: number;
  lowPressure: number;
  duration: number;
  standardFlow: number;
  gasTemperature: number;
  standardTemperature: number;
  standardPressure: number;
}

export interface CompressedAirReceiverOutput {
  receiverVolume: number;
  pressureDifference: number;
  standardVolume: number;
  standardFlow: number;
  duration: number;
  sourceStatus: SourceStatus;
}
