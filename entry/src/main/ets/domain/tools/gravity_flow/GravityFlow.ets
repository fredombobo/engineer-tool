import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  findGravityFlowMedium,
  GRAVITY_FLOW_FORMULA_SOURCE,
  GRAVITY_FLOW_MEDIA,
  GRAVITY_FLOW_PROPERTIES,
  GRAVITY_FLOW_REVIEW_NOTE
} from './GravityFlowData';
import {
  GravityFlowInput,
  GravityFlowMedium,
  GravityFlowMediumId,
  GravityFlowOutput,
  GravityFlowPropertyPoint
} from './GravityFlowTypes';

const GRAVITY = 9.81;

interface HydraulicState {
  velocity: number;
  reynolds: number;
  frictionFactor: number;
  frictionLoss: number;
  localLoss: number;
  totalLoss: number;
}

interface MediaProperties {
  density: number;
  viscosity: number;
}

export function defaultInput(): GravityFlowInput {
  return {
    medium: 'water',
    concentration: 0,
    temperature: 20,
    head: 5,
    innerDiameter: 100,
    pipeLength: 100,
    roughness: 0.046,
    localK: 1.5
  };
}

export function getGravityFlowMedia(): GravityFlowMedium[] {
  return GRAVITY_FLOW_MEDIA.slice();
}

export function validate(input: GravityFlowInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  const medium = findGravityFlowMedium(input.medium);
  if (!medium) {
    errors.push({ field: 'medium', code: 'INVALID_MEDIUM', message: '请选择有效介质' });
  } else {
    if (!Number.isFinite(input.temperature) || input.temperature < medium.tempRange[0] || input.temperature > medium.tempRange[1]) {
      errors.push({
        field: 'temperature',
        code: 'TEMPERATURE_OUT_OF_RANGE',
        message: `温度范围应为 ${formatValue(medium.tempRange[0], 0)}~${formatValue(medium.tempRange[1], 0)} degC`
      });
    }
    if (medium.concentrationRange !== undefined &&
      (!Number.isFinite(input.concentration) || input.concentration < medium.concentrationRange[0] || input.concentration > medium.concentrationRange[1])) {
      errors.push({
        field: 'concentration',
        code: 'CONCENTRATION_OUT_OF_RANGE',
        message: `浓度范围应为 ${formatValue(medium.concentrationRange[0], 0)}~${formatValue(medium.concentrationRange[1], 0)} ${medium.concentrationUnit}`
      });
    }
  }

  validatePositive(input.head, 'head', '水位差应大于 0', errors);
  validatePositive(input.innerDiameter, 'innerDiameter', '管道内径应大于 0', errors);
  validatePositive(input.pipeLength, 'pipeLength', '管长应大于 0', errors);
  if (!Number.isFinite(input.roughness) || input.roughness < 0) {
    errors.push({ field: 'roughness', code: 'INVALID_ROUGHNESS', message: '粗糙度应大于或等于 0' });
  }
  if (!Number.isFinite(input.localK) || input.localK < 0) {
    errors.push({ field: 'localK', code: 'INVALID_LOCAL_K', message: '局部阻力 ΣK 应大于或等于 0' });
  }

  return { valid: errors.length === 0, errors };
}

export function calculate(input: GravityFlowInput): CalcResult<GravityFlowInput, GravityFlowOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const warnings: CalcWarning[] = [];
  const trace: string[] = [];
  const medium = findGravityFlowMedium(input.medium) as GravityFlowMedium;
  const concentration = medium.concentrationRange === undefined ? 0 : input.concentration;
  const properties = getMediaProperties(input.medium, input.temperature, concentration);
  const diameterM = input.innerDiameter / 1000;
  const area = Math.PI * Math.pow(diameterM, 2) / 4;
  const relativeRoughness = input.innerDiameter > 0 ? input.roughness / input.innerDiameter : 0;

  trace.push(`介质: ${medium.name}; T=${formatValue(input.temperature, 1)} degC; C=${formatValue(concentration, 3)} ${medium.concentrationUnit}`);
  trace.push(`物性插值: rho=${formatValue(properties.density, 2)} kg/m3; mu=${formatValue(properties.viscosity, 4)} cP`);
  trace.push(`几何参数: H=${formatValue(input.head, 3)} m; D=${formatValue(input.innerDiameter, 2)} mm; L=${formatValue(input.pipeLength, 2)} m; localK=${formatValue(input.localK, 3)}`);

  let lowVelocity = 0;
  let highVelocity = Math.sqrt(2 * GRAVITY * input.head);
  let highState = stateForVelocity(highVelocity, diameterM, input.pipeLength, input.localK, properties, relativeRoughness);
  let expandCount = 0;
  while (highState.totalLoss < input.head && expandCount < 20) {
    highVelocity *= 2;
    highState = stateForVelocity(highVelocity, diameterM, input.pipeLength, input.localK, properties, relativeRoughness);
    expandCount++;
  }

  let state = highState;
  let iterations = 0;
  let converged = false;
  for (let index = 0; index < 80; index++) {
    const midVelocity = (lowVelocity + highVelocity) / 2;
    const midState = stateForVelocity(midVelocity, diameterM, input.pipeLength, input.localK, properties, relativeRoughness);
    state = midState;
    iterations = index + 1;

    const residual = midState.totalLoss - input.head;
    if (Math.abs(residual) / input.head < 1e-6) {
      converged = true;
      break;
    }
    if (residual > 0) {
      highVelocity = midVelocity;
    } else {
      lowVelocity = midVelocity;
    }
  }

  if (!converged) {
    warnings.push({
      level: 'warning',
      code: 'NOT_CONVERGED',
      message: `迭代 ${formatValue(iterations, 0)} 次后仍未达到 1e-6 相对水头残差。`
    });
  }
  if (input.localK === 0) {
    warnings.push({
      level: 'info',
      code: 'NO_LOCAL_LOSS',
      message: '局部阻力 ΣK 为 0；工程评审建议实际重力流应考虑进出口、弯头和阀门损失。'
    });
  }
  if (state.localLoss / input.head > 0.3) {
    warnings.push({
      level: 'warning',
      code: 'LOCAL_LOSS_DOMINANT',
      message: `局部损失占可用水头 ${formatValue(state.localLoss / input.head * 100, 1)}%，请复核管件 K 值。`
    });
  }
  if (state.velocity < 0.3) {
    warnings.push({
      level: 'warning',
      code: 'LOW_VELOCITY',
      message: `流速 ${formatValue(state.velocity, 3)} m/s 偏低，可能不利于稳定排放或自清洁。`
    });
  }
  if (state.velocity > 5) {
    warnings.push({
      level: 'warning',
      code: 'HIGH_VELOCITY',
      message: `流速 ${formatValue(state.velocity, 3)} m/s 偏高，请复核噪声、冲蚀和出口条件。`
    });
  }

  const flow = area * state.velocity * 3600;
  trace.push(`求解方程: H = [f*(L/D)+ΣK] * v2/(2g)`);
  trace.push(`摩擦因子: Re=${formatValue(state.reynolds, 0)}; f=${formatValue(state.frictionFactor, 6)}`);
  trace.push(`沿程损失: hf = f*(L/D)*v2/(2g) = ${formatValue(state.frictionLoss, 4)} m`);
  trace.push(`局部损失: hl = ΣK*v2/(2g) = ${formatValue(state.localLoss, 4)} m`);
  trace.push(`总损失: hf+hl = ${formatValue(state.totalLoss, 4)} m; 迭代次数 ${formatValue(iterations, 0)}`);
  trace.push(`流量: Q = A*v*3600 = ${formatValue(flow, 3)} m3/h`);

  return {
    toolId: 'gravity-flow',
    title: '重力流计算',
    inputs: input,
    normalizedInputs: [
      { key: 'medium', value: input.medium },
      { key: 'concentration', value: `${concentration}` },
      { key: 'temperature', value: `${input.temperature}` },
      { key: 'head', value: `${input.head}` },
      { key: 'innerDiameter', value: `${input.innerDiameter}` },
      { key: 'pipeLength', value: `${input.pipeLength}` },
      { key: 'roughness', value: `${input.roughness}` },
      { key: 'localK', value: `${input.localK}` }
    ],
    assumptions: [
      GRAVITY_FLOW_FORMULA_SOURCE,
      GRAVITY_FLOW_REVIEW_NOTE,
      `介质数据: ${medium.source}; 数据状态 ${medium.sourceStatus}`,
      '二分迭代求解水头平衡，避免 Newton 初值导致的负流量'
    ],
    formulaTrace: trace,
    outputs: {
      flow,
      velocity: state.velocity,
      reynolds: state.reynolds,
      frictionFactor: state.frictionFactor,
      frictionLoss: state.frictionLoss,
      localLoss: state.localLoss,
      totalLoss: state.totalLoss,
      density: properties.density,
      viscosity: properties.viscosity,
      iterations,
      converged
    },
    warnings,
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<GravityFlowInput, GravityFlowOutput>): FormattedResult {
  return {
    primary: {
      label: '重力流量',
      value: formatValue(result.outputs.flow, 3),
      unit: 'm3/h',
      statusText: result.outputs.converged ? `已收敛 ${formatValue(result.outputs.iterations, 0)} 次` : '未完全收敛'
    },
    secondary: [
      { label: '流速', value: formatValue(result.outputs.velocity, 3), unit: 'm/s' },
      { label: '雷诺数', value: formatRe(result.outputs.reynolds), unit: '' },
      { label: '摩擦因子', value: formatValue(result.outputs.frictionFactor, 6), unit: '' },
      { label: '沿程损失', value: formatValue(result.outputs.frictionLoss, 4), unit: 'm' },
      { label: '局部损失', value: formatValue(result.outputs.localLoss, 4), unit: 'm' },
      { label: '总损失', value: formatValue(result.outputs.totalLoss, 4), unit: 'm' },
      { label: '密度', value: formatValue(result.outputs.density, 1), unit: 'kg/m3' },
      { label: '黏度', value: formatValue(result.outputs.viscosity, 4), unit: 'cP' }
    ],
    trace: result.formulaTrace,
    source: `${GRAVITY_FLOW_FORMULA_SOURCE}; ${GRAVITY_FLOW_REVIEW_NOTE}`
  };
}

export function formatInputSummary(input: GravityFlowInput): string {
  return `${input.medium}, H=${formatValue(input.head, 2)} m, D=${formatValue(input.innerDiameter, 1)} mm, L=${formatValue(input.pipeLength, 1)} m`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? fixed.replace(/0+$/, '').replace(/\.$/, '') : fixed;
}

function stateForVelocity(
  velocity: number,
  diameterM: number,
  pipeLength: number,
  localK: number,
  properties: MediaProperties,
  relativeRoughness: number
): HydraulicState {
  const viscosityPaS = properties.viscosity / 1000;
  const reynolds = properties.density * velocity * diameterM / viscosityPaS;
  const frictionFactor = reynolds < 2300 ? 64 / reynolds : solveColebrook(reynolds, relativeRoughness);
  const velocityHead = Math.pow(velocity, 2) / (2 * GRAVITY);
  const frictionLoss = frictionFactor * (pipeLength / diameterM) * velocityHead;
  const localLoss = localK * velocityHead;
  return {
    velocity,
    reynolds,
    frictionFactor,
    frictionLoss,
    localLoss,
    totalLoss: frictionLoss + localLoss
  };
}

function getMediaProperties(medium: GravityFlowMediumId, temperature: number, concentration: number): MediaProperties {
  const mediumPoints = GRAVITY_FLOW_PROPERTIES.filter((item: GravityFlowPropertyPoint) => item.medium === medium);
  const temperatures = uniqueSorted(mediumPoints.map((item: GravityFlowPropertyPoint) => item.temperature));
  const tBounds = boundsFor(temperatures, temperature);
  const lower = propertiesAtTemperature(mediumPoints, tBounds[0], concentration);
  const upper = propertiesAtTemperature(mediumPoints, tBounds[1], concentration);
  const ratio = tBounds[1] === tBounds[0] ? 0 : (temperature - tBounds[0]) / (tBounds[1] - tBounds[0]);
  return {
    density: lower.density + ratio * (upper.density - lower.density),
    viscosity: lower.viscosity + ratio * (upper.viscosity - lower.viscosity)
  };
}

function propertiesAtTemperature(points: GravityFlowPropertyPoint[], temperature: number, concentration: number): MediaProperties {
  const atTemperature = points.filter((item: GravityFlowPropertyPoint) => item.temperature === temperature);
  if (atTemperature.length === 0) {
    return { density: points[0].density, viscosity: points[0].viscosity };
  }
  const concentrations = uniqueSorted(atTemperature.map((item: GravityFlowPropertyPoint) => item.concentration));
  const cBounds = boundsFor(concentrations, concentration);
  const lower = pointAt(atTemperature, cBounds[0]);
  const upper = pointAt(atTemperature, cBounds[1]);
  const ratio = cBounds[1] === cBounds[0] ? 0 : (concentration - cBounds[0]) / (cBounds[1] - cBounds[0]);
  return {
    density: lower.density + ratio * (upper.density - lower.density),
    viscosity: lower.viscosity + ratio * (upper.viscosity - lower.viscosity)
  };
}

function pointAt(points: GravityFlowPropertyPoint[], concentration: number): GravityFlowPropertyPoint {
  const match = points.find((item: GravityFlowPropertyPoint) => item.concentration === concentration);
  if (!match) {
    throw new Error(`缺少重力流物性网格点: concentration=${concentration}`);
  }
  return match;
}

function uniqueSorted(values: number[]): number[] {
  const result: number[] = [];
  values.forEach((value: number) => {
    if (result.indexOf(value) < 0) {
      result.push(value);
    }
  });
  return result.sort((a: number, b: number) => a - b);
}

function boundsFor(sorted: number[], value: number): number[] {
  let lower = sorted[0];
  let upper = sorted[sorted.length - 1];
  sorted.forEach((item: number) => {
    if (item <= value) {
      lower = item;
    }
    if (item >= value && upper === sorted[sorted.length - 1]) {
      upper = item;
    }
  });
  return [lower, upper];
}

function solveColebrook(reynolds: number, relativeRoughness: number): number {
  let frictionFactor = 0.25 / Math.pow(Math.log10(relativeRoughness / 3.7 + 5.74 / Math.pow(reynolds, 0.9)), 2);
  let iterations = 0;
  while (iterations < 80) {
    const rhs = -2 * Math.log10(relativeRoughness / 3.7 + 2.51 / (reynolds * Math.sqrt(Math.abs(frictionFactor))));
    const next = Math.pow(1 / rhs, 2);
    if (Math.abs(next - frictionFactor) / Math.abs(frictionFactor) < 1e-8) {
      return next;
    }
    frictionFactor = next;
    iterations++;
  }
  return frictionFactor;
}

function validatePositive(value: number, field: string, message: string, errors: ValidationIssue[]): void {
  if (!Number.isFinite(value) || value <= 0) {
    errors.push({ field, code: 'INVALID_POSITIVE_NUMBER', message });
  }
}

function formatRe(reynolds: number): string {
  if (reynolds >= 100000) {
    return `${formatValue(reynolds / 10000, 1)}x10^4`;
  }
  return formatValue(reynolds, 0);
}


