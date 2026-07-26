import {
  CalcResult, CalcWarning, FormattedResult, ValidationIssue, ValidationResult
} from '../../core/Models';
import { PumpSystemCurveInput, PumpSystemCurveOutput } from './PumpSystemCurveTypes';

export const PUMP_SYSTEM_CURVE_SOURCE: string =
  'U.S. DOE Improving Pumping System Performance; DOE-HDBK-1012/3-92 centrifugal-pump operating-point concept';
export const PUMP_SYSTEM_CURVE_SOURCE_STATUS = 'partial';
const GRAVITY: number = 9.80665;

export function defaultInput(): PumpSystemCurveInput {
  return {
    pumpShutoffHead: 60,
    referenceFlow: 100,
    pumpHeadAtReference: 45,
    staticHead: 10,
    systemHeadAtReference: 35,
    density: 998,
    efficiency: 75
  };
}

export function validate(input: PumpSystemCurveInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  validatePositive(input.pumpShutoffHead, 'pumpShutoffHead', '泵关死扬程应大于 0 m', errors);
  validatePositive(input.referenceFlow, 'referenceFlow', '参考流量应大于 0 m3/h', errors);
  if (!Number.isFinite(input.pumpHeadAtReference) || input.pumpHeadAtReference < 0) {
    errors.push({ field: 'pumpHeadAtReference', code: 'INVALID_PUMP_REFERENCE_HEAD', message: '泵参考点扬程应为不小于 0 的有效数值' });
  }
  if (!Number.isFinite(input.staticHead) || input.staticHead < -1000 || input.staticHead > 10000) {
    errors.push({ field: 'staticHead', code: 'INVALID_STATIC_HEAD', message: '系统静扬程应在 -1000..10000 m 范围内' });
  }
  if (!Number.isFinite(input.systemHeadAtReference)) {
    errors.push({ field: 'systemHeadAtReference', code: 'INVALID_SYSTEM_REFERENCE_HEAD', message: '系统参考点扬程必须为有效数值' });
  }
  validateRange(input.density, 1, 5000, 'density', '介质密度应在 1..5000 kg/m3 范围内', errors);
  validateRange(input.efficiency, 1, 100, 'efficiency', '泵效率应在 1..100% 范围内', errors);

  if (Number.isFinite(input.pumpShutoffHead) && Number.isFinite(input.pumpHeadAtReference) &&
    input.pumpHeadAtReference >= input.pumpShutoffHead) {
    errors.push({ field: 'pumpHeadAtReference', code: 'PUMP_CURVE_NOT_DESCENDING', message: '二次泵曲线要求参考点扬程低于关死扬程' });
  }
  if (Number.isFinite(input.systemHeadAtReference) && Number.isFinite(input.staticHead) &&
    input.systemHeadAtReference <= input.staticHead) {
    errors.push({ field: 'systemHeadAtReference', code: 'SYSTEM_CURVE_NOT_RISING', message: '二次系统曲线要求参考点扬程高于静扬程' });
  }
  if (Number.isFinite(input.pumpShutoffHead) && Number.isFinite(input.staticHead) &&
    input.pumpShutoffHead <= input.staticHead) {
    errors.push({ field: 'staticHead', code: 'NO_POSITIVE_OPERATING_POINT', message: '泵关死扬程不高于系统静扬程，不存在正流量交点' });
  }
  return { valid: errors.length === 0, errors };
}

export function calculate(input: PumpSystemCurveInput): CalcResult<PumpSystemCurveInput, PumpSystemCurveOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }
  const referenceFlowSquared = input.referenceFlow * input.referenceFlow;
  const pumpCoefficient = (input.pumpShutoffHead - input.pumpHeadAtReference) / referenceFlowSquared;
  const systemCoefficient = (input.systemHeadAtReference - input.staticHead) / referenceFlowSquared;
  const operatingFlow = Math.sqrt((input.pumpShutoffHead - input.staticHead) /
    (pumpCoefficient + systemCoefficient));
  const operatingHead = input.pumpShutoffHead - pumpCoefficient * operatingFlow * operatingFlow;
  const hydraulicPower = input.density * GRAVITY * (operatingFlow / 3600) * operatingHead / 1000;
  const shaftPower = hydraulicPower / (input.efficiency / 100);
  const flowRatio = operatingFlow / input.referenceFlow;
  const staticHeadFraction = operatingHead === 0 ? 0 : input.staticHead / operatingHead;

  return {
    toolId: 'pump-system-curve',
    title: '泵系统曲线交点',
    inputs: input,
    normalizedInputs: [
      { key: 'pumpShutoffHead', value: `${formatValue(input.pumpShutoffHead, 3)} m` },
      { key: 'referenceFlow', value: `${formatValue(input.referenceFlow, 3)} m3/h` },
      { key: 'pumpHeadAtReference', value: `${formatValue(input.pumpHeadAtReference, 3)} m` },
      { key: 'staticHead', value: `${formatValue(input.staticHead, 3)} m` },
      { key: 'systemHeadAtReference', value: `${formatValue(input.systemHeadAtReference, 3)} m` }
    ],
    assumptions: [
      '泵曲线近似为 H_p=H_0-aQ^2，系统曲线近似为 H_s=H_static+kQ^2。',
      '两个参考扬程都对应同一个参考流量，流量单位为 m3/h。',
      '效率视为交点处用户给定常数，不推断 BEP 或厂家功率曲线。',
      `sourceStatus=${PUMP_SYSTEM_CURVE_SOURCE_STATUS}`
    ],
    formulaTrace: [
      `a=(H0-Hp_ref)/Qref^2=${formatValue(pumpCoefficient, 8)} h2/m5`,
      `k=(Hsys_ref-Hstatic)/Qref^2=${formatValue(systemCoefficient, 8)} h2/m5`,
      `Qop=sqrt((H0-Hstatic)/(a+k))=${formatValue(operatingFlow, 4)} m3/h`,
      `Hop=H0-a*Qop^2=${formatValue(operatingHead, 4)} m`,
      `P_h=rho*g*(Qop/3600)*Hop=${formatValue(hydraulicPower, 4)} kW`,
      `P_shaft=P_h/eta=${formatValue(shaftPower, 4)} kW`
    ],
    outputs: {
      pumpCoefficient,
      systemCoefficient,
      operatingFlow,
      operatingHead,
      hydraulicPower,
      shaftPower,
      flowRatio,
      staticHeadFraction,
      sourceStatus: PUMP_SYSTEM_CURVE_SOURCE_STATUS
    },
    warnings: buildWarnings(input, flowRatio, staticHeadFraction),
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<PumpSystemCurveInput, PumpSystemCurveOutput>): FormattedResult {
  return {
    primary: { label: '估算运行流量', value: formatValue(result.outputs.operatingFlow, 3), unit: 'm3/h', statusText: '二次曲线交点' },
    secondary: [
      { label: '运行扬程', value: formatValue(result.outputs.operatingHead, 3), unit: 'm' },
      { label: '水力功率', value: formatValue(result.outputs.hydraulicPower, 3), unit: 'kW' },
      { label: '轴功率', value: formatValue(result.outputs.shaftPower, 3), unit: 'kW' },
      { label: '交点/参考流量比', value: formatValue(result.outputs.flowRatio, 3), unit: '' },
      { label: '静扬程占比', value: formatValue(result.outputs.staticHeadFraction * 100, 2), unit: '%' },
      { label: '泵曲线系数 a', value: formatValue(result.outputs.pumpCoefficient, 8), unit: 'h2/m5' }
    ],
    trace: result.formulaTrace,
    source: `${PUMP_SYSTEM_CURVE_SOURCE}; status=${result.outputs.sourceStatus}`
  };
}

export function formatInputSummary(input: PumpSystemCurveInput): string {
  return `H0=${formatValue(input.pumpShutoffHead, 1)} m, Qref=${formatValue(input.referenceFlow, 1)} m3/h, Hp/Hsys=${formatValue(input.pumpHeadAtReference, 1)}/${formatValue(input.systemHeadAtReference, 1)} m`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) return '--';
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? (fixed.replace(/0+$/, '').replace(/\.$/, '') || '0') : fixed;
}

function buildWarnings(input: PumpSystemCurveInput, flowRatio: number, staticHeadFraction: number): CalcWarning[] {
  const warnings: CalcWarning[] = [{
    level: 'warning', code: 'QUADRATIC_SCREENING_ONLY',
    message: '二次曲线仅用于初步交点筛查，不替代厂家完整 H-Q/效率/NPSHr 曲线和现场系统测试。'
  }];
  if (flowRatio < 0.5 || flowRatio > 1.2) {
    warnings.push({ level: 'warning', code: 'OPERATING_POINT_FAR_FROM_REFERENCE', message: '交点流量远离输入参考流量，二次外推误差可能较大。' });
  }
  if (staticHeadFraction > 0.8) {
    warnings.push({ level: 'warning', code: 'HIGH_STATIC_HEAD_FRACTION', message: '静扬程占运行扬程超过 80%，调速或曲线变化可能使交点对关死扬程非常敏感。' });
  }
  if (input.efficiency < 60) {
    warnings.push({ level: 'warning', code: 'LOW_ASSUMED_EFFICIENCY', message: '输入效率低于 60%，请核对交点处厂家效率或实测 wire-to-water 数据。' });
  }
  return warnings;
}

function validatePositive(value: number, field: string, message: string, errors: ValidationIssue[]): void {
  if (!Number.isFinite(value) || value <= 0) errors.push({ field, code: 'INVALID_POSITIVE_NUMBER', message });
}

function validateRange(value: number, min: number, max: number, field: string, message: string, errors: ValidationIssue[]): void {
  if (!Number.isFinite(value) || value < min || value > max) errors.push({ field, code: 'VALUE_OUT_OF_RANGE', message });
}
