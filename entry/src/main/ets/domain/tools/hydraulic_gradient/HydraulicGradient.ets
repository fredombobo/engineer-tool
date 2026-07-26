import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  CHANNEL_PRESETS,
  HYDRAULIC_GRADIENT_SOURCE,
  HYDRAULIC_GRADIENT_SOURCE_STATUS
} from './HydraulicGradientData';
import {
  ChannelPreset,
  HydraulicGradientInput,
  HydraulicGradientOutput
} from './HydraulicGradientTypes';

interface SectionGeometry {
  area: number;
  wettedPerimeter: number;
  topWidth: number;
}

export function defaultInput(): HydraulicGradientInput {
  return {
    shape: 'trapezoidal',
    roughnessN: 0.013,
    bottomWidth: 2,
    waterDepth: 1,
    sideSlope: 1.5,
    diameter: 1,
    slope: 0.001,
    flow: 5,
    target: 'flow'
  };
}

export function getChannelPresets(): ChannelPreset[] {
  return CHANNEL_PRESETS;
}

export function validate(input: HydraulicGradientInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  validatePositive(input.roughnessN, 'roughnessN', 'Manning 粗糙系数 n 应大于 0', errors);
  validatePositive(input.waterDepth, 'waterDepth', '水深应大于 0', errors);

  if (input.shape === 'rectangular') {
    validatePositive(input.bottomWidth, 'bottomWidth', '矩形断面底宽应大于 0', errors);
  } else if (input.shape === 'trapezoidal') {
    validatePositive(input.bottomWidth, 'bottomWidth', '梯形断面底宽应大于 0', errors);
    if (input.sideSlope === undefined || !Number.isFinite(input.sideSlope) || input.sideSlope < 0) {
      errors.push({ field: 'sideSlope', code: 'INVALID_SIDE_SLOPE', message: '梯形边坡系数 m 应大于或等于 0' });
    }
  } else if (input.shape === 'circular') {
    validatePositive(input.diameter, 'diameter', '圆形断面管径应大于 0', errors);
    if (input.diameter !== undefined && input.waterDepth > input.diameter) {
      errors.push({ field: 'waterDepth', code: 'DEPTH_EXCEEDS_DIAMETER', message: '圆形断面水深不能超过管径' });
    }
  } else {
    errors.push({ field: 'shape', code: 'INVALID_SHAPE', message: '请选择有效断面形状' });
  }

  if (input.target === 'flow') {
    validatePositive(input.slope, 'slope', '已知坡度求流量时，水力坡度 i 应大于 0', errors);
  } else if (input.target === 'slope') {
    validatePositive(input.flow, 'flow', '已知流量求坡度时，流量 Q 应大于 0', errors);
  } else {
    errors.push({ field: 'target', code: 'INVALID_TARGET', message: '请选择有效计算目标' });
  }

  return { valid: errors.length === 0, errors };
}

export function calculate(input: HydraulicGradientInput): CalcResult<HydraulicGradientInput, HydraulicGradientOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const warnings: CalcWarning[] = [];
  const trace: string[] = [];
  const geometry = sectionGeometry(input);
  const hydraulicRadius = geometry.area / geometry.wettedPerimeter;
  let velocity = 0;
  let flow = 0;
  let slope = 0;

  trace.push(`过水面积 A = ${formatValue(geometry.area, 4)} m2`);
  trace.push(`湿周 P = ${formatValue(geometry.wettedPerimeter, 4)} m`);
  trace.push(`水力半径 R = A/P = ${formatValue(geometry.area, 4)}/${formatValue(geometry.wettedPerimeter, 4)} = ${formatValue(hydraulicRadius, 4)} m`);

  if (input.target === 'flow') {
    slope = input.slope as number;
    velocity = (1 / input.roughnessN) * Math.pow(hydraulicRadius, 2 / 3) * Math.sqrt(slope);
    flow = geometry.area * velocity;
    trace.push(`Manning 流速 v=(1/n)*R^(2/3)*i^(1/2) = ${formatValue(velocity, 4)} m/s`);
    trace.push(`流量 Q=A*v = ${formatValue(geometry.area, 4)}*${formatValue(velocity, 4)} = ${formatValue(flow, 4)} m3/s`);
  } else {
    flow = input.flow as number;
    velocity = flow / geometry.area;
    slope = Math.pow(velocity * input.roughnessN / Math.pow(hydraulicRadius, 2 / 3), 2);
    trace.push(`流速 v=Q/A = ${formatValue(flow, 4)}/${formatValue(geometry.area, 4)} = ${formatValue(velocity, 4)} m/s`);
    trace.push(`水力坡度 i=(v*n/R^(2/3))^2 = ${formatValue(slope, 8)}`);
  }

  if (velocity < 0.3) {
    warnings.push({
      level: 'warning',
      code: 'LOW_VELOCITY',
      message: `流速 ${formatValue(velocity, 2)} m/s 偏低，明渠或非满管排水可能沉积。`
    });
  }
  if (velocity > 5) {
    warnings.push({
      level: 'warning',
      code: 'HIGH_VELOCITY',
      message: `流速 ${formatValue(velocity, 2)} m/s 偏高，请复核冲刷、噪声和结构防护。`
    });
  }
  if (slope > 0.02) {
    warnings.push({
      level: 'info',
      code: 'STEEP_SLOPE',
      message: `水力坡度 i=${formatValue(slope, 5)} 较大，Manning 均匀流假设应结合现场流态复核。`
    });
  }

  return {
    toolId: 'hydraulic-gradient',
    title: '水力坡度计算',
    inputs: input,
    normalizedInputs: [
      { key: 'shape', value: input.shape },
      { key: 'roughnessN', value: `${input.roughnessN}` },
      { key: 'waterDepth', value: `${input.waterDepth}` },
      { key: 'bottomWidth', value: input.bottomWidth !== undefined ? `${input.bottomWidth}` : '' },
      { key: 'sideSlope', value: input.sideSlope !== undefined ? `${input.sideSlope}` : '' },
      { key: 'diameter', value: input.diameter !== undefined ? `${input.diameter}` : '' },
      { key: 'slope', value: input.slope !== undefined ? `${input.slope}` : '' },
      { key: 'flow', value: input.flow !== undefined ? `${input.flow}` : '' },
      { key: 'target', value: input.target }
    ],
    assumptions: [
      'Manning 均匀流公式: v=(1/n)*R^(2/3)*i^(1/2)',
      '水面线与渠底坡度近似平行，断面参数按恒定均匀流处理',
      `${HYDRAULIC_GRADIENT_SOURCE}; 数据状态 ${HYDRAULIC_GRADIENT_SOURCE_STATUS}`
    ],
    formulaTrace: trace,
    outputs: {
      area: geometry.area,
      wettedPerimeter: geometry.wettedPerimeter,
      hydraulicRadius,
      velocity,
      flow,
      slope,
      topWidth: geometry.topWidth,
      target: input.target
    },
    warnings,
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<HydraulicGradientInput, HydraulicGradientOutput>): FormattedResult {
  const isFlowTarget = result.outputs.target === 'flow';
  return {
    primary: {
      label: isFlowTarget ? '流量 Q' : '水力坡度 i',
      value: isFlowTarget ? formatValue(result.outputs.flow, 4) : formatValue(result.outputs.slope, 6),
      unit: isFlowTarget ? 'm3/s' : '',
      statusText: `v=${formatValue(result.outputs.velocity, 3)} m/s`
    },
    secondary: [
      { label: '过水面积 A', value: formatValue(result.outputs.area, 4), unit: 'm2' },
      { label: '湿周 P', value: formatValue(result.outputs.wettedPerimeter, 4), unit: 'm' },
      { label: '水力半径 R', value: formatValue(result.outputs.hydraulicRadius, 4), unit: 'm' },
      { label: '水面宽', value: formatValue(result.outputs.topWidth, 4), unit: 'm' },
      { label: '流速 v', value: formatValue(result.outputs.velocity, 3), unit: 'm/s' },
      { label: isFlowTarget ? '水力坡度 i' : '流量 Q', value: isFlowTarget ? formatValue(result.outputs.slope, 6) : formatValue(result.outputs.flow, 4), unit: isFlowTarget ? '' : 'm3/s' }
    ],
    trace: result.formulaTrace,
    source: `${HYDRAULIC_GRADIENT_SOURCE}; 来源状态 ${HYDRAULIC_GRADIENT_SOURCE_STATUS}`
  };
}

export function formatInputSummary(input: HydraulicGradientInput): string {
  return `${input.shape}, n=${formatValue(input.roughnessN, 3)}, h=${formatValue(input.waterDepth, 2)} m, target=${input.target}`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? fixed.replace(/0+$/, '').replace(/\.$/, '') : fixed;
}

function sectionGeometry(input: HydraulicGradientInput): SectionGeometry {
  if (input.shape === 'rectangular') {
    const bottomWidth = input.bottomWidth as number;
    const area = bottomWidth * input.waterDepth;
    return {
      area,
      wettedPerimeter: bottomWidth + 2 * input.waterDepth,
      topWidth: bottomWidth
    };
  }
  if (input.shape === 'trapezoidal') {
    const bottomWidth = input.bottomWidth as number;
    const sideSlope = input.sideSlope as number;
    const area = (bottomWidth + sideSlope * input.waterDepth) * input.waterDepth;
    return {
      area,
      wettedPerimeter: bottomWidth + 2 * input.waterDepth * Math.sqrt(1 + sideSlope * sideSlope),
      topWidth: bottomWidth + 2 * sideSlope * input.waterDepth
    };
  }

  const diameter = input.diameter as number;
  const radius = diameter / 2;
  const theta = 2 * Math.acos(1 - input.waterDepth / radius);
  return {
    area: radius * radius * (theta - Math.sin(theta)) / 2,
    wettedPerimeter: radius * theta,
    topWidth: 2 * radius * Math.sin(theta / 2)
  };
}

function validatePositive(value: number | undefined, field: string, message: string, errors: ValidationIssue[]): void {
  if (value === undefined || !Number.isFinite(value) || value <= 0) {
    errors.push({ field, code: 'INVALID_POSITIVE_NUMBER', message });
  }
}


