import {
  CalcResult,
  CalcWarning,
  FormattedPrimaryResult,
  FormattedResult,
  FormattedSecondaryResult,
  NormalizedInput,
  UnitCategory,
  UnitDefinition,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import { findCategory, findUnit, getUnitCategories, getUnits } from './UnitDefinitions';
import { UnitConverterInput, UnitConverterOutput, UnitEquivalent } from './UnitConverterTypes';

export function defaultInput(): UnitConverterInput {
  return {
    category: 'length',
    value: 1,
    fromUnit: 'm',
    toUnit: 'mm',
    isGauge: false,
    targetIsGauge: false,
    atmPressure: 101.325,
    displayPrecision: 6
  };
}

export function validate(input: UnitConverterInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  const category = findCategory(input.category);
  if (!category) {
    errors.push(issue('category', 'UNKNOWN_CATEGORY', '请选择有效的单位类别'));
    return validationResult(false, errors);
  }

  const fromDef = findUnit(input.category, input.fromUnit);
  const toDef = findUnit(input.category, input.toUnit);
  if (!fromDef) {
    errors.push(issue('fromUnit', 'UNKNOWN_UNIT', '请选择有效的源单位'));
  }
  if (!toDef) {
    errors.push(issue('toUnit', 'UNKNOWN_UNIT', '请选择有效的目标单位'));
  }
  if (!Number.isFinite(input.value)) {
    errors.push(issue('value', 'INVALID_NUMBER', '请输入有效数值'));
  }
  if (fromDef && !fromDef.allowNegative && input.value < 0 && !(input.category === 'pressure' && input.isGauge)) {
    errors.push(issue('value', 'NEGATIVE_NOT_ALLOWED', `${fromDef.name}不允许负值`));
  }
  if (input.category === 'pressure' && (input.atmPressure <= 0 || input.atmPressure > 200)) {
    errors.push(issue('atmPressure', 'ATM_OUT_OF_RANGE', '大气压范围应为 0~200 kPa'));
  }
  if (input.category === 'temperature') {
    if (input.fromUnit === 'K' && input.value < 0) {
      errors.push(issue('value', 'NEGATIVE_KELVIN', '开尔文温度不能为负值'));
    }
    if (input.fromUnit === 'degC' && input.value < -273.15) {
      errors.push(issue('value', 'BELOW_ABSOLUTE_ZERO', '温度不能低于 -273.15 degC'));
    }
    if (input.fromUnit === 'degF' && input.value < -459.67) {
      errors.push(issue('value', 'BELOW_ABSOLUTE_ZERO', '温度不能低于 -459.67 degF'));
    }
  }
  return validationResult(errors.length === 0, errors);
}

export function calculate(input: UnitConverterInput): CalcResult<UnitConverterInput, UnitConverterOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((validationIssue: ValidationIssue) => validationIssue.message).join('; '));
  }

  const category = findCategory(input.category) as UnitCategory;
  const fromDef = findUnit(input.category, input.fromUnit) as UnitDefinition;
  const toDef = findUnit(input.category, input.toUnit) as UnitDefinition;
  const warnings: CalcWarning[] = [];
  const assumptions: string[] = [];
  const trace: string[] = [];
  let convertedValue = 0;
  let siValue = 0;
  let siUnit = getSIUnit(input.category);

  if (input.category === 'pressure') {
    const absolutePa = pressureToAbsolute(input.value, input.fromUnit, input.isGauge, input.atmPressure);
    const targetPa = input.targetIsGauge ? absolutePa - input.atmPressure * 1000 : absolutePa;
    convertedValue = targetPa / toDef.factorToSI;
    siValue = absolutePa;
    siUnit = 'Pa';
    assumptions.push(`大气压按 ${input.atmPressure} kPa 处理`);
    trace.push(`输入${input.isGauge ? '表压' : '绝压'} = ${input.value} ${input.fromUnit}`);
    trace.push(`绝对压力 = ${round(absolutePa / 1000, 6)} kPaA`);
    trace.push(`输出${input.targetIsGauge ? '表压' : '绝压'} = ${round(convertedValue, 6)} ${input.toUnit}`);
    if (absolutePa <= 0) {
      warnings.push(warning('danger', 'NEGATIVE_ABSOLUTE_PRESSURE', '绝对压力小于或等于零，请检查输入和大气压。'));
    }
  } else if (input.category === 'temperature') {
    const kelvin = convertTemperature(input.value, input.fromUnit, 'K');
    convertedValue = convertTemperature(input.value, input.fromUnit, input.toUnit);
    siValue = kelvin;
    siUnit = 'K';
    trace.push(`T(K) = ${input.value} ${input.fromUnit} -> ${round(kelvin, 6)} K`);
    trace.push(`T(${input.toUnit}) = ${round(convertedValue, 6)} ${input.toUnit}`);
  } else {
    convertedValue = convertLinear(input.value, fromDef, toDef);
    siValue = input.value * fromDef.factorToSI;
    trace.push(`${input.value} ${input.fromUnit} * (${fromDef.factorToSI}/${toDef.factorToSI}) = ${round(convertedValue, 6)} ${input.toUnit}`);
  }

  if (input.category === 'normal-flow') {
    warnings.push(warning('warning', 'NORMAL_FLOW_ASSUMPTION', '标准体积流量按标称标准状态换算；与实际体积流量之间需要温度、压力和压缩因子修正。'));
  }

  const equivalents: UnitEquivalent[] = [];
  category.units.forEach((unitDefinition: UnitDefinition) => {
    if (unitDefinition.symbol !== input.fromUnit) {
      let value = 0;
      if (input.category === 'temperature') {
        value = convertTemperature(input.value, input.fromUnit, unitDefinition.symbol);
      } else if (input.category === 'pressure') {
        const targetPa = input.targetIsGauge ? siValue - input.atmPressure * 1000 : siValue;
        value = targetPa / unitDefinition.factorToSI;
      } else {
        value = convertLinear(input.value, fromDef, unitDefinition);
      }
      equivalents.push({ unit: unitDefinition.symbol, value });
    }
  });

  const normalizedInputs: NormalizedInput[] = [
    normalizedInput('category', input.category),
    normalizedInput('value', `${input.value}`),
    normalizedInput('fromUnit', input.fromUnit),
    normalizedInput('toUnit', input.toUnit),
    normalizedInput('isGauge', `${input.isGauge}`),
    normalizedInput('targetIsGauge', `${input.targetIsGauge}`),
    normalizedInput('atmPressure', `${input.atmPressure}`)
  ];
  const outputs: UnitConverterOutput = { convertedValue, convertedUnit: input.toUnit, siValue, siUnit, equivalents };
  return {
    toolId: 'unit-converter',
    title: '单位换算',
    inputs: input,
    normalizedInputs,
    assumptions,
    formulaTrace: trace,
    outputs,
    warnings,
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<UnitConverterInput, UnitConverterOutput>): FormattedResult {
  const primary: FormattedPrimaryResult = {
    label: `${result.inputs.fromUnit} -> ${result.inputs.toUnit}`,
    value: formatValue(result.outputs.convertedValue, result.inputs.displayPrecision),
    unit: result.outputs.convertedUnit,
    statusText: result.warnings.length > 0 ? '需注意适用条件' : '可用'
  };
  const siValue: FormattedSecondaryResult = {
    label: result.inputs.category === 'pressure' ? 'SI 值（绝压）' : 'SI 值',
    value: formatValue(result.outputs.siValue, result.inputs.displayPrecision),
    unit: result.outputs.siUnit
  };
  return {
    primary,
    secondary: [siValue],
    trace: result.formulaTrace,
    source: '工程常用单位换算手册；SI/NIST 因子已按类别标注来源状态'
  };
}

export function getCategories(): UnitCategory[] {
  return getUnitCategories();
}

export function getUnitsForCategory(categoryId: string): UnitDefinition[] {
  return getUnits(categoryId);
}

export function swapInput(input: UnitConverterInput): UnitConverterInput {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((validationIssue: ValidationIssue) => validationIssue.message).join('; '));
  }
  const convertedValue = calculate(input).outputs.convertedValue;
  return {
    category: input.category,
    value: convertedValue,
    fromUnit: input.toUnit,
    toUnit: input.fromUnit,
    isGauge: input.targetIsGauge,
    targetIsGauge: input.isGauge,
    atmPressure: input.atmPressure,
    displayPrecision: input.displayPrecision
  };
}

export function convertLinear(value: number, fromDef: UnitDefinition, toDef: UnitDefinition): number {
  return value * fromDef.factorToSI / toDef.factorToSI;
}

export function convertTemperature(value: number, fromSymbol: string, toSymbol: string): number {
  let kelvin = 0;
  if (fromSymbol === 'K') {
    kelvin = value;
  } else if (fromSymbol === 'degC') {
    kelvin = value + 273.15;
  } else if (fromSymbol === 'degF') {
    kelvin = (value + 459.67) * 5 / 9;
  } else {
    throw new Error(`未知温度单位: ${fromSymbol}`);
  }
  if (kelvin < 0) {
    throw new Error('开尔文温度不能为负值');
  }
  if (toSymbol === 'K') {
    return kelvin;
  }
  if (toSymbol === 'degC') {
    return kelvin - 273.15;
  }
  if (toSymbol === 'degF') {
    return kelvin * 9 / 5 - 459.67;
  }
  throw new Error(`未知温度单位: ${toSymbol}`);
}

export function pressureToAbsolute(value: number, fromSymbol: string, isGauge: boolean, atmPressure: number = 101.325): number {
  const fromDef = findUnit('pressure', fromSymbol);
  const paValue = fromDef ? value * fromDef.factorToSI : value;
  return isGauge ? paValue + atmPressure * 1000 : paValue;
}

export function formatValue(value: number, precision: number = 4): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  if (Math.abs(value) >= 1e9 || (Math.abs(value) < 1e-6 && value !== 0)) {
    return value.toExponential(precision);
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? fixed.replace(/0+$/, '').replace(/\.$/, '') : fixed;
}

function getSIUnit(category: string): string {
  if (category === 'length') return 'm';
  if (category === 'area') return 'm2';
  if (category === 'volume') return 'm3';
  if (category === 'mass') return 'kg';
  if (category === 'mass-flow') return 'kg/s';
  if (category === 'flow') return 'm3/s';
  if (category === 'normal-flow') return 'Nm3/s';
  if (category === 'velocity') return 'm/s';
  if (category === 'pressure') return 'Pa';
  if (category === 'temperature' || category === 'temperature-difference') return 'K';
  if (category === 'density') return 'kg/m3';
  if (category === 'dynamic-viscosity') return 'Pa.s';
  if (category === 'kinematic-viscosity') return 'm2/s';
  if (category === 'thermal-conductivity') return 'W/(m.K)';
  if (category === 'heat-transfer-coefficient') return 'W/(m2.K)';
  if (category === 'power') return 'W';
  if (category === 'energy') return 'J';
  if (category === 'force') return 'N';
  return 'SI';
}

function round(value: number, precision: number): number {
  const factor = Math.pow(10, precision);
  return Math.round(value * factor) / factor;
}

function issue(field: string, code: string, message: string): ValidationIssue {
  return { field, code, message };
}

function validationResult(valid: boolean, errors: ValidationIssue[]): ValidationResult {
  return { valid, errors };
}

function warning(level: 'info' | 'warning' | 'danger', code: string, message: string): CalcWarning {
  return { level, code, message };
}

function normalizedInput(key: string, value: string): NormalizedInput {
  return { key, value };
}
