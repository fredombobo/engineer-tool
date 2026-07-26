import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import { NpshMarginInput, NpshMarginOutput, NpshMarginStatus } from './NpshMarginTypes';

const MIN_ABSOLUTE_MARGIN = 1.0;
const MIN_NPSHA_RATIO = 1.3;
const SUCTION_SPECIFIC_SPEED_SCREENING_LIMIT = 252;
const SOURCE_NOTE = 'NPSH margin formula and conservative project criteria; suction-specific-speed metric convention N[rpm]*sqrt(Q[m3/s])/NPSHr[m]^0.75; screening limit 252 source status partial';

export function defaultInput(): NpshMarginInput {
  return { npsha: 5, npshr: 3, speed: 2950, flow: 0.05, doubleSuction: false };
}

export function validate(input: NpshMarginInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  validateNonNegative(input.npsha, 'npsha', '请输入大于或等于 0 的有效 NPSHa', errors);
  validatePositive(input.npshr, 'npshr', '请输入大于 0 的必需 NPSHr', errors);
  validatePositive(input.speed, 'speed', '请输入大于 0 的泵转速', errors);
  validatePositive(input.flow, 'flow', '请输入大于 0 的流量', errors);
  return { valid: errors.length === 0, errors };
}

export function calculate(input: NpshMarginInput): CalcResult<NpshMarginInput, NpshMarginOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const warnings: CalcWarning[] = [];
  const trace: string[] = [];
  const effectiveFlow = input.doubleSuction ? input.flow / 2 : input.flow;
  const margin = input.npsha - input.npshr;
  const marginPercent = margin / input.npshr * 100;
  const npshaRatio = input.npsha / input.npshr;
  const absoluteMarginMet = margin >= MIN_ABSOLUTE_MARGIN;
  const ratioMarginMet = npshaRatio >= MIN_NPSHA_RATIO;
  const suctionSpecificSpeed = input.speed * Math.sqrt(effectiveFlow) / Math.pow(input.npshr, 0.75);
  const status = classifyMargin(margin, npshaRatio, absoluteMarginMet, ratioMarginMet);
  const safe = absoluteMarginMet && ratioMarginMet;

  trace.push(`NPSH 余量: ΔNPSH = NPSHa - NPSHr = ${formatValue(input.npsha, 3)} - ${formatValue(input.npshr, 3)} = ${formatValue(margin, 3)} m`);
  trace.push(`余量百分比: M = ΔNPSH/NPSHr×100 = ${formatValue(marginPercent, 2)} %`);
  trace.push(`NPSHa/NPSHr = ${formatValue(npshaRatio, 3)}`);
  trace.push('本工具保守校核: 绝对余量 >= 1.0 m 且 NPSHa/NPSHr >= 1.3');
  trace.push(input.doubleSuction
    ? `双吸单侧有效流量: Qeff = Q/2 = ${formatValue(input.flow, 5)}/2 = ${formatValue(effectiveFlow, 5)} m³/s`
    : `单吸有效流量: Qeff = Q = ${formatValue(effectiveFlow, 5)} m³/s`);
  trace.push(`吸入比转速筛查值: S = N×sqrt(Qeff)/NPSHr^0.75 = ${formatValue(suctionSpecificSpeed, 3)}`);

  if (input.npsha < input.npshr) {
    warnings.push({ level: 'danger', code: 'NPSHA_BELOW_NPSHR', message: 'NPSHa 小于 NPSHr，入口条件不能满足泵样本必需汽蚀余量。' });
  } else if (margin < 0.5) {
    warnings.push({ level: 'danger', code: 'CRITICAL_NPSH_MARGIN', message: `NPSH 绝对余量仅 ${formatValue(margin, 3)} m，低于 0.5 m 临界筛查值。` });
  } else if (!absoluteMarginMet) {
    warnings.push({ level: 'warning', code: 'LOW_ABSOLUTE_NPSH_MARGIN', message: `NPSH 绝对余量 ${formatValue(margin, 3)} m，低于本工具 1.0 m 保守校核值。` });
  }
  if (!ratioMarginMet) {
    warnings.push({ level: input.npsha < input.npshr ? 'danger' : 'warning', code: 'LOW_NPSH_RATIO', message: `NPSHa/NPSHr=${formatValue(npshaRatio, 3)}，低于本工具 1.3 保守校核值。` });
  }
  if (suctionSpecificSpeed > SUCTION_SPECIFIC_SPEED_SCREENING_LIMIT) {
    warnings.push({ level: 'warning', code: 'HIGH_SUCTION_SPECIFIC_SPEED', message: `吸入比转速筛查值 S=${formatValue(suctionSpecificSpeed, 0)}，高于参考阈值 ${SUCTION_SPECIFIC_SPEED_SCREENING_LIMIT}；该阈值为部分来源，需按制造商定义和曲线复核。` });
  }
  warnings.push({ level: 'info', code: 'SUCTION_SPECIFIC_SPEED_SOURCE_PARTIAL', message: '吸入比转速对单位制和制造商定义敏感；本工具仅按显示的 SI 输入约定提供筛查，不作为 API 610 硬性验收值。' });

  return {
    toolId: 'npsh-margin',
    title: '汽蚀余量校核',
    inputs: input,
    normalizedInputs: [
      { key: 'npsha', value: `${input.npsha}` },
      { key: 'npshr', value: `${input.npshr}` },
      { key: 'speed', value: `${input.speed}` },
      { key: 'flow', value: `${input.flow}` },
      { key: 'doubleSuction', value: input.doubleSuction ? 'true' : 'false' }
    ],
    assumptions: [
      'NPSHa 与 NPSHr 必须对应同一流量、转速、叶轮和介质工况',
      '双吸泵仅在吸入比转速计算中按单侧 Qeff=Q/2；NPSH 余量不因此改变',
      SOURCE_NOTE
    ],
    formulaTrace: trace,
    outputs: { margin, marginPercent, npshaRatio, absoluteMarginMet, ratioMarginMet, effectiveFlow, suctionSpecificSpeed, status, safe },
    warnings,
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<NpshMarginInput, NpshMarginOutput>): FormattedResult {
  return {
    primary: { label: 'NPSH 余量', value: formatValue(result.outputs.margin, 3), unit: 'm', statusText: statusLabel(result.outputs.status) },
    secondary: [
      { label: '余量百分比', value: formatValue(result.outputs.marginPercent, 1), unit: '%' },
      { label: 'NPSHa/NPSHr', value: formatValue(result.outputs.npshaRatio, 3), unit: '' },
      { label: '吸入比转速筛查值 S', value: formatValue(result.outputs.suctionSpecificSpeed, 3), unit: '' },
      { label: '有效流量 Qeff', value: formatValue(result.outputs.effectiveFlow, 5), unit: 'm³/s' },
      { label: '吸入形式', value: result.inputs.doubleSuction ? '双吸' : '单吸', unit: '' }
    ],
    trace: result.formulaTrace,
    source: SOURCE_NOTE
  };
}

export function formatInputSummary(input: NpshMarginInput): string {
  return `NPSHa=${formatValue(input.npsha, 2)} m, NPSHr=${formatValue(input.npshr, 2)} m, N=${formatValue(input.speed, 0)} rpm, Q=${formatValue(input.flow, 4)} m³/s`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) return '--';
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? fixed.replace(/0+$/, '').replace(/\.$/, '') : fixed;
}

function classifyMargin(margin: number, ratio: number, absoluteMet: boolean, ratioMet: boolean): NpshMarginStatus {
  if (margin < 0 || ratio < 1) return 'unsafe';
  if (margin < 0.5 || ratio < 1.1) return 'critical';
  if (!absoluteMet || !ratioMet) return 'monitor';
  return 'safe';
}

function statusLabel(status: NpshMarginStatus): string {
  if (status === 'unsafe') return '不满足';
  if (status === 'critical') return '临界高风险';
  if (status === 'monitor') return '需复核';
  return '余量满足';
}

function validatePositive(value: number, field: string, message: string, errors: ValidationIssue[]): void {
  if (!Number.isFinite(value) || value <= 0) errors.push({ field, code: 'INVALID_POSITIVE_NUMBER', message });
}

function validateNonNegative(value: number, field: string, message: string, errors: ValidationIssue[]): void {
  if (!Number.isFinite(value) || value < 0) errors.push({ field, code: 'INVALID_NON_NEGATIVE_NUMBER', message });
}
