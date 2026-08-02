import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  FormattedSecondaryResult,
  NormalizedInput,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  buildGasMixture,
  gasProperty as sharedGasProperty
} from '../../shared/gas_condition/GasCondition';
import {
  GasReducerDirection,
  GasReducerCrossCheckResult,
  GasReducerCrossCheckStatus,
  GasReducerGasId,
  GasReducerGasProperty,
  GasReducerGeometry,
  GasReducerInput,
  GasReducerMixtureProperty,
  GasReducerOutput,
  GasReducerStageInput,
  GasReducerStageOutput
} from './GasReducerPressureDropTypes';

const R_KPA = 8.314462618;
const UNIVERSAL_GAS_CONSTANT_J_PER_MOL_K = 8.314462618;
const STANDARD_PRESSURE_KPA = 101.325;
const MIN_GEOMETRY_ANGLE_TOLERANCE_DEG = 0.1;
const GEOMETRY_ANGLE_RELATIVE_TOLERANCE = 0.005;

interface InternalModelA {
  deltaP: number;
  kValue: number;
}

interface InternalModelB {
  deltaP: number;
  iterations: number;
  converged: boolean;
  choked: boolean;
  mach: number;
}

export function gasProperty(gas: GasReducerGasId, temperatureC: number, pressureKPaAbs: number): GasReducerGasProperty {
  return sharedGasProperty(gas, temperatureC, pressureKPaAbs);
}

function outsideDiameterForDn(dn: number): number {
  // Keep the frozen WeChat contract: GB selection uses Sch40 internal diameter.
  if (dn === 15) return 15.76;
  if (dn === 20) return 21.16;
  if (dn === 25) return 26.94;
  if (dn === 32) return 35.28;
  if (dn === 40) return 40.94;
  if (dn === 50) return 52.48;
  if (dn === 65) return 65.78;
  if (dn === 80) return 77.92;
  if (dn === 100) return 102.26;
  if (dn === 125) return 126.6;
  if (dn === 150) return 154.08;
  if (dn === 200) return 202.74;
  if (dn === 250) return 254.46;
  if (dn === 300) return 303.28;
  if (dn === 350) return 333.34;
  if (dn === 400) return 381;
  if (dn === 450) return 428.66;
  if (dn === 500) return 477.82;
  if (dn === 600) return 574.64;
  throw new Error(`GB 管径数据缺少 DN${dn}`);
}

export function getReducerGeometry(input: GasReducerStageInput): GasReducerGeometry {
  let inlet = input.inletDiameterMm;
  let outlet = input.outletDiameterMm;
  if (input.mode === 'gb') {
    if (input.inletDn === undefined || input.outletDn === undefined) {
      throw new Error('GB 模式必须选择入口和出口 DN');
    }
    inlet = outsideDiameterForDn(input.inletDn);
    outlet = outsideDiameterForDn(input.outletDn);
  }
  if (inlet === undefined || outlet === undefined || !Number.isFinite(inlet) || !Number.isFinite(outlet) ||
    inlet <= 0 || outlet <= 0 || inlet === outlet) {
    throw new Error('大小头两端直径必须为正且不相等');
  }
  if (input.lengthMm !== undefined && (!Number.isFinite(input.lengthMm) || input.lengthMm <= 0)) {
    throw new Error('大小头长度必须为大于 0 mm 的有限值');
  }
  if (input.halfAngleDeg !== undefined && (!Number.isFinite(input.halfAngleDeg) ||
    input.halfAngleDeg <= 0 || input.halfAngleDeg >= 90)) {
    throw new Error('大小头半锥角必须在 0~90° 之间且为有限值');
  }
  if (input.mode !== 'sudden' && input.lengthMm !== undefined && input.halfAngleDeg !== undefined) {
    const expectedHalfAngle = Math.atan(Math.abs(inlet - outlet) / (2 * input.lengthMm)) * 180 / Math.PI;
    const angleTolerance = Math.max(MIN_GEOMETRY_ANGLE_TOLERANCE_DEG,
      Math.abs(expectedHalfAngle) * GEOMETRY_ANGLE_RELATIVE_TOLERANCE);
    if (Math.abs(input.halfAngleDeg - expectedHalfAngle) > angleTolerance) {
      throw new Error(`大小头长度与半锥角不一致（允许误差 ${angleTolerance}°）`);
    }
  }
  const defaultLength = input.mode === 'sudden' ? 1 : Math.max(50, Math.abs(inlet - outlet) * (input.mode === 'gb' ? 0.75 : 1));
  let length = input.lengthMm === undefined ? defaultLength : input.lengthMm;
  let halfAngle = input.halfAngleDeg === undefined ?
    (input.mode === 'sudden' ? 90 : Math.atan(Math.abs(inlet - outlet) / (2 * length)) * 180 / Math.PI) :
    input.halfAngleDeg;
  if (input.mode !== 'sudden' && input.lengthMm === undefined && input.halfAngleDeg !== undefined) {
    halfAngle = input.halfAngleDeg;
    length = Math.abs(inlet - outlet) / (2 * Math.tan(halfAngle * Math.PI / 180));
    if (!Number.isFinite(length) || length <= 0) {
      throw new Error('大小头半锥角反算长度必须为大于 0 mm 的有限值');
    }
  }
  return {
    inletDiameterMm: inlet,
    outletDiameterMm: outlet,
    lengthMm: length,
    halfAngleDeg: halfAngle,
    mode: input.mode,
    direction: outlet < inlet ? 'reduction' : 'expansion',
    sourceVersion: input.mode === 'gb' ? 'GB/T 12459-2025' : (input.mode === 'cone' ? 'A-actual-cone' : 'B-sudden'),
    sourceNote: input.mode === 'gb' ? 'DN/外径适配 GB/T 17395-2008 Sch40；长度为工程估算，须按制造商图纸复核' : '尺寸由用户输入'
  };
}

export function validate(input: GasReducerInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  if (input.gas !== 'chlorine' && input.gas !== 'hydrogen' && input.gas !== 'oxygen') {
    errors.push({ field: 'gas', code: 'UNSUPPORTED_GAS', message: '请选择氯气、氢气或氧气' });
  }
  if (!Number.isFinite(input.inletPressure) || input.inletPressure < 0) {
    errors.push({ field: 'inletPressure', code: 'INVALID_PRESSURE', message: '入口压力必须为非负有限值' });
  }
  if (input.pressureBand === 'low' && input.pressureUnit !== 'kPag') {
    errors.push({ field: 'pressureUnit', code: 'PRESSURE_BAND_UNIT_MISMATCH', message: '低压区间仅支持 kPag' });
  }
  if (input.pressureBand === 'high' && input.pressureUnit !== 'barg') {
    errors.push({ field: 'pressureUnit', code: 'PRESSURE_BAND_UNIT_MISMATCH', message: '高压区间仅支持 barg' });
  }
  if (input.pressureBand === 'low' && Number.isFinite(input.inletPressure) && input.inletPressure > 50) {
    errors.push({ field: 'inletPressure', code: 'LOW_PRESSURE_LIMIT', message: '低压区间上限为 50 kPag' });
  }
  if (input.pressureBand === 'high') {
    if (input.gas !== 'hydrogen' && input.gas !== 'oxygen') {
      errors.push({ field: 'gas', code: 'HIGH_PRESSURE_GAS', message: '高压 1~16 barg 仅开放氢气和氧气' });
    }
    if (!Number.isFinite(input.inletPressure) || input.inletPressure < 1 || input.inletPressure > 16) {
      errors.push({ field: 'inletPressure', code: 'HIGH_PRESSURE_LIMIT', message: '高压区间为 1~16 barg' });
    }
  }
  if (!Number.isFinite(input.temperatureC) || input.temperatureC < 0 || input.temperatureC > 100) {
    errors.push({ field: 'temperatureC', code: 'TEMPERATURE_RANGE', message: '温度工程估算范围为 0~100 °C' });
  }
  if (!Number.isFinite(input.flow) || input.flow <= 0) {
    errors.push({ field: 'flow', code: 'INVALID_FLOW', message: '流量必须为正有限值' });
  }
  if (input.stages.length < 1 || input.stages.length > 2) {
    errors.push({ field: 'stages', code: 'STAGE_COUNT', message: '仅支持单级或两级' });
  }
  input.stages.forEach((stage: GasReducerStageInput, index: number) => {
    try {
      const geometry = getReducerGeometry(stage);
      if (input.direction === 'expansion' && geometry.direction !== 'expansion') {
        errors.push({ field: `stages[${index}]`, code: 'EXPANSION_DIRECTION', message: '突扩出口直径必须大于入口直径' });
      }
      if (input.direction === 'reduction' && geometry.direction !== 'reduction') {
        errors.push({ field: `stages[${index}]`, code: 'REDUCTION_DIRECTION', message: '缩径出口直径必须小于入口直径' });
      }
    } catch (error) {
      errors.push({ field: `stages[${index}]`, code: 'INVALID_GEOMETRY', message: `${error}` });
    }
  });
  if ((input.humidityMode === 'saturated-rh' || input.humidityMode === 'both') &&
    (input.relativeHumidity === undefined || !Number.isFinite(input.relativeHumidity) ||
      input.relativeHumidity < 0 || input.relativeHumidity > 1)) {
    errors.push({ field: 'relativeHumidity', code: 'RELATIVE_HUMIDITY', message: '相对湿度必须为 0~1' });
  }
  if ((input.humidityMode === 'extra-steam' || input.humidityMode === 'both') &&
    (input.extraSteamKgH === undefined || !Number.isFinite(input.extraSteamKgH) || input.extraSteamKgH < 0)) {
    errors.push({ field: 'extraSteamKgH', code: 'EXTRA_STEAM', message: '额外蒸汽流量必须为非负有限值' });
  }
  return { valid: errors.length === 0, errors };
}

function area(diameterMm: number): number {
  return Math.PI * Math.pow(diameterMm / 1000, 2) / 4;
}

export function absolutePressure(input: GasReducerInput): number {
  const atmospheric = input.localAtmosphericPressureKPa === undefined ? STANDARD_PRESSURE_KPA : input.localAtmosphericPressureKPa;
  if (!Number.isFinite(atmospheric) || atmospheric <= 0) {
    throw new Error('当地大气压必须为正有限值');
  }
  return input.pressureUnit === 'barg' ? input.inletPressure * 100 + atmospheric : input.inletPressure + atmospheric;
}

function dryMassFlowKgH(input: GasReducerInput, dryProperty: GasReducerGasProperty): number {
  if (input.flowBasis === 'mass-kg-h') {
    return input.flow;
  }
  if (input.flowBasis === 'Nm3h-dry') {
    const standardTemperatureK = (input.standardTemperatureC === undefined ? 0 : input.standardTemperatureC) + 273.15;
    return input.flow * STANDARD_PRESSURE_KPA * dryProperty.molarMassKgPerMol * 1000 /
      (R_KPA * standardTemperatureK);
  }
  return input.flow * dryProperty.density;
}

function mixtureForFlow(input: GasReducerInput, pressureKPaAbs: number): GasReducerMixtureProperty {
  const dry = sharedGasProperty(input.gas, input.temperatureC, pressureKPaAbs);
  const dryMass = dryMassFlowKgH(input, dry);
  return buildGasMixture({
    gasId: input.gas,
    temperatureC: input.temperatureC,
    pressureKPaAbs,
    dryMassFlowKgH: dryMass,
    humidityMode: input.humidityMode,
    relativeHumidity: input.relativeHumidity,
    extraSteamKgH: input.extraSteamKgH
  });
}

function lossCoefficient(geometry: GasReducerGeometry): number {
  const inletArea = area(geometry.inletDiameterMm);
  const outletArea = area(geometry.outletDiameterMm);
  if (geometry.direction === 'reduction') {
    const beta = outletArea / inletArea;
    const contraction = geometry.mode === 'sudden' ? 0.42 : 0.20 + Math.min(0.55, geometry.halfAngleDeg / 90) * 0.35;
    const lengthFactor = geometry.mode === 'sudden' ? 1 :
      0.55 + Math.min(0.45, geometry.lengthMm / (geometry.inletDiameterMm * 4));
    return Math.max(0.02, contraction * Math.pow(1 - beta, 2) * lengthFactor);
  }
  const beta = inletArea / outletArea;
  const recovery = geometry.mode === 'sudden' ? 1 : 0.4 + Math.min(0.6, geometry.halfAngleDeg / 45);
  return Math.max(0.02, Math.pow(1 - beta, 2) * recovery);
}

function referenceAreaM2(geometry: GasReducerGeometry): number {
  const referenceDiameterMm = geometry.direction === 'reduction' ?
    geometry.outletDiameterMm : geometry.inletDiameterMm;
  return area(referenceDiameterMm);
}

function soundSpeedMps(mixture: GasReducerMixtureProperty): number {
  const temperatureK = mixture.temperatureC + 273.15;
  return Math.sqrt(mixture.gamma * UNIVERSAL_GAS_CONSTANT_J_PER_MOL_K * temperatureK / mixture.molarMass);
}

function densityAtPressure(mixture: GasReducerMixtureProperty, localPressureKPaAbs: number): number {
  return mixture.density * localPressureKPaAbs / mixture.pressureKPaAbs;
}

function maximumSectionMach(
  geometry: GasReducerGeometry,
  mixture: GasReducerMixtureProperty,
  massFlowKgH: number,
  inletPressureKPaAbs: number,
  outletPressureKPaAbs: number
): number {
  const maximumVelocityPressure = geometry.direction === 'reduction' ? outletPressureKPaAbs : inletPressureKPaAbs;
  const localDensity = densityAtPressure(mixture, maximumVelocityPressure);
  if (!Number.isFinite(localDensity) || localDensity <= 0) {
    return Number.POSITIVE_INFINITY;
  }
  const velocity = massFlowKgH / 3600 / localDensity / referenceAreaM2(geometry);
  return velocity / soundSpeedMps(mixture);
}

function sonicPressureKPaAbs(
  geometry: GasReducerGeometry,
  mixture: GasReducerMixtureProperty,
  massFlowKgH: number
): number {
  return massFlowKgH * mixture.pressureKPaAbs /
    (3600 * mixture.density * referenceAreaM2(geometry) * soundSpeedMps(mixture));
}

function chokedModelB(
  inletPressureKPaAbs: number,
  sonicPressure: number,
  iterations: number
): InternalModelB {
  const minimumPositivePressure = Math.max(inletPressureKPaAbs * 1e-9, Number.MIN_VALUE);
  const finiteSonicPressure = Number.isFinite(sonicPressure) && sonicPressure > 0 ?
    sonicPressure : inletPressureKPaAbs;
  const outletPressure = Math.min(inletPressureKPaAbs, Math.max(minimumPositivePressure, finiteSonicPressure));
  return {
    deltaP: inletPressureKPaAbs - outletPressure,
    iterations,
    converged: true,
    choked: true,
    mach: 1
  };
}

function modelA(
  geometry: GasReducerGeometry,
  mixture: GasReducerMixtureProperty,
  massFlowKgH: number,
  inletPressureKPaAbs: number
): InternalModelA {
  const referenceArea = referenceAreaM2(geometry);
  const inletDensity = densityAtPressure(mixture, inletPressureKPaAbs);
  const velocity = massFlowKgH / 3600 / inletDensity / referenceArea;
  const kValue = lossCoefficient(geometry);
  return { deltaP: kValue * inletDensity * Math.pow(velocity, 2) / 2000, kValue };
}

function modelB(
  geometry: GasReducerGeometry,
  mixture: GasReducerMixtureProperty,
  massFlowKgH: number,
  inletPressureKPaAbs: number
): InternalModelB {
  const referenceArea = referenceAreaM2(geometry);
  const soundSpeed = soundSpeedMps(mixture);
  const sonicPressure = sonicPressureKPaAbs(geometry, mixture, massFlowKgH);
  if (!Number.isFinite(sonicPressure) || sonicPressure <= 0 || sonicPressure >= inletPressureKPaAbs) {
    return chokedModelB(inletPressureKPaAbs, sonicPressure, 0);
  }
  const kValue = lossCoefficient(geometry) * (geometry.direction === 'reduction' ? 1.05 : 0.97);
  let outletPressure = inletPressureKPaAbs * 0.99;
  let converged = false;
  let iterations = 0;
  let velocity = 0;
  let mach = 0;
  for (iterations = 1; iterations <= 30; iterations += 1) {
    const meanPressure = (inletPressureKPaAbs + outletPressure) / 2;
    const meanDensity = densityAtPressure(mixture, meanPressure);
    velocity = massFlowKgH / 3600 / meanDensity / referenceArea;
    mach = velocity / soundSpeed;
    const compressibleFactor = 1 + Math.min(0.35, 0.5 * Math.pow(mach, 2));
    const deltaP = kValue * meanDensity * Math.pow(velocity, 2) / 2000 * compressibleFactor;
    const next = inletPressureKPaAbs - deltaP;
    if (!Number.isFinite(next) || next <= 0 ||
      (geometry.direction === 'reduction' && next <= sonicPressure)) {
      return chokedModelB(inletPressureKPaAbs, sonicPressure, iterations);
    }
    if (Math.abs(next - outletPressure) < 1e-6) {
      outletPressure = next;
      converged = true;
      break;
    }
    outletPressure = (outletPressure + next) / 2;
  }
  const deltaP = inletPressureKPaAbs - outletPressure;
  mach = maximumSectionMach(geometry, mixture, massFlowKgH, inletPressureKPaAbs, outletPressure);
  return { deltaP, iterations, converged, choked: false, mach };
}

function calculateStage(
  stage: GasReducerStageInput,
  index: number,
  inletPressure: number,
  mixture: GasReducerMixtureProperty,
  massFlowKgH: number
): GasReducerStageOutput {
  const geometry = getReducerGeometry(stage);
  const aResult = modelA(geometry, mixture, massFlowKgH, inletPressure);
  const bResult = modelB(geometry, mixture, massFlowKgH, inletPressure);
  const inletDensity = densityAtPressure(mixture, inletPressure);
  const inletVelocity = massFlowKgH / 3600 / inletDensity / area(geometry.inletDiameterMm);
  return {
    stage: index + 1,
    inletPressureKPaAbs: inletPressure,
    outletPressureKPaAbs: Math.max(0, inletPressure - bResult.deltaP),
    deltaP: bResult.deltaP,
    geometry,
    velocityInlet: inletVelocity,
    machNumber: bResult.mach,
    modelA: { deltaP: aResult.deltaP, kValue: aResult.kValue },
    modelB: {
      deltaP: bResult.deltaP,
      iterations: bResult.iterations,
      converged: bResult.converged,
      choked: bResult.choked
    }
  };
}

export function calculate(input: GasReducerInput): CalcResult<GasReducerInput, GasReducerOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => `${issue.field}: ${issue.message}`).join('；'));
  }
  const inletPressure = absolutePressure(input);
  const mixture = mixtureForFlow(input, inletPressure);
  const massFlowKgH = mixture.totalMassFlowKgH;
  const stageResults: GasReducerStageOutput[] = [];
  const warnings: CalcWarning[] = [];
  let pressure = inletPressure;
  input.stages.forEach((stage: GasReducerStageInput, index: number) => {
    const result = calculateStage(stage, index, pressure, mixture, massFlowKgH);
    stageResults.push(result);
    pressure = result.outletPressureKPaAbs;
    if (!result.modelB.converged && !result.modelB.choked) {
      warnings.push({ level: 'danger', code: 'MODEL_B_NOT_CONVERGED', message: `第 ${index + 1} 级 Model B 未收敛` });
    }
    if (result.modelB.choked || result.machNumber >= 1) {
      warnings.push({ level: 'danger', code: 'CHOKED_RISK', message: `第 ${index + 1} 级存在阻塞流风险` });
    } else if (result.machNumber >= 0.3) {
      warnings.push({ level: 'warning', code: 'HIGH_MACH', message: `第 ${index + 1} 级马赫数较高，建议复核可压缩性` });
    }
  });
  const totalA = stageResults.reduce((sum: number, stage: GasReducerStageOutput) => sum + stage.modelA.deltaP, 0);
  const totalB = stageResults.reduce((sum: number, stage: GasReducerStageOutput) => sum + stage.modelB.deltaP, 0);
  const relativeDeviation = Math.abs(totalA - totalB) / Math.max(totalA, totalB, 1e-12);
  const status: GasReducerCrossCheckStatus = relativeDeviation < 0.1 ? 'consistent' :
    (relativeDeviation <= 0.2 ? 'review' : 'reject');
  const crossCheck: GasReducerCrossCheckResult = {
    status,
    relativeDeviation,
    message: status === 'consistent' ? '两种模型结果一致' :
      (status === 'review' ? '两种模型偏差需工程复核' : '两种模型偏差过大，不应直接用于设计定案')
  };
  if (status !== 'consistent') {
    warnings.push({ level: status === 'reject' ? 'danger' : 'warning', code: 'MODEL_CROSS_CHECK', message: crossCheck.message });
  }
  if (input.humidityMode !== 'dry') {
    warnings.push({ level: 'warning', code: 'WET_GAS_ESTIMATE', message: '含湿气体按单相混合物工程估算；出现冷凝时必须改用两相模型' });
  }
  warnings.push({ level: 'danger', code: 'HAZARDOUS_GAS', message: '危险气体：结果仅供工程估算，必须执行工艺、材料和安全复核' });
  const normalizedInputs: NormalizedInput[] = [
    { key: 'inletPressureKPaAbs', value: `${inletPressure}` },
    { key: 'massFlowKgH', value: `${massFlowKgH}` },
    { key: 'localAtmosphericPressureKPa', value: `${input.localAtmosphericPressureKPa === undefined ? STANDARD_PRESSURE_KPA : input.localAtmosphericPressureKPa}` }
  ];
  const outputs: GasReducerOutput = {
    totalDeltaP: totalB,
    outletPressureKPaAbs: pressure,
    massFlowKgH,
    mixture,
    stageResults,
    modelA: { deltaP: totalA },
    modelB: {
      deltaP: totalB,
      converged: stageResults.every((stage: GasReducerStageOutput) => stage.modelB.converged),
      choked: stageResults.some((stage: GasReducerStageOutput) => stage.modelB.choked)
    },
    crossCheck
  };
  const result: CalcResult<GasReducerInput, GasReducerOutput> = {
    toolId: 'gas-reducer-pressure-drop',
    title: '气体大小头压降',
    inputs: input,
    normalizedInputs,
    assumptions: [
      'GB/T 12459-2025 系列，DN/外径适配 GB/T 17395-2008 Sch40；长度须按制造商图纸复核',
      'Model A 为局部阻力系数法；Model B 为质量守恒与压力迭代的可压缩一维能量估算',
      '公开参数与 Peng-Robinson/Sutherland 工程估算，未使用未授权 REFPROP 数据'
    ],
    formulaTrace: [
      `入口绝对压力=${formatValue(inletPressure, 3)} kPa(abs)`,
      `混合物质量流量=${formatValue(massFlowKgH, 4)} kg/h`,
      'Model A: ΔP=K·ρ·v²/2',
      'Model B: 以平均压力更新密度并迭代出口压力',
      `交叉验证偏差=${formatValue(relativeDeviation * 100, 2)}%（${status}）`
    ],
    outputs,
    warnings,
    createdAt: new Date().toISOString()
  };
  return result;
}

export function defaultInput(): GasReducerInput {
  return {
    gas: 'hydrogen',
    pressureBand: 'low',
    pressureUnit: 'kPag',
    inletPressure: 20,
    temperatureC: 25,
    localAtmosphericPressureKPa: 101.325,
    flow: 100,
    flowBasis: 'Nm3h-dry',
    humidityMode: 'dry',
    direction: 'reduction',
    stages: [{ mode: 'gb', inletDn: 80, outletDn: 50 }]
  };
}

export function format(result: CalcResult<GasReducerInput, GasReducerOutput>): FormattedResult {
  const pressurePa = Math.abs(result.outputs.totalDeltaP) < 0.01;
  const secondary: FormattedSecondaryResult[] = [
    { label: '出口绝对压力', value: formatValue(result.outputs.outletPressureKPaAbs, 3), unit: 'kPa(a)' },
    { label: '质量流量', value: formatValue(result.outputs.massFlowKgH, 3), unit: 'kg/h' },
    { label: '模型偏差', value: formatValue(result.outputs.crossCheck.relativeDeviation * 100, 2), unit: '%' }
  ];
  result.outputs.stageResults.forEach((stage: GasReducerStageOutput) => {
    secondary.push({ label: `第 ${stage.stage} 级压降`, value: formatValue(stage.deltaP, 5), unit: 'kPa' });
    secondary.push({ label: `第 ${stage.stage} 级马赫数`, value: formatValue(stage.machNumber, 3), unit: '' });
  });
  return {
    primary: {
      label: '总压降（Model B）',
      value: pressurePa ? formatValue(result.outputs.totalDeltaP * 1000, 3) : formatValue(result.outputs.totalDeltaP, 4),
      unit: pressurePa ? 'Pa' : 'kPa',
      statusText: result.outputs.crossCheck.status === 'consistent' ? '模型一致' :
        (result.outputs.crossCheck.status === 'review' ? '建议复核' : '拒绝采用')
    },
    secondary,
    trace: result.formulaTrace,
    source: '工程估算：公开物性参数 + Peng-Robinson/Sutherland；非 REFPROP 授权数据'
  };
}

export function formatInputSummary(input: GasReducerInput): string {
  return `${input.gas}, ${formatValue(input.inletPressure, 3)} ${input.pressureUnit}, ${formatValue(input.flow, 3)} ${input.flowBasis}`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? (fixed.replace(/0+$/, '').replace(/\.$/, '') || '0') : fixed;
}
