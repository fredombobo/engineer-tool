import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  GAS_CONSTANT,
  GAS_DENSITY_SOURCE,
  GAS_PRESETS,
  STANDARD_ATM_KPA,
  getGasPreset
} from './GasDensityData';
import { GasDensityInput, GasDensityOutput, GasPreset, GasPresetId } from './GasDensityTypes';

export function defaultInput(): GasDensityInput {
  const air = getGasPreset('air');
  return {
    presetId: 'air',
    molarMass: air.molarMass,
    temperatureK: 293.15,
    pressureKPa: 101.325
  };
}

export function getPresetOptions(): GasPreset[] {
  return GAS_PRESETS.slice();
}

export function validate(input: GasDensityInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  if (!isSupportedPreset(input.presetId)) {
    errors.push({ field: 'presetId', code: 'UNKNOWN_GAS', message: '请选择有效气体' });
  }
  if (input.presetId === 'custom' && (!Number.isFinite(input.molarMass) || input.molarMass <= 0)) {
    errors.push({ field: 'molarMass', code: 'INVALID_MOLAR_MASS', message: '请输入大于 0 的分子量 g/mol' });
  }
  if (!Number.isFinite(input.temperatureK) || input.temperatureK <= 0) {
    errors.push({ field: 'temperatureK', code: 'INVALID_TEMPERATURE', message: '请输入大于 0 K 的绝对温度' });
  } else if (input.temperatureK > 2000) {
    errors.push({ field: 'temperatureK', code: 'TEMPERATURE_OUT_OF_SCOPE', message: '温度超过 2000 K，理想气体简化不适合作为工程结果' });
  }
  if (!Number.isFinite(input.pressureKPa) || input.pressureKPa <= 0) {
    errors.push({ field: 'pressureKPa', code: 'INVALID_PRESSURE', message: '请输入大于 0 kPa(abs) 的绝对压力' });
  } else if (input.pressureKPa > 50000) {
    errors.push({ field: 'pressureKPa', code: 'PRESSURE_OUT_OF_SCOPE', message: '压力超过 50 MPa，理想气体假设不适用' });
  }
  return { valid: errors.length === 0, errors };
}

export function calculate(input: GasDensityInput): CalcResult<GasDensityInput, GasDensityOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const preset = getGasPreset(input.presetId);
  const molarMass = input.presetId === 'custom' ? input.molarMass : preset.molarMass;
  const pressurePa = input.pressureKPa * 1000;
  const density = pressurePa * molarMass / (1000 * GAS_CONSTANT * input.temperatureK);
  const pressureAtm = input.pressureKPa / STANDARD_ATM_KPA;
  const temperatureC = input.temperatureK - 273.15;
  const warnings = buildWarnings(input, preset);
  const trace: string[] = [
    `气体: ${preset.name} (${preset.formula})`,
    `压力换算: P=${formatValue(input.pressureKPa, 4)} kPa(abs) = ${formatValue(pressurePa, 1)} Pa`,
    `理想气体密度: rho=P*M/(R*T) = ${formatValue(pressurePa, 1)}*${formatValue(molarMass, 4)}/(1000*${formatValue(GAS_CONSTANT, 6)}*${formatValue(input.temperatureK, 2)}) = ${formatValue(density, 6)} kg/m3`,
    `压力倍率: ${formatValue(input.pressureKPa, 4)}/${STANDARD_ATM_KPA} = ${formatValue(pressureAtm, 5)} atm`
  ];

  return {
    toolId: 'gas-density',
    title: '气体密度计算',
    inputs: input,
    normalizedInputs: [
      { key: 'presetId', value: preset.name },
      { key: 'molarMass', value: `${molarMass}` },
      { key: 'temperatureK', value: `${input.temperatureK}` },
      { key: 'pressureKPa', value: `${input.pressureKPa}` }
    ],
    assumptions: [
      '气体按理想气体处理，忽略压缩因子 Z 与真实气体偏差',
      '压力必须输入绝对压力 kPa(abs)，不是表压',
      `R=${formatValue(GAS_CONSTANT, 6)} J/(mol*K)`,
      `sourceStatus=${preset.sourceStatus}`
    ],
    formulaTrace: trace,
    outputs: {
      gasName: preset.name,
      gasFormula: preset.formula,
      density,
      molarMass,
      temperatureK: input.temperatureK,
      temperatureC,
      pressureKPa: input.pressureKPa,
      pressurePa,
      pressureAtm,
      gasConstant: GAS_CONSTANT,
      sourceStatus: preset.sourceStatus
    },
    warnings,
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<GasDensityInput, GasDensityOutput>): FormattedResult {
  return {
    primary: {
      label: '气体密度',
      value: formatValue(result.outputs.density, 4),
      unit: 'kg/m3',
      statusText: result.warnings.length > 0 ? '需复核' : '已计算'
    },
    secondary: [
      { label: '气体', value: `${result.outputs.gasName} ${result.outputs.gasFormula}`, unit: '' },
      { label: '分子量', value: formatValue(result.outputs.molarMass, 4), unit: 'g/mol' },
      { label: '温度', value: `${formatValue(result.outputs.temperatureK, 2)} K (${formatValue(result.outputs.temperatureC, 2)} degC)`, unit: '' },
      { label: '压力', value: `${formatValue(result.outputs.pressureKPa, 4)} kPa(abs)`, unit: '' },
      { label: '压力倍率', value: formatValue(result.outputs.pressureAtm, 5), unit: 'atm' }
    ],
    trace: result.formulaTrace,
    source: `${GAS_DENSITY_SOURCE}; status=${result.outputs.sourceStatus}`
  };
}

export function formatInputSummary(input: GasDensityInput): string {
  const preset = getGasPreset(input.presetId);
  const molarMass = input.presetId === 'custom' ? input.molarMass : preset.molarMass;
  return `${preset.name}, M=${formatValue(molarMass, 4)} g/mol, T=${formatValue(input.temperatureK, 2)} K, P=${formatValue(input.pressureKPa, 3)} kPa(abs)`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? (fixed.replace(/0+$/, '').replace(/\.$/, '') || '0') : fixed;
}

function buildWarnings(input: GasDensityInput, preset: GasPreset): CalcWarning[] {
  const warnings: CalcWarning[] = [];
  if (input.pressureKPa > 2000) {
    warnings.push({
      level: 'warning',
      code: 'HIGH_PRESSURE_REAL_GAS',
      message: '压力高于 2 MPa，理想气体密度可能偏离真实气体；建议使用压缩因子 Z 或状态方程复核。'
    });
  }
  if (input.temperatureK < 200) {
    warnings.push({
      level: 'warning',
      code: 'LOW_TEMPERATURE_LIQUEFACTION',
      message: '温度低于 200 K，请确认气体未接近液化或相变范围。'
    });
  }
  if (preset.id === 'custom') {
    warnings.push({
      level: 'info',
      code: 'CUSTOM_MOLAR_MASS',
      message: '自定义气体分子量由用户输入，未绑定外部数据源。'
    });
  }
  if (input.pressureKPa < 80 || input.pressureKPa > 120) {
    warnings.push({
      level: 'info',
      code: 'NON_STANDARD_PRESSURE',
      message: '该工况不是 1 atm 附近；介质物性表中的气体密度不能直接套用，应按当前绝对压力换算。'
    });
  }
  return warnings;
}

function isSupportedPreset(id: GasPresetId): boolean {
  return id === 'air' || id === 'nitrogen' || id === 'oxygen' || id === 'hydrogen' ||
    id === 'carbon_dioxide' || id === 'chlorine' || id === 'water_vapor' || id === 'custom';
}
