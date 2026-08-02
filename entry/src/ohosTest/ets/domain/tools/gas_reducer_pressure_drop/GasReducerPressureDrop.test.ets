import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  defaultInput,
  getReducerGeometry,
  validate
} from '../../../../../main/ets/domain/tools/gas_reducer_pressure_drop/GasReducerPressureDrop';
import {
  GasReducerGeometry,
  GasReducerInput,
  GasReducerMixtureProperty,
  GasReducerStageInput
} from '../../../../../main/ets/domain/tools/gas_reducer_pressure_drop/GasReducerPressureDropTypes';

const UNIVERSAL_GAS_CONSTANT_J_PER_MOL_K = 8.314462618;

function expectClose(actual: number, expected: number): void {
  const scale = Math.max(Math.abs(expected), 1e-12);
  expect(Math.abs(actual - expected) / scale < 1e-8).assertTrue();
}

function baseInput(): GasReducerInput {
  return defaultInput();
}

function areaM2(diameterMm: number): number {
  return Math.PI * Math.pow(diameterMm / 1000, 2) / 4;
}

function referenceAreaM2(geometry: GasReducerGeometry): number {
  return areaM2(geometry.direction === 'reduction' ? geometry.outletDiameterMm : geometry.inletDiameterMm);
}

function independentSoundSpeedMps(mixture: GasReducerMixtureProperty): number {
  return Math.sqrt(mixture.gamma * UNIVERSAL_GAS_CONSTANT_J_PER_MOL_K * (mixture.temperatureC + 273.15) /
    mixture.molarMass);
}

function independentDensityAtPressure(mixture: GasReducerMixtureProperty, pressureKPaAbs: number): number {
  return mixture.density * pressureKPaAbs / mixture.pressureKPaAbs;
}

function independentLossCoefficient(geometry: GasReducerGeometry): number {
  const inletArea = areaM2(geometry.inletDiameterMm);
  const outletArea = areaM2(geometry.outletDiameterMm);
  if (geometry.direction === 'reduction') {
    const beta = outletArea / inletArea;
    const contraction = geometry.mode === 'sudden' ? 0.42 :
      0.20 + Math.min(0.55, geometry.halfAngleDeg / 90) * 0.35;
    const lengthFactor = geometry.mode === 'sudden' ? 1 :
      0.55 + Math.min(0.45, geometry.lengthMm / (geometry.inletDiameterMm * 4));
    return Math.max(0.02, contraction * Math.pow(1 - beta, 2) * lengthFactor);
  }
  const beta = inletArea / outletArea;
  const recovery = geometry.mode === 'sudden' ? 1 : 0.4 + Math.min(0.6, geometry.halfAngleDeg / 45);
  return Math.max(0.02, Math.pow(1 - beta, 2) * recovery);
}

function independentModelADeltaP(
  geometry: GasReducerGeometry,
  mixture: GasReducerMixtureProperty,
  massFlowKgH: number,
  inletPressureKPaAbs: number
): number {
  const inletDensity = independentDensityAtPressure(mixture, inletPressureKPaAbs);
  const velocity = massFlowKgH / 3600 / inletDensity / referenceAreaM2(geometry);
  return independentLossCoefficient(geometry) * inletDensity * Math.pow(velocity, 2) / 2000;
}

function independentModelBDeltaP(
  geometry: GasReducerGeometry,
  mixture: GasReducerMixtureProperty,
  massFlowKgH: number,
  inletPressureKPaAbs: number
): number {
  const referenceArea = referenceAreaM2(geometry);
  const soundSpeed = independentSoundSpeedMps(mixture);
  const kValue = independentLossCoefficient(geometry) * (geometry.direction === 'reduction' ? 1.05 : 0.97);
  let outletPressure = inletPressureKPaAbs * 0.99;
  for (let iterations = 1; iterations <= 30; iterations += 1) {
    const meanPressure = (inletPressureKPaAbs + outletPressure) / 2;
    const meanDensity = independentDensityAtPressure(mixture, meanPressure);
    const velocity = massFlowKgH / 3600 / meanDensity / referenceArea;
    const mach = velocity / soundSpeed;
    const compressibleFactor = 1 + Math.min(0.35, 0.5 * Math.pow(mach, 2));
    const deltaP = kValue * meanDensity * Math.pow(velocity, 2) / 2000 * compressibleFactor;
    const next = inletPressureKPaAbs - deltaP;
    if (Math.abs(next - outletPressure) < 1e-6) {
      outletPressure = next;
      break;
    }
    outletPressure = (outletPressure + next) / 2;
  }
  return inletPressureKPaAbs - outletPressure;
}

function independentMaximumMach(
  geometry: GasReducerGeometry,
  mixture: GasReducerMixtureProperty,
  massFlowKgH: number,
  inletPressureKPaAbs: number,
  outletPressureKPaAbs: number
): number {
  const maximumVelocityPressure = geometry.direction === 'reduction' ? outletPressureKPaAbs : inletPressureKPaAbs;
  const localDensity = independentDensityAtPressure(mixture, maximumVelocityPressure);
  const velocity = massFlowKgH / 3600 / localDensity / referenceAreaM2(geometry);
  return velocity / independentSoundSpeedMps(mixture);
}

function geometryError(stage: GasReducerStageInput): string {
  try {
    getReducerGeometry(stage);
  } catch (error) {
    return `${error}`;
  }
  return '';
}

function calculationError(input: GasReducerInput): string {
  try {
    calculate(input);
  } catch (error) {
    return `${error}`;
  }
  return '';
}

export default function gasReducerPressureDropTest() {
  describe('gasReducerPressureDrop', () => {
    it('rebaselines the dry vector for corrected sound-speed units and reduction reference area', 0, () => {
      const result = calculate(baseInput());
      expectClose(result.outputs.massFlowKgH, 8.993855354307708);
      const stage = result.outputs.stageResults[0];
      const inletDensity = independentDensityAtPressure(result.outputs.mixture, stage.inletPressureKPaAbs);
      const inletVelocity = result.outputs.massFlowKgH / 3600 / inletDensity /
        areaM2(stage.geometry.inletDiameterMm);
      const soundSpeed = independentSoundSpeedMps(result.outputs.mixture);
      expectClose(soundSpeed, 1314.4386582538807);
      expectClose(stage.velocityInlet, inletVelocity);
      expectClose(stage.machNumber, independentMaximumMach(stage.geometry, result.outputs.mixture,
        result.outputs.massFlowKgH, stage.inletPressureKPaAbs, stage.outletPressureKPaAbs));
      expectClose(stage.modelA.deltaP,
        independentModelADeltaP(stage.geometry, result.outputs.mixture, result.outputs.massFlowKgH,
          stage.inletPressureKPaAbs));
      expectClose(stage.modelB.deltaP, independentModelBDeltaP(stage.geometry, result.outputs.mixture,
        result.outputs.massFlowKgH, stage.inletPressureKPaAbs));
      expectClose(stage.modelA.deltaP, 0.00036645137128729817);
      expectClose(stage.modelB.deltaP, 0.00038478982072831514);
      expectClose(result.outputs.totalDeltaP, 0.00038478982072831514);
      expectClose(result.outputs.outletPressureKPaAbs, 121.32461521017927);
      expectClose(stage.velocityInlet, 5.311996769742334);
      expectClose(stage.machNumber, 0.008909002714166454);
      expect(result.outputs.crossCheck.status).assertEqual('consistent');
    });

    it('rebaselines mass and actual-volume vectors after the reference-area correction', 0, () => {
      const massInput = baseInput();
      massInput.flow = 8.994;
      massInput.flowBasis = 'mass-kg-h';
      const actualInput = baseInput();
      actualInput.flowBasis = 'actual-m3h';
      const massResult = calculate(massInput);
      const actualResult = calculate(actualInput);
      expectClose(massResult.outputs.modelA.deltaP, independentModelADeltaP(
        massResult.outputs.stageResults[0].geometry, massResult.outputs.mixture, massResult.outputs.massFlowKgH,
        massResult.outputs.stageResults[0].inletPressureKPaAbs));
      expectClose(actualResult.outputs.modelB.deltaP, independentModelBDeltaP(
        actualResult.outputs.stageResults[0].geometry, actualResult.outputs.mixture, actualResult.outputs.massFlowKgH,
        actualResult.outputs.stageResults[0].inletPressureKPaAbs));
      expectClose(massResult.outputs.totalDeltaP, 0.0003848021982832961);
      expectClose(actualResult.outputs.totalDeltaP, 0.00046273362673332485);
    });

    it('rebaselines staged reduction and expansion vectors after the physical corrections', 0, () => {
      const twoStage = baseInput();
      twoStage.stages = [
        { mode: 'gb', inletDn: 150, outletDn: 100 },
        { mode: 'gb', inletDn: 100, outletDn: 50 }
      ];
      const expansion = baseInput();
      expansion.direction = 'expansion';
      expansion.stages = [{ mode: 'sudden', inletDiameterMm: 50, outletDiameterMm: 88.9 }];
      const twoStageResult = calculate(twoStage);
      const expansionResult = calculate(expansion);
      expectClose(twoStageResult.outputs.stageResults[0].modelB.deltaP, independentModelBDeltaP(
        twoStageResult.outputs.stageResults[0].geometry, twoStageResult.outputs.mixture,
        twoStageResult.outputs.massFlowKgH, twoStageResult.outputs.stageResults[0].inletPressureKPaAbs));
      expectClose(twoStageResult.outputs.stageResults[1].modelB.deltaP, independentModelBDeltaP(
        twoStageResult.outputs.stageResults[1].geometry, twoStageResult.outputs.mixture,
        twoStageResult.outputs.massFlowKgH, twoStageResult.outputs.stageResults[1].inletPressureKPaAbs));
      expectClose(twoStageResult.outputs.stageResults[1].modelA.deltaP, independentModelADeltaP(
        twoStageResult.outputs.stageResults[1].geometry, twoStageResult.outputs.mixture,
        twoStageResult.outputs.massFlowKgH, twoStageResult.outputs.stageResults[1].inletPressureKPaAbs));
      const stage2Density = independentDensityAtPressure(twoStageResult.outputs.mixture,
        twoStageResult.outputs.stageResults[1].inletPressureKPaAbs);
      const stage2InletVelocity = twoStageResult.outputs.massFlowKgH / 3600 / stage2Density /
        areaM2(twoStageResult.outputs.stageResults[1].geometry.inletDiameterMm);
      expectClose(twoStageResult.outputs.stageResults[1].velocityInlet, stage2InletVelocity);
      expectClose(twoStageResult.outputs.stageResults[1].machNumber, independentMaximumMach(
        twoStageResult.outputs.stageResults[1].geometry, twoStageResult.outputs.mixture,
        twoStageResult.outputs.massFlowKgH, twoStageResult.outputs.stageResults[1].inletPressureKPaAbs,
        twoStageResult.outputs.stageResults[1].outletPressureKPaAbs));
      expectClose(twoStageResult.outputs.stageResults[1].modelA.deltaP, 0.0007472067331895005);
      expectClose(twoStageResult.outputs.stageResults[1].velocityInlet, 3.0842119817511686);
      expectClose(twoStageResult.outputs.stageResults[1].machNumber, 0.008909034263415001);
      expectClose(expansionResult.outputs.modelA.deltaP, independentModelADeltaP(
        expansionResult.outputs.stageResults[0].geometry, expansionResult.outputs.mixture,
        expansionResult.outputs.massFlowKgH, expansionResult.outputs.stageResults[0].inletPressureKPaAbs));
      expectClose(expansionResult.outputs.modelB.deltaP, independentModelBDeltaP(
        expansionResult.outputs.stageResults[0].geometry, expansionResult.outputs.mixture,
        expansionResult.outputs.massFlowKgH, expansionResult.outputs.stageResults[0].inletPressureKPaAbs));
      expectClose(twoStageResult.outputs.totalDeltaP, 0.000814432397788778);
      expectClose(expansionResult.outputs.totalDeltaP, 0.0037213040611305814);
    });

    it('rebaselines oxygen and wet-gas vectors after the physical corrections', 0, () => {
      const oxygen = baseInput();
      oxygen.gas = 'oxygen';
      oxygen.pressureBand = 'high';
      oxygen.pressureUnit = 'barg';
      oxygen.inletPressure = 8;
      const humid = baseInput();
      humid.humidityMode = 'both';
      humid.relativeHumidity = 0.5;
      humid.extraSteamKgH = 0.5;
      const oxygenResult = calculate(oxygen);
      const dryResult = calculate(baseInput());
      const humidResult = calculate(humid);
      expectClose(oxygenResult.outputs.totalDeltaP, 0.0008151899181711997);
      expectClose(humidResult.outputs.mixture.relativeHumidityWaterKgH, 1.0611178305);
      expectClose(humidResult.outputs.massFlowKgH, 10.5549731848);
      expectClose(humidResult.outputs.massFlowKgH,
        humidResult.outputs.mixture.dryMassFlowKgH +
        humidResult.outputs.mixture.relativeHumidityWaterKgH +
        humidResult.outputs.mixture.extraSteamKgH);
      expectClose(humidResult.outputs.modelA.deltaP, independentModelADeltaP(
        humidResult.outputs.stageResults[0].geometry, humidResult.outputs.mixture, humidResult.outputs.massFlowKgH,
        humidResult.outputs.stageResults[0].inletPressureKPaAbs));
      expectClose(humidResult.outputs.modelB.deltaP, independentModelBDeltaP(
        humidResult.outputs.stageResults[0].geometry, humidResult.outputs.mixture, humidResult.outputs.massFlowKgH,
        humidResult.outputs.stageResults[0].inletPressureKPaAbs));
      expectClose(humidResult.outputs.modelA.deltaP, 0.00043825163052395235);
      expectClose(humidResult.outputs.modelB.deltaP, 0.0004601869398754843);
      expectClose(humidResult.outputs.totalDeltaP, 0.0004601869398754843);
      expectClose(humidResult.outputs.stageResults[0].machNumber, independentMaximumMach(
        humidResult.outputs.stageResults[0].geometry, humidResult.outputs.mixture, humidResult.outputs.massFlowKgH,
        humidResult.outputs.stageResults[0].inletPressureKPaAbs,
        humidResult.outputs.stageResults[0].outletPressureKPaAbs));
      expectClose(humidResult.outputs.stageResults[0].machNumber, 0.009745961892513422);
      expect(humidResult.outputs.massFlowKgH > dryResult.outputs.massFlowKgH + 0.5).assertTrue();
      expect(humidResult.outputs.massFlowKgH < 20).assertTrue();
      expect(humidResult.warnings.find((warning) => warning.code === 'WET_GAS_ESTIMATE') !== undefined).assertTrue();
    });

    it('enforces the hazardous-gas pressure bands', 0, () => {
      const chlorine = baseInput();
      chlorine.gas = 'chlorine';
      chlorine.inletPressure = 50.1;
      const hydrogen = baseInput();
      hydrogen.inletPressure = 50.1;
      const oxygen = baseInput();
      oxygen.gas = 'oxygen';
      oxygen.pressureBand = 'high';
      oxygen.pressureUnit = 'barg';
      oxygen.inletPressure = 0.9;
      expect(validate(chlorine).errors.find((issue) => issue.code === 'LOW_PRESSURE_LIMIT') !== undefined).assertTrue();
      expect(validate(hydrogen).errors.find((issue) => issue.code === 'LOW_PRESSURE_LIMIT') !== undefined).assertTrue();
      expect(validate(oxygen).errors.find((issue) => issue.code === 'HIGH_PRESSURE_LIMIT') !== undefined).assertTrue();
    });

    it('rejects pressure-band and pressure-unit mismatches', 0, () => {
      const lowBarg = baseInput();
      lowBarg.pressureUnit = 'barg';
      const highKPag = baseInput();
      highKPag.pressureBand = 'high';
      highKPag.pressureUnit = 'kPag';
      highKPag.inletPressure = 8;
      const lowIssue = validate(lowBarg).errors.find((issue) => issue.code === 'PRESSURE_BAND_UNIT_MISMATCH');
      const highIssue = validate(highKPag).errors.find((issue) => issue.code === 'PRESSURE_BAND_UNIT_MISMATCH');
      expect(lowIssue !== undefined && lowIssue.message.indexOf('低压区间仅支持 kPag') >= 0).assertTrue();
      expect(highIssue !== undefined && highIssue.message.indexOf('高压区间仅支持 barg') >= 0).assertTrue();
    });

    it('rejects non-finite and non-positive cone lengths', 0, () => {
      expect(geometryError({ mode: 'cone', inletDiameterMm: 100, outletDiameterMm: 50,
        lengthMm: Number.NaN }).indexOf('长度必须为大于 0') >= 0).assertTrue();
      expect(geometryError({ mode: 'cone', inletDiameterMm: 100, outletDiameterMm: 50,
        lengthMm: 0 }).indexOf('长度必须为大于 0') >= 0).assertTrue();
      expect(geometryError({ mode: 'cone', inletDiameterMm: 100, outletDiameterMm: 50,
        lengthMm: -1 }).indexOf('长度必须为大于 0') >= 0).assertTrue();
    });

    it('rejects non-finite and out-of-range cone half angles', 0, () => {
      expect(geometryError({ mode: 'cone', inletDiameterMm: 100, outletDiameterMm: 50,
        halfAngleDeg: Number.NaN }).indexOf('半锥角必须在 0~90') >= 0).assertTrue();
      expect(geometryError({ mode: 'cone', inletDiameterMm: 100, outletDiameterMm: 50,
        halfAngleDeg: 0 }).indexOf('半锥角必须在 0~90') >= 0).assertTrue();
      expect(geometryError({ mode: 'cone', inletDiameterMm: 100, outletDiameterMm: 50,
        halfAngleDeg: 90 }).indexOf('半锥角必须在 0~90') >= 0).assertTrue();
    });

    it('derives cone length from a supplied half angle', 0, () => {
      const expectedLength = 50 / (2 * Math.tan(20 * Math.PI / 180));
      const geometry = getReducerGeometry({ mode: 'cone', inletDiameterMm: 100, outletDiameterMm: 50,
        halfAngleDeg: 20 });
      expectClose(geometry.lengthMm, expectedLength);
      expectClose(geometry.halfAngleDeg, 20);
    });

    it('rejects a non-finite length derived from an extremely small finite cone angle', 0, () => {
      expect(geometryError({ mode: 'cone', inletDiameterMm: 100, outletDiameterMm: 50,
        halfAngleDeg: Number.MIN_VALUE }).indexOf('反算长度必须为大于 0') >= 0).assertTrue();
    });

    it('accepts engineering-rounded consistent cone length and angle but rejects inconsistent pairs', 0, () => {
      const expectedAngle = Math.atan(50 / 200) * 180 / Math.PI;
      expect(geometryError({ mode: 'cone', inletDiameterMm: 100, outletDiameterMm: 50,
        lengthMm: 100, halfAngleDeg: 14.0 })).assertEqual('');
      expect(geometryError({ mode: 'cone', inletDiameterMm: 100, outletDiameterMm: 50,
        lengthMm: 100, halfAngleDeg: expectedAngle + 0.2 }).indexOf('长度与半锥角不一致') >= 0).assertTrue();
      expectClose(getReducerGeometry({ mode: 'cone', inletDiameterMm: 100, outletDiameterMm: 50,
        lengthMm: 100, halfAngleDeg: expectedAngle }).halfAngleDeg, expectedAngle);
      expectClose(getReducerGeometry({ mode: 'cone', inletDiameterMm: 100, outletDiameterMm: 50,
        lengthMm: 100 }).halfAngleDeg, expectedAngle);
    });

    it('emits high-Mach and choked-risk warnings from smaller-area reference velocity', 0, () => {
      const dry = calculate(baseInput());
      const referenceArea = referenceAreaM2(dry.outputs.stageResults[0].geometry);
      const soundSpeed = independentSoundSpeedMps(dry.outputs.mixture);
      const highMach = baseInput();
      highMach.flowBasis = 'mass-kg-h';
      highMach.flow = 0.35 * soundSpeed * dry.outputs.mixture.density * referenceArea * 3600;
      const choked = baseInput();
      choked.flowBasis = 'mass-kg-h';
      choked.flow = 1.05 * soundSpeed * dry.outputs.mixture.density * referenceArea * 3600;
      const highResult = calculate(highMach);
      const chokedResult = calculate(choked);
      expectClose(highResult.outputs.stageResults[0].machNumber, independentMaximumMach(
        highResult.outputs.stageResults[0].geometry, highResult.outputs.mixture, highResult.outputs.massFlowKgH,
        highResult.outputs.stageResults[0].inletPressureKPaAbs,
        highResult.outputs.stageResults[0].outletPressureKPaAbs));
      expect(highResult.warnings.find((warning) => warning.code === 'HIGH_MACH') !== undefined).assertTrue();
      const requestedChokedMach = independentMaximumMach(
        chokedResult.outputs.stageResults[0].geometry, chokedResult.outputs.mixture, chokedResult.outputs.massFlowKgH,
        chokedResult.outputs.stageResults[0].inletPressureKPaAbs,
        chokedResult.outputs.stageResults[0].outletPressureKPaAbs);
      expect(requestedChokedMach >= 1).assertTrue();
      expect(chokedResult.outputs.stageResults[0].modelB.choked).assertTrue();
      expect(chokedResult.outputs.modelB.choked).assertTrue();
      expect(Number.isFinite(chokedResult.outputs.stageResults[0].outletPressureKPaAbs) &&
        chokedResult.outputs.stageResults[0].outletPressureKPaAbs > 0).assertTrue();
      expectClose(chokedResult.outputs.stageResults[0].machNumber, 1);
      expect(chokedResult.warnings.find((warning) => warning.code === 'CHOKED_RISK') !== undefined).assertTrue();
      expect(chokedResult.warnings.find((warning) => warning.code === 'MODEL_B_NOT_CONVERGED') === undefined).assertTrue();
    });

    it('promotes a single-stage near-threshold reduction to HIGH_MACH using outlet density', 0, () => {
      const dry = calculate(baseInput());
      const referenceArea = referenceAreaM2(dry.outputs.stageResults[0].geometry);
      const soundSpeed = independentSoundSpeedMps(dry.outputs.mixture);
      const input = baseInput();
      input.flowBasis = 'mass-kg-h';
      input.flow = 0.2995 * soundSpeed * dry.outputs.mixture.density * referenceArea * 3600;
      const result = calculate(input);
      expect(result.outputs.stageResults[0].machNumber >= 0.3).assertTrue();
      expectClose(result.outputs.stageResults[0].machNumber, independentMaximumMach(
        result.outputs.stageResults[0].geometry, result.outputs.mixture, result.outputs.massFlowKgH,
        result.outputs.stageResults[0].inletPressureKPaAbs,
        result.outputs.stageResults[0].outletPressureKPaAbs));
      expect(result.warnings.find((warning) => warning.code === 'HIGH_MACH') !== undefined).assertTrue();
    });

    it('flags the 8-barg oxygen two-stage reviewer scenario as choked at stage 2', 0, () => {
      const propertyInput = baseInput();
      propertyInput.gas = 'oxygen';
      propertyInput.pressureBand = 'high';
      propertyInput.pressureUnit = 'barg';
      propertyInput.inletPressure = 8;
      propertyInput.stages = [
        { mode: 'gb', inletDn: 150, outletDn: 100 },
        { mode: 'gb', inletDn: 100, outletDn: 50 }
      ];
      const input = baseInput();
      input.gas = 'oxygen';
      input.pressureBand = 'high';
      input.pressureUnit = 'barg';
      input.inletPressure = 8;
      input.stages = propertyInput.stages;
      input.flow = 51061.16823551031;
      const result = calculate(input);
      const stage1 = result.outputs.stageResults[0];
      const stage2 = result.outputs.stageResults[1];
      expectClose(stage1.modelB.deltaP, independentModelBDeltaP(stage1.geometry, result.outputs.mixture,
        result.outputs.massFlowKgH, stage1.inletPressureKPaAbs));
      expect(Number.isFinite(stage1.outletPressureKPaAbs) && stage1.outletPressureKPaAbs > 0).assertTrue();
      expectClose(stage1.outletPressureKPaAbs, 881.177025);
      expect(stage2.modelB.choked).assertTrue();
      expect(result.outputs.modelB.choked).assertTrue();
      expect(stage2.modelB.converged).assertTrue();
      expect(Number.isFinite(stage2.outletPressureKPaAbs) && stage2.outletPressureKPaAbs > 0 &&
        stage2.outletPressureKPaAbs <= stage2.inletPressureKPaAbs).assertTrue();
      expect(Number.isFinite(stage2.deltaP) && stage2.deltaP >= 0 &&
        stage2.deltaP < stage2.inletPressureKPaAbs).assertTrue();
      expect(Number.isFinite(stage2.machNumber)).assertTrue();
      expectClose(stage2.machNumber, 1);
      expectClose(stage2.outletPressureKPaAbs, 881.177025);
      expectClose(stage2.deltaP, 0);
      expectClose(result.outputs.totalDeltaP, 20.14797500000003);
      expect(result.warnings.find((warning) => warning.code === 'CHOKED_RISK') !== undefined).assertTrue();
      expect(result.warnings.find((warning) => warning.code === 'MODEL_B_NOT_CONVERGED') === undefined).assertTrue();
    });

    it('keeps generic finite nonconvergence distinct from choked flow', 0, () => {
      const input = baseInput();
      input.localAtmosphericPressureKPa = 1000000;
      input.inletPressure = 0;
      input.flowBasis = 'mass-kg-h';
      input.flow = 0.000001;
      const result = calculate(input);
      const stage = result.outputs.stageResults[0];
      expect(!stage.modelB.converged).assertTrue();
      expect(!stage.modelB.choked).assertTrue();
      expect(Number.isFinite(stage.outletPressureKPaAbs) && stage.outletPressureKPaAbs > 0 &&
        stage.outletPressureKPaAbs <= stage.inletPressureKPaAbs).assertTrue();
      expect(Number.isFinite(stage.deltaP) && stage.deltaP >= 0 && stage.deltaP < stage.inletPressureKPaAbs).assertTrue();
      expect(Number.isFinite(stage.machNumber)).assertTrue();
      expect(result.warnings.find((warning) => warning.code === 'MODEL_B_NOT_CONVERGED') !== undefined).assertTrue();
      expect(result.warnings.find((warning) => warning.code === 'CHOKED_RISK') === undefined).assertTrue();
    });

    it('preserves the shared total-pressure condensation diagnosis', 0, () => {
      const input = baseInput();
      input.inletPressure = 0.1;
      input.temperatureC = 100;
      input.localAtmosphericPressureKPa = 1;
      input.humidityMode = 'saturated-rh';
      input.relativeHumidity = 1;
      expect(calculationError(input).indexOf(
        '相对湿度对应的水蒸气分压达到或超过总绝对压力，存在冷凝/两相风险') >= 0).assertTrue();
    });

    it('preserves the shared combined-steam saturation diagnosis', 0, () => {
      const input = baseInput();
      input.humidityMode = 'both';
      input.relativeHumidity = 0.5;
      input.extraSteamKgH = 1.5;
      expect(calculationError(input).indexOf(
        '水蒸气分压超过饱和压力，存在冷凝/两相风险') >= 0).assertTrue();
    });

  });
}
