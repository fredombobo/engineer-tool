import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import { SPHERICAL_TANK_SOURCE, SPHERICAL_TANK_SOURCE_STATUS } from './SphericalTankData';
import { SphericalTankInput, SphericalTankOutput } from './SphericalTankTypes';

export function defaultInput(): SphericalTankInput {
  return {
    diameter: 10,
    liquidHeight: 5,
    density: 800
  };
}

export function validate(input: SphericalTankInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  if (!Number.isFinite(input.diameter) || input.diameter <= 0) {
    errors.push({ field: 'diameter', code: 'INVALID_DIAMETER', message: '请输入大于 0 的球罐内径 D' });
  }
  if (!Number.isFinite(input.liquidHeight) || input.liquidHeight < 0) {
    errors.push({ field: 'liquidHeight', code: 'INVALID_LIQUID_HEIGHT', message: '请输入不小于 0 的当前液位 h' });
  }
  if (Number.isFinite(input.liquidHeight) && Number.isFinite(input.diameter) && input.liquidHeight > input.diameter) {
    errors.push({ field: 'liquidHeight', code: 'LEVEL_ABOVE_TANK', message: '当前液位不能超过球罐内径 D' });
  }
  if (!Number.isFinite(input.density) || input.density <= 0) {
    errors.push({ field: 'density', code: 'INVALID_DENSITY', message: '请输入大于 0 的介质密度' });
  }
  return { valid: errors.length === 0, errors };
}

export function calculate(input: SphericalTankInput): CalcResult<SphericalTankInput, SphericalTankOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const radius = input.diameter / 2;
  const totalVolume = (4 / 3) * Math.PI * radius * radius * radius;
  const liquidVolume = sphericalCapVolume(radius, input.liquidHeight);
  const emptyVolume = totalVolume - liquidVolume;
  const fillRatio = liquidVolume / totalVolume;
  const inventoryMass = liquidVolume * input.density;
  const surfaceArea = 4 * Math.PI * radius * radius;
  const wettedSurfaceArea = 2 * Math.PI * radius * input.liquidHeight;
  const drySurfaceArea = surfaceArea - wettedSurfaceArea;
  const warnings = buildWarnings(fillRatio);
  const trace: string[] = [
    `球罐半径: R=D/2=${formatValue(input.diameter, 4)}/2=${formatValue(radius, 4)} m`,
    `总容积: V_total=4/3*pi*R^3=4/3*pi*${formatValue(radius, 4)}^3=${formatValue(totalVolume, 6)} m3`,
    `液体容积: V_liquid=pi*h^2*(3R-h)/3=pi*${formatValue(input.liquidHeight, 4)}^2*(3*${formatValue(radius, 4)}-${formatValue(input.liquidHeight, 4)})/3=${formatValue(liquidVolume, 6)} m3`,
    `空余容积: V_empty=V_total-V_liquid=${formatValue(totalVolume, 6)}-${formatValue(liquidVolume, 6)}=${formatValue(emptyVolume, 6)} m3`,
    `充装率: V_liquid/V_total=${formatValue(liquidVolume, 6)}/${formatValue(totalVolume, 6)}=${formatValue(fillRatio * 100, 3)}%`,
    `库存质量: m=V_liquid*rho=${formatValue(liquidVolume, 6)}*${formatValue(input.density, 3)}=${formatValue(inventoryMass, 3)} kg`,
    `球罐内表面积: A=4*pi*R^2=4*pi*${formatValue(radius, 4)}^2=${formatValue(surfaceArea, 6)} m2`,
    `液相润湿内表面积: Awet=2*pi*R*h=${formatValue(wettedSurfaceArea, 6)} m2`,
    `干燥内表面积: Adry=A-Awet=${formatValue(drySurfaceArea, 6)} m2`
  ];

  return {
    toolId: 'spherical-tank',
    title: '球罐体积',
    inputs: input,
    normalizedInputs: [
      { key: 'diameter', value: `${input.diameter} m` },
      { key: 'liquidHeight', value: `${input.liquidHeight} m` },
      { key: 'density', value: `${input.density} kg/m3` }
    ],
    assumptions: [
      '球罐按理想球形内表面处理',
      '液位 h 从球罐最低内壁垂直量取',
      '介质密度均匀，库存质量按当前液位体积直接换算',
      '不计内部构件、接管、支座、附件和罐底死角体积',
      '润湿/干燥面积是理想球形内表面几何值，不包括附件与液面自由表面积',
      'TODO: 未在参考 ENGINEERING_REVIEW.md 中找到 spherical-tank 专项审查条目',
      `sourceStatus=${SPHERICAL_TANK_SOURCE_STATUS}`
    ],
    formulaTrace: trace,
    outputs: {
      radius,
      totalVolume,
      liquidVolume,
      emptyVolume,
      fillRatio,
      inventoryMass,
      surfaceArea,
      wettedSurfaceArea,
      drySurfaceArea,
      sourceStatus: SPHERICAL_TANK_SOURCE_STATUS
    },
    warnings,
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<SphericalTankInput, SphericalTankOutput>): FormattedResult {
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
      { label: '库存质量', value: formatValue(result.outputs.inventoryMass / 1000, 3), unit: 't' },
      { label: '球罐内表面积', value: formatValue(result.outputs.surfaceArea, 2), unit: 'm²' },
      { label: '液相润湿内表面', value: formatValue(result.outputs.wettedSurfaceArea, 2), unit: 'm²' },
      { label: '干燥内表面', value: formatValue(result.outputs.drySurfaceArea, 2), unit: 'm²' }
    ],
    trace: result.formulaTrace,
    source: `${SPHERICAL_TANK_SOURCE}; status=${result.outputs.sourceStatus}`
  };
}

export function formatInputSummary(input: SphericalTankInput): string {
  return `D=${formatValue(input.diameter, 3)} m, h=${formatValue(input.liquidHeight, 3)} m, rho=${formatValue(input.density, 1)} kg/m3`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? (fixed.replace(/0+$/, '').replace(/\.$/, '') || '0') : fixed;
}

function sphericalCapVolume(radius: number, height: number): number {
  if (height <= 0) {
    return 0;
  }
  if (height >= 2 * radius) {
    return (4 / 3) * Math.PI * radius * radius * radius;
  }
  return Math.PI * height * height * (3 * radius - height) / 3;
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
