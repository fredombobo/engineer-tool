import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  FinTubeHtInput,
  FinTubeHtOutput
} from './FinTubeHtTypes';

export const FIN_TUBE_HT_SOURCE = 'Fin-tube total heat-transfer coefficient model adapted from the imported reference calculator; outer-area U basis corrected by Uo=Ui/(Ao/Ai).';
export const FIN_TUBE_HT_SOURCE_STATUS = 'partial';

export function defaultInput(): FinTubeHtInput {
  return {
    outerConvectionCoefficient: 80,
    innerConvectionCoefficient: 3000,
    finEfficiency: 0.85,
    areaRatio: 15,
    wallResistance: 0.0002
  };
}

export function validate(input: FinTubeHtInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  validatePositive(input.outerConvectionCoefficient, 'outerConvectionCoefficient', '管外对流换热系数 h_o 应大于 0 W/(m2*K)', errors);
  validatePositive(input.innerConvectionCoefficient, 'innerConvectionCoefficient', '管内对流换热系数 h_i 应大于 0 W/(m2*K)', errors);
  if (!Number.isFinite(input.finEfficiency) || input.finEfficiency <= 0 || input.finEfficiency > 1) {
    errors.push({ field: 'finEfficiency', code: 'INVALID_FIN_EFFICIENCY', message: '翅片效率 eta_fin 应位于 (0, 1] 区间' });
  }
  validatePositive(input.areaRatio, 'areaRatio', '面积比 Ao/Ai 应大于 0', errors);
  if (!Number.isFinite(input.wallResistance) || input.wallResistance < 0) {
    errors.push({ field: 'wallResistance', code: 'INVALID_WALL_RESISTANCE', message: '管壁热阻 R_wall 应为非负数' });
  }
  return { valid: errors.length === 0, errors };
}

export function calculate(input: FinTubeHtInput): CalcResult<FinTubeHtInput, FinTubeHtOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const effectiveOuterCoefficient = input.outerConvectionCoefficient * input.finEfficiency;
  const innerResistance = 1 / input.innerConvectionCoefficient;
  const outerResistanceOnInnerArea = 1 / (effectiveOuterCoefficient * input.areaRatio);
  const totalResistanceOnInnerArea = innerResistance + input.wallResistance + outerResistanceOnInnerArea;
  const overallCoefficientInnerArea = 1 / totalResistanceOnInnerArea;
  const overallCoefficientOuterArea = overallCoefficientInnerArea / input.areaRatio;

  return {
    toolId: 'fin-tube-ht',
    title: '翅片管换热',
    inputs: input,
    normalizedInputs: [
      { key: 'outerConvectionCoefficient', value: `${formatValue(input.outerConvectionCoefficient, 3)} W/(m2*K)` },
      { key: 'innerConvectionCoefficient', value: `${formatValue(input.innerConvectionCoefficient, 3)} W/(m2*K)` },
      { key: 'finEfficiency', value: `${formatValue(input.finEfficiency, 4)}` },
      { key: 'areaRatio', value: `${formatValue(input.areaRatio, 4)}` },
      { key: 'wallResistance', value: `${formatValue(input.wallResistance, 7)} m2*K/W` }
    ],
    assumptions: [
      '翅片外侧换热按 h_eff=h_o*eta_fin 折算。',
      '外侧热阻按内表面积基准折算为 1/(h_eff*Ao/Ai)。',
      '污垢热阻、接触热阻、翅片导热温度分布、管排布局和旁路漏风未单独建模。',
      `sourceStatus=${FIN_TUBE_HT_SOURCE_STATUS}`
    ],
    formulaTrace: [
      `h_eff=h_o*eta_fin=${formatValue(input.outerConvectionCoefficient, 3)}*${formatValue(input.finEfficiency, 4)}=${formatValue(effectiveOuterCoefficient, 3)} W/(m2*K)`,
      `R_i=1/h_i=1/${formatValue(input.innerConvectionCoefficient, 3)}=${formatValue(innerResistance, 8)} m2*K/W`,
      `R_o,i=1/(h_eff*Ao/Ai)=1/(${formatValue(effectiveOuterCoefficient, 3)}*${formatValue(input.areaRatio, 4)})=${formatValue(outerResistanceOnInnerArea, 8)} m2*K/W`,
      `R_total,i=R_i+R_wall+R_o,i=${formatValue(totalResistanceOnInnerArea, 8)} m2*K/W`,
      `U_i=1/R_total,i=${formatValue(overallCoefficientInnerArea, 3)} W/(m2*K)`,
      `U_o=U_i/(Ao/Ai)=${formatValue(overallCoefficientInnerArea, 3)}/${formatValue(input.areaRatio, 4)}=${formatValue(overallCoefficientOuterArea, 3)} W/(m2*K)`
    ],
    outputs: {
      effectiveOuterCoefficient,
      innerResistance,
      wallResistance: input.wallResistance,
      outerResistanceOnInnerArea,
      totalResistanceOnInnerArea,
      overallCoefficientInnerArea,
      overallCoefficientOuterArea,
      sourceStatus: FIN_TUBE_HT_SOURCE_STATUS
    },
    warnings: buildWarnings(input, effectiveOuterCoefficient, overallCoefficientOuterArea),
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<FinTubeHtInput, FinTubeHtOutput>): FormattedResult {
  return {
    primary: {
      label: '总传热系数 U_i',
      value: formatValue(result.outputs.overallCoefficientInnerArea, 1),
      unit: 'W/(m2*K)',
      statusText: '管内面积基准'
    },
    secondary: [
      { label: '管外面积基准 U_o', value: formatValue(result.outputs.overallCoefficientOuterArea, 2), unit: 'W/(m2*K)' },
      { label: '有效管外 h_eff', value: formatValue(result.outputs.effectiveOuterCoefficient, 2), unit: 'W/(m2*K)' },
      { label: '总热阻 R_i', value: formatValue(result.outputs.totalResistanceOnInnerArea, 7), unit: 'm2*K/W' },
      { label: '外侧折算热阻', value: formatValue(result.outputs.outerResistanceOnInnerArea, 7), unit: 'm2*K/W' }
    ],
    trace: result.formulaTrace,
    source: `${FIN_TUBE_HT_SOURCE}; status=${result.outputs.sourceStatus}`
  };
}

export function formatInputSummary(input: FinTubeHtInput): string {
  return `ho=${formatValue(input.outerConvectionCoefficient, 1)} W/(m2*K), hi=${formatValue(input.innerConvectionCoefficient, 1)} W/(m2*K), eta=${formatValue(input.finEfficiency, 3)}, Ao/Ai=${formatValue(input.areaRatio, 2)}`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? (fixed.replace(/0+$/, '').replace(/\.$/, '') || '0') : fixed;
}

function buildWarnings(input: FinTubeHtInput, effectiveOuterCoefficient: number, overallCoefficientOuterArea: number): CalcWarning[] {
  const warnings: CalcWarning[] = [
    {
      level: 'info',
      code: 'NO_FOULING_RESISTANCE',
      message: 'V1 未单独计入管内/管外污垢热阻；正式设计应按介质、清洁系数和标准污垢热阻修正。'
    },
    {
      level: 'info',
      code: 'AREA_BASIS_CONVERSION',
      message: '外面积基准满足 U_i*A_i=U_o*A_o，因此 U_o=U_i/(A_o/A_i)。'
    }
  ];
  if (input.finEfficiency < 0.6) {
    warnings.push({
      level: 'warning',
      code: 'LOW_FIN_EFFICIENCY',
      message: `翅片效率 eta=${formatValue(input.finEfficiency, 3)} 偏低，翅片几何、材料导热和接触热阻需要复核。`
    });
  }
  if (input.areaRatio > 40) {
    warnings.push({
      level: 'warning',
      code: 'HIGH_AREA_RATIO',
      message: `面积比 Ao/Ai=${formatValue(input.areaRatio, 1)} 较大，外侧积灰、翅片效率和风侧压降会强烈影响实际 U 值。`
    });
  }
  if (input.wallResistance > 0.002) {
    warnings.push({
      level: 'warning',
      code: 'HIGH_WALL_RESISTANCE',
      message: `管壁热阻 ${formatValue(input.wallResistance, 6)} m2*K/W 较高，请复核壁厚、材料导热系数和面积基准。`
    });
  }
  if (overallCoefficientOuterArea > effectiveOuterCoefficient) {
    warnings.push({
      level: 'warning',
      code: 'OUTER_U_EXCEEDS_EFFECTIVE_H',
      message: '管外面积基准 U_o 不应超过有效管外对流 h_eff；请复核面积基准和输入数据。'
    });
  }
  return warnings;
}

function validatePositive(value: number | undefined, field: string, message: string, errors: ValidationIssue[]): void {
  if (value === undefined || !Number.isFinite(value) || value <= 0) {
    errors.push({ field, code: 'INVALID_POSITIVE_NUMBER', message });
  }
}
