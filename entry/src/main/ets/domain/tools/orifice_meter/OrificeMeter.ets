import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  SourceStatus,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  findOrificeTapPreset,
  getOrificeTapPresets,
  ORIFICE_METER_SOURCE,
  ORIFICE_METER_SOURCE_STATUS
} from './OrificeMeterData';
import {
  OrificeFluidPhase,
  OrificeMeterInput,
  OrificeMeterMode,
  OrificeMeterOutput,
  OrificeTapPreset,
  OrificeTapType
} from './OrificeMeterTypes';

const MAX_ITERATIONS = 50;
const CONVERGENCE_TOLERANCE = 1e-7;

interface TapDistances {
  l1: number;
  l2: number;
}

interface SolveResult {
  beta: number;
  dischargeCoefficient: number;
  expansibilityFactor: number;
  reynolds: number;
  flowRate: number;
  orificeDiameter: number;
  iterations: number;
  converged: boolean;
  trace: string[];
}

export function defaultInput(): OrificeMeterInput {
  return {
    mode: 'diameter_to_flow',
    phase: 'liquid',
    pipeDiameter: 100,
    orificeDiameter: 50,
    flowRate: 40,
    deltaP: 10,
    upstreamPressure: 300,
    density: 1000,
    viscosity: 0.001,
    isentropicExp: 1.4,
    tapType: 'd_d2'
  };
}

export function getTapPresets(): OrificeTapPreset[] {
  return getOrificeTapPresets();
}

export function validate(input: OrificeMeterInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  if (!isSupportedMode(input.mode)) {
    errors.push({ field: 'mode', code: 'INVALID_MODE', message: '请选择孔径求流量或流量求孔径模式' });
  }
  if (!isSupportedPhase(input.phase)) {
    errors.push({ field: 'phase', code: 'INVALID_PHASE', message: '请选择液体或气体工况' });
  }
  if (!findOrificeTapPreset(input.tapType)) {
    errors.push({ field: 'tapType', code: 'INVALID_TAP_TYPE', message: '请选择支持的取压方式' });
  }
  validatePositive(input.pipeDiameter, 'pipeDiameter', '管道内径 D 应大于 0 mm', errors);
  if (Number.isFinite(input.pipeDiameter) && (input.pipeDiameter < 50 || input.pipeDiameter > 1000)) {
    errors.push({ field: 'pipeDiameter', code: 'PIPE_DIAMETER_OUTSIDE_ISO_SCOPE', message: 'ISO 5167-2:2022 标准孔板管道内径范围为 50~1000 mm' });
  }
  validatePositive(input.deltaP, 'deltaP', '孔板压差 dP 应大于 0 kPa', errors);
  validatePositive(input.upstreamPressure, 'upstreamPressure', '上游绝压 P1 应大于 0 kPa(abs)', errors);
  validatePositive(input.density, 'density', '介质密度 rho 应大于 0 kg/m3', errors);
  validatePositive(input.viscosity, 'viscosity', '动力黏度 mu 应大于 0 Pa*s', errors);

  if (Number.isFinite(input.upstreamPressure) && Number.isFinite(input.deltaP) && input.upstreamPressure <= input.deltaP) {
    errors.push({ field: 'upstreamPressure', code: 'DOWNSTREAM_PRESSURE_NON_POSITIVE', message: '上游绝压 P1 必须大于压差 dP，确保下游绝压为正' });
  }
  if (input.phase === 'gas' && (!Number.isFinite(input.isentropicExp) || input.isentropicExp <= 1 || input.isentropicExp > 2)) {
    errors.push({ field: 'isentropicExp', code: 'INVALID_ISENTROPIC_EXP', message: '气体等熵指数 k 应位于 (1, 2] 区间' });
  }

  if (input.mode === 'diameter_to_flow') {
    if (!isPositiveFinite(input.orificeDiameter)) {
      errors.push({ field: 'orificeDiameter', code: 'INVALID_ORIFICE_DIAMETER', message: '孔板孔径 d 应大于 0 mm' });
    } else if ((input.orificeDiameter as number) >= input.pipeDiameter) {
      errors.push({ field: 'orificeDiameter', code: 'ORIFICE_NOT_SMALLER_THAN_PIPE', message: '孔板孔径 d 必须小于管道内径 D' });
    }
  } else if (input.mode === 'flow_to_diameter') {
    validatePositive(input.flowRate, 'flowRate', '体积流量 Q 应大于 0 m3/h', errors);
  }

  return { valid: errors.length === 0, errors };
}

export function calculate(input: OrificeMeterInput): CalcResult<OrificeMeterInput, OrificeMeterOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const solve = input.mode === 'diameter_to_flow' ? solveFlow(input) : solveDiameter(input);
  const pressureRatio = input.deltaP / input.upstreamPressure;
  const tapPreset = findOrificeTapPreset(input.tapType);
  const tapLabel = tapPreset ? tapPreset.name : input.tapType;
  const phaseLabel = phaseName(input.phase);
  const pressureLossRoot = Math.sqrt(1 - Math.pow(solve.beta, 4) * (1 - solve.dischargeCoefficient * solve.dischargeCoefficient));
  const pressureLossTerm = solve.dischargeCoefficient * solve.beta * solve.beta;
  const permanentPressureLossRatio = (pressureLossRoot - pressureLossTerm) / (pressureLossRoot + pressureLossTerm);
  const permanentPressureLoss = input.deltaP * permanentPressureLossRatio;
  const sourceStatus: SourceStatus = solve.converged && solve.beta >= 0.1 && solve.beta <= 0.75 && solve.reynolds >= 5000 ?
    ORIFICE_METER_SOURCE_STATUS : 'source_required';
  const warnings = buildWarnings(input, solve.beta, solve.reynolds, pressureRatio, solve.converged);
  const trace: string[] = solve.trace.concat([
    `Re_D=rho*v*D/mu=${formatValue(solve.reynolds, 0)}`,
    `C=${formatValue(solve.dischargeCoefficient, 5)}, epsilon=${formatValue(solve.expansibilityFactor, 5)}`,
    `永久压损比=(sqrt(1-beta^4*(1-C^2))-C*beta^2)/(sqrt(1-beta^4*(1-C^2))+C*beta^2)=${formatValue(permanentPressureLossRatio, 5)}`,
    `永久压损=${formatValue(input.deltaP, 3)}*${formatValue(permanentPressureLossRatio, 5)}=${formatValue(permanentPressureLoss, 3)} kPa`
  ]);

  return {
    toolId: 'orifice-meter',
    title: '孔板流量计计算',
    inputs: input,
    normalizedInputs: [
      { key: 'mode', value: modeName(input.mode) },
      { key: 'phase', value: phaseLabel },
      { key: 'pipeDiameter', value: `${input.pipeDiameter} mm` },
      { key: 'orificeDiameter', value: `${formatValue(solve.orificeDiameter, 3)} mm` },
      { key: 'flowRate', value: `${formatValue(solve.flowRate, 5)} m3/h` },
      { key: 'deltaP', value: `${input.deltaP} kPa` },
      { key: 'upstreamPressure', value: `${input.upstreamPressure} kPa(abs)` },
      { key: 'tapType', value: tapLabel }
    ],
    assumptions: [
      '按现行 ISO 5167-1:2022 / ISO 5167-2:2022 节流孔板范围与 Reader-Harris/Gallagher 流出系数迁移。',
      '上游压力必须由用户输入为绝压，避免承压系统被误算为大气系统。',
      '取压修正项按工程审查要求对所有beta值应用，不保留beta>0.5的非标准门槛。',
      '未建模直管段、管壁粗糙度、孔板锐边状态、安装偏心、脉动流和多相流。',
      `sourceStatus=${sourceStatus}`
    ],
    formulaTrace: trace,
    outputs: {
      beta: solve.beta,
      dischargeCoefficient: solve.dischargeCoefficient,
      expansibilityFactor: solve.expansibilityFactor,
      reynolds: solve.reynolds,
      flowRate: solve.flowRate,
      orificeDiameter: solve.orificeDiameter,
      permanentPressureLoss,
      pressureRatio,
      iterations: solve.iterations,
      converged: solve.converged,
      phaseLabel,
      tapLabel,
      sourceStatus
    },
    warnings,
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<OrificeMeterInput, OrificeMeterOutput>): FormattedResult {
  const output = result.outputs;
  const isFlowMode = result.inputs.mode === 'diameter_to_flow';
  return {
    primary: {
      label: isFlowMode ? '计算流量' : '计算孔径',
      value: isFlowMode ? formatValue(output.flowRate, 3) : formatValue(output.orificeDiameter, 2),
      unit: isFlowMode ? 'm3/h' : 'mm',
      statusText: `beta=${formatValue(output.beta, 4)}`
    },
    secondary: [
      { label: '工况', value: output.phaseLabel, unit: '' },
      { label: '取压方式', value: output.tapLabel, unit: '' },
      { label: '孔径比 beta', value: formatValue(output.beta, 4), unit: '' },
      { label: '流出系数 C', value: formatValue(output.dischargeCoefficient, 5), unit: '' },
      { label: '可膨胀系数 epsilon', value: formatValue(output.expansibilityFactor, 5), unit: '' },
      { label: 'Re_D', value: formatValue(output.reynolds, 0), unit: '' },
      { label: 'dP/P1', value: formatValue(output.pressureRatio, 4), unit: '' },
      { label: '永久压损', value: formatValue(output.permanentPressureLoss, 3), unit: 'kPa' },
      { label: '迭代状态', value: output.converged ? '已收敛' : '未收敛', unit: '' }
    ],
    trace: result.formulaTrace,
    source: `${ORIFICE_METER_SOURCE}; status=${output.sourceStatus}`
  };
}

export function formatInputSummary(input: OrificeMeterInput): string {
  if (input.mode === 'diameter_to_flow') {
    return `D=${formatValue(input.pipeDiameter, 1)} mm, d=${formatValue(input.orificeDiameter || 0, 1)} mm, dP=${formatValue(input.deltaP, 2)} kPa`;
  }
  return `D=${formatValue(input.pipeDiameter, 1)} mm, Q=${formatValue(input.flowRate || 0, 2)} m3/h, dP=${formatValue(input.deltaP, 2)} kPa`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? (fixed.replace(/0+$/, '').replace(/\.$/, '') || '0') : fixed;
}

function solveFlow(input: OrificeMeterInput): SolveResult {
  const pipeDiameterM = input.pipeDiameter / 1000;
  const orificeDiameterM = (input.orificeDiameter as number) / 1000;
  const beta = orificeDiameterM / pipeDiameterM;
  let flowM3s = orificeArea(orificeDiameterM) * Math.sqrt(2 * input.deltaP * 1000 / input.density);
  let reynolds = reynoldsPipe(input, flowM3s);
  let dischargeCoefficient = dischargeCoefficientFor(input.tapType, pipeDiameterM, beta, reynolds);
  let expansibilityFactor = expansibilityFactorFor(input, beta);
  let iterations = 0;
  let converged = false;

  for (let i = 0; i < MAX_ITERATIONS; i++) {
    dischargeCoefficient = dischargeCoefficientFor(input.tapType, pipeDiameterM, beta, reynolds);
    expansibilityFactor = expansibilityFactorFor(input, beta);
    const nextFlow = flowFromGeometry(input, orificeDiameterM, beta, dischargeCoefficient, expansibilityFactor);
    const nextReynolds = reynoldsPipe(input, nextFlow);
    iterations = i + 1;
    if (Math.abs(nextReynolds - reynolds) / Math.max(Math.abs(reynolds), 1) < CONVERGENCE_TOLERANCE) {
      flowM3s = nextFlow;
      reynolds = nextReynolds;
      converged = true;
      break;
    }
    flowM3s = nextFlow;
    reynolds = nextReynolds;
  }

  dischargeCoefficient = dischargeCoefficientFor(input.tapType, pipeDiameterM, beta, reynolds);
  expansibilityFactor = expansibilityFactorFor(input, beta);
  return {
    beta,
    dischargeCoefficient,
    expansibilityFactor,
    reynolds,
    flowRate: flowM3s * 3600,
    orificeDiameter: orificeDiameterM * 1000,
    iterations,
    converged,
    trace: [
      `已知孔径求流量: D=${formatValue(input.pipeDiameter, 3)} mm, d=${formatValue(orificeDiameterM * 1000, 3)} mm`,
      `beta=d/D=${formatValue(beta, 5)}`,
      `Q=C/sqrt(1-beta^4)*epsilon*A0*sqrt(2*dP/rho)=${formatValue(flowM3s * 3600, 5)} m3/h`
    ]
  };
}

function solveDiameter(input: OrificeMeterInput): SolveResult {
  const pipeDiameterM = input.pipeDiameter / 1000;
  const flowM3s = (input.flowRate as number) / 3600;
  const reynolds = reynoldsPipe(input, flowM3s);
  const idealArea = flowM3s / Math.sqrt(2 * input.deltaP * 1000 / input.density);
  let beta = Math.min(Math.max(Math.sqrt(4 * idealArea / Math.PI) / pipeDiameterM, 0.05), 0.9);
  let dischargeCoefficient = dischargeCoefficientFor(input.tapType, pipeDiameterM, beta, reynolds);
  let expansibilityFactor = expansibilityFactorFor(input, beta);
  let iterations = 0;
  let converged = false;

  for (let i = 0; i < MAX_ITERATIONS; i++) {
    dischargeCoefficient = dischargeCoefficientFor(input.tapType, pipeDiameterM, beta, reynolds);
    expansibilityFactor = expansibilityFactorFor(input, beta);
    const base = 16 * flowM3s * flowM3s * input.density /
      (Math.PI * Math.PI * 2 * input.deltaP * 1000 * Math.pow(pipeDiameterM, 4));
    const ratio = base / (dischargeCoefficient * dischargeCoefficient * expansibilityFactor * expansibilityFactor);
    const nextBeta = Math.pow(ratio / (1 + ratio), 0.25);
    iterations = i + 1;
    if (!Number.isFinite(nextBeta) || nextBeta <= 0 || nextBeta >= 1) {
      break;
    }
    if (Math.abs(nextBeta - beta) < CONVERGENCE_TOLERANCE) {
      beta = nextBeta;
      converged = true;
      break;
    }
    beta = nextBeta;
  }

  dischargeCoefficient = dischargeCoefficientFor(input.tapType, pipeDiameterM, beta, reynolds);
  expansibilityFactor = expansibilityFactorFor(input, beta);
  return {
    beta,
    dischargeCoefficient,
    expansibilityFactor,
    reynolds,
    flowRate: flowM3s * 3600,
    orificeDiameter: beta * pipeDiameterM * 1000,
    iterations,
    converged,
    trace: [
      `已知流量求孔径: D=${formatValue(input.pipeDiameter, 3)} mm, Q=${formatValue(flowM3s * 3600, 5)} m3/h`,
      `Re_D=rho*v*D/mu=${formatValue(reynolds, 0)}`,
      `迭代求得 beta=${formatValue(beta, 5)}, d=${formatValue(beta * pipeDiameterM * 1000, 5)} mm`
    ]
  };
}

function flowFromGeometry(input: OrificeMeterInput, orificeDiameterM: number, beta: number, dischargeCoefficient: number, expansibilityFactor: number): number {
  return dischargeCoefficient / Math.sqrt(1 - Math.pow(beta, 4)) *
    expansibilityFactor * orificeArea(orificeDiameterM) * Math.sqrt(2 * input.deltaP * 1000 / input.density);
}

function dischargeCoefficientFor(tapType: OrificeTapType, pipeDiameterM: number, beta: number, reynolds: number): number {
  if (beta <= 0 || beta >= 1 || reynolds <= 0) {
    return 0.6;
  }
  const distances = tapDistances(tapType, pipeDiameterM);
  const beta4 = Math.pow(beta, 4);
  const a = Math.pow(19000 * beta / reynolds, 0.8);
  let coefficient = 0.5961 + 0.0261 * beta * beta - 0.216 * Math.pow(beta, 8) +
    0.000521 * Math.pow(1e6 * beta / reynolds, 0.7) +
    (0.0188 + 0.0063 * a) * Math.pow(beta, 3.5) * Math.pow(1e6 / reynolds, 0.3);

  coefficient += (0.043 + 0.080 * Math.exp(-10 * distances.l1) - 0.123 * Math.exp(-7 * distances.l1)) *
    (1 - 0.11 * a) * beta4 / (1 - beta4);
  const m2Prime = 2 * distances.l2 / (1 - beta);
  coefficient -= 0.031 * (m2Prime - 0.8 * Math.pow(m2Prime, 1.1)) * Math.pow(beta, 1.3);
  const pipeDiameterMm = pipeDiameterM * 1000;
  if (pipeDiameterMm < 71.12) {
    coefficient += 0.011 * (0.75 - beta) * (2.8 - pipeDiameterMm / 25.4);
  }
  if (beta < 0.2) {
    coefficient = Math.max(coefficient, 0.595);
  }
  return coefficient;
}

function expansibilityFactorFor(input: OrificeMeterInput, beta: number): number {
  if (input.phase === 'liquid') {
    return 1;
  }
  const tau = 1 - input.deltaP / input.upstreamPressure;
  return 1 - (0.351 + 0.256 * Math.pow(beta, 4) + 0.93 * Math.pow(beta, 8)) *
    (1 - Math.pow(tau, 1 / input.isentropicExp));
}

function tapDistances(tapType: OrificeTapType, pipeDiameterM: number): TapDistances {
  if (tapType === 'corner') {
    return { l1: 0, l2: 0 };
  }
  if (tapType === 'flange') {
    const distanceRatio = 0.0254 / pipeDiameterM;
    return { l1: distanceRatio, l2: distanceRatio };
  }
  return { l1: 1, l2: 0.47 };
}

function reynoldsPipe(input: OrificeMeterInput, flowM3s: number): number {
  const pipeDiameterM = input.pipeDiameter / 1000;
  const velocity = flowM3s / pipeArea(pipeDiameterM);
  return input.density * velocity * pipeDiameterM / input.viscosity;
}

function pipeArea(pipeDiameterM: number): number {
  return Math.PI * pipeDiameterM * pipeDiameterM / 4;
}

function orificeArea(orificeDiameterM: number): number {
  return Math.PI * orificeDiameterM * orificeDiameterM / 4;
}

function buildWarnings(input: OrificeMeterInput, beta: number, reynolds: number, pressureRatio: number, converged: boolean): CalcWarning[] {
  const warnings: CalcWarning[] = [
    {
      level: 'info',
      code: 'INSTALLATION_REQUIRED',
      message: '孔板计算结果需结合ISO 5167安装条件复核，包括直管段、取压口、孔板锐边、粗糙度和脉动流。'
    }
  ];
  if (!converged) {
    warnings.push({
      level: 'danger',
      code: 'ITERATION_NOT_CONVERGED',
      message: '迭代未在 50 次内收敛，结果不可用于工程判断；请调整输入并复核。'
    });
  }
  if (beta < 0.1 || beta > 0.75) {
    warnings.push({
      level: 'warning',
      code: 'BETA_RANGE',
      message: `beta=${formatValue(beta, 4)} 超出常用推荐范围0.1~0.75，建议调整管径、孔径或压差。`
    });
  } else if (beta > 0.7) {
    warnings.push({
      level: 'info',
      code: 'BETA_NEAR_LIMIT',
      message: `beta=${formatValue(beta, 4)} 接近0.75上限，需重点复核ISO 5167适用性。`
    });
  }
  if (reynolds < 5000) {
    warnings.push({
      level: 'warning',
      code: 'LOW_REYNOLDS',
      message: `Re_D=${formatValue(reynolds, 0)} 低于 ISO 5167-2:2022 的 5000 下限，结果已标为 source_required。`
    });
  }
  if (input.phase === 'gas' && pressureRatio > 0.25) {
    warnings.push({
      level: 'warning',
      code: 'HIGH_GAS_PRESSURE_RATIO',
      message: `dP/P1=${formatValue(pressureRatio, 4)} 较高，可膨胀系数近似需用完整ISO 5167流程或厂家软件复核。`
    });
  }
  if (input.phase === 'gas') {
    warnings.push({
      level: 'info',
      code: 'UPSTREAM_DENSITY_BASIS',
      message: '气体密度必须对应输入的上游绝压和实际温度；输出体积流量也以上游工况为基准。'
    });
  }
  return warnings;
}

function phaseName(phase: OrificeFluidPhase): string {
  return phase === 'gas' ? '气体' : '液体';
}

function modeName(mode: OrificeMeterMode): string {
  return mode === 'diameter_to_flow' ? '已知孔径求流量' : '已知流量求孔径';
}

function isSupportedMode(mode: OrificeMeterMode): boolean {
  return mode === 'diameter_to_flow' || mode === 'flow_to_diameter';
}

function isSupportedPhase(phase: OrificeFluidPhase): boolean {
  return phase === 'liquid' || phase === 'gas';
}

function isPositiveFinite(value: number | undefined): boolean {
  return value !== undefined && Number.isFinite(value) && value > 0;
}

function validatePositive(value: number | undefined, field: string, message: string, errors: ValidationIssue[]): void {
  if (!isPositiveFinite(value)) {
    errors.push({ field, code: 'INVALID_POSITIVE_NUMBER', message });
  }
}
