import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  FormattedSecondaryResult,
  NormalizedInput,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import { buildGasMixture } from '../../shared/gas_condition/GasCondition';
import {
  DryGasId,
  GasHumidityMode,
  GasMixtureProperty
} from '../../shared/gas_condition/GasConditionTypes';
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
    temperatureC: preset.temperatureC,
    gasId: preset.gasId,
    humidityMode: preset.humidityMode,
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
  if (input.phase === 'liquid') {
    validatePositive(input.t1, 't1', '上游温度 T1 应大于 0 K', errors);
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
  } else if (input.phase === 'gas') {
    if (!isDryGasId(input.gasId)) {
      errors.push({ field: 'gasId', code: 'INVALID_GAS_ID', message: '请选择支持的固定气体' });
    }
    if (input.temperatureC === undefined || !Number.isFinite(input.temperatureC) ||
      input.temperatureC < 0 || input.temperatureC > 100) {
      errors.push({ field: 'temperatureC', code: 'INVALID_GAS_TEMPERATURE', message: '气体温度必须在 0..100 °C 范围内' });
    }
    if (!isGasHumidityMode(input.humidityMode)) {
      errors.push({ field: 'humidityMode', code: 'INVALID_HUMIDITY_MODE', message: '请选择干气、相对湿度、额外蒸汽或两者叠加模式' });
    }
    validateCoefficient(input.xT, 'xT', '压差比系数 xT 应大于 0 且不大于 1', errors);
    if (requiresRelativeHumidity(input.humidityMode) &&
      (input.relativeHumidityPercent === undefined || !Number.isFinite(input.relativeHumidityPercent) ||
        input.relativeHumidityPercent < 0 || input.relativeHumidityPercent > 100)) {
      errors.push({ field: 'relativeHumidityPercent', code: 'INVALID_RELATIVE_HUMIDITY', message: '相对湿度必须是 0..100% 范围内的有限值' });
    }
    if (requiresExtraSteam(input.humidityMode) &&
      (input.extraSteamKgH === undefined || !Number.isFinite(input.extraSteamKgH) || input.extraSteamKgH < 0)) {
      errors.push({ field: 'extraSteamKgH', code: 'INVALID_EXTRA_STEAM', message: '额外蒸汽质量流量必须是非负有限值' });
    }
  } else if (input.phase === 'steam') {
    validatePositive(input.t1, 't1', '上游温度 T1 应大于 0 K', errors);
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
  const warnings = buildWarnings(input, branch.isChoked, branch.cv, branch.waterMoleFraction);
  const fl = input.phase === 'liquid' ? (input.fl as number) : 0;
  const xT = input.phase === 'liquid' ? 0 : (input.xT as number);
  const xRatio = (input.p1 - input.p2) / input.p1;
  const phaseLabel = phaseName(input.phase);

  return {
    toolId: 'control-valve-cv',
    title: '调节阀 Cv 计算',
    inputs: input,
    normalizedInputs: buildNormalizedInputs(input, phaseLabel),
    assumptions: buildAssumptions(input.phase),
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
      totalMassFlowKgH: branch.totalMassFlowKgH,
      mixtureMolarMassGPerMol: branch.mixtureMolarMassGPerMol,
      waterMoleFraction: branch.waterMoleFraction,
      compressibilityFactor: branch.compressibilityFactor,
      mixtureGamma: branch.mixtureGamma,
      phaseLabel,
      sourceStatus: CONTROL_VALVE_CV_SOURCE_STATUS
    },
    warnings,
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<ControlValveCvInput, ControlValveCvOutput>): FormattedResult {
  const secondary: FormattedSecondaryResult[] = [
    { label: '压差 dP', value: formatValue(result.outputs.deltaP, 2), unit: 'kPa' },
    { label: 'x=dP/P1', value: formatValue(result.outputs.xRatio, 4), unit: '' },
    { label: '计算 x', value: formatValue(result.outputs.xCalc, 4), unit: '' },
    { label: result.inputs.phase === 'liquid' ? 'FL' : 'xT', value: formatValue(result.inputs.phase === 'liquid' ? result.outputs.fl : result.outputs.xT, 3), unit: '' },
    { label: '膨胀系数 Y', value: formatValue(result.outputs.yExpansion, 4), unit: '' },
    { label: '上游密度', value: formatValue(result.outputs.upstreamDensity, 4), unit: 'kg/m3' }
  ];
  if (result.inputs.phase === 'gas') {
    secondary.push({ label: '湿气总质量流量', value: formatValue(result.outputs.totalMassFlowKgH, 4), unit: 'kg/h' });
    secondary.push({ label: '混合物分子量 MWmix', value: formatValue(result.outputs.mixtureMolarMassGPerMol, 4), unit: 'g/mol' });
    secondary.push({ label: '水摩尔分数', value: formatValue(result.outputs.waterMoleFraction * 100, 4), unit: '%' });
    secondary.push({ label: '压缩因子 Z', value: formatValue(result.outputs.compressibilityFactor, 5), unit: '' });
    secondary.push({ label: '混合物比热比 k', value: formatValue(result.outputs.mixtureGamma, 4), unit: '' });
  }
  return {
    primary: {
      label: `${result.outputs.phaseLabel} Cv值`,
      value: formatValue(result.outputs.cv, 3),
      unit: '',
      statusText: result.outputs.isChoked ? '阻塞流，需复核' : '非阻塞流'
    },
    secondary,
    trace: result.formulaTrace,
    source: `${CONTROL_VALVE_CV_SOURCE}; status=${result.outputs.sourceStatus}`
  };
}

export function formatInputSummary(input: ControlValveCvInput): string {
  if (input.phase === 'gas') {
    const humidity = input.humidityMode;
    let summary = `${phaseName(input.phase)}, ${gasDisplayName(input.gasId)}, Wdry=${formatValue(input.flow, 1)} kg/h, P1=${formatValue(input.p1, 1)} kPa(abs), P2=${formatValue(input.p2, 1)} kPa(abs), T=${formatValue(input.temperatureC as number, 2)} °C, 湿度=${humidityModeName(humidity)}`;
    if (requiresRelativeHumidity(humidity)) {
      summary += `, RH=${formatValue(input.relativeHumidityPercent as number, 1)}%`;
    }
    if (requiresExtraSteam(humidity)) {
      summary += `, Wextra=${formatValue(input.extraSteamKgH as number, 3)} kg/h`;
    }
    return summary;
  }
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
  totalMassFlowKgH: number;
  mixtureMolarMassGPerMol: number;
  waterMoleFraction: number;
  compressibilityFactor: number;
  mixtureGamma: number;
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
    totalMassFlowKgH: input.flow,
    mixtureMolarMassGPerMol: 0,
    waterMoleFraction: 0,
    compressibilityFactor: 0,
    mixtureGamma: 0,
    trace
  };
}

function calculateGas(input: ControlValveCvInput): BranchResult {
  const mixture: GasMixtureProperty = buildGasMixture({
    gasId: input.gasId as DryGasId,
    temperatureC: input.temperatureC as number,
    pressureKPaAbs: input.p1,
    dryMassFlowKgH: input.flow,
    humidityMode: input.humidityMode as GasHumidityMode,
    relativeHumidity: input.relativeHumidityPercent === undefined ? undefined : input.relativeHumidityPercent / 100,
    extraSteamKgH: input.extraSteamKgH
  });
  const temperatureK = mixture.temperatureC + 273.15;
  const prefixTrace: string[] = [
    '气体工况: ISA 75.01.01-2012 可压缩流体估算',
    `T = ${formatValue(mixture.temperatureC, 2)} °C + 273.15 = ${formatValue(temperatureK, 2)} K`,
    `Psat = ${formatValue(mixture.saturationPressureKPa, 6)} kPa(abs)`,
    `Pw = ywater*P1 = ${formatValue(mixture.waterMoleFraction, 8)}*${formatValue(input.p1, 3)} = ${formatValue(mixture.waterPartialPressureKPa, 6)} kPa(abs)`,
    `Wtotal = Wdry + Wrh + Wextra = ${formatValue(input.flow, 6)} + ${formatValue(mixture.relativeHumidityWaterKgH, 6)} + ${formatValue(mixture.extraSteamKgH, 6)} = ${formatValue(mixture.totalMassFlowKgH, 6)} kg/h`,
    `MWmix = ${formatValue(mixture.molarMass * 1000, 6)} g/mol, Z = ${formatValue(mixture.z, 8)}, k = ${formatValue(mixture.gamma, 6)}`
  ];
  const result = calculateCompressible(input, mixture.gamma, input.xT as number,
    mixture.totalMassFlowKgH, mixture.density, prefixTrace);
  result.volumetricFlow = mixture.totalMassFlowKgH / mixture.density;
  result.totalMassFlowKgH = mixture.totalMassFlowKgH;
  result.mixtureMolarMassGPerMol = mixture.molarMass * 1000;
  result.waterMoleFraction = mixture.waterMoleFraction;
  result.compressibilityFactor = mixture.z;
  result.mixtureGamma = mixture.gamma;
  assertFinitePositiveGasResult(result);
  return result;
}

function assertFinitePositiveGasResult(result: BranchResult): void {
  const positiveOutputs: number[] = [
    result.cv,
    result.xCalc,
    result.yExpansion,
    result.fk,
    result.upstreamDensity,
    result.volumetricFlow,
    result.totalMassFlowKgH,
    result.mixtureMolarMassGPerMol,
    result.compressibilityFactor,
    result.mixtureGamma
  ];
  for (let index = 0; index < positiveOutputs.length; index += 1) {
    if (!Number.isFinite(positiveOutputs[index]) || positiveOutputs[index] <= 0) {
      throw new Error('气体工况超出可计算范围：无法生成有限正数的 Cv、密度、体积流量或混合物输出');
    }
  }
  if (!Number.isFinite(result.waterMoleFraction) ||
    result.waterMoleFraction < 0 || result.waterMoleFraction >= 1) {
    throw new Error('气体工况超出可计算范围：水摩尔分数不是有限有效值');
  }
}

function calculateSteam(input: ControlValveCvInput): BranchResult {
  const superheat = input.superheat !== undefined ? input.superheat : 0;
  const kappa = input.k !== undefined ? input.k : (superheat > 0 ? 1.30 : 1.33);
  const mw = input.mw as number;
  const upstreamDensity = input.p1 * mw / (GAS_CONSTANT * input.t1);
  const prefixTrace: string[] = [
    '蒸汽工况: ISA 75.01.01-2012 可压缩流体估算',
    `rho1 = P1*MW/(R*T1) = ${formatValue(input.p1, 3)}*${formatValue(mw, 4)}/(${formatValue(GAS_CONSTANT, 3)}*${formatValue(input.t1, 3)}) = ${formatValue(upstreamDensity, 4)} kg/m3`
  ];
  const result = calculateCompressible(input, kappa, input.xT as number,
    input.flow, upstreamDensity, prefixTrace);
  result.totalMassFlowKgH = input.flow;
  result.mixtureMolarMassGPerMol = mw;
  result.waterMoleFraction = 1;
  result.compressibilityFactor = 1;
  result.mixtureGamma = kappa;
  return result;
}

function calculateCompressible(
  input: ControlValveCvInput,
  kappa: number,
  xT: number,
  massFlowKgH: number,
  upstreamDensity: number,
  prefixTrace: string[]
): BranchResult {
  const deltaP = input.p1 - input.p2;
  const x = deltaP / input.p1;
  const fk = kappa / 1.4;
  const xCritical = fk * xT;
  let isChoked = false;
  let xCalc = x;
  let yExpansion = 1;
  const trace: string[] = prefixTrace.slice();
  trace.push(
    `dP = P1 - P2 = ${formatValue(input.p1, 3)} - ${formatValue(input.p2, 3)} = ${formatValue(deltaP, 3)} kPa`,
    `x = dP/P1 = ${formatValue(deltaP, 3)}/${formatValue(input.p1, 3)} = ${formatValue(x, 4)}`,
    `Fk = k/1.4 = ${formatValue(kappa, 4)}/1.4 = ${formatValue(fk, 4)}, xT=${formatValue(xT, 3)}, Fk*xT=${formatValue(xCritical, 4)}`
  );

  if (x >= xCritical) {
    isChoked = true;
    xCalc = xCritical;
    yExpansion = 0.667;
    trace.push(`阻塞流: x ${formatValue(x, 4)} >= Fk*xT ${formatValue(xCritical, 4)}，使用 xcalc=${formatValue(xCalc, 4)}，Y=0.667。`);
  } else {
    yExpansion = 1 - x / (3 * xCritical);
    trace.push(`Y = 1 - x/(3*Fk*xT) = 1 - ${formatValue(x, 4)}/(3*${formatValue(xCritical, 4)}) = ${formatValue(yExpansion, 4)}`);
  }

  const cv = massFlowKgH / (GAS_STEAM_N6 * yExpansion * Math.sqrt(xCalc * input.p1 * upstreamDensity));
  const massFlowLabel = input.phase === 'gas' ? 'Wtotal' : 'W';
  const densityLabel = input.phase === 'gas' ? 'rhoMix1' : 'rho1';
  trace.push(`Cv = ${massFlowLabel}/(N6*Y*sqrt(xcalc*P1*${densityLabel})) = ${formatValue(massFlowKgH, 6)}/(${formatValue(GAS_STEAM_N6, 3)}*${formatValue(yExpansion, 4)}*sqrt(${formatValue(xCalc, 4)}*${formatValue(input.p1, 3)}*${formatValue(upstreamDensity, 6)})) = ${formatValue(cv, 6)}`);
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
    totalMassFlowKgH: 0,
    mixtureMolarMassGPerMol: 0,
    waterMoleFraction: 0,
    compressibilityFactor: 0,
    mixtureGamma: 0,
    trace
  };
}

function buildWarnings(
  input: ControlValveCvInput,
  isChoked: boolean,
  cv: number,
  waterMoleFraction: number
): CalcWarning[] {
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
  const preset = input.phase === 'gas' ? gasPreset(input.gasId) : findControlValveMediaPreset(input.mediumId);
  if (preset && preset.safetyNote !== undefined) {
    warnings.push({
      level: 'danger',
      code: 'HAZARDOUS_MEDIUM',
      message: preset.safetyNote
    });
  }
  if (input.phase === 'gas' && input.gasId === 'chlorine' && waterMoleFraction > 1e-12) {
    warnings.push({
      level: 'danger',
      code: 'WET_CHLORINE_CORROSION',
      message: '湿氯气具有强腐蚀风险；必须专项复核耐湿氯材料、泄漏等级、系统干燥控制和应急处置。'
    });
  }
  if (input.phase !== 'gas' && input.mediumId === undefined) {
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

function buildNormalizedInputs(input: ControlValveCvInput, phaseLabel: string): NormalizedInput[] {
  const normalized: NormalizedInput[] = [
    { key: 'phase', value: phaseLabel },
    { key: 'flow', value: `${input.flow} kg/h` },
    { key: 'p1', value: `${input.p1} kPa(abs)` },
    { key: 'p2', value: `${input.p2} kPa(abs)` }
  ];
  if (input.phase === 'gas') {
    const humidity = input.humidityMode;
    normalized.push({ key: 'gasId', value: gasDisplayName(input.gasId) });
    normalized.push({ key: 'temperatureC', value: `${input.temperatureC} °C` });
    normalized.push({ key: 'humidityMode', value: humidityModeName(humidity) });
    if (requiresRelativeHumidity(humidity)) {
      normalized.push({ key: 'relativeHumidityPercent', value: `${input.relativeHumidityPercent}%` });
    }
    if (requiresExtraSteam(humidity)) {
      normalized.push({ key: 'extraSteamKgH', value: `${input.extraSteamKgH} kg/h` });
    }
    normalized.push({ key: 'xT', value: `${input.xT}` });
    return normalized;
  }
  normalized.push({ key: 't1', value: `${input.t1} K` });
  normalized.push({ key: 'sg', value: input.sg !== undefined ? `${input.sg}` : '--' });
  normalized.push({ key: 'mw', value: input.mw !== undefined ? `${input.mw} g/mol` : '--' });
  normalized.push({ key: 'k', value: input.k !== undefined ? `${input.k}` : '--' });
  normalized.push({ key: 'FL', value: input.fl !== undefined ? `${input.fl}` : '--' });
  normalized.push({ key: 'xT', value: input.xT !== undefined ? `${input.xT}` : '--' });
  return normalized;
}

function buildAssumptions(phase: FluidPhase): string[] {
  const assumptions: string[] = [
    '按 ISA 75.01.01-2012 控制阀 Cv 估算公式迁移。',
    `液体采用 Cv=Q[m3/h]*sqrt(SG/dP[kPa])*${LIQUID_CV_SI_FACTOR}，工程审查已修正原 10 倍偏差。`,
    `气体/蒸汽采用 Cv=W/(N6*Y*sqrt(x*P1*rho1))，N6=${GAS_STEAM_N6}。`,
    'FL 与 xT 必须取自具体阀型/行程的厂家数据；预设值仅用于初步估算，未做管件几何、噪声、闪蒸损伤或阀门开度曲线修正。'
  ];
  if (phase === 'gas') {
    assumptions.push('气体物性与湿气平衡采用共享 Peng-Robinson/Sutherland 单相混合物工程估算；水蒸气超过饱和限度时拒绝计算，需改用两相模型复核。');
  }
  if (phase === 'steam') {
    assumptions.push('饱和蒸汽密度按理想气体近似，正式选型应使用蒸汽表或状态方程复核。');
  }
  assumptions.push(`sourceStatus=${CONTROL_VALVE_CV_SOURCE_STATUS}`);
  return assumptions;
}

function gasPreset(gasId: DryGasId | undefined): ControlValveMediaPreset | undefined {
  return getControlValveMediaPresets().find((preset: ControlValveMediaPreset) =>
    preset.phase === 'gas' && preset.gasId === gasId);
}

function gasDisplayName(gasId: DryGasId | undefined): string {
  const preset = gasPreset(gasId);
  if (preset !== undefined) {
    const temperatureMarker = preset.name.lastIndexOf(' 20');
    const name = temperatureMarker > 0 ? preset.name.substring(0, temperatureMarker) : preset.name;
    return `${name} (${gasId})`;
  }
  return gasId === undefined ? '--' : `${gasId}`;
}

function humidityModeName(mode: GasHumidityMode | undefined): string {
  if (mode === 'dry') {
    return '干气 (dry)';
  }
  if (mode === 'saturated-rh') {
    return '相对湿度 (saturated-rh)';
  }
  if (mode === 'extra-steam') {
    return '额外蒸汽 (extra-steam)';
  }
  if (mode === 'both') {
    return '相对湿度+额外蒸汽 (both)';
  }
  return '--';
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

function isDryGasId(value: DryGasId | undefined): boolean {
  return value === 'air' || value === 'nitrogen' || value === 'oxygen' ||
    value === 'hydrogen' || value === 'chlorine';
}

function isGasHumidityMode(value: GasHumidityMode | undefined): boolean {
  return value === 'dry' || value === 'saturated-rh' || value === 'extra-steam' || value === 'both';
}

function requiresRelativeHumidity(mode: GasHumidityMode | undefined): boolean {
  return mode === 'saturated-rh' || mode === 'both';
}

function requiresExtraSteam(mode: GasHumidityMode | undefined): boolean {
  return mode === 'extra-steam' || mode === 'both';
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
