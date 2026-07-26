import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  findPipeWallStandard,
  PIPE_WALL_STANDARD_OPTIONS,
  PIPE_WALL_THICKNESS_SOURCE,
  PIPE_WALL_THICKNESS_SOURCE_STATUS
} from './PipeWallThicknessData';
import {
  PipeWallStandardOption,
  PipeWallThicknessInput,
  PipeWallThicknessOutput
} from './PipeWallThicknessTypes';

export function defaultInput(): PipeWallThicknessInput {
  return {
    standard: 'ASME_B31_3',
    designPressure: 1.6,
    outerDiameter: 114.3,
    allowableStress: 137.9,
    weldJointEfficiency: 1,
    weldStrengthReduction: 1,
    coefficientY: 0.4,
    corrosionAllowance: 1.5,
    additionalAllowance: 0,
    millTolerance: 0.125
  };
}

export function getPipeWallStandardOptions(): PipeWallStandardOption[] {
  return PIPE_WALL_STANDARD_OPTIONS;
}

export function validate(input: PipeWallThicknessInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  if (!findPipeWallStandard(input.standard)) {
    errors.push({ field: 'standard', code: 'INVALID_STANDARD', message: '请选择有效的设计规范' });
  }
  validatePositive(input.designPressure, 'designPressure', '设计压力 P 应大于 0 MPa', errors);
  validatePositive(input.outerDiameter, 'outerDiameter', '管道外径 D 应大于 0 mm', errors);
  validatePositive(input.allowableStress, 'allowableStress', '许用应力 S 应大于 0 MPa', errors);
  validatePositive(input.weldJointEfficiency, 'weldJointEfficiency', '焊接接头系数 E 应大于 0 且不大于 1', errors);
  if (Number.isFinite(input.weldJointEfficiency) && input.weldJointEfficiency > 1) {
    errors.push({ field: 'weldJointEfficiency', code: 'EFFICIENCY_TOO_HIGH', message: '焊接接头系数 E 不应大于 1' });
  }
  validatePositive(input.weldStrengthReduction, 'weldStrengthReduction', '焊接接头高温强度降低系数 W 应大于 0 且不大于 1', errors);
  if (Number.isFinite(input.weldStrengthReduction) && input.weldStrengthReduction > 1) {
    errors.push({ field: 'weldStrengthReduction', code: 'WELD_REDUCTION_TOO_HIGH', message: '焊接接头高温强度降低系数 W 不应大于 1' });
  }
  if (!Number.isFinite(input.coefficientY) || input.coefficientY < 0) {
    errors.push({ field: 'coefficientY', code: 'INVALID_Y', message: '温度系数 Y 应大于或等于 0' });
  }
  if (!Number.isFinite(input.corrosionAllowance) || input.corrosionAllowance < 0) {
    errors.push({ field: 'corrosionAllowance', code: 'INVALID_CORROSION', message: '腐蚀裕量 C 不能为负数' });
  }
  if (!Number.isFinite(input.additionalAllowance) || input.additionalAllowance < 0) {
    errors.push({ field: 'additionalAllowance', code: 'INVALID_ADDITIONAL_ALLOWANCE', message: '螺纹、沟槽等其他厚度附加量不能为负数' });
  }
  if (!Number.isFinite(input.millTolerance) || input.millTolerance < 0 || input.millTolerance >= 1) {
    errors.push({ field: 'millTolerance', code: 'INVALID_MILL_TOLERANCE', message: '制造负偏差系数 mill 应大于等于 0 且小于 1' });
  }
  return { valid: errors.length === 0, errors };
}

export function calculate(input: PipeWallThicknessInput): CalcResult<PipeWallThicknessInput, PipeWallThicknessOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const standard = findPipeWallStandard(input.standard) as PipeWallStandardOption;
  const warnings: CalcWarning[] = [];
  const trace: string[] = [];
  const designStrength = input.allowableStress * input.weldJointEfficiency * input.weldStrengthReduction;
  const denominator = 2 * (designStrength + input.designPressure * input.coefficientY);
  const calculationThickness = input.designPressure * input.outerDiameter / denominator;
  const minimumThickness = calculationThickness + input.corrosionAllowance + input.additionalAllowance;
  const unroundedNominalThickness = minimumThickness / (1 - input.millTolerance);
  const nominalThickness = Math.ceil(unroundedNominalThickness * 100) / 100;
  const millAllowance = unroundedNominalThickness - minimumThickness;
  const thicknessRatio = nominalThickness / input.outerDiameter;

  trace.push(`Pressure thickness: t = P*D/[2*(S*E*W + P*Y)] = ${formatValue(input.designPressure, 3)}*${formatValue(input.outerDiameter, 3)}/[2*(${formatValue(input.allowableStress, 3)}*${formatValue(input.weldJointEfficiency, 3)}*${formatValue(input.weldStrengthReduction, 3)} + ${formatValue(input.designPressure, 3)}*${formatValue(input.coefficientY, 3)})] = ${formatValue(calculationThickness, 3)} mm`);
  trace.push(`Design thickness: t_d = t + C + A = ${formatValue(calculationThickness, 3)} + ${formatValue(input.corrosionAllowance, 3)} + ${formatValue(input.additionalAllowance, 3)} = ${formatValue(minimumThickness, 3)} mm`);
  trace.push(`Mill tolerance compensation: t_nom_raw = t_min/(1 - mill) = ${formatValue(minimumThickness, 3)}/${formatValue(1 - input.millTolerance, 3)} = ${formatValue(unroundedNominalThickness, 3)} mm`);
  trace.push(`Rounded nominal thickness: t_nom = ceil(t_nom_raw*100)/100 = ${formatValue(nominalThickness, 2)} mm`);

  if (calculationThickness > input.outerDiameter / 6) {
    warnings.push({
      level: 'warning',
      code: 'THICK_WALL_CHECK_REQUIRED',
      message: `计算厚度 ${formatValue(calculationThickness, 2)} mm 已超过 D/6，请按厚壁或规范附加条件复核。`
    });
  }
  if (input.designPressure / designStrength > 0.385) {
    warnings.push({
      level: 'warning',
      code: 'FORMULA_SCOPE_EXCEEDED',
      message: 'P/(S*E*W) 已超过 0.385，简化直管公式超出适用范围，必须按所选规范进行其他失效模式校核。'
    });
  }
  if (input.millTolerance > 0.2) {
    warnings.push({
      level: 'info',
      code: 'HIGH_MILL_TOLERANCE',
      message: `制造负偏差 ${(input.millTolerance * 100).toFixed(1)}% 偏高，请确认采购标准。`
    });
  }
  if (input.corrosionAllowance > nominalThickness * 0.5) {
    warnings.push({
      level: 'info',
      code: 'HIGH_CORROSION_ALLOWANCE_RATIO',
      message: '腐蚀裕量占公称壁厚比例较高，建议复核材料、腐蚀速率和设计寿命。'
    });
  }
  warnings.push({
    level: 'info',
    code: 'SOURCE_PARTIAL',
    message: '本工具公式按参考项目迁移，尚未在工程审查中找到独立验算记录，结果不能替代规范设计校核。'
  });
  warnings.push({
    level: 'info',
    code: 'STANDARD_SIZE_NOT_SELECTED',
    message: '结果是所需最小名义厚度的数学值，尚未按管材标准选择实际可采购的 Schedule/系列壁厚。'
  });

  return {
    toolId: 'pipe-wall-thickness',
    title: '管道壁厚计算',
    inputs: input,
    normalizedInputs: [
      { key: 'standard', value: standard.label },
      { key: 'designPressure', value: `${input.designPressure}` },
      { key: 'outerDiameter', value: `${input.outerDiameter}` },
      { key: 'allowableStress', value: `${input.allowableStress}` },
      { key: 'weldJointEfficiency', value: `${input.weldJointEfficiency}` },
      { key: 'weldStrengthReduction', value: `${input.weldStrengthReduction}` },
      { key: 'coefficientY', value: `${input.coefficientY}` },
      { key: 'corrosionAllowance', value: `${input.corrosionAllowance}` },
      { key: 'additionalAllowance', value: `${input.additionalAllowance}` },
      { key: 'millTolerance', value: `${input.millTolerance}` }
    ],
    assumptions: [
      `${standard.reference}`,
      'Straight pipe under internal pressure; external pressure, bending, branch reinforcement, and code-specific minimum wall rules are not included.',
      'Actual purchased wall thickness must be selected from the applicable pipe product standard at or above the calculated requirement.',
      `Source status: ${PIPE_WALL_THICKNESS_SOURCE_STATUS}`
    ],
    formulaTrace: trace,
    outputs: {
      calculationThickness,
      minimumThickness,
      nominalThickness,
      unroundedNominalThickness,
      millAllowance,
      corrosionAllowance: input.corrosionAllowance,
      additionalAllowance: input.additionalAllowance,
      thicknessRatio,
      standardLabel: standard.label
    },
    warnings,
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<PipeWallThicknessInput, PipeWallThicknessOutput>): FormattedResult {
  return {
    primary: {
      label: '所需名义厚度',
      value: formatValue(result.outputs.nominalThickness, 2),
      unit: 'mm',
      statusText: `${result.outputs.standardLabel}, t/D=${formatValue(result.outputs.thicknessRatio, 4)}`
    },
    secondary: [
      { label: '计算厚度 t', value: formatValue(result.outputs.calculationThickness, 3), unit: 'mm' },
      { label: '最小厚度 t_min', value: formatValue(result.outputs.minimumThickness, 3), unit: 'mm' },
      { label: '负偏差补偿', value: formatValue(result.outputs.millAllowance, 3), unit: 'mm' },
      { label: '腐蚀裕量 C', value: formatValue(result.outputs.corrosionAllowance, 3), unit: 'mm' },
      { label: '其他附加量 A', value: formatValue(result.outputs.additionalAllowance, 3), unit: 'mm' },
      { label: '未圆整壁厚', value: formatValue(result.outputs.unroundedNominalThickness, 3), unit: 'mm' },
      { label: 't_nom/D', value: formatValue(result.outputs.thicknessRatio, 4), unit: '' }
    ],
    trace: result.formulaTrace,
    source: `${PIPE_WALL_THICKNESS_SOURCE}; status=${PIPE_WALL_THICKNESS_SOURCE_STATUS}`
  };
}

export function formatInputSummary(input: PipeWallThicknessInput): string {
  const standard = findPipeWallStandard(input.standard);
  return `${standard ? standard.label : input.standard}, P=${formatValue(input.designPressure, 2)} MPa, D=${formatValue(input.outerDiameter, 1)} mm, S=${formatValue(input.allowableStress, 1)} MPa`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? fixed.replace(/0+$/, '').replace(/\.$/, '') : fixed;
}

function validatePositive(value: number, field: string, message: string, errors: ValidationIssue[]): void {
  if (!Number.isFinite(value) || value <= 0) {
    errors.push({ field, code: 'INVALID_POSITIVE_NUMBER', message });
  }
}


