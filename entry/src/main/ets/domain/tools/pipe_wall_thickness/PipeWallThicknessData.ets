import { PipeWallStandardOption } from './PipeWallThicknessTypes';

export const PIPE_WALL_THICKNESS_SOURCE = 'ASME B31.3-2024 para. 304.1.2 / GB/T 20801.1-2025 clause 6.6.1.2 straight-pipe internal-pressure formula t=P*D/[2*(S*quality*W+P*Y)]';
export const PIPE_WALL_THICKNESS_SOURCE_STATUS = 'partial';

export const PIPE_WALL_STANDARD_OPTIONS: PipeWallStandardOption[] = [
  {
    id: 'ASME_B31_3',
    label: 'ASME B31.3',
    reference: 'ASME B31.3 process piping pressure design formula',
    sourceStatus: 'partial'
  },
  {
    id: 'GB_T_20801_1_2025',
    label: 'GB/T 20801.1-2025',
    reference: 'GB/T 20801.1-2025 clause 6.6.1.2, formula (1)',
    sourceStatus: 'partial'
  }
];

export function findPipeWallStandard(id: string): PipeWallStandardOption | undefined {
  return PIPE_WALL_STANDARD_OPTIONS.find((item: PipeWallStandardOption) => item.id === id);
}
