import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  STANDARD_PLATE_THICKNESSES,
  TANK_WALL_THICKNESS_SOURCE,
  TANK_WALL_THICKNESS_SOURCE_STATUS
} from './TankWallThicknessData';
import { TankWallThicknessInput, TankWallThicknessOutput } from './TankWallThicknessTypes';

export function defaultInput(): TankWallThicknessInput {
  return {
    pressure: 1.6,
    diameter: 2000,
    designTemperature: 20,
    allowableStress: 185,
    weldEfficiency: 0.85,
    corrosionAllowance: 2,
    negativeToleranceAllowance: 0.3,
    material: 'Q345R'
  };
}

export function validate(input: TankWallThicknessInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  validatePositive(input.pressure, 'pressure', '设计压力 P 应大于 0 MPa', errors);
  validatePositive(input.diameter, 'diameter', '储罐内径 D 应大于 0 mm', errors);
  if (!Number.isFinite(input.designTemperature)) {
    errors.push({ field: 'designTemperature', code: 'INVALID_DESIGN_TEMPERATURE', message: '请输入有效设计温度' });
  }
  validatePositive(input.allowableStress, 'allowableStress', '许用应力 [sigma] 应大于 0 MPa', errors);
  validatePositive(input.weldEfficiency, 'weldEfficiency', '焊接接头系数 phi 应大于 0 且不大于 1', errors);
  if (Number.isFinite(input.weldEfficiency) && input.weldEfficiency > 1) {
    errors.push({ field: 'weldEfficiency', code: 'EFFICIENCY_TOO_HIGH', message: '焊接接头系数 phi 不应大于 1' });
  }
  if (!Number.isFinite(input.corrosionAllowance) || input.corrosionAllowance < 0) {
    errors.push({ field: 'corrosionAllowance', code: 'INVALID_CORROSION_ALLOWANCE', message: '腐蚀裕量 C 不应为负数' });
  }
  if (!Number.isFinite(input.negativeToleranceAllowance) || input.negativeToleranceAllowance < 0) {
    errors.push({ field: 'negativeToleranceAllowance', code: 'INVALID_NEGATIVE_TOLERANCE', message: '材料厚度负偏差附加量 C1 不应为负数' });
  }
  if (input.material.trim().length === 0) {
    errors.push({ field: 'material', code: 'MATERIAL_REQUIRED', message: '请输入与许用应力对应的材料牌号' });
  }

  if (Number.isFinite(input.pressure) && Number.isFinite(input.allowableStress) && Number.isFinite(input.weldEfficiency)) {
    const denominator = calculateDenominator(input);
    if (denominator <= 0) {
      errors.push({
        field: 'pressure',
        code: 'INVALID_DENOMINATOR',
        message: '2*[sigma]t*phi-Pc 必须大于 0，请复核压力、许用应力和焊接系数'
      });
    }
    if (input.pressure > 0.4 * input.allowableStress * input.weldEfficiency) {
      errors.push({ field: 'pressure', code: 'FORMULA_SCOPE_EXCEEDED', message: '计算压力超出 Pc<=0.4*[sigma]t*phi 的本工具公式范围' });
    }
  }

  return { valid: errors.length === 0, errors };
}

export function calculate(input: TankWallThicknessInput): CalcResult<TankWallThicknessInput, TankWallThicknessOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const denominator = calculateDenominator(input);
  const calculatedThickness = input.pressure * input.diameter / denominator;
  const designThickness = calculatedThickness + input.corrosionAllowance;
  const requiredNominalThickness = designThickness + input.negativeToleranceAllowance;
  const nominalThickness = findNextPlateThickness(requiredNominalThickness);
  const standardThicknessMatched = nominalThickness > 0;
  const pressureStressRatio = input.pressure / (input.allowableStress * input.weldEfficiency);
  const warnings = buildWarnings(input, requiredNominalThickness, standardThicknessMatched);
  const trace: string[] = [
    `Denominator = 2*[sigma]t*phi - Pc = 2*${formatValue(input.allowableStress, 3)}*${formatValue(input.weldEfficiency, 3)} - ${formatValue(input.pressure, 3)} = ${formatValue(denominator, 3)} MPa`,
    `Calculated thickness: delta = Pc*Di/(2*[sigma]t*phi-Pc) = ${formatValue(calculatedThickness, 3)} mm`,
    `Design thickness: t_design = t + C = ${formatValue(calculatedThickness, 3)} + ${formatValue(input.corrosionAllowance, 3)} = ${formatValue(designThickness, 3)} mm`,
    `Required nominal thickness before grade selection = t_design+C1 = ${formatValue(requiredNominalThickness, 3)} mm`,
    standardThicknessMatched ? `Listed plate selection = ${formatValue(nominalThickness, 3)} mm` : 'Required thickness exceeds the internal plate table; no listed recommendation is produced'
  ];

  return {
    toolId: 'tank-wall-thickness',
    title: '储罐壁厚',
    inputs: input,
    normalizedInputs: [
      { key: 'pressure', value: `${input.pressure} MPa` },
      { key: 'diameter', value: `${input.diameter} mm` },
      { key: 'designTemperature', value: `${input.designTemperature} degC` },
      { key: 'allowableStress', value: `${input.allowableStress} MPa` },
      { key: 'weldEfficiency', value: `${input.weldEfficiency}` },
      { key: 'corrosionAllowance', value: `${input.corrosionAllowance} mm` },
      { key: 'negativeToleranceAllowance', value: `${input.negativeToleranceAllowance} mm` },
      { key: 'material', value: input.material.length > 0 ? input.material : '未指定' }
    ],
    assumptions: [
      '仅用于 GB/T 150.3-2024 以内径计算的单层内压圆筒初算，不覆盖完整压力容器或常压储罐结构设计。',
      '用户输入的许用应力已按材料、温度、标准和设计条件确认。',
      '未计入外压、风载、地震、液柱分段、封头、底板、开孔补强、局部应力和制造详细规则。',
      'TODO: 参考工程审查文档中未找到 tank-wall-thickness 专项复核条目。',
      `sourceStatus=${TANK_WALL_THICKNESS_SOURCE_STATUS}`
    ],
    formulaTrace: trace,
    outputs: {
      denominator,
      calculatedThickness,
      designThickness,
      requiredNominalThickness,
      nominalThickness,
      corrosionAllowance: input.corrosionAllowance,
      negativeToleranceAllowance: input.negativeToleranceAllowance,
      pressureStressRatio,
      standardThicknessMatched,
      material: input.material,
      sourceStatus: TANK_WALL_THICKNESS_SOURCE_STATUS
    },
    warnings,
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<TankWallThicknessInput, TankWallThicknessOutput>): FormattedResult {
  return {
    primary: {
      label: result.outputs.standardThicknessMatched ? '参考公称厚度' : '所需最小公称厚度',
      value: formatValue(result.outputs.standardThicknessMatched ? result.outputs.nominalThickness : result.outputs.requiredNominalThickness, 2),
      unit: 'mm',
      statusText: result.warnings.length > 0 ? '需复核' : '已计算'
    },
    secondary: [
      { label: '计算厚度 t', value: formatValue(result.outputs.calculatedThickness, 3), unit: 'mm' },
      { label: '设计厚度 t_design', value: formatValue(result.outputs.designThickness, 3), unit: 'mm' },
      { label: '所需最小公称厚度', value: formatValue(result.outputs.requiredNominalThickness, 3), unit: 'mm' },
      { label: '腐蚀裕量 C', value: formatValue(result.outputs.corrosionAllowance, 3), unit: 'mm' },
      { label: '负偏差附加量 C1', value: formatValue(result.outputs.negativeToleranceAllowance, 3), unit: 'mm' },
      { label: '分母校核', value: formatValue(result.outputs.denominator, 3), unit: 'MPa' },
      { label: '内置板厚表匹配', value: result.outputs.standardThicknessMatched ? '是' : '否，需采购/制造复核', unit: '' },
      { label: '材料', value: result.outputs.material.length > 0 ? result.outputs.material : '未指定', unit: '' }
    ],
    trace: result.formulaTrace,
    source: `${TANK_WALL_THICKNESS_SOURCE}; status=${result.outputs.sourceStatus}`
  };
}

export function formatInputSummary(input: TankWallThicknessInput): string {
  return `P=${formatValue(input.pressure, 2)} MPa, D=${formatValue(input.diameter, 1)} mm, [sigma]=${formatValue(input.allowableStress, 1)} MPa, phi=${formatValue(input.weldEfficiency, 2)}, C=${formatValue(input.corrosionAllowance, 1)} mm`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? (fixed.replace(/0+$/, '').replace(/\.$/, '') || '0') : fixed;
}

function calculateDenominator(input: TankWallThicknessInput): number {
  return 2 * input.allowableStress * input.weldEfficiency - input.pressure;
}

function findNextPlateThickness(designThickness: number): number {
  for (let index = 0; index < STANDARD_PLATE_THICKNESSES.length; index++) {
    if (STANDARD_PLATE_THICKNESSES[index] >= designThickness) {
      return STANDARD_PLATE_THICKNESSES[index];
    }
  }
  return 0;
}

function validatePositive(value: number, field: string, message: string, errors: ValidationIssue[]): void {
  if (!Number.isFinite(value) || value <= 0) {
    errors.push({ field, code: 'INVALID_POSITIVE_NUMBER', message });
  }
}

function buildWarnings(
  input: TankWallThicknessInput,
  designThickness: number,
  standardThicknessMatched: boolean
): CalcWarning[] {
  const warnings: CalcWarning[] = [
    {
      level: 'warning',
      code: 'PRESSURE_VESSEL_REVIEW_REQUIRED',
      message: '压力容器或承压储罐壁厚设计必须由具备资质的设计单位按适用规范复核，本工具仅用于内压圆筒初算。'
    },
    {
      level: 'info',
      code: 'SOURCE_PARTIAL',
      message: '参考工程审查文档未提供 tank-wall-thickness 专项复核记录，结果不能替代规范校核。'
    }
  ];

  if (input.weldEfficiency < 0.7) {
    warnings.push({
      level: 'warning',
      code: 'LOW_WELD_EFFICIENCY',
      message: `焊接接头系数 phi=${formatValue(input.weldEfficiency, 3)} 低于常用 0.7 下限，请复核焊缝类别、无损检测比例和标准条件。`
    });
  }
  if (!standardThicknessMatched) {
    warnings.push({
      level: 'warning',
      code: 'PLATE_TABLE_EXCEEDED',
      message: `所需最小公称厚度 ${formatValue(designThickness, 2)} mm 超出内置板厚表，不生成伪标准推荐，需按采购和制造标准复核。`
    });
  }

  return warnings;
}
