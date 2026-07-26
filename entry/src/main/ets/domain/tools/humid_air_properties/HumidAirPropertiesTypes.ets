import { SourceStatus } from '../../core/Models';

export interface HumidAirPropertiesInput {
  dryBulbTemperature: number;
  relativeHumidity: number;
  pressure: number;
}

export interface HumidAirPropertiesOutput {
  saturationVaporPressure: number;
  vaporPressure: number;
  humidityRatio: number;
  moistureContent: number;
  dewPointTemperature: number;
  enthalpy: number;
  specificVolume: number;
  moistAirDensity: number;
  degreeOfSaturation: number;
  sourceStatus: SourceStatus;
}
