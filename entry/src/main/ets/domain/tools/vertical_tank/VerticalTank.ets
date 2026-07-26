import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import { VERTICAL_TANK_SOURCE, VERTICAL_TANK_SOURCE_STATUS } from './VerticalTankData';
import { VerticalTankInput, VerticalTankOutput } from './VerticalTankTypes';

export function defaultInput(): VerticalTankInput {
  return { diameter: 4, totalHeight: 10, liquidHeight: 6, density: 1000 };
}

export function validate(input: VerticalTankInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  if (!Number.isFinite(input.diameter) || input.diameter <= 0) {
    errors.push({ field: 'diameter', code: 'INVALID_DIAMETER', message: '请输入大于 0 的罐内径 D' });
  }
  if (!Number.isFinite(input.totalHeight) || input.totalHeight <= 0) {
    errors.push({ field: 'totalHeight', code: 'INVALID_TOTAL_HEIGHT', message: '请输入大于 0 的直筒段内高 H' });
  }
  if (!Number.isFinite(input.liquidHeight) || input.liquidHeight < 0) {
    errors.push({ field: 'liquidHeight', code: 'INVALID_LIQUID_HEIGHT', message: '请输入不小于 0 的直筒段液位 h' });
  }
  if (Number.isFinite(input.liquidHeight) && Number.isFinite(input.totalHeight) && input.liquidHeight > input.totalHeight) {
    errors.push({ field: 'liquidHeight', code: 'LEVEL_ABOVE_TANK', message: '当前液位不能超过直筒段内高' });
  }
  if (!Number.isFinite(input.density) || input.density <= 0) {
    errors.push({ field: 'density', code: 'INVALID_DENSITY', message: '请输入大于 0 的当前工况介质密度' });
  }
  if (input.concentration !== undefined && (!Number.isFinite(input.concentration) || input.concentration < 0 || input.concentration > 100)) {
    errors.push({ field: 'concentration', code: 'INVALID_CONCENTRATION', message: '质量分数需在 0 到 100 wt% 范围内，或留空不计算有效成分' });
  }
  return { valid: errors.length === 0, errors };
}

export function calculate(input: VerticalTankInput): CalcResult<VerticalTankInput, VerticalTankOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const radius = input.diameter / 2;
  const crossSectionArea = Math.PI * radius * radius;
  const totalVolume = crossSectionArea * input.totalHeight;
  const liquidVolume = crossSectionArea * input.liquidHeight;
  const fillRatio = input.liquidHeight / input.totalHeight;
  const freeboardHeight = input.totalHeight - input.liquidHeight;
  const freeboardVolume = totalVolume - liquidVolume;
  const inventoryMass = liquidVolume * input.density;
  const activeMass = input.concentration !== undefined ? inventoryMass * input.concentration / 100 : undefined;
  const warnings = buildWarnings(fillRatio, input.concentration);
  const trace: string[] = [
    `截面积: A=pi×(D/2)^2=pi×(${formatValue(input.diameter, 4)}/2)^2=${formatValue(crossSectionArea, 6)} m²`,
    `直筒段总容积: Vtotal=A×H=${formatValue(crossSectionArea, 6)}×${formatValue(input.totalHeight, 4)}=${formatValue(totalVolume, 6)} m³`,
    `液位容积: Vliquid=A×h=${formatValue(crossSectionArea, 6)}×${formatValue(input.liquidHeight, 4)}=${formatValue(liquidVolume, 6)} m³`,
    `充装率: h/H=${formatValue(input.liquidHeight, 4)}/${formatValue(input.totalHeight, 4)}=${formatValue(fillRatio * 100, 3)}%`,
    `库存质量: m=Vliquid×rho=${formatValue(liquidVolume, 6)}×${formatValue(input.density, 3)}=${formatValue(inventoryMass, 3)} kg`
  ];
  if (input.concentration !== undefined && activeMass !== undefined) {
    trace.push(`有效成分: mactive=m×wt%/100=${formatValue(inventoryMass, 3)}×${formatValue(input.concentration, 3)}/100=${formatValue(activeMass, 3)} kg`);
  } else {
    trace.push('未输入质量分数，不计算有效成分质量。');
  }

  return {
    toolId: 'vertical-tank',
    title: '立式圆柱罐体积',
    inputs: input,
    normalizedInputs: [
      { key: 'diameter', value: `${input.diameter}` },
      { key: 'totalHeight', value: `${input.totalHeight}` },
      { key: 'liquidHeight', value: `${input.liquidHeight}` },
      { key: 'density', value: `${input.density}` },
      { key: 'concentration', value: input.concentration !== undefined ? `${input.concentration}` : '' }
    ],
    assumptions: [
      '只计算竖直圆柱直筒段，不包含封头、锥底、裙座、内件或死角体积',
      '直筒段液位从直筒段底切线起计',
      '密度与可选 wt% 必须对应同一均匀介质工况',
      `sourceStatus=${VERTICAL_TANK_SOURCE_STATUS}`
    ],
    formulaTrace: trace,
    outputs: {
      crossSectionArea,
      totalVolume,
      liquidVolume,
      fillRatio,
      freeboardHeight,
      freeboardVolume,
      inventoryMass,
      activeMass,
      concentration: input.concentration,
      sourceStatus: VERTICAL_TANK_SOURCE_STATUS
    },
    warnings,
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<VerticalTankInput, VerticalTankOutput>): FormattedResult {
  return {
    primary: {
      label: '液位容积',
      value: formatValue(result.outputs.liquidVolume, 3),
      unit: 'm³',
      statusText: result.warnings.some((warning: CalcWarning) => warning.level === 'warning' || warning.level === 'danger') ? '需关注' : '已计算'
    },
    secondary: [
      { label: '直筒段总容积', value: formatValue(result.outputs.totalVolume, 3), unit: 'm³' },
      { label: '充装率', value: formatValue(result.outputs.fillRatio * 100, 1), unit: '%' },
      { label: '空余高度', value: formatValue(result.outputs.freeboardHeight, 3), unit: 'm' },
      { label: '空余容积', value: formatValue(result.outputs.freeboardVolume, 3), unit: 'm³' },
      { label: '库存质量', value: formatValue(result.outputs.inventoryMass / 1000, 3), unit: 't' },
      { label: '有效成分', value: result.outputs.activeMass !== undefined ? formatValue(result.outputs.activeMass / 1000, 3) : '--', unit: 't' }
    ],
    trace: result.formulaTrace,
    source: `${VERTICAL_TANK_SOURCE}; status=${result.outputs.sourceStatus}`
  };
}

export function formatInputSummary(input: VerticalTankInput): string {
  return `D=${formatValue(input.diameter, 3)} m, H=${formatValue(input.totalHeight, 3)} m, h=${formatValue(input.liquidHeight, 3)} m, rho=${formatValue(input.density, 1)} kg/m³`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) return '--';
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? (fixed.replace(/0+$/, '').replace(/\.$/, '') || '0') : fixed;
}

function buildWarnings(fillRatio: number, concentration?: number): CalcWarning[] {
  const warnings: CalcWarning[] = [];
  if (fillRatio > 0.9) {
    warnings.push({ level: 'warning', code: 'HIGH_LEVEL', message: `充装率 ${formatValue(fillRatio * 100, 1)}% > 90%，接近满罐，请按工艺、热膨胀、泡沫和液位仪表要求复核安全余量。` });
  }
  if (fillRatio < 0.1) {
    warnings.push({ level: 'info', code: 'LOW_LEVEL', message: `充装率 ${formatValue(fillRatio * 100, 1)}% < 10%，当前液位较低。` });
  }
  if (concentration === undefined) {
    warnings.push({ level: 'info', code: 'ACTIVE_MASS_NOT_CALCULATED', message: '未输入质量分数，有效成分质量保持未计算，不会默认为 100 wt%。' });
  } else if (concentration === 0) {
    warnings.push({ level: 'info', code: 'ZERO_ACTIVE_COMPONENT', message: '质量分数为 0，有效成分质量为 0。' });
  }
  return warnings;
}
