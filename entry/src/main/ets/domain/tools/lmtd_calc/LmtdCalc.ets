import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  LMTD_CALC_SOURCE,
  LMTD_CALC_SOURCE_STATUS,
  getLmtdFlowPresets
} from './LmtdCalcData';
import {
  LmtdCalcInput,
  LmtdCalcOutput,
  LmtdFlowPreset,
  LmtdFlowType
} from './LmtdCalcTypes';

export function defaultInput(): LmtdCalcInput {
  return {
    hotInlet: 150,
    hotOutlet: 90,
    coldInlet: 30,
    coldOutlet: 70,
    flowType: 'counter'
  };
}

export function getFlowPresets(): LmtdFlowPreset[] {
  return getLmtdFlowPresets();
}

export function validate(input: LmtdCalcInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  validateFinite(input.hotInlet, 'hotInlet', '热流体入口温度必须是有效数字', errors);
  validateFinite(input.hotOutlet, 'hotOutlet', '热流体出口温度必须是有效数字', errors);
  validateFinite(input.coldInlet, 'coldInlet', '冷流体入口温度必须是有效数字', errors);
  validateFinite(input.coldOutlet, 'coldOutlet', '冷流体出口温度必须是有效数字', errors);
  if (!isSupportedFlow(input.flowType)) {
    errors.push({ field: 'flowType', code: 'INVALID_FLOW_TYPE', message: '流型必须为顺流或逆流' });
  }
  if (Number.isFinite(input.hotInlet) && Number.isFinite(input.hotOutlet) && input.hotInlet <= input.hotOutlet) {
    errors.push({ field: 'hotOutlet', code: 'HOT_SIDE_NOT_COOLING', message: '热流体入口温度应高于出口温度' });
  }
  if (Number.isFinite(input.coldInlet) && Number.isFinite(input.coldOutlet) && input.coldOutlet <= input.coldInlet) {
    errors.push({ field: 'coldOutlet', code: 'COLD_SIDE_NOT_HEATING', message: '冷流体出口温度应高于入口温度' });
  }

  if (errors.length === 0) {
    const dT = terminalDifferences(input);
    if (dT.dT1 <= 0 || dT.dT2 <= 0) {
      errors.push({
        field: 'flowType',
        code: 'NON_POSITIVE_TERMINAL_DIFFERENCE',
        message: '两端温差必须均大于 0，当前温度组合存在温度交叉或夹点'
      });
    }
  }

  return { valid: errors.length === 0, errors };
}

export function calculate(input: LmtdCalcInput): CalcResult<LmtdCalcInput, LmtdCalcOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const dT = terminalDifferences(input);
  const arithmeticMean = (dT.dT1 + dT.dT2) / 2;
  const usedArithmeticLimit = Math.abs(dT.dT1 - dT.dT2) < 0.01;
  const lmtd = usedArithmeticLimit ? arithmeticMean : (dT.dT1 - dT.dT2) / Math.log(dT.dT1 / dT.dT2);
  const terminalRatio = Math.max(dT.dT1, dT.dT2) / Math.min(dT.dT1, dT.dT2);
  const amtdErrorPercent = (arithmeticMean - lmtd) / lmtd * 100;
  const flowLabel = flowName(input.flowType);

  return {
    toolId: 'lmtd-calc',
    title: 'LMTD 对数平均温差',
    inputs: input,
    normalizedInputs: [
      { key: 'flowType', value: flowLabel },
      { key: 'hotInlet', value: `${formatValue(input.hotInlet, 2)} degC` },
      { key: 'hotOutlet', value: `${formatValue(input.hotOutlet, 2)} degC` },
      { key: 'coldInlet', value: `${formatValue(input.coldInlet, 2)} degC` },
      { key: 'coldOutlet', value: `${formatValue(input.coldOutlet, 2)} degC` }
    ],
    assumptions: [
      `${flowLabel}换热器端差计算。`,
      '稳态换热，冷热流体温度沿程单调变化。',
      'V1 仅计算顺流/逆流 LMTD；多壳程、多管程和交叉流需另用温差修正系数 Ft。',
      `sourceStatus=${LMTD_CALC_SOURCE_STATUS}`
    ],
    formulaTrace: [
      input.flowType === 'parallel' ?
        `顺流: dT1=Th,in-Tc,in=${formatValue(input.hotInlet, 3)}-${formatValue(input.coldInlet, 3)}=${formatValue(dT.dT1, 3)} K` :
        `逆流: dT1=Th,in-Tc,out=${formatValue(input.hotInlet, 3)}-${formatValue(input.coldOutlet, 3)}=${formatValue(dT.dT1, 3)} K`,
      input.flowType === 'parallel' ?
        `顺流: dT2=Th,out-Tc,out=${formatValue(input.hotOutlet, 3)}-${formatValue(input.coldOutlet, 3)}=${formatValue(dT.dT2, 3)} K` :
        `逆流: dT2=Th,out-Tc,in=${formatValue(input.hotOutlet, 3)}-${formatValue(input.coldInlet, 3)}=${formatValue(dT.dT2, 3)} K`,
      usedArithmeticLimit ?
        `dT1 与 dT2 几乎相等，LMTD 取算术平均 ${(formatValue(arithmeticMean, 3))} K` :
        `LMTD=(dT1-dT2)/ln(dT1/dT2)=(${formatValue(dT.dT1, 3)}-${formatValue(dT.dT2, 3)})/ln(${formatValue(dT.dT1, 3)}/${formatValue(dT.dT2, 3)})=${formatValue(lmtd, 3)} K`,
      `AMTD=(dT1+dT2)/2=(${formatValue(dT.dT1, 3)}+${formatValue(dT.dT2, 3)})/2=${formatValue(arithmeticMean, 3)} K`,
      `AMTD 相对 LMTD 偏差=(AMTD-LMTD)/LMTD=${formatValue(amtdErrorPercent, 3)}%`
    ],
    outputs: {
      terminalDifference1: dT.dT1,
      terminalDifference2: dT.dT2,
      lmtd,
      arithmeticMean,
      terminalRatio,
      amtdErrorPercent,
      usedArithmeticLimit,
      flowLabel,
      sourceStatus: LMTD_CALC_SOURCE_STATUS
    },
    warnings: buildWarnings(input, dT.dT1, dT.dT2, terminalRatio, amtdErrorPercent),
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<LmtdCalcInput, LmtdCalcOutput>): FormattedResult {
  return {
    primary: {
      label: '对数平均温差 LMTD',
      value: formatValue(result.outputs.lmtd, 2),
      unit: 'K',
      statusText: result.outputs.flowLabel
    },
    secondary: [
      { label: '端差 dT1', value: formatValue(result.outputs.terminalDifference1, 2), unit: 'K' },
      { label: '端差 dT2', value: formatValue(result.outputs.terminalDifference2, 2), unit: 'K' },
      { label: '算术平均 AMTD', value: formatValue(result.outputs.arithmeticMean, 2), unit: 'K' },
      { label: '端差比', value: formatValue(result.outputs.terminalRatio, 3), unit: '' },
      { label: 'AMTD 偏差', value: formatValue(result.outputs.amtdErrorPercent, 3), unit: '%' }
    ],
    trace: result.formulaTrace,
    source: `${LMTD_CALC_SOURCE}; status=${result.outputs.sourceStatus}`
  };
}

export function formatInputSummary(input: LmtdCalcInput): string {
  return `${flowName(input.flowType)}, Th=${formatValue(input.hotInlet, 1)}->${formatValue(input.hotOutlet, 1)} degC, Tc=${formatValue(input.coldInlet, 1)}->${formatValue(input.coldOutlet, 1)} degC`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? (fixed.replace(/0+$/, '').replace(/\.$/, '') || '0') : fixed;
}

interface TerminalDifferences {
  dT1: number;
  dT2: number;
}

function terminalDifferences(input: LmtdCalcInput): TerminalDifferences {
  if (input.flowType === 'parallel') {
    return {
      dT1: input.hotInlet - input.coldInlet,
      dT2: input.hotOutlet - input.coldOutlet
    };
  }
  return {
    dT1: input.hotInlet - input.coldOutlet,
    dT2: input.hotOutlet - input.coldInlet
  };
}

function buildWarnings(input: LmtdCalcInput, dT1: number, dT2: number, ratio: number, amtdErrorPercent: number): CalcWarning[] {
  const warnings: CalcWarning[] = [
    {
      level: 'info',
      code: 'LMTD_SCOPE',
      message: 'LMTD 适用于顺流/逆流基本温差计算；复杂流程应再乘以温差修正系数 Ft。'
    }
  ];
  if (Math.min(dT1, dT2) < 5) {
    warnings.push({
      level: 'warning',
      code: 'SMALL_TERMINAL_DIFFERENCE',
      message: `最小端差 ${formatValue(Math.min(dT1, dT2), 2)} K 较小，可能接近夹点或需要较大换热面积。`
    });
  }
  if (ratio >= 1.7) {
    warnings.push({
      level: 'warning',
      code: 'AMTD_APPROXIMATION_ERROR',
      message: `端差比 ${formatValue(ratio, 3)} 较大，AMTD 相对 LMTD 偏差约 ${formatValue(amtdErrorPercent, 2)}%，不宜用算术平均替代。`
    });
  } else {
    warnings.push({
      level: 'info',
      code: 'AMTD_APPROXIMATION_SMALL',
      message: `端差比 ${formatValue(ratio, 3)} 小于 1.7，AMTD 近似误差约 ${formatValue(amtdErrorPercent, 2)}%。`
    });
  }
  if (input.flowType === 'parallel') {
    warnings.push({
      level: 'info',
      code: 'PARALLEL_FLOW_SELECTED',
      message: '顺流 LMTD 通常低于相同端温的逆流布置，请结合设备布置复核。'
    });
  }
  return warnings;
}

function flowName(flowType: LmtdFlowType): string {
  return flowType === 'parallel' ? '顺流' : '逆流';
}

function isSupportedFlow(flowType: LmtdFlowType): boolean {
  return flowType === 'parallel' || flowType === 'counter';
}

function validateFinite(value: number, field: string, message: string, errors: ValidationIssue[]): void {
  if (!Number.isFinite(value)) {
    errors.push({ field, code: 'INVALID_NUMBER', message });
  }
}
