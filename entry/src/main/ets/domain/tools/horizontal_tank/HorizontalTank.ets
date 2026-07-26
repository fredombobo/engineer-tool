import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  headTypeName,
  headTypeSourceStatus,
  HORIZONTAL_TANK_SOURCE
} from './HorizontalTankData';
import {
  HorizontalTankHeadType,
  HorizontalTankInput,
  HorizontalTankOutput
} from './HorizontalTankTypes';

export function defaultInput(): HorizontalTankInput {
  return {
    diameter: 2000,
    cylinderLength: 5000,
    liquidHeight: 1000,
    headType: 'ellipsoidal',
    density: 1000
  };
}

export function validate(input: HorizontalTankInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  if (!Number.isFinite(input.diameter) || input.diameter <= 0) {
    errors.push({ field: 'diameter', code: 'INVALID_DIAMETER', message: '请输入大于 0 的罐内径 D' });
  }
  if (!Number.isFinite(input.cylinderLength) || input.cylinderLength <= 0) {
    errors.push({ field: 'cylinderLength', code: 'INVALID_CYLINDER_LENGTH', message: '请输入大于 0 的直段筒体长度 L' });
  }
  if (!Number.isFinite(input.liquidHeight) || input.liquidHeight < 0) {
    errors.push({ field: 'liquidHeight', code: 'INVALID_LIQUID_HEIGHT', message: '请输入不小于 0 的当前液位 h' });
  }
  if (Number.isFinite(input.liquidHeight) && Number.isFinite(input.diameter) && input.liquidHeight > input.diameter) {
    errors.push({ field: 'liquidHeight', code: 'LEVEL_ABOVE_TANK', message: '当前液位不能超过罐内径 D' });
  }
  if (input.headType !== 'ellipsoidal' && input.headType !== 'dished' && input.headType !== 'none') {
    errors.push({ field: 'headType', code: 'INVALID_HEAD_TYPE', message: '请选择有效的封头类型' });
  }
  if (!Number.isFinite(input.density) || input.density <= 0) {
    errors.push({ field: 'density', code: 'INVALID_DENSITY', message: '请输入大于 0 的介质密度' });
  }
  return { valid: errors.length === 0, errors };
}

export function calculate(input: HorizontalTankInput): CalcResult<HorizontalTankInput, HorizontalTankOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const radiusM = input.diameter / 2000;
  const lengthM = input.cylinderLength / 1000;
  const liquidHeightM = input.liquidHeight / 1000;
  const cylinderSegmentAreaValue = cylinderSegmentArea(radiusM, liquidHeightM);
  const cylinderVolume = cylinderSegmentAreaValue * lengthM;
  const fullCylinderVolume = Math.PI * radiusM * radiusM * lengthM;
  const headDepth = headDepthFor(input.headType, radiusM);
  const singleHeadVolume = partialHeadVolume(input.headType, radiusM, liquidHeightM, headDepth);
  const fullSingleHeadVolume = fullHeadVolume(input.headType, radiusM, headDepth);
  const totalHeadVolume = 2 * fullSingleHeadVolume;
  const liquidVolume = cylinderVolume + 2 * singleHeadVolume;
  const totalVolume = fullCylinderVolume + totalHeadVolume;
  const freeboardVolume = totalVolume - liquidVolume;
  const fillRatio = totalVolume > 0 ? liquidVolume / totalVolume : 0;
  const inventoryMass = liquidVolume * input.density;
  const sourceStatus = headTypeSourceStatus(input.headType);
  const warnings = buildWarnings(input.headType, fillRatio);
  const trace = buildTrace(input, radiusM, lengthM, liquidHeightM, cylinderSegmentAreaValue, cylinderVolume, singleHeadVolume, fullSingleHeadVolume, totalVolume, liquidVolume, fillRatio, inventoryMass, headDepth);

  return {
    toolId: 'horizontal-tank',
    title: '卧罐液位-体积',
    inputs: input,
    normalizedInputs: [
      { key: 'diameter', value: `${input.diameter} mm` },
      { key: 'cylinderLength', value: `${input.cylinderLength} mm` },
      { key: 'liquidHeight', value: `${input.liquidHeight} mm` },
      { key: 'headType', value: headTypeName(input.headType) },
      { key: 'density', value: `${input.density} kg/m3` }
    ],
    assumptions: buildAssumptions(input.headType),
    formulaTrace: trace,
    outputs: {
      cylinderSegmentArea: cylinderSegmentAreaValue,
      cylinderVolume,
      singleHeadVolume,
      totalHeadVolume,
      totalVolume,
      liquidVolume,
      freeboardVolume,
      fillRatio,
      inventoryMass,
      headDepth,
      sourceStatus
    },
    warnings,
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<HorizontalTankInput, HorizontalTankOutput>): FormattedResult {
  return {
    primary: {
      label: '液位以下容积',
      value: formatValue(result.outputs.liquidVolume, 3),
      unit: 'm3',
      statusText: result.warnings.length > 0 ? '需关注' : '已计算'
    },
    secondary: [
      { label: '总容积', value: formatValue(result.outputs.totalVolume, 3), unit: 'm3' },
      { label: '充装率', value: formatValue(result.outputs.fillRatio * 100, 1), unit: '%' },
      { label: '筒体容积', value: formatValue(result.outputs.cylinderVolume, 3), unit: 'm3' },
      { label: '单个封头液体积', value: formatValue(result.outputs.singleHeadVolume, 3), unit: 'm3' },
      { label: '空余容积', value: formatValue(result.outputs.freeboardVolume, 3), unit: 'm3' },
      { label: '库存质量', value: formatValue(result.outputs.inventoryMass / 1000, 3), unit: 't' },
      { label: '封头类型', value: headTypeName(result.inputs.headType), unit: '' }
    ],
    trace: result.formulaTrace,
    source: `${HORIZONTAL_TANK_SOURCE}; status=${result.outputs.sourceStatus}`
  };
}

export function formatInputSummary(input: HorizontalTankInput): string {
  return `D=${formatValue(input.diameter, 0)} mm, L=${formatValue(input.cylinderLength, 0)} mm, h=${formatValue(input.liquidHeight, 0)} mm, ${headTypeName(input.headType)}, rho=${formatValue(input.density, 1)} kg/m3`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? (fixed.replace(/0+$/, '').replace(/\.$/, '') || '0') : fixed;
}

function cylinderSegmentArea(radius: number, height: number): number {
  if (height <= 0) {
    return 0;
  }
  if (height >= 2 * radius) {
    return Math.PI * radius * radius;
  }
  const d = radius - height;
  return radius * radius * Math.acos(d / radius) - d * Math.sqrt(2 * radius * height - height * height);
}

function headDepthFor(headType: HorizontalTankHeadType, radius: number): number {
  if (headType === 'none') {
    return 0;
  }
  return radius / 2;
}

function partialHeadVolume(headType: HorizontalTankHeadType, radius: number, height: number, depth: number): number {
  if (headType === 'none') {
    return 0;
  }
  return fullHeadVolume(headType, radius, depth) * ellipsoidalHeadFillFraction(radius, height);
}

function fullHeadVolume(headType: HorizontalTankHeadType, radius: number, depth: number): number {
  if (headType === 'none') {
    return 0;
  }
  const correction = headType === 'dished' ? 1.10 : 1;
  return (2 / 3) * Math.PI * radius * radius * depth * correction;
}

function ellipsoidalHeadFillFraction(radius: number, height: number): number {
  if (height <= 0) return 0;
  if (height >= 2 * radius) return 1;
  const normalizedLevel = (height - radius) / radius;
  return 0.5 + 0.75 * normalizedLevel - 0.25 * Math.pow(normalizedLevel, 3);
}

function buildAssumptions(headType: HorizontalTankHeadType): string[] {
  const assumptions: string[] = [
    '卧式罐体水平安装，直段筒体按圆柱处理',
    '液位 h 从卧罐最低内壁垂直量取',
    '介质密度均匀，库存质量按当前液位体积直接换算',
    '不计内部构件、接管、支座、死角和安装倾斜影响',
    `sourceStatus=${headTypeSourceStatus(headType)}`
  ];
  if (headType === 'ellipsoidal') {
    assumptions.push('封头按 GB/T 25198-2023 标准 2:1 椭圆封头几何处理，深度 D/4，部分液体积按半椭球解析积分');
  } else if (headType === 'dished') {
    assumptions.push('碟形封头缺少实际球冠半径、转角半径和直边段参数，仅以 2:1 椭圆封头体积乘 1.10 估算');
  } else {
    assumptions.push('无封头模式只计算水平圆柱直段容积');
  }
  return assumptions;
}

function buildWarnings(headType: HorizontalTankHeadType, fillRatio: number): CalcWarning[] {
  const warnings: CalcWarning[] = [];
  if (headType === 'dished') {
    warnings.push({
      level: 'warning',
      code: 'DISHED_HEAD_APPROXIMATION',
      message: '碟形封头结果仅以 2:1 椭圆封头体积乘 1.10 估算；正式库存计量必须按制造图的球冠、转角和直边段尺寸积分。'
    });
  }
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

function buildTrace(
  input: HorizontalTankInput,
  radiusM: number,
  lengthM: number,
  liquidHeightM: number,
  cylinderSegmentAreaValue: number,
  cylinderVolume: number,
  singleHeadVolume: number,
  fullSingleHeadVolume: number,
  totalVolume: number,
  liquidVolume: number,
  fillRatio: number,
  inventoryMass: number,
  headDepth: number
): string[] {
  const trace: string[] = [
    `单位换算: D=${formatValue(input.diameter, 0)} mm -> R=${formatValue(radiusM, 4)} m, L=${formatValue(lengthM, 4)} m, h=${formatValue(liquidHeightM, 4)} m`,
    `圆弓形面积: A_seg=R^2*acos((R-h)/R)-(R-h)*sqrt(2Rh-h^2)=${formatValue(cylinderSegmentAreaValue, 6)} m2`,
    `筒体液位容积: V_cyl=A_seg*L=${formatValue(cylinderSegmentAreaValue, 6)}*${formatValue(lengthM, 4)}=${formatValue(cylinderVolume, 6)} m3`
  ];

  if (input.headType === 'none') {
    trace.push('无封头: V_head_single=0 m3');
  } else if (input.headType === 'ellipsoidal') {
    const fillFraction = ellipsoidalHeadFillFraction(radiusM, liquidHeightM);
    trace.push(`椭圆封头深度: depth=D/4=${formatValue(headDepth, 4)} m`);
    trace.push(`单个椭圆封头满容积: V_head_full=(2/3)*pi*R^2*depth=${formatValue(fullSingleHeadVolume, 6)} m3`);
    trace.push(`半椭球液位体积分数: F=0.5+0.75u-0.25u^3, u=(h-R)/R, F=${formatValue(fillFraction, 6)}`);
    trace.push(`单个椭圆封头液位容积: V_head=V_head_full*F=${formatValue(singleHeadVolume, 6)} m3`);
  } else {
    const fillFraction = ellipsoidalHeadFillFraction(radiusM, liquidHeightM);
    trace.push(`碟形封头深度: depth≈D/4=${formatValue(headDepth, 4)} m`);
    trace.push(`单个碟形封头满容积: V_head_full=(2/3)*pi*R^2*depth*1.10=${formatValue(fullSingleHeadVolume, 6)} m3`);
    trace.push(`近似液位体积分数沿用半椭球 F=${formatValue(fillFraction, 6)}`);
    trace.push(`单个碟形封头液位容积近似: V_head=V_head_full*F=${formatValue(singleHeadVolume, 6)} m3`);
  }

  trace.push(`液位以下总容积: V=${formatValue(cylinderVolume, 6)}+2*${formatValue(singleHeadVolume, 6)}=${formatValue(liquidVolume, 6)} m3`);
  trace.push(`满罐总容积: V_total=${formatValue(totalVolume, 6)} m3`);
  trace.push(`充装率: V/V_total=${formatValue(liquidVolume, 6)}/${formatValue(totalVolume, 6)}=${formatValue(fillRatio * 100, 3)}%`);
  trace.push(`库存质量: m=V*rho=${formatValue(liquidVolume, 6)}*${formatValue(input.density, 3)}=${formatValue(inventoryMass, 3)} kg`);
  return trace;
}
