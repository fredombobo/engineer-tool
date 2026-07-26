import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  findLmtdCorrectionPreset,
  getLmtdCorrectionPresets,
  LMTD_CORRECTION_SOURCE,
  LMTD_CORRECTION_SOURCE_STATUS
} from './LmtdCorrectionData';
import {
  LmtdCorrectionInput,
  LmtdCorrectionOutput,
  LmtdCorrectionPreset,
  LmtdCorrectionType
} from './LmtdCorrectionTypes';

const CORRECTION_EPSILON = 1e-8;

export function defaultInput(): LmtdCorrectionInput {
  return {
    hotInlet: 150,
    hotOutlet: 90,
    coldInlet: 30,
    coldOutlet: 70,
    correctionType: 'shellTube1'
  };
}

export function getCorrectionPresets(): LmtdCorrectionPreset[] {
  return getLmtdCorrectionPresets();
}

export function validate(input: LmtdCorrectionInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  validateFinite(input.hotInlet, 'hotInlet', '热流体入口温度必须是有效数字', errors);
  validateFinite(input.hotOutlet, 'hotOutlet', '热流体出口温度必须是有效数字', errors);
  validateFinite(input.coldInlet, 'coldInlet', '冷流体入口温度必须是有效数字', errors);
  validateFinite(input.coldOutlet, 'coldOutlet', '冷流体出口温度必须是有效数字', errors);
  if (!isSupportedType(input.correctionType)) {
    errors.push({ field: 'correctionType', code: 'INVALID_CORRECTION_TYPE', message: '换热器类型不在支持范围内' });
  }
  if (Number.isFinite(input.hotInlet) && Number.isFinite(input.hotOutlet) && input.hotInlet <= input.hotOutlet) {
    errors.push({ field: 'hotOutlet', code: 'HOT_SIDE_NOT_COOLING', message: '热流体入口温度应高于出口温度' });
  }
  if (Number.isFinite(input.coldInlet) && Number.isFinite(input.coldOutlet) && input.coldOutlet <= input.coldInlet) {
    errors.push({ field: 'coldOutlet', code: 'COLD_SIDE_NOT_HEATING', message: '冷流体出口温度应高于入口温度' });
  }
  if (Number.isFinite(input.hotInlet) && Number.isFinite(input.coldInlet) && input.hotInlet <= input.coldInlet) {
    errors.push({ field: 'hotInlet', code: 'HOT_INLET_NOT_ABOVE_COLD_INLET', message: '热流体入口温度应高于冷流体入口温度' });
  }

  if (errors.length === 0) {
    const params = correctionParameters(input);
    if (params.dT1 <= 0 || params.dT2 <= 0) {
      errors.push({
        field: 'coldOutlet',
        code: 'NON_POSITIVE_COUNTERFLOW_TERMINAL_DIFFERENCE',
        message: '逆流端温差必须均大于 0，当前温度组合存在温度交叉或夹点'
      });
    }
    if (params.P <= 0 || params.P >= 1) {
      errors.push({ field: 'coldOutlet', code: 'P_OUT_OF_RANGE', message: '温度效率 P 应位于 (0, 1) 区间' });
    }
    if (params.R <= 0) {
      errors.push({ field: 'hotOutlet', code: 'R_OUT_OF_RANGE', message: '热容量比 R 应大于 0' });
    }
    if (params.P * params.R >= 1) {
      errors.push({ field: 'hotOutlet', code: 'TEMPERATURE_CROSS_BY_PR', message: 'P*R 必须小于 1，否则热端出口已低于冷端入口' });
    }
    if (errors.length === 0) {
      const correctionFactor = calculateCorrectionFactor(params.P, params.R, input.correctionType);
      if (!Number.isFinite(correctionFactor) || correctionFactor <= 0 || correctionFactor > 1 + 1e-6) {
        errors.push({
          field: 'correctionType',
          code: 'CORRELATION_OUT_OF_RANGE',
          message: '当前 P/R 与换热器类型组合超出修正系数公式的有效范围'
        });
      }
    }
  }

  return { valid: errors.length === 0, errors };
}

export function calculate(input: LmtdCorrectionInput): CalcResult<LmtdCorrectionInput, LmtdCorrectionOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const params = correctionParameters(input);
  const correctionFactor = Math.min(1, calculateCorrectionFactor(params.P, params.R, input.correctionType));
  const correctedLmtd = params.lmtd * correctionFactor;
  const preset = findLmtdCorrectionPreset(input.correctionType);
  const typeName = preset ? preset.name : input.correctionType;

  return {
    toolId: 'lmtd-correction',
    title: '温差修正系数 Ft',
    inputs: input,
    normalizedInputs: [
      { key: 'type', value: typeName },
      { key: 'hotInlet', value: `${formatValue(input.hotInlet, 2)} degC` },
      { key: 'hotOutlet', value: `${formatValue(input.hotOutlet, 2)} degC` },
      { key: 'coldInlet', value: `${formatValue(input.coldInlet, 2)} degC` },
      { key: 'coldOutlet', value: `${formatValue(input.coldOutlet, 2)} degC` }
    ],
    assumptions: [
      `${typeName} LMTD correction-factor estimate.`,
      'P=(Tc,out-Tc,in)/(Th,in-Tc,in), R=(Th,in-Th,out)/(Tc,out-Tc,in).',
      'Base LMTD is calculated from counter-flow terminal temperature differences before applying Ft.',
      'Cross-flow correlations are simplified reference approximations; use vendor/TEMA/HEI charts for formal design.',
      `sourceStatus=${LMTD_CORRECTION_SOURCE_STATUS}`
    ],
    formulaTrace: [
      `P=(Tc,out-Tc,in)/(Th,in-Tc,in)=(${formatValue(input.coldOutlet, 3)}-${formatValue(input.coldInlet, 3)})/(${formatValue(input.hotInlet, 3)}-${formatValue(input.coldInlet, 3)})=${formatValue(params.P, 5)}`,
      `R=(Th,in-Th,out)/(Tc,out-Tc,in)=(${formatValue(input.hotInlet, 3)}-${formatValue(input.hotOutlet, 3)})/(${formatValue(input.coldOutlet, 3)}-${formatValue(input.coldInlet, 3)})=${formatValue(params.R, 5)}`,
      `Counter-flow dT1=Th,in-Tc,out=${formatValue(input.hotInlet, 3)}-${formatValue(input.coldOutlet, 3)}=${formatValue(params.dT1, 3)} K`,
      `Counter-flow dT2=Th,out-Tc,in=${formatValue(input.hotOutlet, 3)}-${formatValue(input.coldInlet, 3)}=${formatValue(params.dT2, 3)} K`,
      params.usedArithmeticLimit ?
        `dT1 and dT2 are nearly equal; LMTD=(dT1+dT2)/2=${formatValue(params.lmtd, 3)} K` :
        `LMTD=(dT1-dT2)/ln(dT1/dT2)=(${formatValue(params.dT1, 3)}-${formatValue(params.dT2, 3)})/ln(${formatValue(params.dT1, 3)}/${formatValue(params.dT2, 3)})=${formatValue(params.lmtd, 3)} K`,
      `${correctionTraceLabel(input.correctionType)} gives Ft=${formatValue(correctionFactor, 5)}`,
      `LMTD_corr=LMTD*Ft=${formatValue(params.lmtd, 3)}*${formatValue(correctionFactor, 5)}=${formatValue(correctedLmtd, 3)} K`
    ],
    outputs: {
      temperatureEffectiveness: params.P,
      heatCapacityRatio: params.R,
      correctionFactor,
      lmtd: params.lmtd,
      correctedLmtd,
      terminalDifference1: params.dT1,
      terminalDifference2: params.dT2,
      usedArithmeticLimit: params.usedArithmeticLimit,
      typeName,
      sourceStatus: LMTD_CORRECTION_SOURCE_STATUS
    },
    warnings: buildWarnings(input, params.P, params.R, correctionFactor),
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<LmtdCorrectionInput, LmtdCorrectionOutput>): FormattedResult {
  return {
    primary: {
      label: '修正后 LMTD',
      value: formatValue(result.outputs.correctedLmtd, 2),
      unit: 'K',
      statusText: `Ft=${formatValue(result.outputs.correctionFactor, 4)}`
    },
    secondary: [
      { label: '修正系数 Ft', value: formatValue(result.outputs.correctionFactor, 4), unit: '' },
      { label: '逆流 LMTD', value: formatValue(result.outputs.lmtd, 2), unit: 'K' },
      { label: '温度效率 P', value: formatValue(result.outputs.temperatureEffectiveness, 4), unit: '' },
      { label: '热容量比 R', value: formatValue(result.outputs.heatCapacityRatio, 4), unit: '' },
      { label: '端温差 dT1', value: formatValue(result.outputs.terminalDifference1, 2), unit: 'K' },
      { label: '端温差 dT2', value: formatValue(result.outputs.terminalDifference2, 2), unit: 'K' }
    ],
    trace: result.formulaTrace,
    source: `${LMTD_CORRECTION_SOURCE}; status=${result.outputs.sourceStatus}`
  };
}

export function formatInputSummary(input: LmtdCorrectionInput): string {
  const preset = findLmtdCorrectionPreset(input.correctionType);
  const typeName = preset ? preset.name : input.correctionType;
  return `${typeName}, Th=${formatValue(input.hotInlet, 1)}->${formatValue(input.hotOutlet, 1)} degC, Tc=${formatValue(input.coldInlet, 1)}->${formatValue(input.coldOutlet, 1)} degC`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? (fixed.replace(/0+$/, '').replace(/\.$/, '') || '0') : fixed;
}

export function calculateCorrectionFactor(P: number, R: number, type: LmtdCorrectionType): number {
  if (P <= 0 || P >= 1 || R <= 0 || P * R >= 1) {
    return NaN;
  }

  if (type === 'shellTube1') {
    return shellTubeOnePassFactor(P, R);
  }
  if (type === 'shellTube2') {
    const onePassFactor = shellTubeOnePassFactor(P, R);
    return Number.isFinite(onePassFactor) && onePassFactor > 0 ? Math.sqrt(onePassFactor) : NaN;
  }
  if (type === 'crossFlowBothMixed') {
    if (Math.abs(R - 1) < 0.001) {
      const denominator = 1 / (0.5 * P) - 0.5;
      return denominator > 0 ? clampUnit(1 - Math.exp(-1 / denominator)) : NaN;
    }
    return clampUnit(Math.max(0.7, 1 - P * (1 + R) * 0.1));
  }
  if (type === 'crossFlowOneMixed') {
    return clampUnit(Math.max(0.75, 1 - P * R * 0.08));
  }
  return NaN;
}

interface CorrectionParameters {
  P: number;
  R: number;
  dT1: number;
  dT2: number;
  lmtd: number;
  usedArithmeticLimit: boolean;
}

function correctionParameters(input: LmtdCorrectionInput): CorrectionParameters {
  const P = (input.coldOutlet - input.coldInlet) / (input.hotInlet - input.coldInlet);
  const R = (input.hotInlet - input.hotOutlet) / (input.coldOutlet - input.coldInlet);
  const dT1 = input.hotInlet - input.coldOutlet;
  const dT2 = input.hotOutlet - input.coldInlet;
  const usedArithmeticLimit = Math.abs(dT1 - dT2) < 0.01;
  const lmtd = usedArithmeticLimit ? (dT1 + dT2) / 2 : (dT1 - dT2) / Math.log(dT1 / dT2);
  return { P, R, dT1, dT2, lmtd, usedArithmeticLimit };
}

function shellTubeOnePassFactor(P: number, R: number): number {
  const sq = Math.sqrt(R * R + 1);
  if (Math.abs(R - 1) < CORRECTION_EPSILON) {
    const sqrt2 = Math.sqrt(2);
    const denominator = Math.log((2 - P * (2 - sqrt2)) / (2 - P * (2 + sqrt2)));
    return Math.abs(denominator) < CORRECTION_EPSILON ? NaN : (sqrt2 * P / (1 - P)) / denominator;
  }

  const numeratorArgument = (1 - P) / (1 - P * R);
  const denominatorNumerator = 2 - P * (R + 1 - sq);
  const denominatorDenominator = 2 - P * (R + 1 + sq);
  if (numeratorArgument <= 0 || denominatorNumerator <= 0 || denominatorDenominator <= 0) {
    return NaN;
  }
  const numerator = Math.log(numeratorArgument);
  const denominator = Math.log(denominatorNumerator / denominatorDenominator);
  if (Math.abs(denominator) < CORRECTION_EPSILON) {
    return NaN;
  }
  return (sq / (R - 1)) * (numerator / denominator);
}

function buildWarnings(input: LmtdCorrectionInput, P: number, R: number, correctionFactor: number): CalcWarning[] {
  const warnings: CalcWarning[] = [
    {
      level: 'info',
      code: 'CORRECTION_FACTOR_SCOPE',
      message: 'Ft 修正系数用于初步热设计筛查；正式换热器设计需结合 TEMA/HEI 图表、厂家数据、相变、污垢热阻和压降复核。'
    }
  ];
  if (input.correctionType === 'crossFlowBothMixed' || input.correctionType === 'crossFlowOneMixed') {
    warnings.push({
      level: 'warning',
      code: 'CROSS_FLOW_APPROXIMATION',
      message: '交叉流 Ft 当前沿用参考项目近似式，未替代标准图表或厂家选型软件。'
    });
  }
  if (input.correctionType === 'shellTube2') {
    warnings.push({
      level: 'info',
      code: 'SHELL_TUBE_TWO_PASS_APPROXIMATION',
      message: '2 壳程/4 管程当前按参考项目 sqrt(F1) 近似处理，复杂壳程布置需查标准图表。'
    });
  }
  if (correctionFactor < 0.75) {
    warnings.push({
      level: 'warning',
      code: 'LOW_CORRECTION_FACTOR',
      message: `Ft=${formatValue(correctionFactor, 3)} 偏低，通常建议调整流程布置或温度方案后再进行面积估算。`
    });
  } else {
    warnings.push({
      level: 'info',
      code: 'CORRECTION_FACTOR_ACCEPTABLE',
      message: `Ft=${formatValue(correctionFactor, 3)}，高于常用初筛下限 0.75。`
    });
  }
  if (P > 0.8) {
    warnings.push({
      level: 'warning',
      code: 'HIGH_TEMPERATURE_EFFECTIVENESS',
      message: `P=${formatValue(P, 3)} 较高，可能接近温度交叉或需要更大换热面积。`
    });
  }
  if (R < 0.2 || R > 5) {
    warnings.push({
      level: 'warning',
      code: 'EXTREME_HEAT_CAPACITY_RATIO',
      message: `R=${formatValue(R, 3)} 位于常见图表边界附近，建议用标准 Ft 图或厂家软件复核。`
    });
  }
  return warnings;
}

function correctionTraceLabel(type: LmtdCorrectionType): string {
  if (type === 'shellTube1') {
    return 'Bowman 1 shell / 2 tube-pass equation';
  }
  if (type === 'shellTube2') {
    return 'Reference 2 shell / 4 tube-pass sqrt(F1) approximation';
  }
  if (type === 'crossFlowBothMixed') {
    return 'Reference cross-flow both-mixed approximation';
  }
  return 'Reference cross-flow one-mixed approximation';
}

function clampUnit(value: number): number {
  if (!Number.isFinite(value)) {
    return NaN;
  }
  return Math.min(1, Math.max(0, value));
}

function validateFinite(value: number, field: string, message: string, errors: ValidationIssue[]): void {
  if (!Number.isFinite(value)) {
    errors.push({ field, code: 'INVALID_NUMBER', message });
  }
}

function isSupportedType(type: LmtdCorrectionType): boolean {
  return type === 'shellTube1' || type === 'shellTube2' || type === 'crossFlowBothMixed' || type === 'crossFlowOneMixed';
}
