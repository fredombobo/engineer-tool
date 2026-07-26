import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  FormattedSecondaryResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  DEFAULT_COMPRESSIBILITY,
  DEFAULT_GAS_K,
  DEFAULT_GAS_MOLECULAR_WEIGHT,
  DEFAULT_GAS_XT,
  GAS_CONSTANT,
  GAS_STEAM_N6,
  LIQUID_CV_SI_FACTOR,
  PRV_SIZING_SOURCE,
  PRV_SIZING_SOURCE_STATUS,
  getPrvPhasePresets
} from './PrvSizingData';
import {
  PrvPhase,
  PrvPhasePreset,
  PrvSizingInput,
  PrvSizingOutput
} from './PrvSizingTypes';

interface BranchResult {
  cv: number;
  isChoked: boolean;
  pressureDropRatio: number;
  criticalRatio: number;
  expansionFactor: number;
  xCalc: number;
  fk: number;
  upstreamDensity: number;
  volumetricFlow: number;
  dpMax: number;
  ff: number;
  criticalDownstreamPressure: number;
  chokeReachable: boolean;
  trace: string[];
}

export function defaultInput(): PrvSizingInput {
  return {
    phase: 'gas',
    massFlow: 500,
    p1: 800,
    p2: 400,
    temperature: 323,
    molecularWeight: DEFAULT_GAS_MOLECULAR_WEIGHT,
    heatCapacityRatio: DEFAULT_GAS_K,
    compressibility: DEFAULT_COMPRESSIBILITY,
    xT: DEFAULT_GAS_XT
  };
}

export function getPhasePresets(): PrvPhasePreset[] {
  return getPrvPhasePresets();
}

export function validate(input: PrvSizingInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  if (!isSupportedPhase(input.phase)) {
    errors.push({ field: 'phase', code: 'INVALID_PHASE', message: '请选择液体、气体或蒸汽工况' });
  }
  validatePositive(input.massFlow, 'massFlow', '质量流量 W 应大于 0 kg/h', errors);
  validatePositive(input.p1, 'p1', '上游绝压 P1 应大于 0 kPa(abs)', errors);
  if (!Number.isFinite(input.p2) || input.p2 < 0) {
    errors.push({ field: 'p2', code: 'INVALID_DOWNSTREAM_PRESSURE', message: '下游绝压 P2 应大于或等于 0 kPa(abs)' });
  }
  if (Number.isFinite(input.p1) && Number.isFinite(input.p2) && input.p2 >= input.p1) {
    errors.push({ field: 'p2', code: 'DOWNSTREAM_NOT_LOWER', message: '下游绝压 P2 必须小于上游绝压 P1' });
  }
  validatePositive(input.temperature, 'temperature', '上游温度 T 应大于 0 K', errors);

  if (input.phase === 'liquid') {
    validatePositive(input.sg, 'sg', '液体相对密度 SG 应大于 0', errors);
    if (input.vaporPressure === undefined || !Number.isFinite(input.vaporPressure) || input.vaporPressure < 0) {
      errors.push({ field: 'vaporPressure', code: 'INVALID_VAPOR_PRESSURE', message: '蒸汽压 Pv 应大于或等于 0 kPa(abs)' });
    }
    validatePositive(input.criticalPressure, 'criticalPressure', '临界压力 Pc 应大于 0 kPa(abs)', errors);
    const pc = input.criticalPressure as number;
    const pv = input.vaporPressure as number;
    if (Number.isFinite(pv) && Number.isFinite(pc) && pv >= pc) {
      errors.push({ field: 'criticalPressure', code: 'PV_NOT_BELOW_PC', message: '蒸汽压 Pv 应小于临界压力 Pc' });
    }
    const fl = input.fl as number;
    if (!Number.isFinite(fl) || fl <= 0 || fl > 1) {
      errors.push({ field: 'fl', code: 'INVALID_FL', message: '液体压力恢复系数 FL 应位于 (0, 1] 区间' });
    }
    if (Number.isFinite(input.p1) && Number.isFinite(pv) && Number.isFinite(pc) && pv < pc && Number.isFinite(fl)) {
      const ff = liquidCriticalPressureRatio(pv, pc);
      const dpMax = fl * fl * (input.p1 - ff * pv);
      if (dpMax <= 0) {
        errors.push({ field: 'p1', code: 'LIQUID_FLASHING_LIMIT_INVALID', message: 'P1 必须大于 FF*Pv，才能按液体阻塞流公式计算' });
      }
    }
  } else if (input.phase === 'gas' || input.phase === 'steam') {
    validatePositive(input.molecularWeight, 'molecularWeight', '分子量 M 应大于 0 g/mol', errors);
    if (input.heatCapacityRatio === undefined || !Number.isFinite(input.heatCapacityRatio) || input.heatCapacityRatio <= 1 || input.heatCapacityRatio > 2) {
      errors.push({ field: 'heatCapacityRatio', code: 'INVALID_HEAT_CAPACITY_RATIO', message: '比热比 k 应位于 (1, 2] 区间' });
    }
    validatePositive(input.compressibility, 'compressibility', '压缩因子 Z 应大于 0', errors);
    const xT = input.xT as number;
    if (!Number.isFinite(xT) || xT <= 0 || xT > 1) {
      errors.push({ field: 'xT', code: 'INVALID_XT', message: '压力降比系数 xT 应位于 (0, 1] 区间' });
    }
  }

  return { valid: errors.length === 0, errors };
}

export function calculate(input: PrvSizingInput): CalcResult<PrvSizingInput, PrvSizingOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const branch = input.phase === 'liquid' ? calculateLiquid(input) : calculateCompressible(input);
  const phaseLabel = phaseName(input.phase);
  const warnings = buildWarnings(input, branch);

  return {
    toolId: 'prv-sizing',
    title: '减压调节阀 Cv 初算',
    inputs: input,
    normalizedInputs: [
      { key: 'phase', value: phaseLabel },
      { key: 'massFlow', value: `${formatValue(input.massFlow, 3)} kg/h` },
      { key: 'p1', value: `${formatValue(input.p1, 3)} kPa(abs)` },
      { key: 'p2', value: `${formatValue(input.p2, 3)} kPa(abs)` },
      { key: 'temperature', value: `${formatValue(input.temperature, 3)} K` }
    ],
    assumptions: [
      '按 ANSI/ISA-75.01.01-2012 阀门 Cv 公式做减压调节阀初步选型估算。',
      `液体分支采用 Cv=Q[m3/h]*sqrt(SG/dP[kPa])*${LIQUID_CV_SI_FACTOR}，并使用 FL 与 Pv/Pc 做阻塞压差上限。`,
      `气体/蒸汽分支采用 Cv=W/(N6*Y*sqrt(x*P1*rho1))，N6=${GAS_STEAM_N6}，rho1=P1*M/(Z*R*T)。`,
      '本工具不是安全阀/泄压阀定径工具，不得用于超压保护设计。',
      '未覆盖阀门开度、噪声、气蚀、闪蒸损伤、阀芯结构、厂商曲线和法规认证选型。',
      `sourceStatus=${PRV_SIZING_SOURCE_STATUS}`
    ],
    formulaTrace: branch.trace,
    outputs: {
      cv: branch.cv,
      deltaP: input.p1 - input.p2,
      isChoked: branch.isChoked,
      pressureDropRatio: branch.pressureDropRatio,
      criticalRatio: branch.criticalRatio,
      expansionFactor: branch.expansionFactor,
      xCalc: branch.xCalc,
      fk: branch.fk,
      upstreamDensity: branch.upstreamDensity,
      volumetricFlow: branch.volumetricFlow,
      dpMax: branch.dpMax,
      ff: branch.ff,
      criticalDownstreamPressure: branch.criticalDownstreamPressure,
      chokeReachable: branch.chokeReachable,
      phaseLabel,
      sourceStatus: PRV_SIZING_SOURCE_STATUS
    },
    warnings,
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<PrvSizingInput, PrvSizingOutput>): FormattedResult {
  const secondary: FormattedSecondaryResult[] = [
    { label: '工况', value: result.outputs.phaseLabel, unit: '' },
    { label: '压差 dP', value: formatValue(result.outputs.deltaP, 3), unit: 'kPa' },
    { label: 'x=dP/P1', value: formatValue(result.outputs.pressureDropRatio, 4), unit: '' },
    { label: '计算 x', value: formatValue(result.outputs.xCalc, 4), unit: '' },
    { label: '临界比', value: formatValue(result.outputs.criticalRatio, 4), unit: '' },
    { label: '膨胀系数 Y', value: formatValue(result.outputs.expansionFactor, 4), unit: '' },
    { label: '临界出口压力 P2,crit', value: formatValue(result.outputs.criticalDownstreamPressure, 3), unit: 'kPa(abs)' }
  ];
  if (result.outputs.volumetricFlow > 0) {
    secondary.push({ label: '体积流量 Q', value: formatValue(result.outputs.volumetricFlow, 5), unit: 'm3/h' });
  }
  if (result.outputs.dpMax > 0) {
    secondary.push({ label: '液体 dPmax', value: formatValue(result.outputs.dpMax, 3), unit: 'kPa' });
  }
  if (result.outputs.upstreamDensity > 0) {
    secondary.push({ label: '上游密度 rho1', value: formatValue(result.outputs.upstreamDensity, 4), unit: 'kg/m3' });
  }

  return {
    primary: {
      label: '所需 Cv 初算',
      value: formatValue(result.outputs.cv, 3),
      unit: '',
      statusText: result.outputs.isChoked ? '阻塞流，需复核' : '非阻塞流'
    },
    secondary,
    trace: result.formulaTrace,
    source: `${PRV_SIZING_SOURCE}; status=${result.outputs.sourceStatus}`
  };
}

export function formatInputSummary(input: PrvSizingInput): string {
  return `${phaseName(input.phase)}, W=${formatValue(input.massFlow, 1)} kg/h, P1=${formatValue(input.p1, 1)} kPa(abs), P2=${formatValue(input.p2, 1)} kPa(abs), T=${formatValue(input.temperature, 2)} K`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? (fixed.replace(/0+$/, '').replace(/\.$/, '') || '0') : fixed;
}

function calculateLiquid(input: PrvSizingInput): BranchResult {
  const sg = input.sg as number;
  const pv = input.vaporPressure as number;
  const pc = input.criticalPressure as number;
  const fl = input.fl as number;
  const deltaP = input.p1 - input.p2;
  const density = sg * 1000;
  const volumetricFlow = input.massFlow / density;
  const ff = liquidCriticalPressureRatio(pv, pc);
  const dpMax = fl * fl * (input.p1 - ff * pv);
  const criticalDownstreamPressure = input.p1 - dpMax;
  const chokeReachable = dpMax <= input.p1;
  const isChoked = chokeReachable && deltaP + 1e-12 >= dpMax;
  const dpCalc = isChoked ? dpMax : deltaP;
  const cv = volumetricFlow * Math.sqrt(sg / dpCalc) * LIQUID_CV_SI_FACTOR;

  return {
    cv,
    isChoked,
    pressureDropRatio: deltaP / input.p1,
    criticalRatio: dpMax / input.p1,
    expansionFactor: 1,
    xCalc: dpCalc / input.p1,
    fk: 1,
    upstreamDensity: density,
    volumetricFlow,
    dpMax,
    ff,
    criticalDownstreamPressure,
    chokeReachable,
    trace: [
      '液体工况: ISA 75.01.01 液体非阻塞/阻塞 Cv 初算。',
      `dP=P1-P2=${formatValue(input.p1, 3)}-${formatValue(input.p2, 3)}=${formatValue(deltaP, 3)} kPa`,
      `rho=SG*1000=${formatValue(sg, 4)}*1000=${formatValue(density, 3)} kg/m3`,
      `Q=W/rho=${formatValue(input.massFlow, 3)}/${formatValue(density, 3)}=${formatValue(volumetricFlow, 5)} m3/h`,
      `FF=0.96-0.28*sqrt(Pv/Pc)=0.96-0.28*sqrt(${formatValue(pv, 4)}/${formatValue(pc, 4)})=${formatValue(ff, 4)}`,
      `dPmax=FL^2*(P1-FF*Pv)=${formatValue(fl, 3)}^2*(${formatValue(input.p1, 3)}-${formatValue(ff, 4)}*${formatValue(pv, 4)})=${formatValue(dpMax, 3)} kPa`,
      isChoked ? `阻塞流修正: dP ${formatValue(deltaP, 3)} > dPmax ${formatValue(dpMax, 3)}，Cv 使用 dPmax。` : '当前压差未超过液体阻塞压差上限。',
      `Cv=Q*sqrt(SG/dPcalc)*${LIQUID_CV_SI_FACTOR}=${formatValue(volumetricFlow, 5)}*sqrt(${formatValue(sg, 4)}/${formatValue(dpCalc, 3)})*${LIQUID_CV_SI_FACTOR}=${formatValue(cv, 3)}`
    ]
  };
}

function calculateCompressible(input: PrvSizingInput): BranchResult {
  const molecularWeight = input.molecularWeight as number;
  const heatCapacityRatio = input.heatCapacityRatio as number;
  const compressibility = input.compressibility as number;
  const xT = input.xT as number;
  const deltaP = input.p1 - input.p2;
  const x = deltaP / input.p1;
  const fk = heatCapacityRatio / 1.4;
  const criticalRatio = fk * xT;
  const criticalDownstreamPressure = input.p1 * (1 - criticalRatio);
  const chokeReachable = criticalRatio <= 1;
  const isChoked = chokeReachable && x + 1e-12 >= criticalRatio;
  const xCalc = isChoked ? criticalRatio : x;
  const expansionFactor = isChoked ? 0.667 : 1 - x / (3 * criticalRatio);
  const upstreamDensity = input.p1 * molecularWeight / (compressibility * GAS_CONSTANT * input.temperature);
  const cv = input.massFlow / (GAS_STEAM_N6 * expansionFactor * Math.sqrt(xCalc * input.p1 * upstreamDensity));
  const phaseLabel = phaseName(input.phase);

  return {
    cv,
    isChoked,
    pressureDropRatio: x,
    criticalRatio,
    expansionFactor,
    xCalc,
    fk,
    upstreamDensity,
    volumetricFlow: 0,
    dpMax: 0,
    ff: 0,
    criticalDownstreamPressure,
    chokeReachable,
    trace: [
      `${phaseLabel}工况: ISA 75.01.01 可压缩流体 Cv 初算。`,
      `dP=P1-P2=${formatValue(input.p1, 3)}-${formatValue(input.p2, 3)}=${formatValue(deltaP, 3)} kPa`,
      `x=dP/P1=${formatValue(deltaP, 3)}/${formatValue(input.p1, 3)}=${formatValue(x, 4)}`,
      `Fk=k/1.4=${formatValue(heatCapacityRatio, 4)}/1.4=${formatValue(fk, 4)}, xT=${formatValue(xT, 3)}, Fk*xT=${formatValue(criticalRatio, 4)}`,
      isChoked ? `阻塞流: x ${formatValue(x, 4)} >= Fk*xT ${formatValue(criticalRatio, 4)}，使用 xcalc=${formatValue(xCalc, 4)}, Y=0.667。` : `Y=1-x/(3*Fk*xT)=1-${formatValue(x, 4)}/(3*${formatValue(criticalRatio, 4)})=${formatValue(expansionFactor, 4)}`,
      `rho1=P1*M/(Z*R*T)=${formatValue(input.p1, 3)}*${formatValue(molecularWeight, 4)}/(${formatValue(compressibility, 4)}*${formatValue(GAS_CONSTANT, 3)}*${formatValue(input.temperature, 3)})=${formatValue(upstreamDensity, 4)} kg/m3`,
      `Cv=W/(N6*Y*sqrt(xcalc*P1*rho1))=${formatValue(input.massFlow, 3)}/(${formatValue(GAS_STEAM_N6, 3)}*${formatValue(expansionFactor, 4)}*sqrt(${formatValue(xCalc, 4)}*${formatValue(input.p1, 3)}*${formatValue(upstreamDensity, 4)}))=${formatValue(cv, 3)}`
    ]
  };
}

function buildWarnings(input: PrvSizingInput, branch: BranchResult): CalcWarning[] {
  const warnings: CalcWarning[] = [
    {
      level: 'danger',
      code: 'NOT_PRESSURE_RELIEF_DEVICE_SIZING',
      message: '本页计算减压调节阀 Cv，不是安全阀/泄压阀定径，禁止用于设备超压保护设计。'
    },
    {
      level: 'warning',
      code: 'PRELIMINARY_PRV_SELECTION_ONLY',
      message: '减压阀 Cv 结果仅用于初步估算，最终阀门口径、阀芯、噪声、气蚀、闪蒸、材料和厂商曲线必须专业复核。'
    }
  ];
  warnings.push({
    level: 'warning',
    code: 'VALVE_COEFFICIENT_MANUFACTURER_DATA',
    message: input.phase === 'liquid' ? 'FL 必须来自候选阀型/行程的厂家数据。' : 'xT 必须来自候选阀型/行程的厂家数据。'
  });
  if (branch.isChoked) {
    warnings.push({
      level: 'warning',
      code: 'CHOKED_FLOW',
      message: input.phase === 'liquid' ? '液体发生阻塞/闪蒸限制，Cv 已按可用压差上限修正。' : '气体或蒸汽达到临界压降比，Cv 已按 Fk*xT 修正。'
    });
  }
  if (input.phase === 'steam') {
    warnings.push({
      level: 'info',
      code: 'STEAM_DENSITY_APPROXIMATION',
      message: '蒸汽密度使用理想气体近似，接近饱和线或高压工况应查蒸汽表复核。'
    });
  }
  if ((input.compressibility !== undefined) && Math.abs(input.compressibility - 1) > 0.0001) {
    warnings.push({
      level: 'info',
      code: 'COMPRESSIBILITY_APPLIED',
      message: `已按 Z=${formatValue(input.compressibility, 4)} 修正上游密度；Z 的来源需由物性或状态方程确认。`
    });
  }
  if (!branch.isChoked && branch.criticalRatio > 0 && branch.criticalRatio - branch.pressureDropRatio < 0.05) {
    warnings.push({
      level: 'info',
      code: 'NEAR_CHOKED_LIMIT',
      message: '当前压降比接近临界值，阀型 xT、FL 和厂商曲线会显著影响结果。'
    });
  }
  if (!branch.chokeReachable) {
    warnings.push({
      level: 'info',
      code: 'CHOKE_UNREACHABLE_WITH_INPUTS',
      message: '当前临界压降比大于 1，在非负下游绝压范围内不可达到；请复核阀型系数和物性。'
    });
  }
  return warnings;
}

function liquidCriticalPressureRatio(pv: number, pc: number): number {
  return 0.96 - 0.28 * Math.sqrt(pv / pc);
}

function phaseName(phase: PrvPhase): string {
  if (phase === 'liquid') {
    return '液体';
  }
  if (phase === 'gas') {
    return '气体';
  }
  return '蒸汽';
}

function isSupportedPhase(phase: PrvPhase): boolean {
  return phase === 'liquid' || phase === 'gas' || phase === 'steam';
}

function validatePositive(value: number | undefined, field: string, message: string, errors: ValidationIssue[]): void {
  if (value === undefined || !Number.isFinite(value) || value <= 0) {
    errors.push({ field, code: 'INVALID_POSITIVE_NUMBER', message });
  }
}
