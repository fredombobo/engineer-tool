import { RoughnessPreset } from './PipePressureDropTypes';

export const ROUGHNESS_SOURCE = 'Crane Technical Paper No. 410 / 化工工艺设计手册 (5th Ed.)';
export const ROUGHNESS_SOURCE_STATUS = 'verified';

export const ROUGHNESS_PRESETS: RoughnessPreset[] = [
  { material: '无缝钢管(新)', roughness: 0.02, condition: '新' },
  { material: '无缝钢管(轻微腐蚀)', roughness: 0.20, condition: '轻微腐蚀' },
  { material: '焊接钢管(新)', roughness: 0.05, condition: '新' },
  { material: '焊接钢管(轻微腐蚀)', roughness: 0.30, condition: '轻微腐蚀' },
  { material: '镀锌钢管', roughness: 0.15, condition: '镀锌' },
  { material: '不锈钢管', roughness: 0.015, condition: '新' },
  { material: '铸铁管', roughness: 0.26, condition: '新' },
  { material: '铸铁管(腐蚀)', roughness: 1.5, condition: '腐蚀' },
  { material: 'PVC/塑料管', roughness: 0.0015, condition: '新' },
  { material: '玻璃管', roughness: 0.0015, condition: '新' },
  { material: '混凝土管', roughness: 1.5, condition: '粗面' },
  { material: '衬胶钢管', roughness: 0.03, condition: '衬胶' },
  { material: '搪玻璃管', roughness: 0.0015, condition: '新' }
];

export function getRoughnessPresets(): RoughnessPreset[] {
  return ROUGHNESS_PRESETS.slice();
}

