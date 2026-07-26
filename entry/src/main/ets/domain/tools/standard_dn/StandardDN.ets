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
  getVelocityRanges,
  PIPE_STANDARDS,
  PipeSpecRecord,
  PipeStandardData,
  PipeStandardId,
  VelocityRange
} from './StandardPipeData';
import { DNRecommendation, StandardDNInput, StandardDNOutput } from './StandardDNTypes';

export function defaultInput(): StandardDNInput {
  return {
    calculatedId: 48.56,
    flow: 10,
    mediaType: '水',
    standard: 'GB',
    schedule: 'ALL'
  };
}

export function validate(input: StandardDNInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  if (!Number.isFinite(input.calculatedId) || input.calculatedId <= 0 || input.calculatedId > 1000) {
    errors.push({ field: 'calculatedId', code: 'INVALID_ID', message: '请输入有效计算内径 (0-1000 mm)' });
  }
  if (!isSupportedStandard(input.standard)) {
    errors.push({ field: 'standard', code: 'UNKNOWN_STANDARD', message: '不支持的管道标准' });
  }
  if (input.flow !== undefined && (!Number.isFinite(input.flow) || input.flow <= 0)) {
    errors.push({ field: 'flow', code: 'INVALID_FLOW', message: '设计流量应为空或大于 0' });
  }
  if (input.schedule && input.schedule !== 'ALL' && !getSchedules(input.standard).includes(input.schedule)) {
    errors.push({ field: 'schedule', code: 'UNKNOWN_SCHEDULE', message: '当前标准不包含该壁厚系列' });
  }
  return { valid: errors.length === 0, errors };
}

export function calculate(input: StandardDNInput): CalcResult<StandardDNInput, StandardDNOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const warnings: CalcWarning[] = [];
  const trace: string[] = [];
  const standard = getStandard(input.standard);
  const schedule = input.schedule || 'ALL';
  const velocityRefs = getVelocityRanges(input.mediaType || '');
  const filtered = standard.records
    .filter((record: PipeSpecRecord) => schedule === 'ALL' || record.schedule === schedule)
    .slice()
    .sort((a: PipeSpecRecord, b: PipeSpecRecord) => a.id - b.id);

  trace.push(`计算内径: ${formatValue(input.calculatedId, 2)} mm`);
  trace.push(`标准: ${standard.standard}`);
  trace.push(`壁厚系列: ${schedule === 'ALL' ? '全部' : schedule}`);
  if (input.flow !== undefined) {
    trace.push(`设计流量: ${formatValue(input.flow, 3)} m³/h`);
  }

  const recommendations = filtered.map((record: PipeSpecRecord) => buildRecommendation(record, input.calculatedId, input.flow, velocityRefs));
  const bestMatch = recommendations
    .filter((item: DNRecommendation) => item.id >= input.calculatedId)
    .sort((a: DNRecommendation, b: DNRecommendation) => a.idMargin - b.idMargin)[0];

  trace.push(`匹配到 ${recommendations.length} 条规格`);
  if (bestMatch) {
    trace.push(`推荐: DN${bestMatch.dn} (${bestMatch.nps}) OD${bestMatch.od}×${bestMatch.wallThickness} ID${bestMatch.id} mm`);
  } else {
    warnings.push({ level: 'danger', code: 'NO_MATCH', message: '无可匹配标准管径，请检查计算内径或切换标准' });
  }

  if (bestMatch && bestMatch.idMargin > 20) {
    warnings.push({ level: 'warning', code: 'HIGH_ID_MARGIN', message: '推荐规格内径余量超过 20%，建议复核计算内径或壁厚系列' });
  }
  if (bestMatch && input.flow !== undefined && velocityRefs.length > 0 && bestMatch.velocityRange === '超出推荐范围') {
    warnings.push({ level: 'warning', code: 'VELOCITY_OUT_OF_RANGE', message: '推荐规格的实际流速超出所选介质参考范围' });
  }

  return {
    toolId: 'standard-dn-recommend',
    title: '标准管径推荐',
    inputs: input,
    normalizedInputs: [
      { key: 'calculatedId', value: `${input.calculatedId}` },
      { key: 'flow', value: input.flow === undefined ? '' : `${input.flow}` },
      { key: 'mediaType', value: input.mediaType || '' },
      { key: 'standard', value: input.standard },
      { key: 'schedule', value: schedule }
    ],
    assumptions: [
      `标准: ${standard.standard}`,
      '匹配策略: 内径 >= 计算内径，最小余量优先',
      '流速校核仅作为工程参考'
    ],
    formulaTrace: trace,
    outputs: {
      calculatedId: input.calculatedId,
      recommendations,
      bestMatch,
      velocityRefs,
      standardName: standard.standard,
      sourceStatus: standard.sourceStatus
    },
    warnings,
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<StandardDNInput, StandardDNOutput>): FormattedResult {
  const best = result.outputs.bestMatch;
  const secondary: FormattedSecondaryResult[] = [];
  displayRecommendations(result.outputs).forEach((item: DNRecommendation) => {
    const resultItem: FormattedSecondaryResult = {
      label: `DN${item.dn} ${item.schedule}`, 
      value: `ID${formatValue(item.id, 2)}mm (${item.idMargin >= 0 ? '+' : ''}${formatValue(item.idMargin, 1)}%)`, 
      unit: item.velocityActual > 0 ? `v=${formatValue(item.velocityActual, 2)}m/s` : item.nps
    };
    secondary.push(resultItem);
  });
  return {
    primary: best ? {
      label: '推荐标准管径',
      value: `DN${best.dn}`,
      unit: best.nps,
      statusText: `OD${formatValue(best.od, 2)}×${formatValue(best.wallThickness, 2)} ID${formatValue(best.id, 2)}mm`
    } : {
      label: '无可匹配规格',
      value: '--',
      unit: '',
      statusText: '需调整输入'
    },
    secondary,
    trace: result.formulaTrace,
    source: `${result.outputs.standardName}；数据状态: ${result.outputs.sourceStatus}`
  };
}

export function formatInputSummary(input: StandardDNInput): string {
  return `计算ID=${formatValue(input.calculatedId, 1)}mm, 标准=${input.standard}`;
}

export function getStandardOptions(): PipeStandardData[] {
  return PIPE_STANDARDS.slice();
}

export function getScheduleOptions(standard: PipeStandardId): string[] {
  return getSchedules(standard);
}

export function getMediaOptions(): string[] {
  return ['水', '蒸汽', '空气', '油品', '硫酸', '盐酸', '不校核'];
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? fixed.replace(/0+$/, '').replace(/\.$/, '') : fixed;
}

function buildRecommendation(record: PipeSpecRecord, calculatedId: number, flow: number | undefined, velocityRefs: VelocityRange[]): DNRecommendation {
  const idMargin = (record.id - calculatedId) / calculatedId * 100;
  const velocityActual = flow === undefined ? 0 : flow / 3600 / (Math.PI * Math.pow(record.id / 1000, 2) / 4);
  return {
    dn: record.dn,
    nps: record.nps,
    od: record.od,
    schedule: record.schedule,
    wallThickness: record.wallThickness,
    id: record.id,
    idMargin: round(idMargin, 1),
    velocityActual: round(velocityActual, 2),
    velocityRange: findVelocityRange(velocityActual, velocityRefs),
    isRecommended: idMargin >= 0 && idMargin <= 20
  };
}

function findVelocityRange(velocity: number, refs: VelocityRange[]): string {
  if (velocity <= 0 || refs.length === 0) {
    return '--';
  }
  const match = refs.find((range: VelocityRange) => velocity >= range.minVelocity && velocity <= range.maxVelocity);
  return match ? `${match.minVelocity}-${match.maxVelocity} m/s` : '超出推荐范围';
}

function displayRecommendations(output: StandardDNOutput): DNRecommendation[] {
  const matched = output.recommendations.filter((item: DNRecommendation) => item.id >= output.calculatedId).slice(0, 5);
  if (matched.length > 0) {
    return matched;
  }
  return output.recommendations.slice(0, 5);
}

function isSupportedStandard(standard: PipeStandardId): boolean {
  return standard === 'GB' || standard === 'HG' || standard === 'ASME';
}

function round(value: number, precision: number): number {
  const factor = Math.pow(10, precision);
  return Math.round(value * factor) / factor;
}




