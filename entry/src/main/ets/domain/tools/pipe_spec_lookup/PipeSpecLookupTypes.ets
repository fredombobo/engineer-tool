import { SourceStatus } from '../../core/Models';
import { PipeSpecRecord, PipeStandardId } from '../standard_dn/StandardPipeData';

export type PipeSpecSearchType = 'dn' | 'nps';

export interface PipeSpecLookupInput {
  standard: PipeStandardId;
  searchType: PipeSpecSearchType;
  searchValue: string;
  schedule: string;
}

export interface PipeSpecLookupOutput {
  records: PipeSpecRecord[];
  count: number;
  standardId: PipeStandardId;
  standardLabel: string;
  standardName: string;
  sourceStatus: SourceStatus;
  selectedSchedule: string;
  searchLabel: string;
}
