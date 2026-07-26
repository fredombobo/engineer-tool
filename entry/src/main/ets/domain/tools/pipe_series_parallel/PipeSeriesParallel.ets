import {
  CalcResult,
  CalcWarning,
  FormattedSecondaryResult,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  GRAVITY,
  PARALLEL_MAX_ITERATIONS,
  PARALLEL_TOLERANCE,
  PIPE_SERIES_PARALLEL_SOURCE,
  PIPE_SERIES_PARALLEL_SOURCE_STATUS
} from './PipeSeriesParallelData';
import {
  PipeNetworkMode,
  PipeSegmentInput,
  PipeSegmentResult,
  PipeSeriesParallelInput,
  PipeSeriesParallelOutput
} from './PipeSeriesParallelTypes';

interface SegmentHydraulicState {
  result: PipeSegmentResult;
  headLoss: number;
  resistance: number;
}

interface ParallelSolveResult {
  flows: number[];
  iterations: number;
  converged: boolean;
  maxHeadLossSpread: number;
  headLossSpreadRatio: number;
  flowBalanceError: number;
}

export function defaultInput(): PipeSeriesParallelInput {
  return {
    mode: 'series',
    density: 1000,
    viscosity: 1,
    totalFlow: 0.05,
    segments: [
      { diameter: 0.2, length: 100, roughness: 0.05, localK: 0 },
      { diameter: 0.15, length: 80, roughness: 0.05, localK: 0 }
    ]
  };
}

export function validate(input: PipeSeriesParallelInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  if (input.mode !== 'series' && input.mode !== 'parallel') {
    errors.push({ field: 'mode', code: 'INVALID_MODE', message: '请选择串联或并联模式' });
  }
  if (!input.segments || input.segments.length < 2) {
    errors.push({ field: 'segments', code: 'TOO_FEW_SEGMENTS', message: '至少需要两段管道' });
  }
  validatePositive(input.density, 'density', '流体密度应大于 0 kg/m3', errors);
  validatePositive(input.viscosity, 'viscosity', '动力粘度应大于 0 mPa*s', errors);
  validatePositive(input.totalFlow, 'totalFlow', '总流量应大于 0 m3/s', errors);

  if (input.segments) {
    input.segments.forEach((segment: PipeSegmentInput, index: number) => {
      const suffix = `${index + 1}`;
      validatePositive(segment.diameter, `diameter${suffix}`, `管段 ${suffix} 内径应大于 0 m`, errors);
      validatePositive(segment.length, `length${suffix}`, `管段 ${suffix} 长度应大于 0 m`, errors);
      if (!Number.isFinite(segment.roughness) || segment.roughness < 0) {
        errors.push({ field: `roughness${suffix}`, code: 'INVALID_ROUGHNESS', message: `管段 ${suffix} 粗糙度不能为负数` });
      }
      if (!Number.isFinite(segment.localK) || segment.localK < 0) {
        errors.push({ field: `localK${suffix}`, code: 'INVALID_LOCAL_K', message: `管段 ${suffix} 局部阻力系数 K 不能为负数` });
      }
    });
  }

  return { valid: errors.length === 0, errors };
}

export function calculate(input: PipeSeriesParallelInput): CalcResult<PipeSeriesParallelInput, PipeSeriesParallelOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const warnings: CalcWarning[] = [];
  const trace: string[] = [];
  const solvedParallel = input.mode === 'parallel' ? solveParallelFlows(input, trace) : undefined;
  const flows = input.mode === 'series'
    ? input.segments.map(() => input.totalFlow)
    : (solvedParallel as ParallelSolveResult).flows;
  let iterations = 0;
  let converged = true;
  let maxHeadLossSpread = 0;
  let headLossSpreadRatio = 0;
  let flowBalanceError = 0;

  if (input.mode === 'parallel') {
    iterations = (solvedParallel as ParallelSolveResult).iterations;
    converged = (solvedParallel as ParallelSolveResult).converged;
    maxHeadLossSpread = (solvedParallel as ParallelSolveResult).maxHeadLossSpread;
    headLossSpreadRatio = (solvedParallel as ParallelSolveResult).headLossSpreadRatio;
    flowBalanceError = (solvedParallel as ParallelSolveResult).flowBalanceError;
  }

  const states: SegmentHydraulicState[] = input.segments.map((segment: PipeSegmentInput, index: number) => hydraulicState(input, segment, index, flows[index]));
  const results = states.map((state: SegmentHydraulicState) => state.result);
  const totalHeadLoss = input.mode === 'series'
    ? states.reduce((sum: number, state: SegmentHydraulicState) => sum + state.headLoss, 0)
    : averageHeadLoss(states);
  const equivalentResistance = totalHeadLoss / (input.totalFlow * input.totalFlow);
  const firstArea = pipeArea(input.segments[0].diameter);
  const baseVelocity = input.mode === 'series' ? input.totalFlow / firstArea : 0;
  const equivalentK = input.mode === 'series' ? totalHeadLoss / (baseVelocity * baseVelocity / (2 * GRAVITY)) : 0;

  trace.push(input.mode === 'series'
    ? '串联模式：每段流量相同，总水头损失为各段沿程损失之和。'
    : `并联模式：每段水头损失相同，总流量按阻力迭代分配；iterations=${iterations}, relativeSpread=${formatValue(headLossSpreadRatio, 10)}, flowBalanceError=${formatValue(flowBalanceError, 12)} m3/s`);
  results.forEach((result: PipeSegmentResult) => {
    trace.push(`管段 ${result.index + 1}: A=pi*D^2/4=${formatValue(result.area, 6)} m2, Q=${formatValue(result.flow, 5)} m3/s, v=Q/A=${formatValue(result.velocity, 4)} m/s`);
    trace.push(`管段 ${result.index + 1}: Re=rho*v*D/mu=${formatValue(result.reynolds, 0)}, eps/D=${formatValue(result.relativeRoughness, 6)}, f=${formatValue(result.frictionFactor, 6)}`);
    trace.push(`管段 ${result.index + 1}: hf=${formatValue(result.frictionHeadLoss, 4)} m, hK=K*v^2/(2g)=${formatValue(result.localHeadLoss, 4)} m, h=${formatValue(result.headLoss, 4)} m`);
  });
  trace.push(input.mode === 'series'
    ? `总水头损失 H=sum(hf_i)=${formatValue(totalHeadLoss, 4)} m`
    : `并联等效水头损失 H=avg(hf_i)=${formatValue(totalHeadLoss, 4)} m`);
  trace.push(input.mode === 'series'
    ? `工作点等效阻力 R=H/Q^2=${formatValue(equivalentResistance, 2)} m/(m3/s)^2; first-segment-reference K=${formatValue(equivalentK, 3)}`
    : `工作点等效阻力 R=H/Q_total^2=${formatValue(equivalentResistance, 2)} m/(m3/s)^2；并联支路无唯一基准管径，不输出等效 K。`);

  addWarnings(input, results, converged, maxHeadLossSpread, flowBalanceError, warnings);

  return {
    toolId: 'pipe-series-parallel',
    title: '串并联管道',
    inputs: input,
    normalizedInputs: [
      { key: 'mode', value: input.mode },
      { key: 'density', value: `${input.density}` },
      { key: 'viscosity', value: `${input.viscosity}` },
      { key: 'totalFlow', value: `${input.totalFlow}` },
      { key: 'segments', value: `${input.segments.length}` }
    ],
    assumptions: [
      'Darcy-Weisbach 沿程损失 hf=f*(L/D)*v^2/(2g)，局部损失 hK=K*v^2/(2g)',
      '湍流摩擦因子使用 Colebrook 迭代，层流使用 f=64/Re',
      input.mode === 'series' ? '串联管段流量相同' : '并联管段两端压降相同，并按阻力迭代分配流量',
      '输入 K 仅包含用户指定的局部阻力；未填写的三通、汇流、分流和连接节点损失不会自动估算',
      `Source status: ${PIPE_SERIES_PARALLEL_SOURCE_STATUS}`
    ],
    formulaTrace: trace,
    outputs: {
      mode: input.mode,
      segments: results,
      totalHeadLoss,
      equivalentK,
      equivalentResistance,
      baseVelocity,
      iterations,
      converged,
      maxHeadLossSpread,
      headLossSpreadRatio,
      flowBalanceError,
      description: input.mode === 'series'
        ? `串联总水头损失为 ${formatValue(totalHeadLoss, 3)} m`
        : `并联等效水头损失为 ${formatValue(totalHeadLoss, 3)} m，流量已按阻力分配`
    },
    warnings,
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<PipeSeriesParallelInput, PipeSeriesParallelOutput>): FormattedResult {
  const secondary: FormattedSecondaryResult[] = [];
  secondary.push({
    label: '等效阻力 R',
    value: formatValue(result.outputs.equivalentResistance, 2),
    unit: 'm/(m3/s)^2'
  });
  if (result.outputs.mode === 'series') {
    secondary.push({
      label: '首段基准等效 K',
      value: formatValue(result.outputs.equivalentK, 3),
      unit: ''
    });
    secondary.push({
      label: '首段基准流速',
      value: formatValue(result.outputs.baseVelocity, 3),
      unit: 'm/s'
    });
  }
  secondary.push({
    label: '管段数量',
    value: `${result.outputs.segments.length}`,
    unit: ''
  });

  if (result.outputs.mode === 'parallel') {
    secondary.push({
      label: '并联迭代次数',
      value: `${result.outputs.iterations}`,
      unit: ''
    });
    secondary.push({
      label: '最大水头差',
      value: formatValue(result.outputs.maxHeadLossSpread, 6),
      unit: 'm'
    });
    secondary.push({
      label: '相对水头差',
      value: formatValue(result.outputs.headLossSpreadRatio, 8),
      unit: ''
    });
    secondary.push({
      label: '流量守恒误差',
      value: formatValue(result.outputs.flowBalanceError, 10),
      unit: 'm3/s'
    });
  }

  result.outputs.segments.forEach((segment: PipeSegmentResult) => {
    secondary.push({
      label: `管段${segment.index + 1} Q/v`,
      value: `${formatValue(segment.flow, 5)} / ${formatValue(segment.velocity, 3)}`,
      unit: 'm3/s, m/s'
    });
    secondary.push({
      label: `管段${segment.index + 1} Re/f/h`,
      value: `${formatValue(segment.reynolds, 0)} / ${formatValue(segment.frictionFactor, 5)} / ${formatValue(segment.headLoss, 3)}`,
      unit: 'm'
    });
    secondary.push({
      label: `管段${segment.index + 1} hf/hK`,
      value: `${formatValue(segment.frictionHeadLoss, 3)} / ${formatValue(segment.localHeadLoss, 3)}`,
      unit: 'm'
    });
    if (result.outputs.mode === 'parallel') {
      secondary.push({
        label: `管段${segment.index + 1} 流量占比`,
        value: formatValue(segment.flowFraction * 100, 1),
        unit: '%'
      });
    }
  });

  return {
    primary: {
      label: '总水头损失',
      value: formatValue(result.outputs.totalHeadLoss, 3),
      unit: 'm',
      statusText: result.outputs.mode === 'series' ? '串联' : (result.outputs.converged ? '并联已收敛' : '并联未完全收敛')
    },
    secondary,
    trace: result.formulaTrace,
    source: `${PIPE_SERIES_PARALLEL_SOURCE}; status=${PIPE_SERIES_PARALLEL_SOURCE_STATUS}`
  };
}

export function formatInputSummary(input: PipeSeriesParallelInput): string {
  return `${input.mode}, Q=${formatValue(input.totalFlow, 4)} m3/s, ${input.segments.length} segments`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? fixed.replace(/0+$/, '').replace(/\.$/, '') : fixed;
}

function solveParallelFlows(input: PipeSeriesParallelInput, trace: string[]): ParallelSolveResult {
  const count = input.segments.length;
  let flows = input.segments.map((segment: PipeSegmentInput) => {
    const area = pipeArea(segment.diameter);
    return area;
  });
  const areaSum = flows.reduce((sum: number, area: number) => sum + area, 0);
  flows = flows.map((area: number) => input.totalFlow * area / areaSum);

  let converged = false;
  let maxHeadLossSpread = Number.MAX_VALUE;
  let headLossSpreadRatio = Number.MAX_VALUE;
  let flowBalanceError = Number.MAX_VALUE;
  let iterations = 0;

  while (iterations < PARALLEL_MAX_ITERATIONS) {
    const states = input.segments.map((segment: PipeSegmentInput, index: number) => hydraulicState(input, segment, index, flows[index]));
    const resistances = states.map((state: SegmentHydraulicState) => Math.max(state.resistance, 1e-12));
    const conductanceSum = resistances.reduce((sum: number, resistance: number) => sum + 1 / Math.sqrt(resistance), 0);
    const targetHead = Math.pow(input.totalFlow / conductanceSum, 2);
    const nextFlows = resistances.map((resistance: number) => Math.sqrt(targetHead / resistance));
    const flowError = maxRelativeFlowChange(flows, nextFlows);
    flows = nextFlows;

    const nextStates = input.segments.map((segment: PipeSegmentInput, index: number) => hydraulicState(input, segment, index, flows[index]));
    maxHeadLossSpread = headLossSpread(nextStates);
    const meanHeadLoss = averageHeadLoss(nextStates);
    headLossSpreadRatio = maxHeadLossSpread / Math.max(meanHeadLoss, 1e-12);
    flowBalanceError = Math.abs(flows.reduce((sum: number, flow: number) => sum + flow, 0) - input.totalFlow);
    iterations++;

    if (flowError < PARALLEL_TOLERANCE && headLossSpreadRatio < 1e-6 && flowBalanceError < 1e-10) {
      converged = true;
      break;
    }
  }

  trace.push(`Parallel allocation iterations=${iterations}, converged=${converged ? 'true' : 'false'}`);
  return { flows, iterations, converged, maxHeadLossSpread, headLossSpreadRatio, flowBalanceError };
}

function hydraulicState(input: PipeSeriesParallelInput, segment: PipeSegmentInput, index: number, flow: number): SegmentHydraulicState {
  const area = pipeArea(segment.diameter);
  const velocity = flow / area;
  const dynamicViscosity = input.viscosity / 1000;
  const reynolds = input.density * velocity * segment.diameter / dynamicViscosity;
  const relativeRoughness = segment.roughness / 1000 / segment.diameter;
  const frictionFactor = frictionFactorFor(reynolds, relativeRoughness);
  const velocityHead = velocity * velocity / (2 * GRAVITY);
  const frictionHeadLoss = frictionFactor * (segment.length / segment.diameter) * velocityHead;
  const localHeadLoss = segment.localK * velocityHead;
  const headLoss = frictionHeadLoss + localHeadLoss;
  const resistance = headLoss / (flow * flow);
  return {
    result: {
      index,
      diameter: segment.diameter,
      length: segment.length,
      roughness: segment.roughness,
      localK: segment.localK,
      area,
      flow,
      flowFraction: flow / input.totalFlow,
      velocity,
      reynolds,
      relativeRoughness,
      frictionFactor,
      frictionHeadLoss,
      localHeadLoss,
      headLoss,
      resistanceCoefficient: resistance
    },
    headLoss,
    resistance
  };
}

function frictionFactorFor(reynolds: number, relativeRoughness: number): number {
  if (reynolds < 2300) {
    return 64 / reynolds;
  }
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

function pipeArea(diameter: number): number {
  return Math.PI * diameter * diameter / 4;
}

function averageHeadLoss(states: SegmentHydraulicState[]): number {
  return states.reduce((sum: number, state: SegmentHydraulicState) => sum + state.headLoss, 0) / states.length;
}

function headLossSpread(states: SegmentHydraulicState[]): number {
  let minValue = Number.MAX_VALUE;
  let maxValue = 0;
  states.forEach((state: SegmentHydraulicState) => {
    minValue = Math.min(minValue, state.headLoss);
    maxValue = Math.max(maxValue, state.headLoss);
  });
  return maxValue - minValue;
}

function maxRelativeFlowChange(previous: number[], next: number[]): number {
  let maxValue = 0;
  for (let index = 0; index < previous.length; index++) {
    const denominator = Math.max(Math.abs(previous[index]), 1e-12);
    maxValue = Math.max(maxValue, Math.abs(next[index] - previous[index]) / denominator);
  }
  return maxValue;
}

function addWarnings(input: PipeSeriesParallelInput, segments: PipeSegmentResult[], converged: boolean, maxHeadLossSpread: number, flowBalanceError: number, warnings: CalcWarning[]): void {
  segments.forEach((segment: PipeSegmentResult) => {
    if (segment.reynolds >= 2300 && segment.reynolds < 4000) {
      warnings.push({
        level: 'info',
        code: `TRANSITIONAL_FLOW_${segment.index + 1}`,
        message: `管段 ${segment.index + 1} 雷诺数 ${formatValue(segment.reynolds, 0)} 处于过渡区，摩擦因子不确定性较高。`
      });
    }
    if (segment.velocity > 5) {
      warnings.push({
        level: 'warning',
        code: `HIGH_VELOCITY_${segment.index + 1}`,
        message: `管段 ${segment.index + 1} 流速 ${formatValue(segment.velocity, 2)} m/s 较高，请复核噪声、冲蚀和压降。`
      });
    }
  });
  if (input.mode === 'parallel' && !converged) {
    warnings.push({
      level: 'warning',
      code: 'PARALLEL_NOT_CONVERGED',
      message: `并联流量分配未完全收敛，最终最大水头差 ${formatValue(maxHeadLossSpread, 6)} m。`
    });
  }
  if (input.mode === 'parallel' && flowBalanceError > 1e-10) {
    warnings.push({
      level: 'warning',
      code: 'FLOW_BALANCE_ERROR',
      message: `并联支路流量和与总流量偏差 ${formatValue(flowBalanceError, 10)} m3/s，结果不可作为收敛解使用。`
    });
  }
  if (input.segments.every((segment: PipeSegmentInput) => segment.localK === 0)) {
    warnings.push({
      level: 'info',
      code: 'NO_LOCAL_LOSS',
      message: '所有管段局部阻力 K 均为 0；若存在三通、阀门、弯头或汇流/分流损失，请补充 K 后再计算。'
    });
  }
  warnings.push({
    level: 'info',
    code: 'SOURCE_PARTIAL',
    message: '串并联管道公式按参考项目迁移，尚未在工程审查中找到独立验算记录；未包含节点局部损失。'
  });
}

function validatePositive(value: number, field: string, message: string, errors: ValidationIssue[]): void {
  if (!Number.isFinite(value) || value <= 0) {
    errors.push({ field, code: 'INVALID_POSITIVE_NUMBER', message });
  }
}



