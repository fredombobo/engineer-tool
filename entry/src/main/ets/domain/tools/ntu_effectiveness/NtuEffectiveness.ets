import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  NTU_EFFECTIVENESS_SOURCE,
  NTU_EFFECTIVENESS_SOURCE_STATUS,
  findNtuExchangerPreset,
  getNtuExchangerPresets
} from './NtuEffectivenessData';
import {
  NtuEffectivenessInput,
  NtuEffectivenessOutput,
  NtuExchangerPreset,
  NtuExchangerType
} from './NtuEffectivenessTypes';

export function defaultInput(): NtuEffectivenessInput {
  return {
    hotCapacityRate: 5000,
    coldCapacityRate: 8000,
    overallCoefficient: 500,
    area: 20,
    exchangerType: 'counter'
  };
}

export function getExchangerPresets(): NtuExchangerPreset[] {
  return getNtuExchangerPresets();
}

export function validate(input: NtuEffectivenessInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  validatePositive(input.hotCapacityRate, 'hotCapacityRate', '热流体热容流率 C_hot 应大于 0 W/K', errors);
  validatePositive(input.coldCapacityRate, 'coldCapacityRate', '冷流体热容流率 C_cold 应大于 0 W/K', errors);
  validatePositive(input.overallCoefficient, 'overallCoefficient', '总传热系数 U 应大于 0 W/(m2*K)', errors);
  validatePositive(input.area, 'area', '换热面积 A 应大于 0 m2', errors);
  if (!isSupportedExchangerType(input.exchangerType)) {
    errors.push({ field: 'exchangerType', code: 'INVALID_EXCHANGER_TYPE', message: '换热器类型必须为顺流、逆流、1-2 壳管或两侧不混合叉流' });
  }
  return { valid: errors.length === 0, errors };
}

export function calculate(input: NtuEffectivenessInput): CalcResult<NtuEffectivenessInput, NtuEffectivenessOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const cMin = Math.min(input.hotCapacityRate, input.coldCapacityRate);
  const cMax = Math.max(input.hotCapacityRate, input.coldCapacityRate);
  const capacityRatio = cMin / cMax;
  const ntu = input.overallCoefficient * input.area / cMin;
  const effectiveness = calculateEffectiveness(ntu, capacityRatio, input.exchangerType);
  const effectivenessPercent = effectiveness * 100;
  const maxHeatDutyPerKelvin = cMin;
  const actualHeatDutyPerKelvin = effectiveness * cMin;
  const preset = findNtuExchangerPreset(input.exchangerType);
  const exchangerLabel = preset ? preset.name : input.exchangerType;

  return {
    toolId: 'ntu-effectiveness',
    title: 'NTU-有效度',
    inputs: input,
    normalizedInputs: [
      { key: 'exchangerType', value: exchangerLabel },
      { key: 'hotCapacityRate', value: `${formatValue(input.hotCapacityRate, 3)} W/K` },
      { key: 'coldCapacityRate', value: `${formatValue(input.coldCapacityRate, 3)} W/K` },
      { key: 'overallCoefficient', value: `${formatValue(input.overallCoefficient, 3)} W/(m2*K)` },
      { key: 'area', value: `${formatValue(input.area, 3)} m2` }
    ],
    assumptions: [
      `${exchangerLabel} NTU-有效度关系。`,
      '稳态换热，热容流率和总传热系数按输入值视为常数。',
      '本工具不输入冷热端入口温差；实际热负荷 Q = epsilon*Cmin*(T_hot,in-T_cold,in)。',
      `sourceStatus=${NTU_EFFECTIVENESS_SOURCE_STATUS}`
    ],
    formulaTrace: [
      `Cmin=min(C_hot,C_cold)=min(${formatValue(input.hotCapacityRate, 3)},${formatValue(input.coldCapacityRate, 3)})=${formatValue(cMin, 3)} W/K`,
      `Cmax=max(C_hot,C_cold)=${formatValue(cMax, 3)} W/K`,
      `Cr=Cmin/Cmax=${formatValue(cMin, 3)}/${formatValue(cMax, 3)}=${formatValue(capacityRatio, 4)}`,
      `NTU=U*A/Cmin=${formatValue(input.overallCoefficient, 3)}*${formatValue(input.area, 3)}/${formatValue(cMin, 3)}=${formatValue(ntu, 4)}`,
      `${effectivenessFormula(input.exchangerType, ntu, capacityRatio)} epsilon=${formatValue(effectiveness, 5)}`,
      `Q_per_K=epsilon*Cmin=${formatValue(effectiveness, 5)}*${formatValue(cMin, 3)}=${formatValue(actualHeatDutyPerKelvin, 3)} W/K`
    ],
    outputs: {
      cMin,
      cMax,
      capacityRatio,
      ntu,
      effectiveness,
      effectivenessPercent,
      maxHeatDutyPerKelvin,
      actualHeatDutyPerKelvin,
      exchangerLabel,
      sourceStatus: NTU_EFFECTIVENESS_SOURCE_STATUS
    },
    warnings: buildWarnings(input, ntu, capacityRatio, effectiveness),
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<NtuEffectivenessInput, NtuEffectivenessOutput>): FormattedResult {
  return {
    primary: {
      label: '换热器有效度 epsilon',
      value: formatValue(result.outputs.effectivenessPercent, 2),
      unit: '%',
      statusText: result.outputs.exchangerLabel
    },
    secondary: [
      { label: 'NTU', value: formatValue(result.outputs.ntu, 3), unit: '' },
      { label: '热容比 Cr', value: formatValue(result.outputs.capacityRatio, 4), unit: '' },
      { label: 'Cmin', value: formatValue(result.outputs.cMin, 1), unit: 'W/K' },
      { label: 'Cmax', value: formatValue(result.outputs.cMax, 1), unit: 'W/K' },
      { label: '最大热负荷系数', value: formatValue(result.outputs.maxHeatDutyPerKelvin, 1), unit: 'W/K' },
      { label: '实际热负荷系数', value: formatValue(result.outputs.actualHeatDutyPerKelvin, 1), unit: 'W/K' }
    ],
    trace: result.formulaTrace,
    source: `${NTU_EFFECTIVENESS_SOURCE}; status=${result.outputs.sourceStatus}`
  };
}

export function formatInputSummary(input: NtuEffectivenessInput): string {
  return `${exchangerTypeName(input.exchangerType)}, Ch=${formatValue(input.hotCapacityRate, 1)} W/K, Cc=${formatValue(input.coldCapacityRate, 1)} W/K, U=${formatValue(input.overallCoefficient, 1)} W/(m2*K), A=${formatValue(input.area, 1)} m2`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? (fixed.replace(/0+$/, '').replace(/\.$/, '') || '0') : fixed;
}

function calculateEffectiveness(ntu: number, capacityRatio: number, exchangerType: NtuExchangerType): number {
  if (exchangerType === 'parallel') {
    return (1 - Math.exp(-ntu * (1 + capacityRatio))) / (1 + capacityRatio);
  }
  if (exchangerType === 'counter') {
    if (capacityRatio < 0.001) {
      return 1 - Math.exp(-ntu);
    }
    if (Math.abs(capacityRatio - 1) < 0.001) {
      return ntu / (1 + ntu);
    }
    return (1 - Math.exp(-ntu * (1 - capacityRatio))) / (1 - capacityRatio * Math.exp(-ntu * (1 - capacityRatio)));
  }
  if (exchangerType === 'shellTube1') {
    const root = Math.sqrt(1 + capacityRatio * capacityRatio);
    const expTerm = Math.exp(-ntu * root);
    const denominator = 1 + capacityRatio + root * (1 + expTerm) / (1 - expTerm);
    return 2 / denominator;
  }
  if (capacityRatio < 0.001) {
    return 1 - Math.exp(-ntu);
  }
  const ntu78 = Math.pow(ntu, 0.78);
  const ntu22 = Math.pow(ntu, 0.22);
  return 1 - Math.exp((Math.exp(-capacityRatio * ntu78) - 1) / (capacityRatio / ntu22));
}

function effectivenessFormula(exchangerType: NtuExchangerType, ntu: number, capacityRatio: number): string {
  if (exchangerType === 'parallel') {
    return `顺流: epsilon=(1-exp[-NTU*(1+Cr)])/(1+Cr), NTU=${formatValue(ntu, 4)}, Cr=${formatValue(capacityRatio, 4)};`;
  }
  if (exchangerType === 'counter') {
    if (capacityRatio < 0.001) {
      return '逆流 Cr->0: epsilon=1-exp(-NTU);';
    }
    if (Math.abs(capacityRatio - 1) < 0.001) {
      return '逆流 Cr≈1: epsilon=NTU/(1+NTU);';
    }
    return '逆流: epsilon=(1-exp[-NTU*(1-Cr)])/(1-Cr*exp[-NTU*(1-Cr)]);';
  }
  if (exchangerType === 'shellTube1') {
    return '1-2 壳管: epsilon=2/{1+Cr+sqrt(1+Cr^2)*(1+exp[-NTU*sqrt(1+Cr^2)])/(1-exp[-NTU*sqrt(1+Cr^2)])};';
  }
  return '叉流两侧不混合: epsilon=1-exp{(exp[-Cr*NTU^0.78]-1)/(Cr/NTU^0.22)};';
}

function buildWarnings(input: NtuEffectivenessInput, ntu: number, capacityRatio: number, effectiveness: number): CalcWarning[] {
  const warnings: CalcWarning[] = [
    {
      level: 'info',
      code: 'NTU_EFFECTIVENESS_SCOPE',
      message: 'NTU-有效度用于换热器初步热性能估算；实际热负荷还需冷热端入口温差、相变、污垢、压降、布管和制造约束复核。'
    }
  ];
  if (input.exchangerType === 'parallel') {
    warnings.push({
      level: 'info',
      code: 'PARALLEL_EFFECTIVENESS_LIMIT',
      message: '顺流有效度受热容比限制，通常低于相同 NTU/Cr 下的逆流布置。'
    });
  }
  if (input.exchangerType === 'shellTube1' || input.exchangerType === 'crossFlowBothUnmixed') {
    warnings.push({
      level: 'warning',
      code: 'ARRANGEMENT_CORRELATION_ASSUMPTION',
      message: '该流型使用标准 NTU-有效度关联式，真实设备仍需按壳程数、管程数、混合状态和制造商数据复核。'
    });
  }
  if (ntu < 0.2) {
    warnings.push({
      level: 'warning',
      code: 'LOW_NTU',
      message: `NTU=${formatValue(ntu, 3)} 较低，换热器面积或 U 值可能不足。`
    });
  }
  if (ntu > 5) {
    warnings.push({
      level: 'info',
      code: 'HIGH_NTU_PLATEAU',
      message: `NTU=${formatValue(ntu, 3)} 较高，有效度继续提升通常会变慢，请结合面积成本复核。`
    });
  }
  if (capacityRatio > 0.95) {
    warnings.push({
      level: 'info',
      code: 'CAPACITY_RATIO_NEAR_ONE',
      message: `Cr=${formatValue(capacityRatio, 3)} 接近 1，逆流计算使用 Cr≈1 的极限形式可避免数值抵消。`
    });
  }
  if (effectiveness < 0 || effectiveness > 1) {
    warnings.push({
      level: 'danger',
      code: 'EFFECTIVENESS_OUT_OF_RANGE',
      message: `计算有效度=${formatValue(effectiveness, 4)} 超出 0~1，请检查输入和流型适用性。`
    });
  }
  return warnings;
}

function exchangerTypeName(exchangerType: NtuExchangerType): string {
  const preset = findNtuExchangerPreset(exchangerType);
  return preset ? preset.name : exchangerType;
}

function isSupportedExchangerType(exchangerType: NtuExchangerType): boolean {
  return exchangerType === 'parallel' || exchangerType === 'counter' || exchangerType === 'shellTube1' || exchangerType === 'crossFlowBothUnmixed';
}

function validatePositive(value: number | undefined, field: string, message: string, errors: ValidationIssue[]): void {
  if (value === undefined || !Number.isFinite(value) || value <= 0) {
    errors.push({ field, code: 'INVALID_POSITIVE_NUMBER', message });
  }
}
