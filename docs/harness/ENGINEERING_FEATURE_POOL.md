# Engineering Feature Pool

## Implemented In Current Unit Converter Audit

- Engineering unit categories: area, volume, mass flow, actual/standard volume flow, velocity, temperature difference, density, dynamic/kinematic viscosity, thermal conductivity, heat-transfer coefficient, energy, and force.
- Standard volume flow is deliberately separated from actual volume flow to prevent an unqualified `Nm3/h = m3/h` conversion.

## Proposed Calculator Pool

## 2026-07-18 Pool Review

- The product pool is locally closed at 55 routed calculators across eight engineering categories. Five candidates passed source review, acceptance-contract, pure-domain, ArkUI, and full local-gate requirements; device acceptance remains deferred to the unified 55-tool run.
- The remaining two candidates were deliberately not implemented because one duplicates an existing load calculator and the other lacks a safe universal engineering boundary.

| Priority | Candidate | Intended value | Status |
| --- | --- | --- | --- |
| P1 | Humid-air properties | dew point, humidity ratio, enthalpy, density | locally closed; device acceptance deferred |
| P1 | Pipe thermal expansion | free expansion and restraint-stress screening; no loop sizing | locally closed; device acceptance deferred |
| P1 | Three-phase electrical power | balanced current/power conversion and user-impedance voltage-drop screening | locally closed; device acceptance deferred |
| P2 | Pump system curve | quadratic pump/system two-point intersection and power screening | locally closed; device acceptance deferred |
| P2 | Steam trap preliminary load | normal/startup load and differential pressure checks | rejected as duplicate/safety-incomplete; use condensate-load plus vendor curves |
| P2 | Compressed-air consumption | explicit-standard-state receiver storage, sizing and pressure-decay leak estimate | locally closed; device acceptance deferred |
| P3 | Flange bolt preload | preliminary bolt load and torque factors | rejected for V1: unsafe without flange/gasket/bolt standard and friction boundary |

Any future calculator must receive a dedicated acceptance contract, source-status declaration, pure-domain tests, and engineering-review pass before implementation.

`Steam trap preliminary load` is not implemented as a separate calculator because `condensate-load` already covers steady/startup load factors; actual trap selection requires manufacturer capacity curves, differential pressure, backpressure, condensate temperature and safety factor. `Flange bolt preload` remains excluded because a generic torque-factor calculator would create an unsafe design claim without a selected flange design standard, gasket constants, bolt material, lubrication/friction distribution and assembly method.
