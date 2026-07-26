import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  findFluidPreset,
  findPipeMaterialPreset,
  FLUID_PRESETS,
  GRAVITY,
  PIPE_MATERIAL_PRESETS,
  WATER_HAMMER_SOURCE,
  WATER_HAMMER_SOURCE_STATUS
} from './WaterHammerData';
import {
  FluidPreset,
  PipeMaterialPreset,
  WaterHammerInput,
  WaterHammerOutput
} from './WaterHammerTypes';

export function defaultInput(): WaterHammerInput {
  return {
    fluidPresetId: 'water_20c',
    pipeMaterialId: 'steel',
    waveMode: 'auto',
    density: 998.2,
    bulkModulus: 2.18,
    pipeDiameter: 0.5,
    wallThickness: 0.008,
    pipeElasticModulus: 210,
    supportCoefficient: 1,
    velocityChange: 2,
    pipeLength: 100,
    closureTime: 0,
    initialPressure: 0,
    manualWaveSpeed: 1200
  };
}

export function getFluidPresets(): FluidPreset[] {
  return FLUID_PRESETS;
}

export function getPipeMaterialPresets(): PipeMaterialPreset[] {
  return PIPE_MATERIAL_PRESETS;
}

export function validate(input: WaterHammerInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  if (!findFluidPreset(input.fluidPresetId)) {
    errors.push({ field: 'fluidPresetId', code: 'INVALID_FLUID_PRESET', message: '请选择有效的流体预设或自定义流体' });
  }
  if (!findPipeMaterialPreset(input.pipeMaterialId)) {
    errors.push({ field: 'pipeMaterialId', code: 'INVALID_PIPE_PRESET', message: '请选择有效的管材预设或自定义管材' });
  }
  if (input.waveMode !== 'auto' && input.waveMode !== 'manual') {
    errors.push({ field: 'waveMode', code: 'INVALID_WAVE_MODE', message: '请选择自动计算或手动输入波速' });
  }
  const resolved = resolvePresetValues(input);
  validatePositive(resolved.density, 'density', '流体密度应大于 0 kg/m3', errors);
  if (input.waveMode === 'auto') {
    validatePositive(resolved.bulkModulus, 'bulkModulus', '流体体积弹性模量 K 应大于 0 GPa', errors);
    validatePositive(resolved.pipeDiameter, 'pipeDiameter', '管道内径 D 应大于 0 m', errors);
    validatePositive(resolved.wallThickness, 'wallThickness', '管道壁厚 t 应大于 0 m', errors);
    validatePositive(resolved.pipeElasticModulus, 'pipeElasticModulus', '管道弹性模量 Ep 应大于 0 GPa', errors);
    if (!Number.isFinite(resolved.supportCoefficient) || resolved.supportCoefficient < 0.5 || resolved.supportCoefficient > 1.2) {
      errors.push({ field: 'supportCoefficient', code: 'INVALID_SUPPORT_COEFFICIENT', message: '管道约束修正系数 Cs 应在 0.5 到 1.2 之间' });
    }
  }
  validatePositive(input.velocityChange, 'velocityChange', '流速降低量 Δv 应大于 0 m/s', errors);
  validatePositive(input.pipeLength, 'pipeLength', '管道长度 L 应大于 0 m', errors);
  if (input.closureTime !== undefined && (!Number.isFinite(input.closureTime) || input.closureTime < 0)) {
    errors.push({ field: 'closureTime', code: 'INVALID_CLOSURE_TIME', message: '关阀时间不能为负数' });
  }
  if (input.initialPressure !== undefined && (!Number.isFinite(input.initialPressure) || input.initialPressure < 0)) {
    errors.push({ field: 'initialPressure', code: 'INVALID_INITIAL_PRESSURE', message: '初始压力不能为负数' });
  }
  if (input.waveMode === 'manual') {
    validatePositive(input.manualWaveSpeed as number, 'manualWaveSpeed', '手动波速 a 应大于 0 m/s', errors);
  }
  return { valid: errors.length === 0, errors };
}

export function calculate(input: WaterHammerInput): CalcResult<WaterHammerInput, WaterHammerOutput> {
  const resolvedInput = resolvePresetValues(input);
  const validation = validate(resolvedInput);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const warnings: CalcWarning[] = [];
  const trace: string[] = [];
  const waveSpeed = resolvedInput.waveMode === 'manual'
    ? resolvedInput.manualWaveSpeed as number
    : calculateWaveSpeed(resolvedInput, trace);
  const velocityChange = resolvedInput.velocityChange;
  const directDeltaPressurePa = resolvedInput.density * waveSpeed * velocityChange;
  const directDeltaPressure = directDeltaPressurePa / 1e6;
  const directHeadRise = directDeltaPressurePa / (resolvedInput.density * GRAVITY);
  const criticalClosureTime = 2 * resolvedInput.pipeLength / waveSpeed;
  const wavePeriod = 4 * resolvedInput.pipeLength / waveSpeed;
  const closureTime = resolvedInput.closureTime === undefined ? 0 : resolvedInput.closureTime;
  const directWaterHammer = closureTime <= 0 || closureTime <= criticalClosureTime;
  const closureRatio = directWaterHammer ? 1 : criticalClosureTime / closureTime;
  const effectiveDeltaPressure = directDeltaPressure * closureRatio;
  const effectiveHeadRise = directHeadRise * closureRatio;
  const initialPressure = resolvedInput.initialPressure === undefined ? 0 : resolvedInput.initialPressure;
  const maxPressure = initialPressure + effectiveDeltaPressure;

  if (resolvedInput.waveMode === 'manual') {
    trace.push(`Pressure wave speed: manual a=${formatValue(waveSpeed, 1)} m/s`);
  }
  trace.push(`Joukowsky direct pressure rise: ΔP=rho*a*Δv=${formatValue(resolvedInput.density, 1)}*${formatValue(waveSpeed, 1)}*${formatValue(velocityChange, 3)}=${formatValue(directDeltaPressure, 3)} MPa`);
  trace.push(`Direct head rise: ΔH=ΔP/(rho*g)=${formatValue(directHeadRise, 2)} m`);
  trace.push(`Critical closure time: tc=2L/a=2*${formatValue(resolvedInput.pipeLength, 2)}/${formatValue(waveSpeed, 1)}=${formatValue(criticalClosureTime, 4)} s`);
  trace.push(`Wave period: T=4L/a=${formatValue(wavePeriod, 4)} s`);
  if (!directWaterHammer) {
    trace.push(`Linear slow-closure estimate (Michaud): effective ΔP=direct ΔP*(tc/t_close)=${formatValue(effectiveDeltaPressure, 3)} MPa`);
  }
  trace.push(`Maximum transient pressure: Pmax=P0+effective ΔP=${formatValue(initialPressure, 3)}+${formatValue(effectiveDeltaPressure, 3)}=${formatValue(maxPressure, 3)} MPa`);

  addWarnings(resolvedInput, waveSpeed, directDeltaPressure, effectiveDeltaPressure, criticalClosureTime, directWaterHammer, warnings);

  return {
    toolId: 'water-hammer',
    title: '水锤压力计算',
    inputs: resolvedInput,
    normalizedInputs: [
      { key: 'waveMode', value: resolvedInput.waveMode },
      { key: 'density', value: `${resolvedInput.density}` },
      { key: 'bulkModulus', value: `${resolvedInput.bulkModulus}` },
      { key: 'pipeDiameter', value: `${resolvedInput.pipeDiameter}` },
      { key: 'wallThickness', value: `${resolvedInput.wallThickness}` },
      { key: 'pipeElasticModulus', value: `${resolvedInput.pipeElasticModulus}` },
      { key: 'supportCoefficient', value: `${resolvedInput.supportCoefficient}` },
      { key: 'velocityChange', value: `${resolvedInput.velocityChange}` },
      { key: 'pipeLength', value: `${resolvedInput.pipeLength}` },
      { key: 'closureTime', value: `${closureTime}` },
      { key: 'initialPressure', value: `${initialPressure}` }
    ],
    assumptions: [
      'Joukowsky equation ΔP=rho*a*Δv for rapid velocity change',
      'Elastic-pipe wave-speed estimate a=sqrt((K/rho)/(1+(K/Ep)*(D/t)*Cs)) in auto mode',
      'Slow closure uses the linear Michaud tc/t_close estimate; the actual valve closure law is not modeled',
      'Friction damping, negative surge, vapor-column separation, anchors, branches, and surge devices are not modeled',
      `Source status: ${WATER_HAMMER_SOURCE_STATUS}`
    ],
    formulaTrace: trace,
    outputs: {
      waveSpeed,
      directDeltaPressure,
      effectiveDeltaPressure,
      directHeadRise,
      effectiveHeadRise,
      wavePeriod,
      criticalClosureTime,
      closureTime,
      directWaterHammer,
      closureRatio,
      initialPressure,
      maxPressure,
      waveMode: resolvedInput.waveMode,
      condition: directWaterHammer
        ? `直接水锤条件：t_close <= 2L/a=${formatValue(criticalClosureTime, 4)} s`
        : `慢关阀估算：t_close > 2L/a=${formatValue(criticalClosureTime, 4)} s`
    },
    warnings,
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<WaterHammerInput, WaterHammerOutput>): FormattedResult {
  return {
    primary: {
      label: '有效压力升高',
      value: formatValue(result.outputs.effectiveDeltaPressure, 3),
      unit: 'MPa',
      statusText: result.outputs.directWaterHammer ? '直接水锤' : '慢关阀估算'
    },
    secondary: [
      { label: 'Joukowsky 直接压力', value: formatValue(result.outputs.directDeltaPressure, 3), unit: 'MPa' },
      { label: '最大瞬态压力（同 P0 基准）', value: formatValue(result.outputs.maxPressure, 3), unit: 'MPa' },
      { label: '水头升高', value: formatValue(result.outputs.effectiveHeadRise, 1), unit: 'm' },
      { label: '压力波速 a', value: formatValue(result.outputs.waveSpeed, 1), unit: 'm/s' },
      { label: '临界关阀时间', value: formatValue(result.outputs.criticalClosureTime, 4), unit: 's' },
      { label: '波动周期 T', value: formatValue(result.outputs.wavePeriod, 4), unit: 's' },
      { label: '关阀时间', value: result.outputs.closureTime > 0 ? formatValue(result.outputs.closureTime, 3) : '瞬时', unit: result.outputs.closureTime > 0 ? 's' : '' }
    ],
    trace: result.formulaTrace,
    source: `${WATER_HAMMER_SOURCE}; status=${WATER_HAMMER_SOURCE_STATUS}`
  };
}

export function formatInputSummary(input: WaterHammerInput): string {
  return input.waveMode === 'manual'
    ? `Δv=${formatValue(input.velocityChange, 2)} m/s, L=${formatValue(input.pipeLength, 1)} m, a=${formatValue(input.manualWaveSpeed as number, 1)} m/s`
    : `Δv=${formatValue(input.velocityChange, 2)} m/s, L=${formatValue(input.pipeLength, 1)} m, D=${formatValue(input.pipeDiameter, 3)} m`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? fixed.replace(/0+$/, '').replace(/\.$/, '') : fixed;
}

function calculateWaveSpeed(input: WaterHammerInput, trace: string[]): number {
  const fluidBulkModulusPa = input.bulkModulus * 1e9;
  const pipeElasticModulusPa = input.pipeElasticModulus * 1e9;
  const denominator = 1 + (fluidBulkModulusPa / pipeElasticModulusPa) * (input.pipeDiameter / input.wallThickness) * input.supportCoefficient;
  const waveSpeed = Math.sqrt((fluidBulkModulusPa / input.density) / denominator);
  trace.push(`Wave speed: a=sqrt((K/rho)/(1+(K/Ep)*(D/t)*Cs))=${formatValue(waveSpeed, 1)} m/s`);
  trace.push(`Elastic denominator: 1+(K/Ep)*(D/t)*Cs=${formatValue(denominator, 5)}`);
  return waveSpeed;
}

function resolvePresetValues(input: WaterHammerInput): WaterHammerInput {
  const fluid = findFluidPreset(input.fluidPresetId);
  const pipe = findPipeMaterialPreset(input.pipeMaterialId);
  return {
    fluidPresetId: input.fluidPresetId,
    pipeMaterialId: input.pipeMaterialId,
    waveMode: input.waveMode,
    density: fluid && fluid.id !== 'custom' ? fluid.density : input.density,
    bulkModulus: fluid && fluid.id !== 'custom' ? fluid.bulkModulus : input.bulkModulus,
    pipeDiameter: input.pipeDiameter,
    wallThickness: input.wallThickness,
    pipeElasticModulus: pipe && pipe.id !== 'custom' ? pipe.elasticModulus : input.pipeElasticModulus,
    supportCoefficient: input.supportCoefficient,
    velocityChange: input.velocityChange,
    pipeLength: input.pipeLength,
    closureTime: input.closureTime,
    initialPressure: input.initialPressure,
    manualWaveSpeed: input.manualWaveSpeed
  };
}

function addWarnings(input: WaterHammerInput, waveSpeed: number, directDeltaPressure: number, effectiveDeltaPressure: number, criticalClosureTime: number, directWaterHammer: boolean, warnings: CalcWarning[]): void {
  if (input.velocityChange > 3) {
    warnings.push({
      level: 'warning',
      code: 'HIGH_VELOCITY_CHANGE',
      message: `流速降低量 ${formatValue(input.velocityChange, 2)} m/s 较大，请复核阀门、管道和设备承压能力。`
    });
  }
  if (input.waveMode === 'auto' && input.wallThickness / input.pipeDiameter < 0.01) {
    warnings.push({
      level: 'warning',
      code: 'THIN_WALL_PIPE',
      message: `壁厚/内径比 ${formatValue(input.wallThickness / input.pipeDiameter, 4)} 较低，波速和应力需结合管道规范复核。`
    });
  }
  if (input.fluidPresetId === 'custom' || (input.waveMode === 'auto' && input.pipeMaterialId === 'custom')) {
    warnings.push({
      level: 'info',
      code: 'CUSTOM_PROPERTY_SOURCE_REQUIRED',
      message: '使用了自定义流体或管材参数，请记录密度、体积弹性模量或弹性模量的数据来源与温度条件。'
    });
  }
  warnings.push({
    level: 'info',
    code: 'NEGATIVE_SURGE_NOT_MODELED',
    message: '本结果仅估算减速导致的正压升高，未计算停泵、下游流出等工况的负压、水柱分离和汽蚀风险。'
  });
  if (!directWaterHammer) {
    warnings.push({
      level: 'info',
      code: 'SLOW_CLOSURE_ESTIMATE',
      message: `关阀时间大于临界值 ${formatValue(criticalClosureTime, 4)} s，已按 tc/t_close 估算有效压力升高。`
    });
  }
  if (effectiveDeltaPressure > 2 || directDeltaPressure > 2) {
    warnings.push({
      level: 'warning',
      code: 'HIGH_TRANSIENT_PRESSURE',
      message: `水锤压力升高达到 ${formatValue(effectiveDeltaPressure, 3)} MPa，应校核安全阀、缓闭阀、气囊罐或其他缓冲措施。`
    });
  }
  if (waveSpeed < 300 || waveSpeed > 1600) {
    warnings.push({
      level: 'info',
      code: 'WAVE_SPEED_OUTSIDE_COMMON_RANGE',
      message: `计算波速 ${formatValue(waveSpeed, 0)} m/s 超出常见液体管道经验范围，请确认材料参数。`
    });
  }
  warnings.push({
    level: 'info',
    code: 'SOURCE_PARTIAL',
    message: '水锤公式按参考项目迁移，尚未在工程审查中找到独立验算记录；不包含摩阻衰减和复杂瞬变分析。'
  });
}

function validatePositive(value: number, field: string, message: string, errors: ValidationIssue[]): void {
  if (!Number.isFinite(value) || value <= 0) {
    errors.push({ field, code: 'INVALID_POSITIVE_NUMBER', message });
  }
}


