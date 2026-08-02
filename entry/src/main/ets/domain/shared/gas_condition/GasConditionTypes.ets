export type GasConditionGasId = 'air' | 'nitrogen' | 'oxygen' | 'hydrogen' | 'chlorine' | 'water';
export type DryGasId = 'air' | 'nitrogen' | 'oxygen' | 'hydrogen' | 'chlorine';
export type GasHumidityMode = 'dry' | 'saturated-rh' | 'extra-steam' | 'both';

export interface GasMixtureInput {
  gasId: DryGasId;
  temperatureC: number;
  pressureKPaAbs: number;
  dryMassFlowKgH: number;
  humidityMode: GasHumidityMode;
  relativeHumidity?: number;
  extraSteamKgH?: number;
}

export interface GasProperty {
  id: GasConditionGasId;
  name: string;
  molarMassKgPerMol: number;
  density: number;
  viscosityPaS: number;
  specificHeat: number;
  thermalConductivity: number;
  z: number;
  gamma: number;
}

export interface GasMixtureComponent {
  id: GasConditionGasId;
  moleFraction: number;
  molarMassKgPerMol: number;
}

export interface GasMixtureProperty {
  temperatureC: number;
  pressureKPaAbs: number;
  molarMass: number;
  density: number;
  viscosityPaS: number;
  specificHeat: number;
  thermalConductivity: number;
  z: number;
  gamma: number;
  dryMassFlowKgH: number;
  relativeHumidityWaterKgH: number;
  extraSteamKgH: number;
  totalMassFlowKgH: number;
  saturationPressureKPa: number;
  waterPartialPressureKPa: number;
  waterMoleFraction: number;
  components: GasMixtureComponent[];
}
