import { describe, expect, it } from '@ohos/hypium';
import {
  calculate,
  validate
} from '../../../../../main/ets/domain/tools/reynolds_number/ReynoldsNumber';
import { ReynoldsNumberInput } from '../../../../../main/ets/domain/tools/reynolds_number/ReynoldsNumberTypes';

export default function reynoldsNumberTest() {
  describe('reynoldsNumber', () => {
    it('calculates turbulent water flow', 0, () => {
      const input: ReynoldsNumberInput = {
        density: 998.2,
        velocity: 1.5,
        diameter: 0.1,
        viscosity: 0.001002
      };
      const result = calculate(input);
      expect(Math.round(result.outputs.re)).assertEqual(149431);
      expect(result.outputs.flowRegime).assertEqual('turbulent');
    });

    it('calculates the same Reynolds number from kinematic viscosity', 0, () => {
      const input: ReynoldsNumberInput = {
        density: 0,
        velocity: 1.5,
        diameter: 0.1,
        viscosity: 0,
        viscosityBasis: 'kinematic',
        kinematicViscosity: 0.001002 / 998.2
      };
      const result = calculate(input);
      expect(Math.round(result.outputs.re)).assertEqual(149431);
      expect(result.outputs.viscosityBasis).assertEqual('kinematic');
    });

    it('classifies transitional flow', 0, () => {
      const input: ReynoldsNumberInput = {
        density: 1000,
        velocity: 0.03,
        diameter: 0.1,
        viscosity: 0.001
      };
      const result = calculate(input);
      expect(Math.round(result.outputs.re)).assertEqual(3000);
      expect(result.outputs.flowRegime).assertEqual('transitional');
    });

    it('classifies exact regime boundaries consistently', 0, () => {
      const at2300: ReynoldsNumberInput = {
        density: 1000,
        velocity: 0.023,
        diameter: 0.1,
        viscosity: 0.001
      };
      const at4000: ReynoldsNumberInput = {
        density: 1000,
        velocity: 0.04,
        diameter: 0.1,
        viscosity: 0.001
      };
      expect(calculate(at2300).outputs.flowRegime).assertEqual('transitional');
      expect(calculate(at4000).outputs.flowRegime).assertEqual('turbulent');
    });

    it('emits low-turbulent and very-high Reynolds warnings', 0, () => {
      const lowTurbulent: ReynoldsNumberInput = {
        density: 1000,
        velocity: 0.05,
        diameter: 0.1,
        viscosity: 0.001
      };
      const veryHigh: ReynoldsNumberInput = {
        density: 1000,
        velocity: 20,
        diameter: 0.1,
        viscosity: 0.001
      };
      expect(calculate(lowTurbulent).warnings.find((warning) => warning.code === 'LOW_TURBULENT') !== undefined).assertTrue();
      expect(calculate(veryHigh).warnings.find((warning) => warning.code === 'VERY_HIGH_RE') !== undefined).assertTrue();
    });

    it('classifies laminar viscous flow', 0, () => {
      const input: ReynoldsNumberInput = {
        density: 850,
        velocity: 0.1,
        diameter: 0.01,
        viscosity: 0.05
      };
      const result = calculate(input);
      expect(Math.round(result.outputs.re)).assertEqual(17);
      expect(result.outputs.flowRegime).assertEqual('laminar');
    });

    it('rejects invalid viscosity', 0, () => {
      const input: ReynoldsNumberInput = {
        density: 998.2,
        velocity: 1.5,
        diameter: 0.1,
        viscosity: 0
      };
      const validation = validate(input);
      expect(validation.valid).assertFalse();
    });

    it('rejects invalid kinematic viscosity without requiring density', 0, () => {
      const input: ReynoldsNumberInput = {
        density: 0,
        velocity: 1,
        diameter: 0.1,
        viscosity: 0,
        viscosityBasis: 'kinematic',
        kinematicViscosity: 0
      };
      const validation = validate(input);
      expect(validation.valid).assertFalse();
      expect(validation.errors.length).assertEqual(1);
    });
  });
}
