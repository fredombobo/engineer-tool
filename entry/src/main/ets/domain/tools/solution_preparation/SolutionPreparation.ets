import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  FormattedSecondaryResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  CONCENTRATION_UNIT_NOTE,
  SOLUTION_PREPARATION_SOURCE,
  SOLUTION_PREPARATION_SOURCE_STATUS,
  VOLUME_UNIT_NOTE
} from './SolutionPreparationData';
import {
  DilutionSolveMode,
  SolutionPreparationInput,
  SolutionPreparationMode,
  SolutionPreparationOutput
} from './SolutionPreparationTypes';

const BALANCE_WARNING_THRESHOLD = 0.001;

export function defaultInput(): SolutionPreparationInput {
  return {
    mode: 'dilute',
    sourceConcentration: 1,
    sourceVolume: 100,
    targetConcentration: 0.5,
    targetVolume: undefined,
    solutionAConcentration: 1,
    solutionAVolume: 50,
    solutionBConcentration: 2,
    solutionBVolume: 50
  };
}

export function validate(input: SolutionPreparationInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  if (!isSupportedMode(input.mode)) {
    errors.push({ field: 'mode', code: 'UNKNOWN_MODE', message: '请选择有效计算模式' });
    return { valid: false, errors };
  }

  if (input.mode === 'dilute') {
    validateDilution(input, errors);
  } else {
    validateMix(input, errors);
  }
  return { valid: errors.length === 0, errors };
}

export function calculate(input: SolutionPreparationInput): CalcResult<SolutionPreparationInput, SolutionPreparationOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }
  return input.mode === 'dilute' ? calculateDilution(input) : calculateMix(input);
}

export function format(result: CalcResult<SolutionPreparationInput, SolutionPreparationOutput>): FormattedResult {
  const secondary: FormattedSecondaryResult[] = [];
  const output = result.outputs;
  if (output.mode === 'dilute') {
    secondary.push({ label: '最终浓度', value: formatValue(output.finalConcentration || 0, 4), unit: output.concentrationUnitNote });
    secondary.push({ label: '最终体积', value: formatValue(output.finalVolume || 0, 2), unit: output.volumeUnitNote });
    secondary.push({ label: '稀释倍数', value: formatValue(output.dilutionFactor || 0, 4), unit: 'x' });
    if (output.balanceRelativeError !== undefined) {
      secondary.push({ label: '物料偏差', value: formatValue(output.balanceRelativeError * 100, 3), unit: '%' });
    }
    return {
      primary: {
        label: '需加入稀释剂',
        value: formatValue(output.diluentVolume || 0, 2),
        unit: output.volumeUnitNote,
        statusText: result.warnings.length > 0 ? '需复核' : '已平衡'
      },
      secondary,
      trace: result.formulaTrace,
      source: `${SOLUTION_PREPARATION_SOURCE}; status=${output.sourceStatus}`
    };
  }

  secondary.push({ label: '总体积', value: formatValue(output.mixVolume || 0, 2), unit: output.volumeUnitNote });
  secondary.push({ label: 'A 贡献量', value: formatValue(output.solutionAContribution || 0, 4), unit: 'C*V' });
  secondary.push({ label: 'B 贡献量', value: formatValue(output.solutionBContribution || 0, 4), unit: 'C*V' });
  return {
    primary: {
      label: '混合后浓度',
      value: formatValue(output.mixConcentration || 0, 4),
      unit: output.concentrationUnitNote,
      statusText: '已平衡'
    },
    secondary,
    trace: result.formulaTrace,
    source: `${SOLUTION_PREPARATION_SOURCE}; status=${output.sourceStatus}`
  };
}

export function formatInputSummary(input: SolutionPreparationInput): string {
  if (input.mode === 'dilute') {
    const target = input.targetConcentration !== undefined
      ? `Ct=${formatValue(input.targetConcentration, 4)}`
      : `Vt=${formatValue(input.targetVolume || 0, 2)}`;
    return `C1=${formatValue(input.sourceConcentration || 0, 4)}, V1=${formatValue(input.sourceVolume || 0, 2)}, ${target}`;
  }
  return `CA=${formatValue(input.solutionAConcentration || 0, 4)}, VA=${formatValue(input.solutionAVolume || 0, 2)}, CB=${formatValue(input.solutionBConcentration || 0, 4)}, VB=${formatValue(input.solutionBVolume || 0, 2)}`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? (fixed.replace(/0+$/, '').replace(/\.$/, '') || '0') : fixed;
}

function calculateDilution(input: SolutionPreparationInput): CalcResult<SolutionPreparationInput, SolutionPreparationOutput> {
  const sourceConcentration = input.sourceConcentration as number;
  const sourceVolume = input.sourceVolume as number;
  const sourceSolute = sourceConcentration * sourceVolume;
  const hasTargetConcentration = isPositiveFinite(input.targetConcentration);
  const hasTargetVolume = isPositiveFinite(input.targetVolume);
  const warnings: CalcWarning[] = [];
  const trace: string[] = [
    `原液溶质量: n1=C1*V1=${formatValue(sourceConcentration, 6)}*${formatValue(sourceVolume, 4)}=${formatValue(sourceSolute, 6)}`
  ];

  let solveMode: DilutionSolveMode = 'target_concentration';
  let finalVolume = 0;
  let finalConcentration = 0;
  let targetSolute: number | undefined = undefined;
  let balanceRelativeError: number | undefined = undefined;

  if (hasTargetConcentration && hasTargetVolume) {
    solveMode = 'balance_check';
    finalVolume = input.targetVolume as number;
    finalConcentration = sourceSolute / finalVolume;
    targetSolute = (input.targetConcentration as number) * finalVolume;
    balanceRelativeError = Math.abs(sourceSolute - targetSolute) / Math.max(Math.abs(targetSolute), 1e-12);
    trace.push(`目标组合校验: nt=Ct*Vt=${formatValue(input.targetConcentration as number, 6)}*${formatValue(finalVolume, 4)}=${formatValue(targetSolute, 6)}`);
    trace.push(`实际终浓度: C2=n1/Vt=${formatValue(sourceSolute, 6)}/${formatValue(finalVolume, 4)}=${formatValue(finalConcentration, 6)}`);
    if (balanceRelativeError > BALANCE_WARNING_THRESHOLD) {
      warnings.push({
        level: 'warning',
        code: 'MATERIAL_BALANCE_MISMATCH',
        message: `给定的目标浓度和目标体积与原液量不守恒；按现有原液量计算，实际终浓度为 ${formatValue(finalConcentration, 4)}。`
      });
    }
  } else if (hasTargetConcentration) {
    solveMode = 'target_concentration';
    finalConcentration = input.targetConcentration as number;
    finalVolume = sourceSolute / finalConcentration;
    trace.push(`由目标浓度求终体积: V2=C1*V1/Ct=${formatValue(sourceSolute, 6)}/${formatValue(finalConcentration, 6)}=${formatValue(finalVolume, 4)}`);
  } else {
    solveMode = 'target_volume';
    finalVolume = input.targetVolume as number;
    finalConcentration = sourceSolute / finalVolume;
    trace.push(`由目标体积求终浓度: C2=C1*V1/Vt=${formatValue(sourceSolute, 6)}/${formatValue(finalVolume, 4)}=${formatValue(finalConcentration, 6)}`);
  }

  const diluentVolume = finalVolume - sourceVolume;
  const dilutionFactor = finalVolume / sourceVolume;
  trace.push(`稀释剂体积: Vd=V2-V1=${formatValue(finalVolume, 4)}-${formatValue(sourceVolume, 4)}=${formatValue(diluentVolume, 4)}`);
  trace.push(`稀释倍数: F=V2/V1=${formatValue(finalVolume, 4)}/${formatValue(sourceVolume, 4)}=${formatValue(dilutionFactor, 6)}`);

  return {
    toolId: 'solution-preparation',
    title: '溶液配制计算',
    inputs: input,
    normalizedInputs: [
      { key: 'mode', value: input.mode },
      { key: 'sourceConcentration', value: `${sourceConcentration}` },
      { key: 'sourceVolume', value: `${sourceVolume}` },
      { key: 'targetConcentration', value: input.targetConcentration !== undefined ? `${input.targetConcentration}` : '' },
      { key: 'targetVolume', value: input.targetVolume !== undefined ? `${input.targetVolume}` : '' }
    ],
    assumptions: [
      '浓度单位在同一次计算中保持一致',
      '体积单位在同一次计算中保持一致',
      '假设混合体积可加和，忽略体积收缩、放热和密度变化',
      `sourceStatus=${SOLUTION_PREPARATION_SOURCE_STATUS}`
    ],
    formulaTrace: trace,
    outputs: {
      mode: 'dilute',
      solveMode,
      diluentVolume,
      finalVolume,
      finalConcentration,
      dilutionFactor,
      sourceSoluteAmount: sourceSolute,
      targetSoluteAmount: targetSolute,
      balanceRelativeError,
      concentrationUnitNote: CONCENTRATION_UNIT_NOTE,
      volumeUnitNote: VOLUME_UNIT_NOTE,
      sourceStatus: SOLUTION_PREPARATION_SOURCE_STATUS
    },
    warnings,
    createdAt: new Date().toISOString()
  };
}

function calculateMix(input: SolutionPreparationInput): CalcResult<SolutionPreparationInput, SolutionPreparationOutput> {
  const ca = input.solutionAConcentration as number;
  const va = input.solutionAVolume as number;
  const cb = input.solutionBConcentration as number;
  const vb = input.solutionBVolume as number;
  const contributionA = ca * va;
  const contributionB = cb * vb;
  const mixVolume = va + vb;
  const mixConcentration = (contributionA + contributionB) / mixVolume;
  const trace: string[] = [
    `A 溶质量: CA*VA=${formatValue(ca, 6)}*${formatValue(va, 4)}=${formatValue(contributionA, 6)}`,
    `B 溶质量: CB*VB=${formatValue(cb, 6)}*${formatValue(vb, 4)}=${formatValue(contributionB, 6)}`,
    `总体积: V=VA+VB=${formatValue(va, 4)}+${formatValue(vb, 4)}=${formatValue(mixVolume, 4)}`,
    `混合浓度: C=(CA*VA+CB*VB)/(VA+VB)=(${formatValue(contributionA, 6)}+${formatValue(contributionB, 6)})/${formatValue(mixVolume, 4)}=${formatValue(mixConcentration, 6)}`
  ];

  return {
    toolId: 'solution-preparation',
    title: '溶液配制计算',
    inputs: input,
    normalizedInputs: [
      { key: 'mode', value: input.mode },
      { key: 'solutionAConcentration', value: `${ca}` },
      { key: 'solutionAVolume', value: `${va}` },
      { key: 'solutionBConcentration', value: `${cb}` },
      { key: 'solutionBVolume', value: `${vb}` }
    ],
    assumptions: [
      'A/B 浓度单位必须一致',
      'A/B 体积单位必须一致',
      '假设混合体积可加和，忽略体积收缩、放热和密度变化',
      `sourceStatus=${SOLUTION_PREPARATION_SOURCE_STATUS}`
    ],
    formulaTrace: trace,
    outputs: {
      mode: 'mix',
      solveMode: 'mix',
      mixConcentration,
      mixVolume,
      solutionAContribution: contributionA,
      solutionBContribution: contributionB,
      concentrationUnitNote: CONCENTRATION_UNIT_NOTE,
      volumeUnitNote: VOLUME_UNIT_NOTE,
      sourceStatus: SOLUTION_PREPARATION_SOURCE_STATUS
    },
    warnings: [],
    createdAt: new Date().toISOString()
  };
}

function validateDilution(input: SolutionPreparationInput, errors: ValidationIssue[]): void {
  if (!isPositiveFinite(input.sourceConcentration)) {
    errors.push({ field: 'sourceConcentration', code: 'INVALID_SOURCE_CONCENTRATION', message: '请输入大于 0 的原液浓度' });
  }
  if (!isPositiveFinite(input.sourceVolume)) {
    errors.push({ field: 'sourceVolume', code: 'INVALID_SOURCE_VOLUME', message: '请输入大于 0 的原液体积' });
  }

  const hasTargetConcentration = input.targetConcentration !== undefined;
  const hasTargetVolume = input.targetVolume !== undefined;
  if (!hasTargetConcentration && !hasTargetVolume) {
    errors.push({ field: 'target', code: 'MISSING_TARGET', message: '目标浓度或目标体积至少输入一项' });
  }
  if (hasTargetConcentration && !isPositiveFinite(input.targetConcentration)) {
    errors.push({ field: 'targetConcentration', code: 'INVALID_TARGET_CONCENTRATION', message: '目标浓度必须大于 0' });
  }
  if (hasTargetVolume && !isPositiveFinite(input.targetVolume)) {
    errors.push({ field: 'targetVolume', code: 'INVALID_TARGET_VOLUME', message: '目标体积必须大于 0' });
  }
  if (isPositiveFinite(input.targetConcentration) && isPositiveFinite(input.sourceConcentration) &&
    (input.targetConcentration as number) >= (input.sourceConcentration as number)) {
    errors.push({ field: 'targetConcentration', code: 'TARGET_NOT_DILUTE', message: '稀释模式下目标浓度必须小于原液浓度' });
  }
  if (isPositiveFinite(input.targetVolume) && isPositiveFinite(input.sourceVolume) &&
    (input.targetVolume as number) <= (input.sourceVolume as number)) {
    errors.push({ field: 'targetVolume', code: 'TARGET_VOLUME_TOO_SMALL', message: '稀释模式下目标体积必须大于原液体积' });
  }
}

function validateMix(input: SolutionPreparationInput, errors: ValidationIssue[]): void {
  if (!isNonNegativeFinite(input.solutionAConcentration)) {
    errors.push({ field: 'solutionAConcentration', code: 'INVALID_A_CONCENTRATION', message: '请输入不小于 0 的溶液 A 浓度' });
  }
  if (!isPositiveFinite(input.solutionAVolume)) {
    errors.push({ field: 'solutionAVolume', code: 'INVALID_A_VOLUME', message: '请输入大于 0 的溶液 A 体积' });
  }
  if (!isNonNegativeFinite(input.solutionBConcentration)) {
    errors.push({ field: 'solutionBConcentration', code: 'INVALID_B_CONCENTRATION', message: '请输入不小于 0 的溶液 B 浓度' });
  }
  if (!isPositiveFinite(input.solutionBVolume)) {
    errors.push({ field: 'solutionBVolume', code: 'INVALID_B_VOLUME', message: '请输入大于 0 的溶液 B 体积' });
  }
  if (isNonNegativeFinite(input.solutionAConcentration) && isNonNegativeFinite(input.solutionBConcentration) &&
    (input.solutionAConcentration as number) === 0 && (input.solutionBConcentration as number) === 0) {
    errors.push({ field: 'solutionAConcentration', code: 'ZERO_MIX_CONCENTRATION', message: 'A/B 浓度不能同时为 0' });
  }
}

function isPositiveFinite(value: number | undefined): boolean {
  return value !== undefined && Number.isFinite(value) && value > 0;
}

function isNonNegativeFinite(value: number | undefined): boolean {
  return value !== undefined && Number.isFinite(value) && value >= 0;
}

function isSupportedMode(mode: SolutionPreparationMode): boolean {
  return mode === 'dilute' || mode === 'mix';
}
