import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  CONTROL_VALVE_CV_SOURCE,
  CONTROL_VALVE_CV_SOURCE_STATUS,
  GAS_CONSTANT,
  GAS_STEAM_N6,
  LIQUID_CV_SI_FACTOR,
  findControlValveMediaPreset,
  getControlValveMediaPresets
} from './ControlValveCvData';
import {
  ControlValveCvInput,
  ControlValveCvOutput,
  ControlValveMediaPreset,
  FluidPhase
} from './ControlValveCvTypes';

export function defaultInput(): ControlValveCvInput {
  const preset = getControlValveMediaPresets()[0];
  return inputFromPreset(preset);
}

export function getMediaPresets(): ControlValveMediaPreset[] {
  return getControlValveMediaPresets();
}

export function inputFromPreset(preset: ControlValveMediaPreset): ControlValveCvInput {
  return {
    phase: preset.phase,
    flow: preset.flow,
    p1: preset.p1,
    p2: preset.p2,
    t1: preset.t1,
    sg: preset.sg,
    mw: preset.mw,
    k: preset.k,
    superheat: preset.superheat,
    pc: preset.pc,
    pv: preset.pv,
    fl: preset.fl,
    xT: preset.xT,
    mediumId: preset.id
  };
}

export function validate(input: ControlValveCvInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  if (!isSupportedPhase(input.phase)) {
    errors.push({ field: 'phase', code: 'INVALID_PHASE', message: '请选择液体、气体或蒸汽工况' });
  }
  validatePositive(input.flow, 'flow', '质量流量 W 应大于 0 kg/h', errors);
  validatePositive(input.p1, 'p1', '上游压力 P1 应大于 0 kPa(abs)', errors);
  if (!Number.isFinite(input.p2) || input.p2 < 0) {
    errors.push({ field: 'p2', code: 'INVALID_DOWNSTREAM_PRESSURE', message: '下游压力 P2 应大于或等于 0 kPa(abs)' });
  }
  if (Number.isFinite(input.p1) && Number.isFinite(input.p2) && input.p2 >= input.p1) {
    errors.push({ field: 'p2', code: 'DOWNSTREAM_NOT_LOWER', message: '下游压力 P2 必须小于上游压力 P1' });
  }
  validatePositive(input.t1, 't1', '上游温度 T1 应大于 0 K', errors);

  if (input.phase === 'liquid') {
    validatePositive(input.sg, 'sg', '液体相对密度 SG 应大于 0', errors);
    validateCoefficient(input.fl, 'fl', '液体压力恢复系数 FL 应大于 0 且不大于 1', errors);
    if (input.pv !== undefined && (!Number.isFinite(input.pv) || input.pv < 0)) {
      errors.push({ field: 'pv', code: 'INVALID_VAPOR_PRESSURE', message: '液体蒸汽压 Pv 应大于或等于 0 kPa(abs)' });
    }
    if (input.pc !== undefined && (!Number.isFinite(input.pc) || input.pc <= 0)) {
      errors.push({ field: 'pc', code: 'INVALID_CRITICAL_PRESSURE', message: '液体临界压力 Pc 应大于 0 kPa(abs)' });
    }
    if (isPositiveFinite(input.pv) && isPositiveFinite(input.pc) && (input.pv as number) >= (input.pc as number)) {
      errors.push({ field: 'pc', code: 'PV_NOT_BELOW_PC', message: '蒸汽压 Pv 应小于临界压力 Pc' });
    }
    if (isPositiveFinite(input.pv) && isPositiveFinite(input.pc) && Number.isFinite(input.p1)) {
      const ff = liquidCriticalPressureRatio(input.pv as number, input.pc as number);
      const fl = input.fl as number;
      const dpMax = fl * fl * (input.p1 - ff * (input.pv as number));
      if (dpMax <= 0) {
        errors.push({ field: 'p1', code: 'LIQUID_FLASHING_LIMIT_INVALID', message: 'P1 必须大于 FF*Pv，才能按液体阻塞流公式计算' });
      }
    }
  } else if (input.phase === 'gas' || input.phase === 'steam') {
    validatePositive(input.mw, 'mw', '分子量 MW 应大于 0 g/mol', errors);
    validateCoefficient(input.xT, 'xT', '压差比系数 xT 应大于 0 且不大于 1', errors);
    if (input.k !== undefined && (!Number.isFinite(input.k) || input.k <= 0)) {
      errors.push({ field: 'k', code: 'INVALID_SPECIFIC_HEAT_RATIO', message: '比热比 k 应大于 0' });
    }
    if (input.superheat !== undefined && (!Number.isFinite(input.superheat) || input.superheat < 0)) {
      errors.push({ field: 'superheat', code: 'INVALID_SUPERHEAT', message: '过热度不应为负数' });
    }
  }

  return { valid: errors.length === 0, errors };
}

export function calculate(input: ControlValveCvInput): CalcResult<ControlValveCvInput, ControlValveCvOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const branch = input.phase === 'liquid' ? calculateLiquid(input) :
    input.phase === 'gas' ? calculateGas(input) : calculateSteam(input);
  const warnings = buildWarnings(input, branch.isChoked, branch.cv);
  const fl = input.phase === 'liquid' ? (input.fl as number) : 0;
  const xT = input.phase === 'liquid' ? 0 : (input.xT as number);
  const xRatio = (input.p1 - input.p2) / input.p1;
  const phaseLabel = phaseName(input.phase);

  return {
    toolId: 'control-valve-cv',
    title: '调节阀 Cv 计算',
    inputs: input,
    normalizedInputs: [
      { key: 'phase', value: phaseLabel },
      { key: 'flow', value: `${input.flow} kg/h` },
      { key: 'p1', value: `${input.p1} kPa(abs)` },
      { key: 'p2', value: `${input.p2} kPa(abs)` },
      { key: 't1', value: `${input.t1} K` },
      { key: 'sg', value: input.sg !== undefined ? `${input.sg}` : '--' },
      { key: 'mw', value: input.mw !== undefined ? `${input.mw} g/mol` : '--' },
      { key: 'k', value: input.k !== undefined ? `${input.k}` : '--' },
      { key: 'FL', value: input.fl !== undefined ? `${input.fl}` : '--' },
      { key: 'xT', value: input.xT !== undefined ? `${input.xT}` : '--' }
    ],
    assumptions: [
      '按 ISA 75.01.01-2012 控制阀 Cv 估算公式迁移。',
      `液体采用 Cv=Q[m3/h]*sqrt(SG/dP[kPa])*${LIQUID_CV_SI_FACTOR}，工程审查已修正原 10 倍偏差。`,
      `气体/蒸汽采用 Cv=W/(N6*Y*sqrt(x*P1*rho1))，N6=${GAS_STEAM_N6}。`,
      'FL 与 xT 必须取自具体阀型/行程的厂家数据；预设值仅用于初步估算，未做管件几何、噪声、闪蒸损伤或阀门开度曲线修正。',
      '饱和蒸汽密度按理想气体近似，正式选型应使用蒸汽表或状态方程复核。',
      `sourceStatus=${CONTROL_VALVE_CV_SOURCE_STATUS}`
    ],
    formulaTrace: branch.trace,
    outputs: {
      cv: branch.cv,
      deltaP: input.p1 - input.p2,
      isChoked: branch.isChoked,
      fl,
      xT,
      xRatio,
      xCalc: branch.xCalc,
      yExpansion: branch.yExpansion,
      fk: branch.fk,
      upstreamDensity: branch.upstreamDensity,
      volumetricFlow: branch.volumetricFlow,
      phaseLabel,
      sourceStatus: CONTROL_VALVE_CV_SOURCE_STATUS
    },
    warnings,
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<ControlValveCvInput, ControlValveCvOutput>): FormattedResult {
  return {
    primary: {
      label: `${result.outputs.phaseLabel} Cv值`,
      value: formatValue(result.outputs.cv, 3),
      unit: '',
      statusText: result.outputs.isChoked ? '阻塞流，需复核' : '非阻塞流'
    },
    secondary: [
      { label: '压差 dP', value: formatValue(result.outputs.deltaP, 2), unit: 'kPa' },
      { label: 'x=dP/P1', value: formatValue(result.outputs.xRatio, 4), unit: '' },
      { label: '计算 x', value: formatValue(result.outputs.xCalc, 4), unit: '' },
      { label: result.inputs.phase === 'liquid' ? 'FL' : 'xT', value: formatValue(result.inputs.phase === 'liquid' ? result.outputs.fl : result.outputs.xT, 3), unit: '' },
      { label: '膨胀系数 Y', value: formatValue(result.outputs.yExpansion, 4), unit: '' },
      { label: '上游密度', value: formatValue(result.outputs.upstreamDensity, 4), unit: 'kg/m3' }
    ],
    trace: result.formulaTrace,
    source: `${CONTROL_VALVE_CV_SOURCE}; status=${result.outputs.sourceStatus}`
  };
}

export function formatInputSummary(input: ControlValveCvInput): string {
  return `${phaseName(input.phase)}, W=${formatValue(input.flow, 1)} kg/h, P1=${formatValue(input.p1, 1)} kPa(abs), P2=${formatValue(input.p2, 1)} kPa(abs), T1=${formatValue(input.t1, 2)} K`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? (fixed.replace(/0+$/, '').replace(/\.$/, '') || '0') : fixed;
}

interface BranchResult {
  cv: number;
  isChoked: boolean;
  xCalc: number;
  yExpansion: number;
  fk: number;
  upstreamDensity: number;
  volumetricFlow: number;
  trace: string[];
}

function calculateLiquid(input: ControlValveCvInput): BranchResult {
  const sg = input.sg as number;
  const deltaP = input.p1 - input.p2;
  const density = sg * 1000;
  const fl = input.fl as number;
  const volumetricFlow = input.flow / density;
  const trace: string[] = [
    '液体工况: ISA 75.01.01 液体非阻塞/阻塞流估算',
    `dP = P1 - P2 = ${formatValue(input.p1, 3)} - ${formatValue(input.p2, 3)} = ${formatValue(deltaP, 3)} kPa`,
    `rho = SG*1000 = ${formatValue(sg, 4)}*1000 = ${formatValue(density, 3)} kg/m3`,
    `Q = W/rho = ${formatValue(input.flow, 3)}/${formatValue(density, 3)} = ${formatValue(volumetricFlow, 5)} m3/h`
  ];
  let isChoked = false;
  let dpCalc = deltaP;

  if (isPositiveFinite(input.pv) && isPositiveFinite(input.pc)) {
    const pv = input.pv as number;
    const pc = input.pc as number;
    const ff = liquidCriticalPressureRatio(pv, pc);
    const dpMax = fl * fl * (input.p1 - ff * pv);
    trace.push(`FF = 0.96 - 0.28*sqrt(Pv/Pc) = 0.96 - 0.28*sqrt(${formatValue(pv, 4)}/${formatValue(pc, 4)}) = ${formatValue(ff, 4)}`);
    trace.push(`dPmax = FL^2*(P1-FF*Pv) = ${formatValue(fl, 3)}^2*(${formatValue(input.p1, 3)}-${formatValue(ff, 4)}*${formatValue(pv, 4)}) = ${formatValue(dpMax, 3)} kPa`);
    if (deltaP > dpMax) {
      isChoked = true;
      dpCalc = dpMax;
      trace.push(`阻塞流修正: dP ${formatValue(deltaP, 3)} > dPmax ${formatValue(dpMax, 3)}，Cv计算使用 dPmax。`);
    }
  } else {
    trace.push('未提供 Pv/Pc，液体阻塞流上限未计算。');
  }

  const cv = volumetricFlow * Math.sqrt(sg / dpCalc) * LIQUID_CV_SI_FACTOR;
  trace.push(`Cv = Q*sqrt(SG/dPcalc)*${LIQUID_CV_SI_FACTOR} = ${formatValue(volumetricFlow, 5)}*sqrt(${formatValue(sg, 4)}/${formatValue(dpCalc, 3)})*${LIQUID_CV_SI_FACTOR} = ${formatValue(cv, 3)}`);
  return {
    cv,
    isChoked,
    xCalc: dpCalc / input.p1,
    yExpansion: 1,
    fk: 1,
    upstreamDensity: density,
    volumetricFlow,
    trace
  };
}

function calculateGas(input: ControlValveCvInput): BranchResult {
  return calculateCompressible(input, '气体', input.mw as number, input.k !== undefined ? input.k : 1.4, input.xT as number);
}

function calculateSteam(input: ControlValveCvInput): BranchResult {
  const superheat = input.superheat !== undefined ? input.superheat : 0;
  const kappa = input.k !== undefined ? input.k : (superheat > 0 ? 1.30 : 1.33);
  return calculateCompressible(input, '蒸汽', input.mw !== undefined ? input.mw : 18.015, kappa, input.xT as number);
}

function calculateCompressible(input: ControlValveCvInput, label: string, mw: number, kappa: number, xT: number): BranchResult {
  const deltaP = input.p1 - input.p2;
  const x = deltaP / input.p1;
  const fk = kappa / 1.4;
  const xCritical = fk * xT;
  let isChoked = false;
  let xCalc = x;
  let yExpansion = 1;
  const trace: string[] = [
    `${label}工况: ISA 75.01.01-2012 可压缩流体估算`,
    `dP = P1 - P2 = ${formatValue(input.p1, 3)} - ${formatValue(input.p2, 3)} = ${formatValue(deltaP, 3)} kPa`,
    `x = dP/P1 = ${formatValue(deltaP, 3)}/${formatValue(input.p1, 3)} = ${formatValue(x, 4)}`,
    `Fk = k/1.4 = ${formatValue(kappa, 4)}/1.4 = ${formatValue(fk, 4)}, xT=${formatValue(xT, 3)}, Fk*xT=${formatValue(xCritical, 4)}`
  ];

  if (x >= xCritical) {
    isChoked = true;
    xCalc = xCritical;
    yExpansion = 0.667;
    trace.push(`阻塞流: x ${formatValue(x, 4)} >= Fk*xT ${formatValue(xCritical, 4)}，使用 xcalc=${formatValue(xCalc, 4)}，Y=0.667。`);
  } else {
    yExpansion = 1 - x / (3 * xCritical);
    trace.push(`Y = 1 - x/(3*Fk*xT) = 1 - ${formatValue(x, 4)}/(3*${formatValue(xCritical, 4)}) = ${formatValue(yExpansion, 4)}`);
  }

  const upstreamDensity = input.p1 * mw / (GAS_CONSTANT * input.t1);
  const cv = input.flow / (GAS_STEAM_N6 * yExpansion * Math.sqrt(xCalc * input.p1 * upstreamDensity));
  trace.push(`rho1 = P1*MW/(R*T1) = ${formatValue(input.p1, 3)}*${formatValue(mw, 4)}/(${formatValue(GAS_CONSTANT, 3)}*${formatValue(input.t1, 3)}) = ${formatValue(upstreamDensity, 4)} kg/m3`);
  trace.push(`Cv = W/(N6*Y*sqrt(xcalc*P1*rho1)) = ${formatValue(input.flow, 3)}/(${formatValue(GAS_STEAM_N6, 3)}*${formatValue(yExpansion, 4)}*sqrt(${formatValue(xCalc, 4)}*${formatValue(input.p1, 3)}*${formatValue(upstreamDensity, 4)})) = ${formatValue(cv, 3)}`);
  if (input.phase === 'steam' && (!isPositiveFinite(input.superheat))) {
    trace.push('饱和蒸汽密度使用理想气体近似，正式选型应查蒸汽表复核。');
  }

  return {
    cv,
    isChoked,
    xCalc,
    yExpansion,
    fk,
    upstreamDensity,
    volumetricFlow: 0,
    trace
  };
}

function buildWarnings(input: ControlValveCvInput, isChoked: boolean, cv: number): CalcWarning[] {
  const warnings: CalcWarning[] = [
    {
      level: 'info',
      code: 'PRELIMINARY_SELECTION_ONLY',
      message: 'Cv 结果仅用于初步估算，最终调节阀选型还需结合阀型、开度、噪声、空化/闪蒸、材质、泄漏等级和厂家曲线。'
    }
  ];
  warnings.push({
    level: 'warning',
    code: 'VALVE_COEFFICIENT_MANUFACTURER_DATA',
    message: input.phase === 'liquid' ? 'FL 必须使用候选阀型和行程对应的厂家数据；预设 0.9 只适合初步估算。' : 'xT 必须使用候选阀型和行程对应的厂家数据；相态预设值只适合初步估算。'
  });
  if (isChoked) {
    warnings.push({
      level: 'warning',
      code: 'CHOKED_FLOW',
      message: input.phase === 'liquid' ? '液体发生闪蒸/空化阻塞流，Cv 已按可用压差上限修正。' : '气相/蒸汽发生阻塞流，Cv 已按 Fk*xT 临界压降比修正。'
    });
  }
  if (cv < 0.1) {
    warnings.push({
      level: 'info',
      code: 'SMALL_CV',
      message: `Cv=${formatValue(cv, 3)} 偏小，可能低于常规调节阀稳定调节范围。`
    });
  }
  if (input.phase === 'steam' && (!isPositiveFinite(input.superheat))) {
    warnings.push({
      level: 'info',
      code: 'STEAM_DENSITY_APPROXIMATION',
      message: '饱和蒸汽密度采用理想气体近似，接近饱和线或高压工况需用蒸汽表复核。'
    });
  }
  const preset = findControlValveMediaPreset(input.mediumId);
  if (preset && preset.safetyNote !== undefined) {
    warnings.push({
      level: 'danger',
      code: 'HAZARDOUS_MEDIUM',
      message: preset.safetyNote
    });
  }
  if (input.mediumId === undefined) {
    warnings.push({
      level: 'info',
      code: 'CUSTOM_MEDIUM_PROPERTIES',
      message: '当前为自定义介质参数；密度相关参数、蒸汽压、临界压力、分子量和比热比应来自同一工况下的可追踪数据源。'
    });
  }
  return warnings;
}

function liquidCriticalPressureRatio(pv: number, pc: number): number {
  return 0.96 - 0.28 * Math.sqrt(pv / pc);
}

function phaseName(phase: FluidPhase): string {
  if (phase === 'liquid') {
    return '液体';
  }
  if (phase === 'gas') {
    return '气体';
  }
  return '蒸汽';
}

function isSupportedPhase(phase: FluidPhase): boolean {
  return phase === 'liquid' || phase === 'gas' || phase === 'steam';
}

function isPositiveFinite(value: number | undefined): boolean {
  return value !== undefined && Number.isFinite(value) && value > 0;
}

function validatePositive(value: number | undefined, field: string, message: string, errors: ValidationIssue[]): void {
  if (!isPositiveFinite(value)) {
    errors.push({ field, code: 'INVALID_POSITIVE_NUMBER', message });
  }
}

function validateCoefficient(value: number | undefined, field: string, message: string, errors: ValidationIssue[]): void {
  if (!isPositiveFinite(value) || (value as number) > 1) {
    errors.push({ field, code: 'INVALID_VALVE_COEFFICIENT', message });
  }
}
