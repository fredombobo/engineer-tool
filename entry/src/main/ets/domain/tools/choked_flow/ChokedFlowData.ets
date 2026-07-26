import { SourceStatus } from '../../core/Models';
import { ChokedFlowGasPreset } from './ChokedFlowTypes';

export const CHOKED_FLOW_SOURCE = 'ANSI/ISA-75.01.01-2012 (IEC 60534-2-1 MOD), currently listed by ISA: xT coefficient method, choked flow when x >= Fk*xT and Fk=k/1.4.';
export const CHOKED_FLOW_SOURCE_STATUS: SourceStatus = 'verified';

export const CHOKED_FLOW_GAS_PRESETS: ChokedFlowGasPreset[] = [
  { id: 'air', name: '空气', k: 1.40, note: '常温空气典型值', sourceStatus: 'partial' },
  { id: 'nitrogen', name: '氮气 N2', k: 1.40, note: '双原子气体典型值', sourceStatus: 'partial' },
  { id: 'oxygen', name: '氧气 O2', k: 1.40, note: '氧气系统需脱脂禁油', sourceStatus: 'partial' },
  { id: 'hydrogen', name: '氢气 H2', k: 1.41, note: '易燃易爆，需专项复核泄漏与防爆', sourceStatus: 'partial' },
  { id: 'chlorine', name: '氯气 Cl2', k: 1.35, note: '剧毒腐蚀性介质，需专项复核材质与安全措施', sourceStatus: 'partial' },
  { id: 'carbon_dioxide', name: '二氧化碳 CO2', k: 1.30, note: '接近液化区时需真实气体复核', sourceStatus: 'partial' },
  { id: 'methane', name: '甲烷 CH4', k: 1.31, note: '易燃气体，需专项复核防爆', sourceStatus: 'partial' },
  { id: 'steam', name: '蒸汽', k: 1.33, note: '蒸汽工况应结合状态表和阀型复核', sourceStatus: 'partial' },
  { id: 'custom', name: '自定义', k: 1.40, note: '用户输入 k 值', sourceStatus: 'source_required' }
];

export function getChokedFlowGasPresets(): ChokedFlowGasPreset[] {
  return CHOKED_FLOW_GAS_PRESETS.slice();
}

export function findChokedFlowGasPreset(id: string): ChokedFlowGasPreset | undefined {
  return CHOKED_FLOW_GAS_PRESETS.find((item: ChokedFlowGasPreset) => item.id === id);
}
