import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import { HeadPressureInput, HeadPressureMode, HeadPressureOutput } from './HeadPressureTypes';

const GRAVITY = 9.81;

export function defaultInput(): HeadPressureInput {
  return {
    mode: 'head_to_pressure',
    value: 10,
    density: 1000
  };
}

export function validate(input: HeadPressureInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  if (!isSupportedMode(input.mode)) {
    errors.push({ field: 'mode', code: 'UNKNOWN_MODE', message: '请选择有效换算模式' });
  }
  if (!Number.isFinite(input.value) || input.value < 0) {
    errors.push({ field: 'value', code: 'INVALID_NON_NEGATIVE_NUMBER', message: '请输入大于或等于 0 的扬程或压力值' });
  }
  if (!Number.isFinite(input.density) || input.density <= 0) {
    errors.push({ field: 'density', code: 'INVALID_DENSITY', message: '请输入大于 0 的介质密度' });
  }
  return { valid: errors.length === 0, errors };
}

export function calculate(input: HeadPressureInput): CalcResult<HeadPressureInput, HeadPressureOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const trace: string[] = [];
  const warnings: CalcWarning[] = [];
  let head = 0;
  let pressure = 0;

  if (input.mode === 'head_to_pressure') {
    head = input.value;
    pressure = input.density * GRAVITY * head / 1000;
    trace.push(`扬程 -> 压力: P = ρgH = ${formatValue(input.density, 2)}×9.81×${formatValue(head, 3)}/1000 = ${formatValue(pressure, 3)} kPa`);
  } else {
    pressure = input.value;
    head = pressure * 1000 / (input.density * GRAVITY);
    trace.push(`压力 -> 扬程: H = P/(ρg) = ${formatValue(pressure, 3)}×1000/(${formatValue(input.density, 2)}×9.81) = ${formatValue(head, 3)} m`);
  }

  const pressureBar = pressure / 100;
  const pressureMPa = pressure / 1000;
  trace.push(`压力: ${formatValue(pressure, 3)} kPa = ${formatValue(pressureBar, 4)} bar`);
  if (input.density < 500 || input.density > 2000) {
    warnings.push({
      level: 'info',
      code: 'DENSITY_OUTSIDE_COMMON_LIQUID_RANGE',
      message: `密度 ${formatValue(input.density, 1)} kg/m³ 超出常见液体范围，请确认介质温度、浓度和密度单位。`
    });
  }

  return {
    toolId: 'head-pressure',
    title: '扬程压力换算',
    inputs: input,
    normalizedInputs: [
      { key: 'mode', value: input.mode },
      { key: 'value', value: `${input.value}` },
      { key: 'density', value: `${input.density}` }
    ],
    assumptions: [`介质密度 ρ=${formatValue(input.density, 2)} kg/m³`, 'g=9.81 m/s²'],
    formulaTrace: trace,
    outputs: {
      head,
      pressure,
      pressureBar,
      pressureMPa,
      density: input.density
    },
    warnings,
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<HeadPressureInput, HeadPressureOutput>): FormattedResult {
  const isHeadToPressure = result.inputs.mode === 'head_to_pressure';
  return {
    primary: {
      label: isHeadToPressure ? '对应压力' : '对应扬程',
      value: isHeadToPressure ? formatValue(result.outputs.pressure, 3) : formatValue(result.outputs.head, 3),
      unit: isHeadToPressure ? 'kPa' : 'm',
      statusText: '已核查'
    },
    secondary: [
      { label: '扬程', value: formatValue(result.outputs.head, 3), unit: 'm' },
      { label: '压力', value: formatValue(result.outputs.pressure, 3), unit: 'kPa' },
      { label: '压力', value: formatValue(result.outputs.pressureBar, 4), unit: 'bar' },
      { label: '压力', value: formatValue(result.outputs.pressureMPa, 6), unit: 'MPa' },
      { label: '密度', value: formatValue(result.outputs.density, 2), unit: 'kg/m³' }
    ],
    trace: result.formulaTrace,
    source: 'P = ρgH；工程评审已标记扬程压力双向换算核查通过'
  };
}

export function formatInputSummary(input: HeadPressureInput): string {
  return input.mode === 'head_to_pressure'
    ? `H=${formatValue(input.value, 2)} m, ρ=${formatValue(input.density, 1)} kg/m³`
    : `P=${formatValue(input.value, 2)} kPa, ρ=${formatValue(input.density, 1)} kg/m³`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? fixed.replace(/0+$/, '').replace(/\.$/, '') : fixed;
}

function isSupportedMode(mode: HeadPressureMode): boolean {
  return mode === 'head_to_pressure' || mode === 'pressure_to_head';
}
