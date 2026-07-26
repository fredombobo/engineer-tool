import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  HT_COEFFICIENT_LOOKUP_SOURCE,
  HT_COEFFICIENT_LOOKUP_SOURCE_STATUS,
  findCoefficientRange,
  getCoefficientRanges
} from './HtCoefficientLookupData';
import {
  HtCoefficientLookupInput,
  HtCoefficientLookupOutput,
  HtCoefficientRange
} from './HtCoefficientLookupTypes';

export function defaultInput(): HtCoefficientLookupInput {
  return {
    rangeId: getCoefficientRanges()[0].id
  };
}

export function getRangeOptions(): HtCoefficientRange[] {
  return getCoefficientRanges();
}

export function inputFromRange(range: HtCoefficientRange): HtCoefficientLookupInput {
  return {
    rangeId: range.id
  };
}

export function validate(input: HtCoefficientLookupInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  if (input.rangeId.length === 0) {
    errors.push({ field: 'rangeId', code: 'MISSING_RANGE', message: '请选择换热组合类型' });
  } else if (findCoefficientRange(input.rangeId) === undefined) {
    errors.push({ field: 'rangeId', code: 'UNKNOWN_RANGE', message: '未找到该换热组合的总传热系数参考范围' });
  }
  return { valid: errors.length === 0, errors };
}

export function calculate(input: HtCoefficientLookupInput): CalcResult<HtCoefficientLookupInput, HtCoefficientLookupOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const range = findCoefficientRange(input.rangeId) as HtCoefficientRange;

  return {
    toolId: 'ht-coefficient-lookup',
    title: '传热系数查询',
    inputs: input,
    normalizedInputs: [
      { key: 'range', value: range.name }
    ],
    assumptions: [
      '总传热系数 U 为工程估算参考值，不代替正式换热器热阻网络计算。',
      '实际 U 值应由管内/管外对流、壁面导热、污垢热阻、翅片效率和相变边界条件综合确定。',
      `sourceStatus=${HT_COEFFICIENT_LOOKUP_SOURCE_STATUS}`
    ],
    formulaTrace: [
      `查询对象: ${range.name}`,
      `参考范围: U_min~U_max=${formatValue(range.min, 0)}~${formatValue(range.max, 0)} W/(m2*K)`,
      `典型值: U_typical=${formatValue(range.typical, 0)} W/(m2*K)`,
      '正式设计复核: U=1/(1/hi+Rwall+Rf,i+Rf,o+1/ho)，带翅片时还需计入翅片效率。'
    ],
    outputs: {
      rangeId: range.id,
      rangeName: range.name,
      minCoefficient: range.min,
      maxCoefficient: range.max,
      typicalCoefficient: range.typical,
      note: range.note,
      sourceStatus: HT_COEFFICIENT_LOOKUP_SOURCE_STATUS
    },
    warnings: buildWarnings(range),
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<HtCoefficientLookupInput, HtCoefficientLookupOutput>): FormattedResult {
  return {
    primary: {
      label: '典型总传热系数 U',
      value: formatValue(result.outputs.typicalCoefficient, 0),
      unit: 'W/(m2*K)',
      statusText: '经验参考范围'
    },
    secondary: [
      { label: '换热组合', value: result.outputs.rangeName, unit: '' },
      { label: '参考下限', value: formatValue(result.outputs.minCoefficient, 0), unit: 'W/(m2*K)' },
      { label: '参考上限', value: formatValue(result.outputs.maxCoefficient, 0), unit: 'W/(m2*K)' },
      { label: '说明', value: result.outputs.note, unit: '' }
    ],
    trace: result.formulaTrace,
    source: `${HT_COEFFICIENT_LOOKUP_SOURCE}; status=${result.outputs.sourceStatus}`
  };
}

export function formatInputSummary(input: HtCoefficientLookupInput): string {
  const range = findCoefficientRange(input.rangeId);
  return `换热组合=${range ? range.name : input.rangeId}`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? (fixed.replace(/0+$/, '').replace(/\.$/, '') || '0') : fixed;
}

function buildWarnings(range: HtCoefficientRange): CalcWarning[] {
  const warnings: CalcWarning[] = [
    {
      level: 'info',
      code: 'REFERENCE_RANGE_ONLY',
      message: '该结果为典型总传热系数范围查询，正式设计需按具体结构、流态、污垢热阻和材料热阻重新计算。'
    }
  ];
  if (range.id.indexOf('air') >= 0 || range.id === 'gas_gas') {
    warnings.push({
      level: 'warning',
      code: 'GAS_SIDE_LIMITING',
      message: '气体或空气侧传热通常为控制热阻，实际 U 值对风速、翅片效率、流道布置和积灰很敏感。'
    });
  }
  if (range.id.indexOf('steam') >= 0) {
    warnings.push({
      level: 'info',
      code: 'CONDENSING_ASSUMPTION',
      message: '蒸汽侧范围通常假设冷凝换热良好；若存在不凝气、过热蒸汽或冷凝液积聚，应单独修正。'
    });
  }
  return warnings;
}
