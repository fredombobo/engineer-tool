import { SourceStatus } from '../../core/Models';
import { ControlValveMediaPreset } from './ControlValveCvTypes';

export const CONTROL_VALVE_CV_SOURCE = 'ANSI/ISA-75.01.01-2012 (IEC 60534-2-1 MOD), currently listed by ISA; preliminary installed-flow sizing only. Engineering review fixed liquid SI factor 11.56 and gas/steam N6=2.73.';
export const CONTROL_VALVE_CV_SOURCE_STATUS: SourceStatus = 'partial';
export const LIQUID_CV_SI_FACTOR = 11.56;
export const GAS_STEAM_N6 = 2.73;
export const GAS_CONSTANT = 8.314;
export const DEFAULT_LIQUID_FL = 0.9;
export const DEFAULT_GAS_XT = 0.72;
export const DEFAULT_STEAM_XT = 0.70;

export const CONTROL_VALVE_MEDIA_PRESETS: ControlValveMediaPreset[] = [
  {
    id: 'water_20c',
    name: '水 20℃',
    phase: 'liquid',
    flow: 10000,
    p1: 600,
    p2: 500,
    t1: 293.15,
    sg: 1,
    pv: 2.34,
    pc: 22064,
    fl: DEFAULT_LIQUID_FL,
    sourceStatus: 'partial'
  },
  {
    id: 'air_20c',
    name: '空气 20℃',
    phase: 'gas',
    flow: 100,
    p1: 500,
    p2: 450,
    t1: 293.15,
    temperatureC: 20,
    gasId: 'air',
    humidityMode: 'dry',
    mw: 28.9652,
    k: 1.4,
    xT: DEFAULT_GAS_XT,
    sourceStatus: 'partial'
  },
  {
    id: 'nitrogen_20c',
    name: '氮气 N₂ 20℃',
    phase: 'gas',
    flow: 100,
    p1: 500,
    p2: 450,
    t1: 293.15,
    temperatureC: 20,
    gasId: 'nitrogen',
    humidityMode: 'dry',
    mw: 28.0134,
    k: 1.4,
    xT: DEFAULT_GAS_XT,
    sourceStatus: 'partial'
  },
  {
    id: 'oxygen_20c',
    name: '氧气 O₂ 20℃',
    phase: 'gas',
    flow: 100,
    p1: 500,
    p2: 450,
    t1: 293.15,
    temperatureC: 20,
    gasId: 'oxygen',
    humidityMode: 'dry',
    mw: 32,
    k: 1.4,
    xT: DEFAULT_GAS_XT,
    sourceStatus: 'partial',
    safetyNote: '氧气系统必须脱脂禁油，阀门材料和密封件需按氧气工况专项复核。'
  },
  {
    id: 'hydrogen_20c',
    name: '氢气 H₂ 20℃',
    phase: 'gas',
    flow: 20,
    p1: 500,
    p2: 450,
    t1: 293.15,
    temperatureC: 20,
    gasId: 'hydrogen',
    humidityMode: 'dry',
    mw: 2.016,
    k: 1.41,
    xT: DEFAULT_GAS_XT,
    sourceStatus: 'partial',
    safetyNote: '氢气易燃易爆且易泄漏，阀门选型必须复核防爆、泄漏和流速噪声风险。'
  },
  {
    id: 'chlorine_20c',
    name: '氯气 Cl₂ 20℃',
    phase: 'gas',
    flow: 100,
    p1: 500,
    p2: 450,
    t1: 293.15,
    temperatureC: 20,
    gasId: 'chlorine',
    humidityMode: 'dry',
    mw: 70.9,
    k: 1.33,
    xT: DEFAULT_GAS_XT,
    sourceStatus: 'partial',
    safetyNote: '氯气为剧毒腐蚀性介质，调节阀选型必须复核材质、泄漏等级和安全措施。'
  },
  {
    id: 'saturated_steam',
    name: '饱和蒸汽',
    phase: 'steam',
    flow: 1000,
    p1: 1000,
    p2: 800,
    t1: 453.15,
    mw: 18.015,
    k: 1.33,
    superheat: 0,
    xT: DEFAULT_STEAM_XT,
    sourceStatus: 'partial'
  }
];

export function getControlValveMediaPresets(): ControlValveMediaPreset[] {
  return CONTROL_VALVE_MEDIA_PRESETS.slice();
}

export function findControlValveMediaPreset(id: string | undefined): ControlValveMediaPreset | undefined {
  if (id === undefined) {
    return undefined;
  }
  return CONTROL_VALVE_MEDIA_PRESETS.find((item: ControlValveMediaPreset) => item.id === id);
}
