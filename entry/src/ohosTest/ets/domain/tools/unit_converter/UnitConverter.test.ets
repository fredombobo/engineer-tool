import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  defaultInput,
  swapInput,
  validate
} from '../../../../../main/ets/domain/tools/unit_converter/UnitConverter';
import { UnitConverterInput } from '../../../../../main/ets/domain/tools/unit_converter/UnitConverterTypes';

function input(overrides: Partial<UnitConverterInput>): UnitConverterInput {
  const base = defaultInput();
  return {
    category: overrides.category || base.category,
    value: overrides.value === undefined ? base.value : overrides.value,
    fromUnit: overrides.fromUnit || base.fromUnit,
    toUnit: overrides.toUnit || base.toUnit,
    isGauge: overrides.isGauge === undefined ? base.isGauge : overrides.isGauge,
    targetIsGauge: overrides.targetIsGauge === undefined ? base.targetIsGauge : overrides.targetIsGauge,
    atmPressure: overrides.atmPressure === undefined ? base.atmPressure : overrides.atmPressure,
    displayPrecision: overrides.displayPrecision === undefined ? base.displayPrecision : overrides.displayPrecision
  };
}

export default function unitConverterTest() {
  describe('unitConverter', () => {
    it('converts 1 m to 1000 mm', 0, () => {
      const result = calculate(input({ category: 'length', value: 1, fromUnit: 'm', toUnit: 'mm' }));
      expect(result.outputs.convertedValue).assertEqual(1000);
      expect(result.outputs.siValue).assertEqual(1);
    });

    it('converts 36 km/h to 10 m/s', 0, () => {
      const result = calculate(input({ category: 'velocity', value: 36, fromUnit: 'km/h', toUnit: 'm/s' }));
      expect(result.outputs.convertedValue).assertEqual(10);
      expect(result.outputs.siUnit).assertEqual('m/s');
    });

    it('converts area and mass flow categories', 0, () => {
      const area = calculate(input({ category: 'area', value: 1, fromUnit: 'm2', toUnit: 'mm2' }));
      const massFlow = calculate(input({ category: 'mass-flow', value: 3.6, fromUnit: 't/h', toUnit: 'kg/s' }));
      expect(area.outputs.convertedValue).assertEqual(1000000);
      expect(massFlow.outputs.convertedValue).assertEqual(1);
    });

    it('converts 25 degC to 298.15 K', 0, () => {
      const result = calculate(input({ category: 'temperature', value: 25, fromUnit: 'degC', toUnit: 'K' }));
      expect(result.outputs.convertedValue).assertEqual(298.15);
    });

    it('keeps temperature difference linear', 0, () => {
      const result = calculate(input({ category: 'temperature-difference', value: 10, fromUnit: 'degC', toUnit: 'degF' }));
      expect(result.outputs.convertedValue).assertEqual(18);
      expect(result.outputs.siUnit).assertEqual('K');
    });

    it('converts 1 MPa absolute to 1000 kPa absolute', 0, () => {
      const result = calculate(input({ category: 'pressure', value: 1, fromUnit: 'MPa', toUnit: 'kPa' }));
      expect(result.outputs.convertedValue).assertEqual(1000);
      expect(result.outputs.siValue).assertEqual(1000000);
    });

    it('converts gauge pressure to an absolute target', 0, () => {
      const result = calculate(input({ category: 'pressure', value: 1, fromUnit: 'MPa', toUnit: 'kPa', isGauge: true, targetIsGauge: false }));
      expect(Number(result.outputs.convertedValue.toFixed(3))).assertEqual(1101.325);
      expect(result.outputs.siValue).assertEqual(1101325);
    });

    it('converts an absolute pressure to a gauge target', 0, () => {
      const result = calculate(input({ category: 'pressure', value: 101.325, fromUnit: 'kPa', toUnit: 'kPa', targetIsGauge: true }));
      expect(Number(result.outputs.convertedValue.toFixed(3))).assertEqual(0);
    });

    it('separates normal flow from actual flow and warns about the reference state', 0, () => {
      const result = calculate(input({ category: 'normal-flow', value: 60, fromUnit: 'NL/min', toUnit: 'Nm3/h' }));
      expect(result.outputs.convertedValue).assertEqual(3.6);
      expect(result.warnings.find((warning) => warning.code === 'NORMAL_FLOW_ASSUMPTION') !== undefined).assertTrue();
    });

    it('swaps units, value, and pressure bases without writing history', 0, () => {
      const swappedLength = swapInput(input({ category: 'length', value: 1, fromUnit: 'm', toUnit: 'mm' }));
      const swappedPressure = swapInput(input({ category: 'pressure', value: 1, fromUnit: 'MPa', toUnit: 'kPa', isGauge: true }));
      expect(swappedLength.fromUnit).assertEqual('mm');
      expect(swappedLength.toUnit).assertEqual('m');
      expect(swappedLength.value).assertEqual(1000);
      expect(calculate(swappedLength).outputs.convertedValue).assertEqual(1);
      expect(swappedPressure.isGauge).assertFalse();
      expect(swappedPressure.targetIsGauge).assertTrue();
    });

    it('rejects negative Kelvin and unknown units', 0, () => {
      const negativeKelvin = validate(input({ category: 'temperature', value: -1, fromUnit: 'K', toUnit: 'degC' }));
      const unknownUnit = validate(input({ fromUnit: 'bad-unit', toUnit: 'mm' }));
      expect(negativeKelvin.valid).assertFalse();
      expect(unknownUnit.valid).assertFalse();
    });
  });
}
