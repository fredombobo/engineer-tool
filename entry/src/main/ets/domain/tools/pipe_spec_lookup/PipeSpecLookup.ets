import {
  CalcResult,
  CalcWarning,
  FormattedSecondaryResult,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  getSchedules,
  getStandard,
  PIPE_STANDARDS,
  PipeSpecRecord,
  PipeStandardData,
  PipeStandardId
} from '../standard_dn/StandardPipeData';
import {
  PipeSpecLookupInput,
  PipeSpecLookupOutput,
  PipeSpecSearchType
} from './PipeSpecLookupTypes';

export function defaultInput(): PipeSpecLookupInput {
  return {
    standard: 'GB',
    searchType: 'dn',
    searchValue: '50',
    schedule: 'ALL'
  };
}

export function validate(input: PipeSpecLookupInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  if (!isSupportedStandard(input.standard)) {
    errors.push({ field: 'standard', code: 'UNKNOWN_STANDARD', message: '请选择有效的管道标准 GB/HG/ASME' });
  }
  if (input.searchType !== 'dn' && input.searchType !== 'nps') {
    errors.push({ field: 'searchType', code: 'INVALID_SEARCH_TYPE', message: '请选择 DN 或 NPS 查询方式' });
  }

  const searchValue = normalizeSearchValue(input.searchValue);
  if (searchValue.length === 0) {
    errors.push({ field: 'searchValue', code: 'EMPTY_SEARCH_VALUE', message: '请选择或输入 DN/NPS 查询值' });
  } else if (input.searchType === 'dn') {
    const dn = Number(searchValue);
    if (!Number.isFinite(dn) || dn <= 0 || Math.floor(dn) !== dn) {
      errors.push({ field: 'searchValue', code: 'INVALID_DN', message: 'DN 应为大于 0 的整数' });
    }
  }

  const schedule = input.schedule || 'ALL';
  if (isSupportedStandard(input.standard) && schedule !== 'ALL' && !getSchedules(input.standard).includes(schedule)) {
    errors.push({ field: 'schedule', code: 'UNKNOWN_SCHEDULE', message: '当前标准不包含该壁厚系列' });
  }
  return { valid: errors.length === 0, errors };
}

export function calculate(input: PipeSpecLookupInput): CalcResult<PipeSpecLookupInput, PipeSpecLookupOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const warnings: CalcWarning[] = [];
  const trace: string[] = [];
  const standard = getStandard(input.standard);
  const schedule = input.schedule || 'ALL';
  const searchValue = normalizeSearchValue(input.searchValue);
  const searchLabel = buildSearchLabel(input.searchType, searchValue);
  let matched: PipeSpecRecord[] = [];

  trace.push(`标准: ${standard.standard}`);
  trace.push(`查询方式: ${input.searchType === 'dn' ? 'DN 公称直径' : 'NPS 英制公称尺寸'}`);
  trace.push(`查询值: ${searchLabel}`);
  trace.push(`壁厚系列: ${schedule === 'ALL' ? '全部' : schedule}`);

  if (input.searchType === 'dn') {
    const dn = Number(searchValue);
    matched = standard.records.filter((record: PipeSpecRecord) => record.dn === dn);
  } else {
    const nps = normalizeNps(searchValue);
    matched = standard.records.filter((record: PipeSpecRecord) => normalizeNps(record.nps) === nps);
  }

  if (schedule !== 'ALL') {
    matched = matched.filter((record: PipeSpecRecord) => record.schedule === schedule);
  }
  matched = matched.slice().sort(compareRecords);

  trace.push(`匹配记录: ${matched.length} 条`);
  if (matched.length > 0) {
    const first = matched[0];
    trace.push(`首条规格: DN${first.dn} ${first.nps} ${first.schedule} OD${formatValue(first.od, 2)} x ${formatValue(first.wallThickness, 2)} mm, ID${formatValue(first.id, 2)} mm`);
  } else {
    warnings.push({
      level: 'warning',
      code: 'NO_MATCH',
      message: '未找到匹配的管道规格，请检查 DN/NPS、标准或壁厚系列。'
    });
  }

  return {
    toolId: 'pipe-spec-lookup',
    title: '管道规格速查',
    inputs: input,
    normalizedInputs: [
      { key: 'standard', value: input.standard },
      { key: 'searchType', value: input.searchType },
      { key: 'searchValue', value: searchValue },
      { key: 'schedule', value: schedule }
    ],
    assumptions: [
      `数据来源: ${standard.standard}`,
      '仅按已迁移的标准管表进行精确匹配；材质过滤暂未启用，因为当前管表没有材质字段。',
      `数据状态: ${standard.sourceStatus}`
    ],
    formulaTrace: trace,
    outputs: {
      records: matched,
      count: matched.length,
      standardId: standard.id,
      standardLabel: standard.label,
      standardName: standard.standard,
      sourceStatus: standard.sourceStatus,
      selectedSchedule: schedule,
      searchLabel
    },
    warnings,
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<PipeSpecLookupInput, PipeSpecLookupOutput>): FormattedResult {
  const first = result.outputs.records[0];
  const secondary: FormattedSecondaryResult[] = [];
  displayRecords(result.outputs.records).forEach((record: PipeSpecRecord) => {
    const item: FormattedSecondaryResult = {
      label: `${record.schedule}`,
      value: `OD${formatValue(record.od, 2)} x ${formatValue(record.wallThickness, 2)} / ID${formatValue(record.id, 2)}`,
      unit: 'mm'
    };
    secondary.push(item);
  });
  return {
    primary: first ? {
      label: '匹配管道规格',
      value: `DN${first.dn}`,
      unit: first.nps,
      statusText: `${result.outputs.count} 条记录`
    } : {
      label: '匹配管道规格',
      value: '--',
      unit: '',
      statusText: '无匹配'
    },
    secondary,
    trace: result.formulaTrace,
    source: `${result.outputs.standardName}; status=${result.outputs.sourceStatus}`
  };
}

export function formatInputSummary(input: PipeSpecLookupInput): string {
  const schedule = input.schedule && input.schedule !== 'ALL' ? `, ${input.schedule}` : '';
  return `${input.standard} ${buildSearchLabel(input.searchType, normalizeSearchValue(input.searchValue))}${schedule}`;
}

export function getStandardOptions(): PipeStandardData[] {
  return PIPE_STANDARDS.slice();
}

export function getScheduleOptions(standard: PipeStandardId): string[] {
  return getSchedules(standard);
}

export function getAvailableDNs(standard: PipeStandardId): string[] {
  const result: string[] = [];
  getStandard(standard).records.forEach((record: PipeSpecRecord) => {
    const value = `${record.dn}`;
    if (!result.includes(value)) {
      result.push(value);
    }
  });
  return result.sort((a: string, b: string) => Number(a) - Number(b));
}

export function getAvailableNPSs(standard: PipeStandardId): string[] {
  const result: string[] = [];
  getStandard(standard).records.forEach((record: PipeSpecRecord) => {
    if (!result.includes(record.nps)) {
      result.push(record.nps);
    }
  });
  return result;
}

export function searchValueLabel(searchType: PipeSpecSearchType, value: string): string {
  return buildSearchLabel(searchType, value);
}

export function scheduleLabel(schedule: string): string {
  return schedule === 'ALL' ? '全部壁厚系列' : schedule;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? fixed.replace(/0+$/, '').replace(/\.$/, '') : fixed;
}

function normalizeSearchValue(value: string): string {
  if (value === undefined || value === null) {
    return '';
  }
  return `${value}`.trim();
}

function normalizeNps(value: string): string {
  let normalized = value.trim();
  normalized = normalized.replace(/^nps\s*/i, '').trim();
  normalized = normalized.replace(/\s*(in|inch|inches)\s*$/i, '').trim();
  normalized = normalized.replace(/\s+/g, '-');
  if (!normalized.endsWith('"')) {
    normalized = `${normalized}"`;
  }
  return normalized;
}

function buildSearchLabel(searchType: PipeSpecSearchType, value: string): string {
  return searchType === 'dn' ? `DN${value}` : `NPS ${normalizeNps(value)}`;
}

function compareRecords(a: PipeSpecRecord, b: PipeSpecRecord): number {
  if (a.dn !== b.dn) {
    return a.dn - b.dn;
  }
  return scheduleRank(a.schedule) - scheduleRank(b.schedule);
}

function scheduleRank(schedule: string): number {
  if (schedule === 'Sch5S') {
    return 5;
  }
  if (schedule === 'Sch10S') {
    return 10;
  }
  if (schedule === 'Sch40') {
    return 40;
  }
  if (schedule === 'Sch80') {
    return 80;
  }
  return 999;
}

function displayRecords(records: PipeSpecRecord[]): PipeSpecRecord[] {
  return records.slice(0, 8);
}

function isSupportedStandard(standard: PipeStandardId): boolean {
  return standard === 'GB' || standard === 'HG' || standard === 'ASME';
}
