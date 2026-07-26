import { SourceStatus } from '../../core/Models';
import { NtuExchangerPreset, NtuExchangerType } from './NtuEffectivenessTypes';

export const NTU_EFFECTIVENESS_SOURCE = 'NTU-effectiveness equations adapted from the reference calculator citing Incropera & DeWitt and Kays & London.';
export const NTU_EFFECTIVENESS_SOURCE_STATUS: SourceStatus = 'partial';

export const NTU_EXCHANGER_PRESETS: NtuExchangerPreset[] = [
  {
    id: 'counter',
    name: '逆流',
    note: '两股流体反向流动，常见换热器理想上限模型。'
  },
  {
    id: 'parallel',
    name: '顺流',
    note: '两股流体同向流动，通常有效度低于同端温条件下的逆流。'
  },
  {
    id: 'shellTube1',
    name: '1-2 壳管',
    note: '1 壳程、2 管程的标准 NTU-有效度关系。'
  },
  {
    id: 'crossFlowBothUnmixed',
    name: '叉流两侧不混合',
    note: '两侧均不混合叉流的经验关联式。'
  }
];

export function getNtuExchangerPresets(): NtuExchangerPreset[] {
  return NTU_EXCHANGER_PRESETS.slice();
}

export function findNtuExchangerPreset(id: NtuExchangerType): NtuExchangerPreset | undefined {
  return NTU_EXCHANGER_PRESETS.find((item: NtuExchangerPreset) => item.id === id);
}
