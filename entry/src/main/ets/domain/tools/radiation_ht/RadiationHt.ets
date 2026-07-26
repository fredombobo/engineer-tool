import {
  CalcResult,
  CalcWarning,
  FormattedResult,
  ValidationIssue,
  ValidationResult
} from '../../core/Models';
import {
  findRadiationGeometryPreset,
  getRadiationGeometryPresets,
  RADIATION_HT_SOURCE,
  RADIATION_HT_SOURCE_STATUS,
  STEFAN_BOLTZMANN
} from './RadiationHtData';
import {
  RadiationGeometryMode,
  RadiationGeometryPreset,
  RadiationHtInput,
  RadiationHtOutput
} from './RadiationHtTypes';

export function defaultInput(): RadiationHtInput {
  return {
    hotSurfaceTemperature: 300,
    coldSurfaceTemperature: 50,
    hotEmissivity: 0.9,
    coldEmissivity: 0.9,
    area: 2,
    geometryMode: 'parallel',
    viewFactor: 1
  };
}

export function getGeometryPresets(): RadiationGeometryPreset[] {
  return getRadiationGeometryPresets();
}

export function validate(input: RadiationHtInput): ValidationResult {
  const errors: ValidationIssue[] = [];
  validateFinite(input.hotSurfaceTemperature, 'hotSurfaceTemperature', '热面温度必须是有效数字', errors);
  validateFinite(input.coldSurfaceTemperature, 'coldSurfaceTemperature', '冷面温度必须是有效数字', errors);
  validateFraction(input.hotEmissivity, 'hotEmissivity', '热面发射率应位于 (0, 1] 区间', errors);
  validateFraction(input.coldEmissivity, 'coldEmissivity', '冷面发射率应位于 (0, 1] 区间', errors);
  validatePositive(input.area, 'area', '换热面积 A 应大于 0 m2', errors);
  if (!isSupportedMode(input.geometryMode)) {
    errors.push({ field: 'geometryMode', code: 'INVALID_GEOMETRY_MODE', message: '几何模式不在支持范围内' });
  }
  if (input.geometryMode === 'general') {
    validateFraction(input.viewFactor, 'viewFactor', '通用模式下角系数 F12 应位于 (0, 1] 区间', errors);
  }
  if (Number.isFinite(input.hotSurfaceTemperature) && input.hotSurfaceTemperature + 273.15 <= 0) {
    errors.push({ field: 'hotSurfaceTemperature', code: 'HOT_TEMPERATURE_BELOW_ABSOLUTE_ZERO', message: '热面绝对温度必须大于 0 K' });
  }
  if (Number.isFinite(input.coldSurfaceTemperature) && input.coldSurfaceTemperature + 273.15 <= 0) {
    errors.push({ field: 'coldSurfaceTemperature', code: 'COLD_TEMPERATURE_BELOW_ABSOLUTE_ZERO', message: '冷面绝对温度必须大于 0 K' });
  }
  if (
    Number.isFinite(input.hotSurfaceTemperature) &&
    Number.isFinite(input.coldSurfaceTemperature) &&
    input.hotSurfaceTemperature <= input.coldSurfaceTemperature
  ) {
    errors.push({ field: 'hotSurfaceTemperature', code: 'HOT_NOT_ABOVE_COLD', message: '热面温度应高于冷面温度' });
  }
  return { valid: errors.length === 0, errors };
}

export function calculate(input: RadiationHtInput): CalcResult<RadiationHtInput, RadiationHtOutput> {
  const validation = validate(input);
  if (!validation.valid) {
    throw new Error(validation.errors.map((issue: ValidationIssue) => issue.message).join('; '));
  }

  const hotTemperatureK = input.hotSurfaceTemperature + 273.15;
  const coldTemperatureK = input.coldSurfaceTemperature + 273.15;
  const temperatureDifference = input.hotSurfaceTemperature - input.coldSurfaceTemperature;
  const viewFactor = viewFactorFor(input);
  const effectiveEmissivity = effectiveEmissivityFor(input, viewFactor);
  const heatFlux = STEFAN_BOLTZMANN * effectiveEmissivity * (Math.pow(hotTemperatureK, 4) - Math.pow(coldTemperatureK, 4));
  const heatTransfer = heatFlux * input.area;
  const heatTransferKw = heatTransfer / 1000;
  const radiationCoefficient = heatFlux / temperatureDifference;
  const preset = findRadiationGeometryPreset(input.geometryMode);
  const modeName = preset ? preset.name : input.geometryMode;

  return {
    toolId: 'radiation-ht',
    title: '辐射换热',
    inputs: input,
    normalizedInputs: [
      { key: 'geometryMode', value: modeName },
      { key: 'hotSurfaceTemperature', value: `${formatValue(input.hotSurfaceTemperature, 2)} degC` },
      { key: 'coldSurfaceTemperature', value: `${formatValue(input.coldSurfaceTemperature, 2)} degC` },
      { key: 'hotEmissivity', value: formatValue(input.hotEmissivity, 4) },
      { key: 'coldEmissivity', value: formatValue(input.coldEmissivity, 4) },
      { key: 'area', value: `${formatValue(input.area, 3)} m2` },
      { key: 'viewFactor', value: formatValue(viewFactor, 4) }
    ],
    assumptions: [
      '灰体表面辐射换热初步估算。',
      '表面温度均匀，发射率为按温度和表面状态选取的等效值。',
      '未耦合对流、导热、遮挡、多反射网络、气体参与辐射和波段发射率。',
      `sourceStatus=${RADIATION_HT_SOURCE_STATUS}`
    ],
    formulaTrace: [
      `T_hot=${formatValue(input.hotSurfaceTemperature, 3)}+273.15=${formatValue(hotTemperatureK, 3)} K`,
      `T_cold=${formatValue(input.coldSurfaceTemperature, 3)}+273.15=${formatValue(coldTemperatureK, 3)} K`,
      effectiveEmissivityTrace(input, viewFactor, effectiveEmissivity),
      `q=sigma*eps_eff*(T_hot^4-T_cold^4)=${formatValue(STEFAN_BOLTZMANN, 12)}*${formatValue(effectiveEmissivity, 6)}*(${formatValue(hotTemperatureK, 3)}^4-${formatValue(coldTemperatureK, 3)}^4)=${formatValue(heatFlux, 3)} W/m2`,
      `Q=q*A=${formatValue(heatFlux, 3)}*${formatValue(input.area, 3)}=${formatValue(heatTransfer, 3)} W`,
      `h_rad=q/dT=${formatValue(heatFlux, 3)}/${formatValue(temperatureDifference, 3)}=${formatValue(radiationCoefficient, 4)} W/(m2*K)`
    ],
    outputs: {
      heatTransfer,
      heatTransferKw,
      heatFlux,
      radiationCoefficient,
      effectiveEmissivity,
      hotTemperatureK,
      coldTemperatureK,
      temperatureDifference,
      viewFactor,
      modeName,
      sourceStatus: RADIATION_HT_SOURCE_STATUS
    },
    warnings: buildWarnings(input, heatFlux, heatTransfer, radiationCoefficient, effectiveEmissivity, viewFactor),
    createdAt: new Date().toISOString()
  };
}

export function format(result: CalcResult<RadiationHtInput, RadiationHtOutput>): FormattedResult {
  return {
    primary: {
      label: '辐射换热量 Q',
      value: formatValue(result.outputs.heatTransfer, 1),
      unit: 'W',
      statusText: result.outputs.modeName
    },
    secondary: [
      { label: '辐射换热量', value: formatValue(result.outputs.heatTransferKw, 3), unit: 'kW' },
      { label: '热流密度 q', value: formatValue(result.outputs.heatFlux, 1), unit: 'W/m2' },
      { label: '等效 h_rad', value: formatValue(result.outputs.radiationCoefficient, 2), unit: 'W/(m2*K)' },
      { label: '有效发射率', value: formatValue(result.outputs.effectiveEmissivity, 4), unit: '' },
      { label: '角系数 F12', value: formatValue(result.outputs.viewFactor, 3), unit: '' }
    ],
    trace: result.formulaTrace,
    source: `${RADIATION_HT_SOURCE}; status=${result.outputs.sourceStatus}`
  };
}

export function formatInputSummary(input: RadiationHtInput): string {
  const preset = findRadiationGeometryPreset(input.geometryMode);
  const modeName = preset ? preset.name : input.geometryMode;
  return `${modeName}, T=${formatValue(input.hotSurfaceTemperature, 1)}->${formatValue(input.coldSurfaceTemperature, 1)} degC, eps=${formatValue(input.hotEmissivity, 2)}/${formatValue(input.coldEmissivity, 2)}, A=${formatValue(input.area, 2)} m2`;
}

export function formatValue(value: number, precision: number): string {
  if (!Number.isFinite(value)) {
    return '--';
  }
  const fixed = value.toFixed(precision);
  return fixed.indexOf('.') >= 0 ? (fixed.replace(/0+$/, '').replace(/\.$/, '') || '0') : fixed;
}

export function effectiveEmissivityFor(input: RadiationHtInput, viewFactor: number = viewFactorFor(input)): number {
  if (input.geometryMode === 'parallel') {
    return 1 / (1 / input.hotEmissivity + 1 / input.coldEmissivity - 1);
  }
  if (input.geometryMode === 'enclosure') {
    return input.hotEmissivity;
  }
  return 1 / (1 / viewFactor + (1 / input.hotEmissivity - 1) + (1 / input.coldEmissivity - 1));
}

function viewFactorFor(input: RadiationHtInput): number {
  return input.geometryMode === 'general' && input.viewFactor !== undefined && Number.isFinite(input.viewFactor) ? input.viewFactor : 1;
}

function effectiveEmissivityTrace(input: RadiationHtInput, viewFactor: number, effectiveEmissivity: number): string {
  if (input.geometryMode === 'parallel') {
    return `eps_eff=1/(1/eps1+1/eps2-1)=1/(1/${formatValue(input.hotEmissivity, 4)}+1/${formatValue(input.coldEmissivity, 4)}-1)=${formatValue(effectiveEmissivity, 6)}`;
  }
  if (input.geometryMode === 'enclosure') {
    return `eps_eff=eps_hot=${formatValue(effectiveEmissivity, 6)} for small object in large enclosure`;
  }
  return `eps_eff=1/(1/F12+(1/eps1-1)+(1/eps2-1))=1/(1/${formatValue(viewFactor, 4)}+(1/${formatValue(input.hotEmissivity, 4)}-1)+(1/${formatValue(input.coldEmissivity, 4)}-1))=${formatValue(effectiveEmissivity, 6)}`;
}

function buildWarnings(
  input: RadiationHtInput,
  heatFlux: number,
  heatTransfer: number,
  radiationCoefficient: number,
  effectiveEmissivity: number,
  viewFactor: number
): CalcWarning[] {
  const warnings: CalcWarning[] = [
    {
      level: 'info',
      code: 'RADIATION_SCOPE',
      message: '辐射换热按灰体表面 Stefan-Boltzmann 公式初步估算；正式热设计需与对流、导热、遮挡和多表面辐射网络一起复核。'
    }
  ];
  if (input.geometryMode === 'general') {
    warnings.push({
      level: 'warning',
      code: 'GENERAL_VIEW_FACTOR_APPROXIMATION',
      message: '通用角系数模式沿用参考项目等面积灰体近似；复杂几何、非等面积表面或遮挡场景应建立辐射网络。'
    });
  }
  if (input.geometryMode === 'enclosure') {
    warnings.push({
      level: 'info',
      code: 'ENCLOSURE_COLD_EMISSIVITY_IGNORED',
      message: '大封闭腔体模式按小物体对大腔体近似处理，等效发射率取热面发射率。'
    });
  }
  if (input.hotSurfaceTemperature >= 250) {
    warnings.push({
      level: 'warning',
      code: 'HIGH_SURFACE_TEMPERATURE',
      message: `热面温度 ${formatValue(input.hotSurfaceTemperature, 1)} degC 较高，辐射占比可能显著，应和对流/导热热阻联算。`
    });
  }
  if (heatFlux > 5000) {
    warnings.push({
      level: 'warning',
      code: 'HIGH_RADIATION_HEAT_FLUX',
      message: `辐射热流密度 ${formatValue(heatFlux, 0)} W/m2 较高，请复核发射率、面积和表面温度。`
    });
  }
  if (heatTransfer > 50000) {
    warnings.push({
      level: 'warning',
      code: 'LARGE_RADIATION_DUTY',
      message: `辐射换热量 ${formatValue(heatTransfer / 1000, 1)} kW 较大，请复核面积单位和温度单位。`
    });
  }
  if (input.hotEmissivity < 0.2 || input.coldEmissivity < 0.2 || effectiveEmissivity < 0.2) {
    warnings.push({
      level: 'warning',
      code: 'LOW_EMISSIVITY',
      message: `有效发射率 ${formatValue(effectiveEmissivity, 3)} 较低，表面氧化、抛光、涂层和温度会显著影响结果。`
    });
  }
  if (input.geometryMode === 'general' && viewFactor < 0.3) {
    warnings.push({
      level: 'warning',
      code: 'LOW_VIEW_FACTOR',
      message: `角系数 F12=${formatValue(viewFactor, 3)} 较低，辐射交换强烈依赖几何遮挡和相对位置。`
    });
  }
  if (radiationCoefficient < 1) {
    warnings.push({
      level: 'info',
      code: 'LOW_RADIATION_COEFFICIENT',
      message: `等效辐射换热系数 ${formatValue(radiationCoefficient, 2)} W/(m2*K) 较低，低温工况可能由对流主导。`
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

function validateFraction(value: number | undefined, field: string, message: string, errors: ValidationIssue[]): void {
  if (value === undefined || !Number.isFinite(value) || value <= 0 || value > 1) {
    errors.push({ field, code: 'INVALID_FRACTION', message });
  }
}

function isSupportedMode(mode: RadiationGeometryMode): boolean {
  return mode === 'parallel' || mode === 'enclosure' || mode === 'general';
}
