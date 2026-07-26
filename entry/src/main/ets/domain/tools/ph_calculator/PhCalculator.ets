import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  FormattedSecondaryResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  KW_25C,
  PH_MODE_OPTIONS,
  PH_SOURCE,
  PH_SOURCE_STATUS,
  PH_TEMPERATURE_C,
  getPhModeOptions
} from './PhCalculatorData';
import { PhCalculationMode, PhCalculatorInput, PhCalculatorOutput, PhModeOption } from './PhCalculatorTypes';

const LOW_STRONG_CONCENTRATION = 4e-7;

export function defaultInput(): PhCalculatorInput {
  return {
    mode: 'strong-acid',
    concentration: 0.1,
    ka: 1.8e-5,
    pKa: undefined,
    kb: 1.8e-5,
    pKb: undefined,
    acidConcentration: 0.1,
    baseConcentration: 0.1
  };
}

export function getModeOptions(): PhModeOption[] {
  return getPhModeOptions();
}

export function validate(input: PhCalculatorInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  if (!isSupportedMode(input.mode)) {
    errors.push({ field: 'mode', code: 'UNKNOWN_MODE', message: '请选择有效 pH 计算模式' });
    return { valid: false, errors };
  }

  if (input.mode !== 'buffer') {
    if (!isPositiveFinite(input.concentration)) {
      errors.push({ field: 'concentration', code: 'INVALID_CONCENTRATION', message: '请输入大于 0 的浓度 mol/L' });
    } else if (input.concentration > 10) {
      errors.push({ field: 'concentration', code: 'CONCENTRATION_TOO_HIGH', message: '浓度超过 10 mol/L，超出本工具适用范围' });
    }
  }

  if (input.mode === 'weak-acid') {
    validateKa(input, errors, 'ka', 'pKa');
  }
  if (input.mode === 'weak-base') {
    validateKb(input, errors);
  }
  if (input.mode === 'buffer') {
    validateKa(input, errors, 'ka', 'pKa');
    if (!isPositiveFinite(input.acidConcentration)) {
      errors.push({ field: 'acidConcentration', code: 'INVALID_ACID_CONCENTRATION', message: '请输入大于 0 的共轭酸浓度 [HA]' });
    }
    if (!isPositiveFinite(input.baseConcentration)) {
      errors.push({ field: 'baseConcentration', code: 'INVALID_BASE_CONCENTRATION', message: '请输入大于 0 的共轭碱浓度 [A-]' });
    }
  }

  return { valid: errors.length === 0, errors };
}

export function calculate(input: PhCalculatorInput): CalcResult<PhCalculatorInput, PhCalculatorOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  switch (input.mode) {
    case 'strong-acid':
      return calculateStrongAcid(input);
    case 'strong-base':
      return calculateStrongBase(input);
    case 'weak-acid':
      return calculateWeakAcid(input);
    case 'weak-base':
      return calculateWeakBase(input);
    case 'buffer':
      return calculateBuffer(input);
    default:
      throw new Error('Unsupported pH mode');
  }
}

export function format(result: CalcResult<PhCalculatorInput, PhCalculatorOutput>): FormattedResult {
  const secondary: FormattedSecondaryResult[] = [
    { label: 'pOH', value: formatValue(result.outputs.pOH, 2), unit: '' },
    { label: '[H+]', value: formatExponential(result.outputs.hPlus, 3), unit: 'mol/L' },
    { label: '[OH-]', value: formatExponential(result.outputs.ohMinus, 3), unit: 'mol/L' },
    { label: '方法', value: result.outputs.method, unit: '' }
  ];
  return {
    primary: {
      label: 'pH',
      value: formatValue(result.outputs.pH, 2),
      unit: '',
      statusText: classifyPh(result.outputs.pH)
    },
    secondary,
    trace: result.formulaTrace,
    source: `${PH_SOURCE}; status=${result.outputs.sourceStatus}`
  };
}

export function formatInputSummary(input: PhCalculatorInput): string {
  if (input.mode === 'buffer') {
    return `buffer, pKa=${formatValue(resolvePka(input), 3)}, HA=${formatValue(input.acidConcentration || 0, 4)}, A-=${formatValue(input.baseConcentration || 0, 4)}`;
  }
  return `${modeName(input.mode)}, C=${formatValue(input.concentration, 6)} mol/L`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? (fixed.replace(/0+$/, '').replace(/\.$/, '') || '0') : fixed;
}

function calculateStrongAcid(input: PhCalculatorInput): CalcResult<PhCalculatorInput, PhCalculatorOutput> {
  const c = input.concentration;
  const h = (c + Math.sqrt(c * c + 4 * KW_25C)) / 2;
  const oh = KW_25C / h;
  const pH = -Math.log10(h);
  const pOH = -Math.log10(oh);
  const warnings = buildCommonWarnings(input, h, oh);
  const trace = [
    `强酸完全电离并修正水自电离: [H+] = (C + sqrt(C^2+4Kw))/2`,
    `[H+] = (${formatExponential(c, 4)} + sqrt(${formatExponential(c, 4)}^2 + 4*${formatExponential(KW_25C, 2)}))/2 = ${formatExponential(h, 6)} mol/L`,
    `pH = -log10([H+]) = ${formatValue(pH, 4)}`
  ];
  return buildResult(input, '强酸完全电离，含水自电离修正', pH, pOH, h, oh, warnings, trace, [
    '25 degC, Kw=1e-14',
    '强酸按一元完全电离处理'
  ]);
}

function calculateStrongBase(input: PhCalculatorInput): CalcResult<PhCalculatorInput, PhCalculatorOutput> {
  const c = input.concentration;
  const oh = (c + Math.sqrt(c * c + 4 * KW_25C)) / 2;
  const h = KW_25C / oh;
  const pOH = -Math.log10(oh);
  const pH = 14 - pOH;
  const warnings = buildCommonWarnings(input, h, oh);
  const trace = [
    `强碱完全电离并修正水自电离: [OH-] = (C + sqrt(C^2+4Kw))/2`,
    `[OH-] = (${formatExponential(c, 4)} + sqrt(${formatExponential(c, 4)}^2 + 4*${formatExponential(KW_25C, 2)}))/2 = ${formatExponential(oh, 6)} mol/L`,
    `pOH = -log10([OH-]) = ${formatValue(pOH, 4)}`,
    `pH = 14 - pOH = ${formatValue(pH, 4)}`
  ];
  return buildResult(input, '强碱完全电离，含水自电离修正', pH, pOH, h, oh, warnings, trace, [
    '25 degC, Kw=1e-14',
    '强碱按一元完全电离处理'
  ]);
}

function calculateWeakAcid(input: PhCalculatorInput): CalcResult<PhCalculatorInput, PhCalculatorOutput> {
  const c = input.concentration;
  const ka = resolveKa(input);
  const h = solveWeakIonConcentration(c, ka);
  const oh = KW_25C / h;
  const pH = -Math.log10(h);
  const pOH = 14 - pH;
  const warnings = buildCommonWarnings(input, h, oh);
  const ratio = c / ka;
  if (ratio < 400) {
    warnings.push({
      level: 'info',
      code: 'WEAK_ACID_APPROXIMATION_RANGE',
      message: 'C/Ka < 400；本工具已使用含 Kw 的电荷平衡求根，参考实现中的 sqrt(Ka*C) 近似在该范围误差可能较大。'
    });
  }
  const trace = [
    `弱酸平衡: Ka=[H+][A-]/[HA], C=[HA]+[A-], [H+]=[A-]+[OH-]`,
    `含水自解离电荷平衡: f(H)=H-Kw/H-Ka*C/(H+Ka)=0`,
    `单调二分求根: [H+] = ${formatExponential(h, 6)} mol/L`,
    `pH = -log10([H+]) = ${formatValue(pH, 4)}`
  ];
  return buildResult(input, '一元弱酸含 Kw 电荷平衡求根', pH, pOH, h, oh, warnings, trace, [
    '25 degC, Kw=1e-14',
    `Ka=${formatExponential(ka, 4)}`,
    `C/Ka=${formatValue(ratio, 2)}`
  ]);
}

function calculateWeakBase(input: PhCalculatorInput): CalcResult<PhCalculatorInput, PhCalculatorOutput> {
  const c = input.concentration;
  const kb = resolveKb(input);
  const oh = solveWeakIonConcentration(c, kb);
  const h = KW_25C / oh;
  const pOH = -Math.log10(oh);
  const pH = 14 - pOH;
  const warnings = buildCommonWarnings(input, h, oh);
  const ratio = c / kb;
  if (ratio < 400) {
    warnings.push({
      level: 'info',
      code: 'WEAK_BASE_APPROXIMATION_RANGE',
      message: 'C/Kb < 400；本工具已使用含 Kw 的电荷平衡求根，参考实现中的 sqrt(Kb*C) 近似在该范围误差可能较大。'
    });
  }
  const trace = [
    `弱碱平衡: Kb=[BH+][OH-]/[B], C=[B]+[BH+], [OH-]=[BH+]+[H+]`,
    `含水自解离电荷平衡: f(OH)=OH-Kw/OH-Kb*C/(OH+Kb)=0`,
    `单调二分求根: [OH-] = ${formatExponential(oh, 6)} mol/L`,
    `pOH = -log10([OH-]) = ${formatValue(pOH, 4)}`,
    `pH = 14 - pOH = ${formatValue(pH, 4)}`
  ];
  return buildResult(input, '一元弱碱含 Kw 电荷平衡求根', pH, pOH, h, oh, warnings, trace, [
    '25 degC, Kw=1e-14',
    `Kb=${formatExponential(kb, 4)}`,
    `C/Kb=${formatValue(ratio, 2)}`
  ]);
}

function calculateBuffer(input: PhCalculatorInput): CalcResult<PhCalculatorInput, PhCalculatorOutput> {
  const pKa = resolvePka(input);
  const acid = input.acidConcentration as number;
  const base = input.baseConcentration as number;
  const ratio = base / acid;
  const pH = pKa + Math.log10(ratio);
  const h = Math.pow(10, -pH);
  const oh = KW_25C / h;
  const pOH = 14 - pH;
  const warnings = buildCommonWarnings(input, h, oh);
  if (ratio > 10 || ratio < 0.1) {
    warnings.push({
      level: 'warning',
      code: 'BUFFER_RATIO_OUT_OF_RANGE',
      message: '共轭酸/碱浓度比超出 0.1 到 10，缓冲能力较弱，Henderson-Hasselbalch 估算需复核。'
    });
  }
  const trace = [
    `Henderson-Hasselbalch: pH = pKa + log10([A-]/[HA])`,
    `pH = ${formatValue(pKa, 4)} + log10(${formatValue(base, 6)}/${formatValue(acid, 6)}) = ${formatValue(pH, 4)}`,
    `[H+] = 10^(-pH) = ${formatExponential(h, 6)} mol/L`
  ];
  return buildResult(input, 'Henderson-Hasselbalch 缓冲液公式', pH, pOH, h, oh, warnings, trace, [
    '25 degC, Kw=1e-14',
    `pKa=${formatValue(pKa, 4)}`,
    `[A-]/[HA]=${formatValue(ratio, 4)}`
  ]);
}

function buildResult(
  input: PhCalculatorInput,
  method: string,
  pH: number,
  pOH: number,
  h: number,
  oh: number,
  warnings: CalcWarning[],
  trace: string[],
  conditionNotes: string[]
): CalcResult<PhCalculatorInput, PhCalculatorOutput> {
  return {
    toolId: 'ph-calculator',
    title: 'pH 值计算',
    inputs: input,
    normalizedInputs: [
      { key: 'mode', value: modeName(input.mode) },
      { key: 'concentration', value: `${input.concentration}` },
      { key: 'ka', value: input.ka !== undefined ? `${input.ka}` : '' },
      { key: 'pKa', value: input.pKa !== undefined ? `${input.pKa}` : '' },
      { key: 'kb', value: input.kb !== undefined ? `${input.kb}` : '' },
      { key: 'pKb', value: input.pKb !== undefined ? `${input.pKb}` : '' },
      { key: 'acidConcentration', value: input.acidConcentration !== undefined ? `${input.acidConcentration}` : '' },
      { key: 'baseConcentration', value: input.baseConcentration !== undefined ? `${input.baseConcentration}` : '' }
    ],
    assumptions: [
      '默认水溶液温度 25 degC，Kw=1e-14',
      '忽略活度系数、离子强度、温度变化和多元酸碱逐级电离',
      `sourceStatus=${PH_SOURCE_STATUS}`
    ],
    formulaTrace: trace,
    outputs: {
      mode: input.mode,
      pH,
      pOH,
      hPlus: h,
      ohMinus: oh,
      method,
      conditionNotes,
      temperatureC: PH_TEMPERATURE_C,
      kw: KW_25C,
      sourceStatus: PH_SOURCE_STATUS
    },
    warnings,
    createdAt: new Date().toISOString()
  };
}

function buildCommonWarnings(input: PhCalculatorInput, h: number, oh: number): CalcWarning[] {
  const warnings: CalcWarning[] = [];
  if (input.mode !== 'buffer' && input.concentration < LOW_STRONG_CONCENTRATION) {
    warnings.push({
      level: 'warning',
      code: 'WATER_AUTOIONIZATION_SIGNIFICANT',
      message: '浓度低于 4e-7 mol/L，水自电离不可忽略；结果已做 Kw 修正，但仍建议复核。'
    });
  }
  if (h > 1 || oh > 1) {
    warnings.push({
      level: 'warning',
      code: 'HIGH_ION_CONCENTRATION',
      message: '计算得到的离子浓度较高，活度系数影响可能明显，pH 需按实验或热力学模型复核。'
    });
  }
  return warnings;
}

function validateKa(input: PhCalculatorInput, errors: ValidationIssue[], kaField: string, pkaField: string): void {
  const hasKa = input.ka !== undefined;
  const hasPka = input.pKa !== undefined;
  if (!hasKa && !hasPka) {
    errors.push({ field: pkaField, code: 'MISSING_KA', message: '请输入 Ka 或 pKa' });
  }
  if (hasKa && !isPositiveFinite(input.ka)) {
    errors.push({ field: kaField, code: 'INVALID_KA', message: 'Ka 必须大于 0' });
  }
  if (hasPka && !Number.isFinite(input.pKa as number)) {
    errors.push({ field: pkaField, code: 'INVALID_PKA', message: 'pKa 必须为有限数值' });
  }
  if (hasKa && hasPka) {
    errors.push({ field: pkaField, code: 'AMBIGUOUS_KA', message: 'Ka 与 pKa 只能输入一项' });
  }
}

function validateKb(input: PhCalculatorInput, errors: ValidationIssue[]): void {
  const hasKb = input.kb !== undefined;
  const hasPkb = input.pKb !== undefined;
  if (!hasKb && !hasPkb) {
    errors.push({ field: 'pKb', code: 'MISSING_KB', message: '请输入 Kb 或 pKb' });
  }
  if (hasKb && !isPositiveFinite(input.kb)) {
    errors.push({ field: 'kb', code: 'INVALID_KB', message: 'Kb 必须大于 0' });
  }
  if (hasPkb && !Number.isFinite(input.pKb as number)) {
    errors.push({ field: 'pKb', code: 'INVALID_PKB', message: 'pKb 必须为有限数值' });
  }
  if (hasKb && hasPkb) {
    errors.push({ field: 'pKb', code: 'AMBIGUOUS_KB', message: 'Kb 与 pKb 只能输入一项' });
  }
}

function solveWeakIonConcentration(concentration: number, dissociationConstant: number): number {
  let lower = 1e-14;
  let upper = Math.max(1, concentration + 1);
  for (let iteration = 0; iteration < 120; iteration++) {
    const midpoint = (lower + upper) / 2;
    const residual = midpoint - KW_25C / midpoint -
      dissociationConstant * concentration / (midpoint + dissociationConstant);
    if (residual > 0) {
      upper = midpoint;
    } else {
      lower = midpoint;
    }
  }
  return (lower + upper) / 2;
}

function resolveKa(input: PhCalculatorInput): number {
  return input.ka !== undefined && input.ka > 0 ? input.ka : Math.pow(10, -(input.pKa as number));
}

function resolveKb(input: PhCalculatorInput): number {
  return input.kb !== undefined && input.kb > 0 ? input.kb : Math.pow(10, -(input.pKb as number));
}

function resolvePka(input: PhCalculatorInput): number {
  return input.pKa !== undefined ? input.pKa : -Math.log10(input.ka as number);
}

function isPositiveFinite(value: number | undefined): boolean {
  return value !== undefined && Number.isFinite(value) && value > 0;
}

function isSupportedMode(mode: PhCalculationMode): boolean {
  return PH_MODE_OPTIONS.find((item: PhModeOption) => item.id === mode) !== undefined;
}

function modeName(mode: PhCalculationMode): string {
  const found = PH_MODE_OPTIONS.find((item: PhModeOption) => item.id === mode);
  return found ? found.name : mode;
}

function classifyPh(pH: number): string {
  if (pH < 6.5) {
    return '酸性';
  }
  if (pH > 7.5) {
    return '碱性';
  }
  return '近中性';
}

function formatExponential(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  return value.toExponential(precision);
}
