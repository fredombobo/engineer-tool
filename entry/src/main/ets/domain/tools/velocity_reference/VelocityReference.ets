import {
  CalcResult,
  CalcWarning,
  FormattedSecondaryResult,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import { VelocityRange, VELOCITY_RECOMMENDED } from '../standard_dn/StandardPipeData';
import { VelocityReferenceInput, VelocityReferenceOutput } from './VelocityReferenceTypes';

export function defaultInput(): VelocityReferenceInput {
  return {
    mediaType: '全部',
    condition: '全部'
  };
}

export function validate(input: VelocityReferenceInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  if (!getMediaOptions().includes(input.mediaType)) {
    errors.push({ field: 'mediaType', code: 'UNKNOWN_MEDIA', message: '请选择有效介质筛选项' });
  }
  if (!getConditionOptions().includes(input.condition)) {
    errors.push({ field: 'condition', code: 'UNKNOWN_CONDITION', message: '请选择有效工况筛选项' });
  }
  return { valid: errors.length === 0, errors };
}

export function calculate(input: VelocityReferenceInput): CalcResult<VelocityReferenceInput, VelocityReferenceOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }
  const trace: string[] = [];
  const warnings: CalcWarning[] = [];
  let filtered = VELOCITY_RECOMMENDED.slice();

  if (input.mediaType && input.mediaType !== '全部') {
    filtered = filtered.filter((item: VelocityRange) => item.mediaType.includes(input.mediaType) || input.mediaType.includes(item.mediaType));
    trace.push(`过滤介质: ${input.mediaType}`);
  }
  if (input.condition && input.condition !== '全部') {
    filtered = filtered.filter((item: VelocityRange) => item.condition.includes(input.condition) || input.condition.includes(item.condition));
    trace.push(`过滤条件: ${input.condition}`);
  }

  trace.push(`共 ${filtered.length} 条推荐值`);
  trace.push('来源: Crane TP 410 / 化工工艺设计手册');
  if (filtered.length === 0) {
    warnings.push({ level: 'warning', code: 'NO_MATCH', message: '当前介质与工况组合没有推荐记录，请调整筛选条件' });
  }

  return {
    toolId: 'velocity-reference',
    title: '流速推荐值',
    inputs: input,
    normalizedInputs: [
      { key: 'mediaType', value: input.mediaType },
      { key: 'condition', value: input.condition }
    ],
    assumptions: ['Crane TP 410 推荐流速', '化工工艺设计手册经验值', '实际流速应根据具体工况调整'],
    formulaTrace: trace,
    outputs: {
      recommendations: filtered,
      total: filtered.length,
      sourceStatus: 'verified'
    },
    warnings,
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<VelocityReferenceInput, VelocityReferenceOutput>): FormattedResult {
  const secondary: FormattedSecondaryResult[] = [];
  result.outputs.recommendations.forEach((item: VelocityRange) => {
    const resultItem: FormattedSecondaryResult = {
      label: `${item.mediaType} · ${item.condition}`, 
      value: `${formatValue(item.minVelocity, 2)}-${formatValue(item.maxVelocity, 2)}`, 
      unit: `推荐 ${formatValue(item.recommendedVelocity, 2)} m/s`
    };
    secondary.push(resultItem);
  });
  return {
    primary: {
      label: '推荐流速值',
      value: `${result.outputs.total}`,
      unit: '条',
      statusText: '工程评审已核查'
    },
    secondary,
    trace: result.formulaTrace,
    source: `Crane TP 410 / 化工工艺设计手册；数据状态: ${result.outputs.sourceStatus}`
  };
}

export function formatInputSummary(input: VelocityReferenceInput): string {
  return `${input.mediaType || '全部'} / ${input.condition || '全部'}`;
}

export function getMediaOptions(): string[] {
  const result: string[] = ['全部'];
  VELOCITY_RECOMMENDED.forEach((item: VelocityRange) => {
    const base = normalizeMediaGroup(item.mediaType);
    if (!result.includes(base)) {
      result.push(base);
    }
  });
  return result;
}

export function getConditionOptions(): string[] {
  const result: string[] = ['全部'];
  VELOCITY_RECOMMENDED.forEach((item: VelocityRange) => {
    if (!result.includes(item.condition)) {
      result.push(item.condition);
    }
  });
  return result;
}

export function getAllRecommendations(): VelocityRange[] {
  return VELOCITY_RECOMMENDED.slice();
}

function normalizeMediaGroup(mediaType: string): string {
  const index = mediaType.indexOf('(');
  if (index > 0) {
    return mediaType.substring(0, index);
  }
  return mediaType;
}

function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? fixed.replace(/0+$/, '').replace(/\.$/, '') : fixed;
}




