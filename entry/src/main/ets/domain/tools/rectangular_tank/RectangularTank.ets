import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import { RECTANGULAR_TANK_SOURCE, RECTANGULAR_TANK_SOURCE_STATUS } from './RectangularTankData';
import { RectangularTankInput, RectangularTankOutput } from './RectangularTankTypes';

export function defaultInput(): RectangularTankInput {
  return {
    length: 5,
    width: 3,
    totalHeight: 4,
    liquidHeight: 2,
    density: 1000
  };
}

export function validate(input: RectangularTankInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  if (!Number.isFinite(input.length) || input.length <= 0) {
    errors.push({ field: 'length', code: 'INVALID_LENGTH', message: '请输入大于 0 的容器长度 L' });
  }
  if (!Number.isFinite(input.width) || input.width <= 0) {
    errors.push({ field: 'width', code: 'INVALID_WIDTH', message: '请输入大于 0 的容器宽度 W' });
  }
  if (!Number.isFinite(input.totalHeight) || input.totalHeight <= 0) {
    errors.push({ field: 'totalHeight', code: 'INVALID_TOTAL_HEIGHT', message: '请输入大于 0 的容器总高 H' });
  }
  if (!Number.isFinite(input.liquidHeight) || input.liquidHeight < 0) {
    errors.push({ field: 'liquidHeight', code: 'INVALID_LIQUID_HEIGHT', message: '请输入不小于 0 的当前液位 h' });
  }
  if (Number.isFinite(input.liquidHeight) && Number.isFinite(input.totalHeight) && input.liquidHeight > input.totalHeight) {
    errors.push({ field: 'liquidHeight', code: 'LEVEL_ABOVE_TANK', message: '当前液位不能超过容器总高 H' });
  }
  if (!Number.isFinite(input.density) || input.density <= 0) {
    errors.push({ field: 'density', code: 'INVALID_DENSITY', message: '请输入大于 0 的介质密度' });
  }
  return { valid: errors.length === 0, errors };
}

export function calculate(input: RectangularTankInput): CalcResult<RectangularTankInput, RectangularTankOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const baseArea = input.length * input.width;
  const totalVolume = baseArea * input.totalHeight;
  const liquidVolume = baseArea * input.liquidHeight;
  const emptyVolume = totalVolume - liquidVolume;
  const freeboardHeight = input.totalHeight - input.liquidHeight;
  const fillRatio = input.liquidHeight / input.totalHeight;
  const inventoryMass = liquidVolume * input.density;
  const warnings = buildWarnings(fillRatio);
  const trace: string[] = [
    `底面积: A=L*W=${formatValue(input.length, 4)}*${formatValue(input.width, 4)}=${formatValue(baseArea, 6)} m2`,
    `总容积: V_total=A*H=${formatValue(baseArea, 6)}*${formatValue(input.totalHeight, 4)}=${formatValue(totalVolume, 6)} m3`,
    `液体容积: V_liquid=A*h=${formatValue(baseArea, 6)}*${formatValue(input.liquidHeight, 4)}=${formatValue(liquidVolume, 6)} m3`,
    `空余容积: V_empty=V_total-V_liquid=${formatValue(totalVolume, 6)}-${formatValue(liquidVolume, 6)}=${formatValue(emptyVolume, 6)} m3`,
    `空余高度: Hfree=H-h=${formatValue(freeboardHeight, 4)} m`,
    `充装率: h/H=${formatValue(input.liquidHeight, 4)}/${formatValue(input.totalHeight, 4)}=${formatValue(fillRatio * 100, 3)}%`,
    `库存质量: m=V_liquid*rho=${formatValue(liquidVolume, 6)}*${formatValue(input.density, 3)}=${formatValue(inventoryMass, 3)} kg`
  ];

  return {
    toolId: 'rectangular-tank',
    title: '矩形容器',
    inputs: input,
    normalizedInputs: [
      { key: 'length', value: `${input.length} m` },
      { key: 'width', value: `${input.width} m` },
      { key: 'totalHeight', value: `${input.totalHeight} m` },
      { key: 'liquidHeight', value: `${input.liquidHeight} m` },
      { key: 'density', value: `${input.density} kg/m3` }
    ],
    assumptions: [
      '矩形容器底部水平，横截面积沿高度不变',
      '液位 h 从容器底部垂直量取',
      '介质密度均匀，库存质量按当前液位体积直接换算',
      '不计圆角、坡底、内件、接管、支座、附件和死角体积',
      'TODO: 未在参考 ENGINEERING_REVIEW.md 中找到 rectangular-tank 专项审查条目',
      `sourceStatus=${RECTANGULAR_TANK_SOURCE_STATUS}`
    ],
    formulaTrace: trace,
    outputs: {
      baseArea,
      totalVolume,
      liquidVolume,
      emptyVolume,
      freeboardHeight,
      fillRatio,
      inventoryMass,
      sourceStatus: RECTANGULAR_TANK_SOURCE_STATUS
    },
    warnings,
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<RectangularTankInput, RectangularTankOutput>): FormattedResult {
  return {
    primary: {
      label: '液体容积',
      value: formatValue(result.outputs.liquidVolume, 3),
      unit: 'm3',
      statusText: result.warnings.length > 0 ? '需关注' : '已计算'
    },
    secondary: [
      { label: '总容积', value: formatValue(result.outputs.totalVolume, 3), unit: 'm3' },
      { label: '充装率', value: formatValue(result.outputs.fillRatio * 100, 1), unit: '%' },
      { label: '空余容积', value: formatValue(result.outputs.emptyVolume, 3), unit: 'm3' },
      { label: '空余高度', value: formatValue(result.outputs.freeboardHeight, 3), unit: 'm' },
      { label: '底面积', value: formatValue(result.outputs.baseArea, 3), unit: 'm2' },
      { label: '库存质量', value: formatValue(result.outputs.inventoryMass / 1000, 3), unit: 't' }
    ],
    trace: result.formulaTrace,
    source: `${RECTANGULAR_TANK_SOURCE}; status=${result.outputs.sourceStatus}`
  };
}

export function formatInputSummary(input: RectangularTankInput): string {
  return `L=${formatValue(input.length, 3)} m, W=${formatValue(input.width, 3)} m, H=${formatValue(input.totalHeight, 3)} m, h=${formatValue(input.liquidHeight, 3)} m, rho=${formatValue(input.density, 1)} kg/m3`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? (fixed.replace(/0+$/, '').replace(/\.$/, '') || '0') : fixed;
}

function buildWarnings(fillRatio: number): CalcWarning[] {
  const warnings: CalcWarning[] = [];
  if (fillRatio > 0.9) {
    warnings.push({
      level: 'warning',
      code: 'HIGH_LEVEL',
      message: `充装率 ${formatValue(fillRatio * 100, 1)}% > 90%，接近满罐，请复核安全余量。`
    });
  }
  if (fillRatio < 0.1) {
    warnings.push({
      level: 'info',
      code: 'LOW_LEVEL',
      message: `充装率 ${formatValue(fillRatio * 100, 1)}% < 10%，当前液位较低。`
    });
  }
  return warnings;
}
