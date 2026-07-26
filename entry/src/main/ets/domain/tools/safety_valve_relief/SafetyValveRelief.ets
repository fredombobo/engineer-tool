import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  FormattedSecondaryResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  DEFAULT_BACK_PRESSURE_FACTOR,
  DEFAULT_COMBINATION_FACTOR,
  DEFAULT_COMPRESSIBILITY,
  DEFAULT_ENVIRONMENTAL_FACTOR,
  DEFAULT_GAS_KD,
  DEFAULT_HEAT_CAPACITY_RATIO,
  DEFAULT_LIQUID_KD,
  DEFAULT_VISCOSITY_FACTOR,
  getReliefModePresets,
  SAFETY_VALVE_RELIEF_SOURCE,
  SAFETY_VALVE_RELIEF_SOURCE_STATUS
} from './SafetyValveReliefData';
import {
  ReliefMode,
  ReliefModePreset,
  SafetyValveReliefInput,
  SafetyValveReliefOutput
} from './SafetyValveReliefTypes';

interface BranchResult {
  area: number;
  gasCoefficient: number;
  fireHeatInput: number;
  fireMassFlow: number;
  deltaP: number;
  specificGravity: number;
  criticalPressureRatio: number;
  actualPressureRatio: number;
  isCriticalFlow: boolean;
  reliefDescription: string;
  trace: string[];
}

export function defaultInput(): SafetyValveReliefInput {
  return {
    mode: 'gas',
    massFlow: 500,
    molecularWeight: 29,
    temperature: 323,
    compressibility: 1,
    heatCapacityRatio: 1.4,
    upstreamPressure: 1000,
    liquidFlowRate: 10,
    liquidDensity: 1000,
    downstreamPressure: 200,
    wettedArea: 50,
    environmentalFactor: 1,
    latentHeat: 2257,
    dischargeCoefficient: DEFAULT_GAS_KD,
    backPressureFactor: DEFAULT_BACK_PRESSURE_FACTOR,
    combinationFactor: DEFAULT_COMBINATION_FACTOR,
    viscosityFactor: DEFAULT_VISCOSITY_FACTOR
  };
}

export function getModePresets(): ReliefModePreset[] {
  return getReliefModePresets();
}

export function validate(input: SafetyValveReliefInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  if (!isSupportedMode(input.mode)) {
    errors.push({ field: 'mode', code: 'INVALID_MODE', message: '请选择气体、液体或火灾泄放工况' });
  }

  if (input.mode === 'gas') {
    validatePositive(input.massFlow, 'massFlow', '气体泄放质量流量 W 应大于 0 kg/h', errors);
    validatePositive(input.molecularWeight, 'molecularWeight', '分子量 M 应大于 0 g/mol', errors);
    validatePositive(input.temperature, 'temperature', '泄放温度 T 应大于 0 K', errors);
    validatePositive(input.upstreamPressure, 'upstreamPressure', '上游泄放绝压 P1 应大于 0 kPa(abs)', errors);
    validateGasPressureBasis(input, errors);
    validateCommonGasFields(input, errors);
  } else if (input.mode === 'liquid') {
    validatePositive(input.liquidFlowRate, 'liquidFlowRate', '液体体积泄放量 Q 应大于 0 m3/h', errors);
    validatePositive(input.liquidDensity, 'liquidDensity', '液体密度 rho 应大于 0 kg/m3', errors);
    validatePositive(input.upstreamPressure, 'upstreamPressure', '上游泄放绝压 P1 应大于 0 kPa(abs)', errors);
    if (input.downstreamPressure === undefined || !Number.isFinite(input.downstreamPressure) || input.downstreamPressure < 0) {
      errors.push({ field: 'downstreamPressure', code: 'INVALID_DOWNSTREAM_PRESSURE', message: '下游背压 P2 应大于或等于 0 kPa(abs)' });
    }
    if (Number.isFinite(input.upstreamPressure) && Number.isFinite(input.downstreamPressure) && (input.downstreamPressure as number) >= (input.upstreamPressure as number)) {
      errors.push({ field: 'downstreamPressure', code: 'DOWNSTREAM_NOT_LOWER', message: '液体工况需要 P1 大于 P2' });
    }
    validateCoefficient(input.dischargeCoefficient, 'dischargeCoefficient', DEFAULT_LIQUID_KD, errors);
    validateCoefficient(input.viscosityFactor, 'viscosityFactor', DEFAULT_VISCOSITY_FACTOR, errors);
    validateCoefficient(input.combinationFactor, 'combinationFactor', DEFAULT_COMBINATION_FACTOR, errors);
  } else if (input.mode === 'fire') {
    validatePositive(input.wettedArea, 'wettedArea', '受火湿润面积 Aw 应大于 0 m2', errors);
    validatePositive(input.latentHeat, 'latentHeat', '汽化潜热 L 应大于 0 kJ/kg', errors);
    validatePositive(input.molecularWeight, 'molecularWeight', '分子量 M 应大于 0 g/mol', errors);
    validatePositive(input.temperature, 'temperature', '泄放温度 T 应大于 0 K', errors);
    validatePositive(input.upstreamPressure, 'upstreamPressure', '上游泄放绝压 P1 应大于 0 kPa(abs)', errors);
    validateGasPressureBasis(input, errors);
    if (input.environmentalFactor === undefined || !Number.isFinite(input.environmentalFactor) || input.environmentalFactor <= 0 || input.environmentalFactor > 1) {
      errors.push({ field: 'environmentalFactor', code: 'INVALID_ENVIRONMENT_FACTOR', message: '环境系数 F 应位于 (0, 1] 区间' });
    }
    validateCommonGasFields(input, errors);
  }

  return { valid: errors.length === 0, errors };
}

export function calculate(input: SafetyValveReliefInput): CalcResult<SafetyValveReliefInput, SafetyValveReliefOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const branch = input.mode === 'gas' ? calculateGas(input) :
    input.mode === 'liquid' ? calculateLiquid(input) : calculateFire(input);
  const warnings = buildWarnings(input);
  const modeLabel = modeName(input.mode);

  return {
    toolId: 'safety-valve-relief',
    title: '安全阀泄放面积',
    inputs: input,
    normalizedInputs: [
      { key: 'mode', value: modeLabel },
      { key: 'area', value: `${formatValue(branch.area, 3)} mm2` },
      { key: 'upstreamPressure', value: `${formatValue(input.upstreamPressure || 0, 3)} kPa(abs)` },
      { key: 'dischargeCoefficient', value: `${formatValue(dischargeCoefficientFor(input), 4)}` },
      { key: 'backPressureFactor', value: `${formatValue(backPressureFactorFor(input), 4)}` },
      { key: 'combinationFactor', value: `${formatValue(combinationFactorFor(input), 4)}` },
      { key: 'viscosityFactor', value: `${formatValue(viscosityFactorFor(input), 4)}` }
    ],
    assumptions: [
      '按 API 520 Part I 第10版 / API 521 第7版参考公式做初步泄放面积估算。',
      '所有压力输入均为绝压；安全阀正式选型必须按完整标准、工况场景和厂家样本复核。',
      '液体路径显式应用 Kw/Kc，但未自行推导黏度修正，也未覆盖两相流、闪蒸和反应失控泄放。',
      '火灾路径使用有适当排液设施的热输入近似，未覆盖所有API 521火灾暴露情形。',
      `sourceStatus=${SAFETY_VALVE_RELIEF_SOURCE_STATUS}`
    ],
    formulaTrace: branch.trace,
    outputs: {
      area: branch.area,
      reliefDescription: branch.reliefDescription,
      gasCoefficient: branch.gasCoefficient,
      fireHeatInput: branch.fireHeatInput,
      fireMassFlow: branch.fireMassFlow,
      deltaP: branch.deltaP,
      specificGravity: branch.specificGravity,
      criticalPressureRatio: branch.criticalPressureRatio,
      actualPressureRatio: branch.actualPressureRatio,
      isCriticalFlow: branch.isCriticalFlow,
      combinationFactor: combinationFactorFor(input),
      viscosityFactor: viscosityFactorFor(input),
      modeLabel,
      sourceStatus: SAFETY_VALVE_RELIEF_SOURCE_STATUS
    },
    warnings,
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<SafetyValveReliefInput, SafetyValveReliefOutput>): FormattedResult {
  const output = result.outputs;
  const secondary: FormattedSecondaryResult[] = [
    { label: '泄放工况', value: output.modeLabel, unit: '' },
    { label: '工况说明', value: output.reliefDescription, unit: '' },
    { label: '气体特性系数 C', value: output.gasCoefficient > 0 ? formatValue(output.gasCoefficient, 5) : '--', unit: '' },
    { label: '压差 dP', value: output.deltaP > 0 ? formatValue(output.deltaP, 3) : '--', unit: 'kPa' }
  ];
  if (output.fireHeatInput > 0) {
    secondary.push({ label: '火灾热输入', value: formatValue(output.fireHeatInput, 0), unit: 'kW' });
  }
  if (output.fireMassFlow > 0) {
    secondary.push({ label: '火灾泄放量', value: formatValue(output.fireMassFlow, 1), unit: 'kg/h' });
  }
  if (output.specificGravity > 0) {
    secondary.push({ label: '相对密度 SG', value: formatValue(output.specificGravity, 4), unit: '' });
  }
  if (result.inputs.mode !== 'liquid') {
    secondary.push({ label: '实际背压比 P2/P1', value: formatValue(output.actualPressureRatio, 4), unit: '' });
    secondary.push({ label: '临界背压比', value: formatValue(output.criticalPressureRatio, 4), unit: '' });
  }
  secondary.push({ label: '组合修正 Kc', value: formatValue(output.combinationFactor, 4), unit: '' });
  if (result.inputs.mode === 'liquid') {
    secondary.push({ label: '黏度修正 Kw', value: formatValue(output.viscosityFactor, 4), unit: '' });
  }

  return {
    primary: {
      label: '最小泄放面积',
      value: formatValue(output.area, 1),
      unit: 'mm2',
      statusText: '需专业复核'
    },
    secondary,
    trace: result.formulaTrace,
    source: `${SAFETY_VALVE_RELIEF_SOURCE}; status=${output.sourceStatus}`
  };
}

export function formatInputSummary(input: SafetyValveReliefInput): string {
  if (input.mode === 'liquid') {
    return `液体, Q=${formatValue(input.liquidFlowRate || 0, 2)} m3/h, P1=${formatValue(input.upstreamPressure || 0, 1)} kPa(abs), P2=${formatValue(input.downstreamPressure || 0, 1)} kPa(abs)`;
  }
  if (input.mode === 'fire') {
    return `火灾, Aw=${formatValue(input.wettedArea || 0, 2)} m2, L=${formatValue(input.latentHeat || 0, 1)} kJ/kg, P1=${formatValue(input.upstreamPressure || 0, 1)} kPa(abs)`;
  }
  return `气体, W=${formatValue(input.massFlow || 0, 1)} kg/h, M=${formatValue(input.molecularWeight || 0, 2)} g/mol, P1=${formatValue(input.upstreamPressure || 0, 1)} kPa(abs)`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? (fixed.replace(/0+$/, '').replace(/\.$/, '') || '0') : fixed;
}

function calculateGas(input: SafetyValveReliefInput): BranchResult {
  const massFlow = input.massFlow as number;
  const molecularWeight = input.molecularWeight as number;
  const temperature = input.temperature as number;
  const compressibility = compressibilityFor(input);
  const heatCapacityRatio = heatCapacityRatioFor(input);
  const upstreamPressure = input.upstreamPressure as number;
  const dischargeCoefficient = dischargeCoefficientFor(input);
  const backPressureFactor = backPressureFactorFor(input);
  const combinationFactor = combinationFactorFor(input);
  const gasCoefficient = gasCriticalFlowCoefficient(heatCapacityRatio);
  const area = massFlow * Math.sqrt(temperature * compressibility / molecularWeight) /
    (gasCoefficient * dischargeCoefficient * upstreamPressure * backPressureFactor * combinationFactor);
  const criticalPressureRatio = gasCriticalBackPressureRatio(heatCapacityRatio);
  const actualPressureRatio = (input.downstreamPressure as number) / upstreamPressure;

  return {
    area,
    gasCoefficient,
    fireHeatInput: 0,
    fireMassFlow: 0,
    deltaP: 0,
    specificGravity: 0,
    criticalPressureRatio,
    actualPressureRatio,
    isCriticalFlow: true,
    reliefDescription: `气体泄放: W=${formatValue(massFlow, 1)} kg/h, M=${formatValue(molecularWeight, 3)} g/mol, T=${formatValue(temperature, 2)} K, P1=${formatValue(upstreamPressure, 2)} kPa(abs)`,
    trace: [
      `C=0.03948*sqrt(k*(2/(k+1))^((k+1)/(k-1)))，k=${formatValue(heatCapacityRatio, 4)}，C=${formatValue(gasCoefficient, 5)}`,
      `P2/P1=${formatValue(actualPressureRatio, 4)} <= (2/(k+1))^(k/(k-1))=${formatValue(criticalPressureRatio, 4)}，临界流公式适用。`,
      `A=W*sqrt(T*Z/M)/(C*Kd*P1*Kb*Kc)=${formatValue(massFlow, 3)}*sqrt(${formatValue(temperature, 3)}*${formatValue(compressibility, 4)}/${formatValue(molecularWeight, 4)})/(${formatValue(gasCoefficient, 5)}*${formatValue(dischargeCoefficient, 4)}*${formatValue(upstreamPressure, 3)}*${formatValue(backPressureFactor, 4)}*${formatValue(combinationFactor, 4)})=${formatValue(area, 3)} mm2`
    ]
  };
}

function calculateLiquid(input: SafetyValveReliefInput): BranchResult {
  const flowRate = input.liquidFlowRate as number;
  const density = input.liquidDensity as number;
  const p1 = input.upstreamPressure as number;
  const p2 = input.downstreamPressure as number;
  const dischargeCoefficient = dischargeCoefficientFor(input);
  const viscosityFactor = viscosityFactorFor(input);
  const combinationFactor = combinationFactorFor(input);
  const specificGravity = density / 1000;
  const deltaP = p1 - p2;
  const area = 196.3 * flowRate * Math.sqrt(specificGravity / deltaP) /
    (dischargeCoefficient * viscosityFactor * combinationFactor);

  return {
    area,
    gasCoefficient: 0,
    fireHeatInput: 0,
    fireMassFlow: 0,
    deltaP,
    specificGravity,
    criticalPressureRatio: 0,
    actualPressureRatio: 0,
    isCriticalFlow: false,
    reliefDescription: `液体泄放: Q=${formatValue(flowRate, 3)} m3/h, rho=${formatValue(density, 2)} kg/m3, dP=${formatValue(deltaP, 2)} kPa`,
    trace: [
      `SG=rho/1000=${formatValue(density, 3)}/1000=${formatValue(specificGravity, 4)}`,
      `dP=P1-P2=${formatValue(p1, 3)}-${formatValue(p2, 3)}=${formatValue(deltaP, 3)} kPa`,
      `A=196.3*Q*sqrt(SG/dP)/(Kd*Kw*Kc)=196.3*${formatValue(flowRate, 3)}*sqrt(${formatValue(specificGravity, 4)}/${formatValue(deltaP, 3)})/(${formatValue(dischargeCoefficient, 4)}*${formatValue(viscosityFactor, 4)}*${formatValue(combinationFactor, 4)})=${formatValue(area, 3)} mm2`
    ]
  };
}

function calculateFire(input: SafetyValveReliefInput): BranchResult {
  const wettedArea = input.wettedArea as number;
  const environmentalFactor = input.environmentalFactor as number;
  const latentHeat = input.latentHeat as number;
  const molecularWeight = input.molecularWeight as number;
  const temperature = input.temperature as number;
  const compressibility = compressibilityFor(input);
  const heatCapacityRatio = heatCapacityRatioFor(input);
  const upstreamPressure = input.upstreamPressure as number;
  const dischargeCoefficient = dischargeCoefficientFor(input);
  const backPressureFactor = backPressureFactorFor(input);
  const combinationFactor = combinationFactorFor(input);
  const fireHeatInput = 43.2 * environmentalFactor * Math.pow(wettedArea, 0.82);
  const fireMassFlow = fireHeatInput * 3600 / latentHeat;
  const gasCoefficient = gasCriticalFlowCoefficient(heatCapacityRatio);
  const area = fireMassFlow * Math.sqrt(temperature * compressibility / molecularWeight) /
    (gasCoefficient * dischargeCoefficient * upstreamPressure * backPressureFactor * combinationFactor);
  const criticalPressureRatio = gasCriticalBackPressureRatio(heatCapacityRatio);
  const actualPressureRatio = (input.downstreamPressure as number) / upstreamPressure;

  return {
    area,
    gasCoefficient,
    fireHeatInput,
    fireMassFlow,
    deltaP: 0,
    specificGravity: 0,
    criticalPressureRatio,
    actualPressureRatio,
    isCriticalFlow: true,
    reliefDescription: `火灾工况: Aw=${formatValue(wettedArea, 2)} m2, F=${formatValue(environmentalFactor, 3)}, Q_fire=${formatValue(fireHeatInput, 0)} kW, W_fire=${formatValue(fireMassFlow, 1)} kg/h`,
    trace: [
      `Q_fire=43.2*F*Aw^0.82=43.2*${formatValue(environmentalFactor, 4)}*${formatValue(wettedArea, 4)}^0.82=${formatValue(fireHeatInput, 3)} kW`,
      `W_fire=Q_fire*3600/L=${formatValue(fireHeatInput, 3)}*3600/${formatValue(latentHeat, 3)}=${formatValue(fireMassFlow, 3)} kg/h`,
      `C=0.03948*sqrt(k*(2/(k+1))^((k+1)/(k-1)))，k=${formatValue(heatCapacityRatio, 4)}，C=${formatValue(gasCoefficient, 5)}`,
      `P2/P1=${formatValue(actualPressureRatio, 4)} <= critical=${formatValue(criticalPressureRatio, 4)}，临界流公式适用。`,
      `A=W_fire*sqrt(T*Z/M)/(C*Kd*P1*Kb*Kc)=${formatValue(fireMassFlow, 3)}*sqrt(${formatValue(temperature, 3)}*${formatValue(compressibility, 4)}/${formatValue(molecularWeight, 4)})/(${formatValue(gasCoefficient, 5)}*${formatValue(dischargeCoefficient, 4)}*${formatValue(upstreamPressure, 3)}*${formatValue(backPressureFactor, 4)}*${formatValue(combinationFactor, 4)})=${formatValue(area, 3)} mm2`
    ]
  };
}

function gasCriticalFlowCoefficient(heatCapacityRatio: number): number {
  const ratio = 2 / (heatCapacityRatio + 1);
  const exponent = (heatCapacityRatio + 1) / (heatCapacityRatio - 1);
  return 0.03948 * Math.sqrt(heatCapacityRatio * Math.pow(ratio, exponent));
}

function gasCriticalBackPressureRatio(heatCapacityRatio: number): number {
  return Math.pow(2 / (heatCapacityRatio + 1), heatCapacityRatio / (heatCapacityRatio - 1));
}

function buildWarnings(input: SafetyValveReliefInput): CalcWarning[] {
  const warnings: CalcWarning[] = [
    {
      level: 'danger',
      code: 'CERTIFIED_PSV_DESIGN_REQUIRED',
      message: '安全阀泄放面积只可作为初步估算；正式选型必须由具备资质的专业人员按API 520/API 521、当地法规、完整泄放场景和厂家样本复核。'
    }
  ];
  if (input.mode === 'liquid') {
    warnings.push({
      level: 'warning',
      code: 'LIQUID_CORRECTIONS_NOT_MODELED',
      message: '液体路径应用输入的 Kw/Kc，但未自行推导黏度修正，也未覆盖闪蒸、两相流和反应失控泄放，不能直接用于最终定径。'
    });
  }
  if (combinationFactorFor(input) === 1) {
    warnings.push({
      level: 'info',
      code: 'COMBINATION_FACTOR_BASIS',
      message: 'Kc=1 表示未采用爆破片-安全阀组合修正；若存在组合装置，必须使用经认证的组合容量系数。'
    });
  }
  if (input.mode === 'liquid' && viscosityFactorFor(input) === 1) {
    warnings.push({
      level: 'warning',
      code: 'VISCOSITY_FACTOR_BASIS',
      message: 'Kw=1 表示未折减黏性影响；非低黏度液体必须按 API 520 迭代求 Kw。'
    });
  }
  if (input.mode === 'fire') {
    warnings.push({
      level: 'warning',
      code: 'FIRE_SCENARIO_PRELIMINARY',
      message: '火灾工况采用简化热输入公式，未覆盖全部暴露面积、保温、排液、消防和压力积聚情形。'
    });
  }
  if (backPressureFactorFor(input) < 0.95) {
    warnings.push({
      level: 'warning',
      code: 'BACK_PRESSURE_CORRECTION',
      message: `Kb=${formatValue(backPressureFactorFor(input), 3)} 已降低有效泄放能力；背压、排放管和阀型需要专项复核。`
    });
  }
  return warnings;
}

function validateCommonGasFields(input: SafetyValveReliefInput, errors: ValidationIssue[]): void {
  if (input.compressibility !== undefined && (!Number.isFinite(input.compressibility) || input.compressibility <= 0)) {
    errors.push({ field: 'compressibility', code: 'INVALID_COMPRESSIBILITY', message: '压缩因子 Z 应大于 0' });
  }
  if (input.heatCapacityRatio !== undefined && (!Number.isFinite(input.heatCapacityRatio) || input.heatCapacityRatio <= 1 || input.heatCapacityRatio > 2)) {
    errors.push({ field: 'heatCapacityRatio', code: 'INVALID_HEAT_CAPACITY_RATIO', message: '气体比热比 k 应位于 (1, 2] 区间' });
  }
  validateCoefficient(input.dischargeCoefficient, 'dischargeCoefficient', DEFAULT_GAS_KD, errors);
  validateCoefficient(input.backPressureFactor, 'backPressureFactor', DEFAULT_BACK_PRESSURE_FACTOR, errors);
  validateCoefficient(input.combinationFactor, 'combinationFactor', DEFAULT_COMBINATION_FACTOR, errors);
}

function validateGasPressureBasis(input: SafetyValveReliefInput, errors: ValidationIssue[]): void {
  if (input.downstreamPressure === undefined || !Number.isFinite(input.downstreamPressure) || input.downstreamPressure < 0) {
    errors.push({ field: 'downstreamPressure', code: 'INVALID_DOWNSTREAM_PRESSURE', message: '气体/火灾下游绝压 P2 应大于或等于 0 kPa(abs)' });
    return;
  }
  if (Number.isFinite(input.upstreamPressure) && (input.downstreamPressure as number) >= (input.upstreamPressure as number)) {
    errors.push({ field: 'downstreamPressure', code: 'DOWNSTREAM_NOT_LOWER', message: '泄放上游绝压 P1 必须大于下游绝压 P2' });
    return;
  }
  const k = heatCapacityRatioFor(input);
  if (Number.isFinite(k) && k > 1 && k <= 2 && Number.isFinite(input.upstreamPressure) && (input.upstreamPressure as number) > 0) {
    const actualRatio = (input.downstreamPressure as number) / (input.upstreamPressure as number);
    const criticalRatio = gasCriticalBackPressureRatio(k);
    if (actualRatio > criticalRatio + 1e-12) {
      errors.push({ field: 'downstreamPressure', code: 'NONCRITICAL_GAS_UNSUPPORTED', message: '当前 P2/P1 高于临界背压比；本工具未实现亚临界气体泄放公式，不能套用临界流面积' });
    }
  }
}

function validateCoefficient(value: number | undefined, field: string, defaultValue: number, errors: ValidationIssue[]): void {
  const actual = value === undefined ? defaultValue : value;
  if (!Number.isFinite(actual) || actual <= 0 || actual > 1) {
    errors.push({ field, code: 'INVALID_COEFFICIENT', message: `${field} 应位于 (0, 1] 区间` });
  }
}

function dischargeCoefficientFor(input: SafetyValveReliefInput): number {
  if (input.dischargeCoefficient !== undefined && Number.isFinite(input.dischargeCoefficient)) {
    return input.dischargeCoefficient;
  }
  return input.mode === 'liquid' ? DEFAULT_LIQUID_KD : DEFAULT_GAS_KD;
}

function backPressureFactorFor(input: SafetyValveReliefInput): number {
  if (input.backPressureFactor !== undefined && Number.isFinite(input.backPressureFactor)) {
    return input.backPressureFactor;
  }
  return DEFAULT_BACK_PRESSURE_FACTOR;
}

function combinationFactorFor(input: SafetyValveReliefInput): number {
  return input.combinationFactor !== undefined && Number.isFinite(input.combinationFactor) ? input.combinationFactor : DEFAULT_COMBINATION_FACTOR;
}

function viscosityFactorFor(input: SafetyValveReliefInput): number {
  return input.viscosityFactor !== undefined && Number.isFinite(input.viscosityFactor) ? input.viscosityFactor : DEFAULT_VISCOSITY_FACTOR;
}

function compressibilityFor(input: SafetyValveReliefInput): number {
  return input.compressibility !== undefined && Number.isFinite(input.compressibility) ? input.compressibility : DEFAULT_COMPRESSIBILITY;
}

function heatCapacityRatioFor(input: SafetyValveReliefInput): number {
  return input.heatCapacityRatio !== undefined && Number.isFinite(input.heatCapacityRatio) ? input.heatCapacityRatio : DEFAULT_HEAT_CAPACITY_RATIO;
}

function modeName(mode: ReliefMode): string {
  if (mode === 'gas') {
    return '气体/蒸汽';
  }
  if (mode === 'liquid') {
    return '液体';
  }
  return '火灾工况';
}

function isSupportedMode(mode: ReliefMode): boolean {
  return mode === 'gas' || mode === 'liquid' || mode === 'fire';
}

function validatePositive(value: number | undefined, field: string, message: string, errors: ValidationIssue[]): void {
  if (value === undefined || !Number.isFinite(value) || value <= 0) {
    errors.push({ field, code: 'INVALID_POSITIVE_NUMBER', message });
  }
}
