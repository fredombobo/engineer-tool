import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  STEAM_CONSUMPTION_SOURCE,
  STEAM_CONSUMPTION_SOURCE_STATUS
} from './SteamConsumptionData';
import {
  SteamConsumptionInput,
  SteamConsumptionOutput
} from './SteamConsumptionTypes';

export function defaultInput(): SteamConsumptionInput {
  return {
    heatLoadKw: 100,
    steamEnthalpyKjKg: 2746,
    condensateEnthalpyKjKg: 419,
    thermalEfficiencyPercent: 90
  };
}

export function validate(input: SteamConsumptionInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  validatePositive(input.heatLoadKw, 'heatLoadKw', '热负荷 Q 必须大于 0 kW', errors);
  validatePositive(input.steamEnthalpyKjKg, 'steamEnthalpyKjKg', '蒸汽入口焓 h1 必须大于 0 kJ/kg', errors);
  validateFinite(input.condensateEnthalpyKjKg, 'condensateEnthalpyKjKg', '冷凝水出口焓 h2 必须是有效数字', errors);
  validatePositive(input.thermalEfficiencyPercent, 'thermalEfficiencyPercent', '热效率必须大于 0%', errors);
  if (Number.isFinite(input.thermalEfficiencyPercent) && input.thermalEfficiencyPercent > 100) {
    errors.push({ field: 'thermalEfficiencyPercent', code: 'EFFICIENCY_ABOVE_100', message: '热效率不能大于 100%' });
  }
  if (
    Number.isFinite(input.steamEnthalpyKjKg) &&
    Number.isFinite(input.condensateEnthalpyKjKg) &&
    input.steamEnthalpyKjKg <= input.condensateEnthalpyKjKg
  ) {
    errors.push({ field: 'steamEnthalpyKjKg', code: 'NON_POSITIVE_ENTHALPY_DROP', message: '蒸汽入口焓必须大于冷凝水出口焓' });
  }
  return { valid: errors.length === 0, errors };
}

export function calculate(input: SteamConsumptionInput): CalcResult<SteamConsumptionInput, SteamConsumptionOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const enthalpyDropKjKg = input.steamEnthalpyKjKg - input.condensateEnthalpyKjKg;
  const theoreticalConsumptionKgH = input.heatLoadKw * 3600 / enthalpyDropKjKg;
  const thermalEfficiency = input.thermalEfficiencyPercent / 100;
  const actualConsumptionKgH = theoreticalConsumptionKgH / thermalEfficiency;
  const actualConsumptionTH = actualConsumptionKgH / 1000;

  const output: SteamConsumptionOutput = {
    heatLoadKw: input.heatLoadKw,
    enthalpyDropKjKg,
    theoreticalConsumptionKgH,
    actualConsumptionKgH,
    actualConsumptionTH,
    thermalEfficiency,
    sourceStatus: STEAM_CONSUMPTION_SOURCE_STATUS
  };

  return {
    toolId: 'steam-consumption',
    title: '蒸汽耗量',
    inputs: input,
    normalizedInputs: [
      { key: 'heatLoad', value: `${formatValue(input.heatLoadKw, 2)} kW` },
      { key: 'steamEnthalpy', value: `${formatValue(input.steamEnthalpyKjKg, 2)} kJ/kg` },
      { key: 'condensateEnthalpy', value: `${formatValue(input.condensateEnthalpyKjKg, 2)} kJ/kg` },
      { key: 'thermalEfficiency', value: `${formatValue(input.thermalEfficiencyPercent, 2)}%` }
    ],
    assumptions: [
      '稳态换热，热负荷 Q 已包含工艺侧所需热量。',
      '蒸汽完全冷凝，凝结水按输入 h2 离开换热边界。',
      '管网散热、疏水、闪蒸、泄漏和启动暖管耗汽未单独建模。',
      `sourceStatus=${STEAM_CONSUMPTION_SOURCE_STATUS}`
    ],
    formulaTrace: [
      `deltaH=h1-h2=${formatValue(input.steamEnthalpyKjKg, 3)}-${formatValue(input.condensateEnthalpyKjKg, 3)}=${formatValue(enthalpyDropKjKg, 3)} kJ/kg`,
      `m_theory=Q*3600/deltaH=${formatValue(input.heatLoadKw, 3)}*3600/${formatValue(enthalpyDropKjKg, 3)}=${formatValue(theoreticalConsumptionKgH, 3)} kg/h`,
      `eta=${formatValue(input.thermalEfficiencyPercent, 3)}%=${formatValue(thermalEfficiency, 5)}`,
      `m_actual=m_theory/eta=${formatValue(theoreticalConsumptionKgH, 3)}/${formatValue(thermalEfficiency, 5)}=${formatValue(actualConsumptionKgH, 3)} kg/h`
    ],
    outputs: output,
    warnings: buildWarnings(output, input),
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<SteamConsumptionInput, SteamConsumptionOutput>): FormattedResult {
  const output = result.outputs;
  return {
    primary: {
      label: '实际蒸汽耗量',
      value: formatValue(output.actualConsumptionKgH, 1),
      unit: 'kg/h',
      statusText: `${formatValue(output.actualConsumptionTH, 3)} t/h`
    },
    secondary: [
      { label: '理论蒸汽耗量', value: formatValue(output.theoreticalConsumptionKgH, 1), unit: 'kg/h' },
      { label: '焓差 deltaH', value: formatValue(output.enthalpyDropKjKg, 1), unit: 'kJ/kg' },
      { label: '热效率 eta', value: formatValue(output.thermalEfficiency * 100, 1), unit: '%' },
      { label: '热负荷 Q', value: formatValue(output.heatLoadKw, 1), unit: 'kW' }
    ],
    trace: result.formulaTrace,
    source: `${STEAM_CONSUMPTION_SOURCE}; status=${output.sourceStatus}`
  };
}

export function formatInputSummary(input: SteamConsumptionInput): string {
  return `Q=${formatValue(input.heatLoadKw, 1)} kW, h1=${formatValue(input.steamEnthalpyKjKg, 0)}, h2=${formatValue(input.condensateEnthalpyKjKg, 0)} kJ/kg, eta=${formatValue(input.thermalEfficiencyPercent, 1)}%`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? (fixed.replace(/0+$/, '').replace(/\.$/, '') || '0') : fixed;
}

function buildWarnings(output: SteamConsumptionOutput, input: SteamConsumptionInput): CalcWarning[] {
  const warnings: CalcWarning[] = [
    {
      level: 'info',
      code: 'STEAM_CONSUMPTION_SCOPE',
      message: '蒸汽耗量按稳态热平衡估算；启动暖管、管网损失、疏水器漏汽、闪蒸回收和安全余量需另行计入。'
    }
  ];
  if (output.enthalpyDropKjKg < 500) {
    warnings.push({
      level: 'warning',
      code: 'LOW_ENTHALPY_DROP',
      message: `焓差仅 ${formatValue(output.enthalpyDropKjKg, 1)} kJ/kg，耗汽量对 h1/h2 输入误差非常敏感。`
    });
  }
  if (input.thermalEfficiencyPercent < 70) {
    warnings.push({
      level: 'warning',
      code: 'LOW_THERMAL_EFFICIENCY',
      message: `热效率 ${formatValue(input.thermalEfficiencyPercent, 1)}% 较低，应检查换热器结垢、疏水和管网损失。`
    });
  }
  if (output.actualConsumptionKgH > 10000) {
    warnings.push({
      level: 'warning',
      code: 'LARGE_STEAM_CONSUMPTION',
      message: `蒸汽耗量 ${formatValue(output.actualConsumptionTH, 2)} t/h 较大，应复核热负荷单位和蒸汽参数。`
    });
  }
  return warnings;
}

function validatePositive(value: number | undefined, field: string, message: string, errors: ValidationIssue[]): void {
  if (value === undefined || !Number.isFinite(value) || value <= 0) {
    errors.push({ field, code: 'INVALID_POSITIVE_NUMBER', message });
  }
}

function validateFinite(value: number | undefined, field: string, message: string, errors: ValidationIssue[]): void {
  if (value === undefined || !Number.isFinite(value)) {
    errors.push({ field, code: 'INVALID_NUMBER', message });
  }
}
