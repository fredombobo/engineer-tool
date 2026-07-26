# Page Audit

## Protocol

Each page is closed independently. The audit must cover the ArkUI input and state flow, domain validation and calculation, formatting and trace consistency, warning/source boundaries, history/favorite side effects, automated regression coverage, API 23 build, and an available-device route smoke.

## Current Page

| Tool ID | Page | Status | Scope | Result |
| --- | --- | --- | --- | --- |
| `saturated-steam` | 饱和蒸汽性质 | Passed | Input, query modes, interpolation, result trace, warning, history/favorite | Corrected latent-heat/trace consistency and verified `0.15 MPa -> 109.9 degC` on the API 23 device. |
| `unit-converter` | 单位换算 | Passed | Categories, units, input, pressure bases, swap, history/favorite | Expanded engineering unit pool; local contract, API 23 build, and full phone acceptance passed. |
| `pipe-diameter-calculation` | 管径计算 | Local passed; device deferred | Three reverse modes, decimal input, warning, history/favorite | Formula/reference, decimal controls, high-velocity warning, local contract, and regression passed; phone acceptance deferred until all local audits complete. |
| `concentration-converter` | 浓度换算 | Local passed; device deferred | Units, medium/common presets, decimal input, exchange, estimate warnings | Reviewed mol/L formula retained; decimal fields, quantity-preserving exchange, and stale-result reset corrected; local regression passed. |
| `media-property-query` | 介质属性查询 | In progress | Media/property selection, 1D/2D interpolation, decimal input, source/warnings | Domain reference cases reviewed; decimal controls and stale-result reset corrected; contract and interpolation-boundary audit pending. |

## Audit Log

### `saturated-steam`

- Input contract: pressure is absolute MPa and temperature is degC; the ArkUI field uses `InputType.NUMBER_DECIMAL`.
- Validation: finite, positive input and data-table bounds are enforced in the pure domain module.
- Calculation: table lookup and linear interpolation are pure; source status remains `partial` and the near-critical warnings remain mandatory.
- Correction: latent heat is derived from the displayed vapor/liquid enthalpies so `r = h_vap - h_liq` remains true in the result card and formula trace.
- Automated evidence: the `0.15 MPa` interpolation regression covers table interpolation, enthalpy values, latent heat, and the interpolation warning; `bash scripts/ai/check.sh` passed after the correction.
- Device evidence on `192.168.0.101:43859`: the signed HAP installed, route smoke passed, the `TextInput` accepted `0.15`, the result card rendered `109.9`, favorite state toggled and restored, and history displayed `P=0.15 MPa`.
- Remaining engineering boundary: the bundled table is explicitly `partial` source status. It remains suitable for initial engineering lookup only; certified steam tables or a full IAPWS-IF97 implementation are required for final design.

### `unit-converter`

- Category and data audit: added area, volume, mass flow, separate actual/standard volume flow, velocity, temperature difference, density, dynamic/kinematic viscosity, thermal conductivity, heat-transfer coefficient, energy, and force. Standard flow does not silently convert to actual flow.
- UI state audit: `UnitInput` now receives reactive selected-unit and unit-list properties; category selection resets both unit selections to category defaults, clears stale output, and accepts decimal input.
- Action audit: exchange is a pure domain operation that converts the current value into the former target unit, swaps units and pressure bases, refreshes the result, and intentionally does not create history.
- Pressure audit: source and target gauge/absolute bases are independent; SI output is explicitly absolute pressure.
- Local evidence: `audit_unit_converter_contract.ps1`, `bash scripts/ai/check.sh`, API 23 signed HAP build, and Hypium regression all passed.
- Device evidence on `192.168.0.101:43859`: route entry passed; switching to `速度` rendered `m/s` and `km/h` with no stale `mm`; exchange rendered `3.6 km/h -> 1 m/s`; `1 MPa(g) -> kPa(a)` rendered `1101.325`, the absolute-SI label, and pressure trace; the history record persisted; favorite toggled/restored; and back returned to 首页.

### `pipe-diameter-calculation`

- Formula/reference audit: the three `Q=v*pi*D^2/4` reverse calculations match the reference implementation and its engineering-review pass.
- Correction: every direct numeric control uses `InputType.NUMBER_DECIMAL`; high-velocity warning now applies to the calculated output in all three modes, including the velocity reverse mode.
- Local evidence: added deterministic diameter/flow/velocity, high-velocity, formatting, and validation cases; `audit_pipe_diameter_contract.ps1` and full `check.sh` passed.
- Device status: latest HAP installed, but the API 23 device entered developer-mode lock screen. `aa start` returns `10106102`, so no phone UI result is recorded until the screen is manually unlocked.

### `gravity-flow` - Local Closure

- Formula audit: bounded bisection solves Bernoulli/Darcy/Colebrook with local K included, closing the reference review defect. Convergence residual and iteration cap are explicit.
- Data correction: five medium tables retain range validation; a missing concentration grid point now fails explicitly instead of falling back to the first concentration.
- UI correction: seven decimal controls and all medium/input edits clear stale results; duplicate root height was removed. Loss split, properties, trace, source, warnings, history, favorite, and back remain wired.
- Local evidence: `audit_gravity_flow_contract.ps1`, API 23 build/sign, and full Hypium regression are required as the closing gate. Phone acceptance remains deferred.

### `fitting-resistance` - Local Closure

- Data audit: 21 fitting records; globe and lift-check valves retain corrected conservative `K=8` values and partial-source/vendor-review warning.
- Logic audit: fitting quantities are positive integers; K and Le/D accumulation, optional complete hydraulic triplet, equivalent length, dynamic pressure, and local pressure loss are deterministic.
- Action correction: all three type/quantity/enable controls, hydraulic toggle, and hydraulic inputs clear stale results. Quantity keeps integer input; hydraulic fields accept decimals; selector labels match options and themes.
- Local evidence: `audit_fitting_resistance_contract.ps1`, API 23 build/sign, and full Hypium regression are required as the closing gate. Phone acceptance remains deferred despite prior representative device evidence.

### `pipe-pressure-drop` - Local Closure

- Formula/unit audit: Darcy-Weisbach, laminar `64/Re`, Colebrook fixed-point iteration, local K, and signed elevation terms use consistent SI conversions. Roughness and inside diameter share mm units for relative roughness.
- Behavior correction: descending lines that overcome losses now emit `NET_PRESSURE_GAIN`. Transitional, high-velocity, and pressure-grade warnings remain explicit.
- UI correction: all eight controls accept decimals; every input/preset edit clears stale result; duplicate root height was removed. Result components, trace, source, history, favorite, and back remain wired.
- Local evidence: `audit_pipe_pressure_drop_contract.ps1`, API 23 build/sign, and full Hypium regression are required as the closing gate. Phone acceptance remains deferred.

### `velocity-reference` - Local Closure

- Data audit: all 18 reviewed Crane/process-handbook records are shared with Standard DN checks. The default result now displays every record instead of silently truncating after eight.
- Filter audit: media and condition selectors are data-derived and validated; valid combinations use conjunctive filtering and emit `NO_MATCH` when empty.
- UI/action audit: filter edits clear stale output; validation, complete result, source, trace, warning, history, favorite, and back paths remain wired; duplicate root height was removed.
- Local evidence: `audit_velocity_reference_contract.ps1`, API 23 build/sign, and full Hypium regression are required as the closing gate. Phone acceptance remains deferred.

### `reynolds-number` - Local Closure

- Functional expansion: supports both `Re=rho*v*D/mu` and `Re=v*D/nu`, with basis-specific validation and result labels. Presets provide paired density/dynamic viscosity and derived kinematic viscosity.
- Formula/threshold audit: reference-reviewed 2300/4000 boundaries are exact. Dynamic and kinematic water cases produce the same Reynolds number; low-turbulent and very-high warnings are covered.
- UI correction: basis-specific fields and units, decimal controls, theme-aware basis actions, stale-result clearing, and duplicate root height are covered. Result, trace, source, history, favorite, and back remain wired.
- Local evidence: `audit_reynolds_contract.ps1`, API 23 build/sign, and full Hypium regression are required as the closing gate. Phone acceptance remains deferred.

### `standard-dn-recommend` - Local Closure

- Selection audit: filters the source-marked GB/HG/ASME records, then chooses the smallest actual inside diameter not below the calculated requirement. Schedule filtering remains exact.
- UI correction: optional flow parsing now distinguishes blank from invalid/non-positive input; both numeric controls accept decimals; every standard/schedule/medium/input edit clears stale result; duplicate root height was removed.
- Boundary audit: excessive ID margin, velocity range, no match, invalid ID/flow, and schedule validation have deterministic cases. Candidate dimensions, source, trace, history, favorite, and back remain wired.
- Local evidence: `audit_standard_dn_contract.ps1`, API 23 build/sign, and full Hypium regression are required as the closing gate. Phone acceptance remains deferred.

### `ph-calculator` - Local Closure

- Formula correction: weak acid/base now solve material and charge balance with `Kw` by monotonic bisection, preventing ultra-dilute weak acid/base from crossing to the wrong side of neutral pH. Strong modes retain their analytical water-autoionization correction.
- Input integrity: Ka/pKa and Kb/pKb are mutually exclusive in validation and UI state; editing one clears the other. Buffer ratio boundaries remain explicit.
- UI correction: decimal controls and stale-result clearing cover every mode; duplicate root height was removed. Five modes retain result, trace, source, warning, history, favorite, and back behavior.
- Local evidence: `audit_ph_calculator_contract.ps1`, API 23 build/sign, and full Hypium regression are required as the closing gate. Phone acceptance remains deferred.

### `solution-preparation` - Local Closure

- Formula audit: dilution uses `C1*V1=C2*V2`; mixing uses `(CA*VA+CB*VB)/(VA+VB)`. Supplying both dilution targets invokes a material-balance check and reports the physically achievable final concentration.
- UI correction: all eight controls now accept decimals, every edit clears stale result state, mode actions use the active theme, and duplicate root height was removed.
- Boundary audit: consistent and inconsistent dual targets, target direction, solvent stream, two zero-concentration streams, and missing targets are covered. Volume additivity and common-unit assumptions remain explicit.
- Local evidence: `audit_solution_preparation_contract.ps1`, API 23 build/sign, and full Hypium regression are required as the closing gate. Phone acceptance remains deferred.

### `gas-density` - Local Closure

- Formula audit: uses `rho=P*M/(R*T)` with explicit Pa/g-to-kg conversion, `R=8.314462618`, kelvin, and `kPa(abs)`. Reference checks for air and hydrogen at 20 degC/1 atm agree with the engineering review.
- Integrity correction: built-in gas identity now owns its preset molar mass, preventing a result labeled as air/oxygen/etc. from silently using an edited incompatible molar mass. Only custom gas accepts editable molar mass and retains source-required status.
- UI/boundary audit: decimal input and stale-result clearing cover molar mass, temperature, and pressure; duplicate root height was removed. High pressure, low temperature, non-standard pressure, and hard scope limits have deterministic regressions.
- Local evidence: `audit_gas_density_contract.ps1`, API 23 build/sign, and full Hypium regression are required as the closing gate. Phone acceptance remains deferred until the local queue is complete.

### `pipe-spec-lookup` - Local Closure

- Data audit: the ArkTS lookup reuses the source-marked GB/T 17395, HG/T 20553, and ASME B36 tables. Reference review evidence verifies ASME DN50 Sch40, HG DN100 Sch40, and sampled GB Sch40 records.
- Domain audit: DN matching requires a positive integer; NPS matching accepts quoted/fractional values plus common `NPS` and inch suffix forms; schedule filtering is exact; a missing size emits `NO_MATCH` and never selects a nearest nominal size.
- UI/action audit: standard or DN/NPS mode changes reset dependent selectors and stale result state. The mode control follows the active theme; history, favorite, source, trace, warning, and back actions remain wired.
- Local evidence: GB/HG/ASME reference cases, NPS normalization, fractional NPS, invalid DN, unsupported schedule, and no-match regressions pass. `audit_pipe_spec_lookup_contract.ps1` is part of the default quality gate. Phone acceptance is deferred until all local audits finish.

### `media-property-query` - Local Closure

- Data/interpolation audit: temperature-only media use linear interpolation; solution media use bilinear interpolation. A missing two-dimensional corner now raises an explicit data/calculation error instead of silently selecting a nearest concentration point.
- UI/state audit: temperature and concentration share a decimal-enabled input builder. Changing medium, property, temperature, or concentration clears an older result. A defensive calculation-error state prevents a future malformed data table from terminating the page.
- Boundary audit: solution concentration remains required; unsupported properties are rejected; extrapolation is labeled; hazardous-media warnings remain; gas values keep the explicit 1 atm pressure-basis warning.
- Local evidence: the `25 degC`, `28 wt%` NaOH bilinear regression (`1300 kg/m3`), `audit_media_property_contract.ps1`, API 23 build/sign, and Hypium regression all pass. Phone acceptance is deferred until all local audits finish.

### `concentration-converter`

- Formula audit: `wt%=c*M*100/rho` and its inverse match the source engineering-review correction; existing HCl, NaOH, ppm, vol%, and Baumé tests pass.
- UI/action audit: all three numeric fields accept decimals; input or property edits clear stale result; unit exchange converts the displayed amount, reverses selectors, refreshes the result, and intentionally avoids a history write.
- Boundary audit: vol% and Baumé remain explicitly estimate-only; custom properties keep `source_required` status.
- Local evidence: full API 23 build/sign and Hypium regression passed after the changes. Phone acceptance is deferred until all local audits finish.

### `hydraulic-gradient` - Local Closure

- Formula/geometry audit: Manning flow and reverse-slope equations are consistent across rectangular, trapezoidal, and circular sections. Half-full and full circular segment boundaries expose correct area, wetted perimeter, hydraulic radius, and top width.
- UI/action correction: all numeric controls accept decimals; preset, shape, target, and input edits clear stale state. Manual shape or roughness edits explicitly change the preset label to `自定义`, preventing a stale preset name from misrepresenting calculation inputs. Duplicate root height was removed.
- Boundary audit: circular depth may equal but not exceed diameter; non-finite values and invalid shape/target fail validation. Flow-to-slope round trip and low-velocity/steep-slope warnings have deterministic regressions.
- Local evidence: `audit_hydraulic_gradient_contract.ps1`, API 23 signed assemble, and the Hypium suite pass with no hidden assertion failures (`lines=72.89%`, `functions=62.72%`, `branches=67.76%`). Phone acceptance remains globally deferred.

### `pipe-wall-thickness` - Local Closure

- Standards audit: replaced obsolete `GB/T 20801.3-2020` with current `GB/T 20801.1-2025`, effective 2026-05-01. The current official formula and applicability conditions were checked against the national-standard text; ASME is identified as B31.3-2024.
- Formula correction: changed the migrated denominator from `2*S*E+P*Y` to `2*(S*quality*W+P*Y)`, added weld strength reduction W and other thickness allowance A, and retained corrosion plus manufacturing negative-tolerance compensation.
- Product-integrity correction: the output now says `所需名义厚度` and always warns that an actual purchasable Schedule/series has not been selected. Thick-wall and high pressure-to-strength scope limits are explicit.
- UI/boundary audit: nine decimal inputs, current-standard selector, stale-result clearing, factor/allowance/tolerance validation, source, trace, warnings, history, favorite, and back actions are covered.
- Local evidence: current ASME/GB deterministic cases, scope/invalid-input regressions, `audit_pipe_wall_thickness_contract.ps1`, API 23 signed assemble, and Hypium pass (`lines=72.93%`, `functions=62.72%`, `branches=67.85%`). Phone acceptance is deferred.

### `pipe-series-parallel` - Local Closure

- Hydraulic audit: each segment now combines Darcy/Colebrook friction and explicit local K while exposing both loss components. Series continuity and total-head summation remain direct.
- Parallel solver audit: branch flow conservation and relative equal-head convergence are explicit output/gates. Three unequal branches with local K converge with positive flows; laminar `64/Re` remains covered.
- Result-semantics correction: parallel mode no longer displays an equivalent K based on the arbitrary first-branch diameter; it reports only operating-point equivalent resistance. Series mode labels its K/velocity as first-segment referenced.
- UI/action correction: all numeric fields accept decimals; mode/input edits clear stale state; the optional third branch uses an ArkUI switch and its four fields participate in validation/calculation.
- Local evidence: `audit_pipe_series_parallel_contract.ps1`, API 23 signed assemble, and Hypium pass after hidden-failure scanning (`lines=73.55%`, `functions=63.05%`, `branches=68.18%`). Phone acceptance is deferred.

### `water-hammer` - Local Closure

- Formula audit: auto elastic-pipe wave speed, Joukowsky positive pressure rise, critical `2L/a`, wave period `4L/a`, and simplified linear slow-closure ratio are deterministic. Pmax explicitly keeps the P0 pressure basis.
- Contract correction: velocity change is now a positive reduction magnitude; manual mode no longer validates or displays irrelevant auto-only pipe properties. The unused Poisson-ratio control was removed rather than implying a nonexistent formula dependency.
- Preset integrity: built-in fluid/pipe properties are authoritative; editing a property selects a source-required custom preset. Negative-surge, column-separation, cavitation, damping, and complex-system limitations are explicit.
- UI/action correction: all active fields accept decimals; every preset/mode/input edit clears stale state. Auto/manual field visibility, result, warning, trace/source, history, favorite, and back actions are covered.
- Local evidence: `audit_water_hammer_contract.ps1`, API 23 signed assemble, and Hypium pass (`lines=73.67%`, `functions=63.10%`, `branches=68.38%`). Phone acceptance is deferred.

### `pump-power` - Local Closure

- Formula/config audit: hydraulic, shaft, and driver-required power chain is unit-consistent. Efficiency and safety-factor table boundaries match the reviewed project config and are always identified as estimates when auto-selected.
- Safety correction: requirements above the 1000 kW output-series ceiling no longer return an undersized 1000 kW recommendation. The result shows the actual calculated requirement and requires manufacturer selection.
- Source/result audit: IEC 60072-1:2022 is identified as the dimensions/output-series source. Motor grade selection remains smallest adequate listed output; margin and estimate sources are visible.
- UI/action correction: five decimal controls and all edits clear stale state. Result, warning, trace/source, history, favorite, and back paths remain wired.
- Local evidence: `audit_pump_power_contract.ps1`, API 23 signed assemble, and Hypium pass (`lines=73.97%`, `functions=63.21%`, `branches=68.54%`). Phone acceptance is deferred.

### `pump-head` - Local Closure

- Formula correction: expanded the outlet-only reference approximation to full Bernoulli velocity-head difference `(v2^2-v1^2)/(2g)`. Signed elevation and pressure terms, non-negative losses, and directional non-positive totals remain explicit.
- UI/semantics correction: added inlet velocity, labeled z2-z1 and P2-P1, and stated the same pressure-basis requirement. Seven decimal controls and all edits clear stale state.
- Boundary/action audit: equal inlet/outlet velocity cancellation, deceleration, negative total head, negative velocity/loss, source/trace/warnings, history, favorite, and back are covered.
- Local evidence: `audit_pump_head_contract.ps1`, API 23 signed assemble, and Hypium report have no hidden assertion errors (`lines=73.97%`, `functions=63.21%`, `branches=68.54%`). Phone acceptance is deferred.

### `head-pressure` - Local Closure

- Formula audit: density-dependent `P=rho*g*H` conversion is symmetric and exposes kPa/bar/MPa. Zero is now accepted as a valid physical magnitude; negative magnitude and invalid mode/density remain rejected.
- UI/action correction: both controls use decimal input; mode/value/density changes clear stale state; duplicate root height was removed. Result, warning, trace/source, history, favorite, and back remain wired.
- Boundary audit: water/non-water, zero, round-trip, uncommon density, unsupported mode, and non-finite density have deterministic coverage.
- Local evidence: `audit_head_pressure_contract.ps1`, API 23 signed assemble, and Hypium pass (`lines=74.01%`, `functions=63.21%`, `branches=68.66%`). Phone acceptance is deferred.

### `npsha` - Local Closure

- Formula/measurement audit: `P1` is now explicitly the upstream free-surface absolute pressure, preventing suction-flange pressure from being combined with duplicate `z-hf` terms. Signed static head, non-negative friction, and vaporization boundary remain explicit.
- Property integrity: each built-in medium owns density/Pv at 20 degC and rejects a mismatched temperature. Manual density/Pv edits select custom and require a traceable same-temperature property source.
- Safety correction: safe status now requires both `NPSHa-NPSHr >= 1.0 m` and `NPSHa/NPSHr >= 1.3`; either criterion failing produces review status and a warning. Missing NPSHr never claims safety.
- UI/action correction: all fields use decimal input; preset/property/input edits clear stale state; result, source, warnings, trace, history, favorite, and back remain wired.
- Local evidence: reference/split-criterion/preset/custom/validation regressions, `audit_npsha_contract.ps1`, API 23 signed assemble, and Hypium pass with no hidden assertion errors (`lines=74.15%`, `functions=63.30%`, `branches=68.85%`). Phone acceptance is deferred.

### `pump-affinity` - Local Closure

- Functional expansion: target speed, flow, head, or pump shaft power can now drive a single consistent speed-ratio solution; every mode returns target speed/flow/head/power and all three affinity ratios.
- Engineering-scope correction: P means pump shaft power, not motor nameplate power. The result is a homologous point under unchanged geometry/medium/near-constant efficiency and explicitly requires pump/system curve review for the actual operating point.
- Warning/boundary audit: any speed increase requires overspeed/NPSH/mechanical review; changes above, but not exactly at, 20% get the large-change warning. Source status remains partial.
- UI/action correction: selector changes target label/unit and resets a usable mode-specific default; all numeric controls are decimal and all edits clear stale state. Result, warning, trace/source, history, favorite, and back remain wired.
- Local evidence: four-mode, exact-boundary, warning, and invalid-input regressions plus `audit_pump_affinity_contract.ps1`, API 23 signed assemble, and Hypium pass (`lines=74.16%`, `functions=63.28%`, `branches=68.72%`). Phone acceptance is deferred.

### `fan-power` - Local Closure

- Formula correction: total-pressure air power, fan shaft power, transmission input power, and required motor output are now separate stages. Fan total efficiency and transmission efficiency no longer collapse into a misleading single shaft-power value.
- Selection safety: the shared verified IEC motor table extends to 1000 kW; requirements above the ceiling return no recommendation and show the required output with a danger warning instead of a rounded pseudo-standard grade.
- Source/basis audit: GB/T 1236-2017 remains current and ANSI/AMCA 210-25 supersedes the old 2016 reference. Total pressure must match total efficiency; project default transmission/factor values are source-marked and warned when omitted.
- UI/action correction: labels reflect total-pressure and transmission semantics; all controls accept decimals and every edit clears stale state. Result, warning, trace/source, history, favorite, and back remain wired.
- Local evidence: separated-chain/default/grade-boundary/over-range/efficiency/invalid regressions, `audit_fan_power_contract.ps1`, API 23 signed assemble, and Hypium pass (`lines=74.53%`, `functions=63.40%`, `branches=68.99%`). Phone acceptance is deferred.

### `npsh-margin` - Local Closure

- Safety consistency correction: safe status now requires the same absolute `>=1.0 m` and ratio `>=1.3` gates as `npsha`; the former 10%..30% automatic-safe state is removed. Zero NPSHa is a valid unsafe physical case.
- Specific-speed scope: SI input convention is explicit, double suction applies Q/2 only to S, and the inherited 252 threshold is marked partial screening guidance rather than a hard API 610 acceptance value.
- Duty contract: NPSHa and NPSHr must describe the same flow, speed, impeller, and medium. Both criteria, margin percentage, Qeff, and S are visible.
- UI/action correction: all numeric controls accept decimals; the double-suction action and every edit clear stale state. Result, warning, trace/source, history, favorite, and back remain wired.
- Local evidence: default/double-suction/split-criterion/inclusive-boundary/zero/source/invalid regressions, `audit_npsh_margin_contract.ps1`, API 23 signed assemble, and Hypium pass (`lines=74.66%`, `functions=63.44%`, `branches=69.07%`). Phone acceptance is deferred.

### `vertical-tank` - Local Closure

- Geometry/scope audit: verified vertical-cylinder area/volume and clarified D/H/h as internal straight-shell dimensions. Heads, cone bottoms, internals, skirts, and dead volume remain explicitly excluded.
- Inventory correction: blank concentration no longer defaults to 100 wt% or fabricates active mass; it returns undefined/`--`. Explicit zero concentration and empty/full levels remain valid.
- Boundary audit: 10% and 90% are inclusive no-warning boundaries; values outside trigger low/high notices. Freeboard height/volume and source status are visible.
- UI/action correction: all controls accept decimals; every edit clears stale state. Result, warning, trace/source, history, favorite, and back remain wired.
- Local evidence: nominal/blank/zero/empty/full/warning-boundary/invalid regressions, `audit_vertical_tank_contract.ps1`, API 23 signed assemble, and Hypium pass (`lines=74.95%`, `functions=63.60%`, `branches=69.32%`). Phone acceptance is deferred.

### `horizontal-tank` - Local Closure

- Formula correction: replaced the circular-segment shortcut for partial 2:1 ellipsoidal heads with the half-ellipsoid analytic fill fraction. At h=0.5R the corrected one-head volume is `0.163625 m3` instead of the former approximately 25%-high value.
- Standard/source correction: replaced obsolete GB/T 25198-2010 with current GB/T 25198-2023. Ellipsoidal/no-head paths are verified; dished mode is dynamically `partial` and warns that real crown/knuckle/flange dimensions are required.
- Boundary audit: half/quarter/complement symmetry, no-head, empty/full, source status, and invalid head/level/density are deterministic.
- UI/action correction: all controls accept decimals; all edits clear stale state; head selector uses the active brand token. Result, warning, trace/source, history, favorite, and back remain wired.
- Local evidence: corrected analytic and symmetry regressions, `audit_horizontal_tank_contract.ps1`, API 23 signed assemble, and Hypium pass (`lines=75.06%`, `functions=63.69%`, `branches=69.54%`). Phone acceptance is deferred.

### `spherical-tank` - Local Closure

- Geometry audit: spherical-cap liquid volume, empty/full and upper/lower complement relationships are deterministic and source-scoped to an ideal internal sphere.
- Functional expansion: added liquid-wetted and dry inner-surface areas alongside total sphere area; explicitly excludes attachments and the liquid free surface.
- Boundary audit: empty/half/full, quarter/complement area and volume, high/low warnings, invalid level/diameter/density, mass, and partial source status are covered.
- UI/action correction: all controls accept decimals and edits clear stale state. Result, warning, trace/source, history, favorite, and back remain wired.
- Local evidence: `audit_spherical_tank_contract.ps1`, API 23 signed assemble, and Hypium pass (`lines=75.09%`, `functions=63.69%`, `branches=69.63%`). Phone acceptance is deferred.

### `rectangular-tank` - Local Closure

- Geometry/scope audit: linear base-area/level-volume and inventory are deterministic; rounded corners, sloped bottoms, internals, nozzles, supports, and dead volume remain excluded and source-partial.
- Functional completion: added freeboard height alongside empty volume. Empty/full and exact 10%/90% warning boundaries are covered.
- UI/action correction: all controls accept decimals and every edit clears stale state. Result, warning, trace/source, history, favorite, and back remain wired.
- Local evidence: `audit_rectangular_tank_contract.ps1`, API 23 signed assemble, and Hypium pass (`lines=75.09%`, `functions=63.69%`, `branches=69.63%`). Phone acceptance is deferred.

### `tank-wall-thickness` - Local Closure

- Formula/standard correction: replaced obsolete GB 150.3-2011 and erroneous `-0.5P` denominator with current GB/T 150.3-2024 internal-diameter `2[σ]tφ-Pc`; added the `Pc<=0.4[σ]tφ` formula-scope gate.
- Thickness-chain completion: design temperature and material trace allowable stress; corrosion and material negative-deviation additions are separate; the required minimum nominal thickness precedes plate-grade selection.
- Selection safety: above-table requirements return no listed grade and display the requirement instead of an arbitrary rounded pseudo-standard thickness. Certified/source warnings remain mandatory.
- UI/action correction: all numeric controls accept decimals; every numeric/material edit clears stale state. Result, warning, trace/source, history, favorite, and back remain wired.
- Local evidence: current-formula/addition/scope/low-phi/over-table/invalid regressions, `audit_tank_wall_thickness_contract.ps1`, API 23 signed assemble, and Hypium pass (`lines=75.27%`, `functions=63.81%`, `branches=69.81%`). Phone acceptance is deferred.

### `control-valve-cv` - Local Closure

- Formula/input correction: liquid `FL` and gas/steam `xT` are explicit mandatory valve-specific inputs and drive both choked-flow branches; phase constants are no longer hidden inside the calculator.
- Preset integrity: every manual edit or phase switch marks the form custom, removes the preset identity, and clears stale output. Hazardous-medium warnings therefore only apply to an unchanged matching preset.
- Source/scope audit: ANSI/ISA-75.01.01-2012 remains in ISA's current catalog; the simplified implementation stays `partial`, always requires manufacturer coefficient/curve review, and retains the steam ideal-gas warning.
- UI/action correction: all controls accept decimals; invalid non-empty optional text reaches validation. Result, source/warnings, trace, history, favorite, back, and phase/preset actions remain wired.
- Local evidence: liquid/gas/steam, FL/xT choke sensitivity, preset/custom integrity, invalid coefficients and non-finite optional-property regressions plus `audit_control_valve_cv_contract.ps1`; API 23 signed assemble and Hypium passed (`lines=75.42%`, `functions=63.81%`, `branches=70.09%`). Phone acceptance is deferred.

### `choked-flow` - Local Closure

- Formula/boundary audit: preserved the verified inclusive `x>=Fk*xT` rule, added tolerance at the exact boundary, theoretical critical downstream pressure, signed margin, and explicit unreachable-threshold handling.
- Property integrity: constrained k to `(1,2]`, source-marked typical presets, rejected unknown/mismatched preset identities, and made manual k edits select custom.
- UI/action correction: all controls accept decimals and every selector/input edit clears stale state. Result, source/warnings, trace, history, favorite, and back remain wired.
- Local evidence: nominal/near/exact/choked/P2-zero/unreachable/preset-mismatch/invalid regressions plus `audit_choked_flow_contract.ps1`; API 23 signed assemble and Hypium passed (`lines=75.46%`, `functions=63.81%`, `branches=70.17%`). Phone acceptance is deferred.

### `orifice-meter` - Local Closure

- Standard/formula correction: upgraded withdrawn ISO 5167-2:2003 to current 5167-1/2:2022, corrected Reader-Harris `M2'`, added the <71.12 mm term, and replaced the simplified permanent-loss estimate with the coefficient-aware relation.
- Scope/convergence safety: hard-gated D to 50..1000 mm, constrained gas k, exposed convergence, and dynamically marks beta/Re/non-converged outputs `source_required`.
- UI/action correction: all controls accept decimals; every mode/phase/tap/input edit clears stale state and selectors use the active brand token. Result, source/warnings, trace, history, favorite, and back remain wired.
- Local evidence: corrected forward/reverse/gas/small-pipe/round-trip/beta/Re/invalid regressions plus `audit_orifice_meter_contract.ps1`; API 23 signed assemble and Hypium passed (`lines=75.56%`, `functions=63.81%`, `branches=70.32%`). Phone acceptance is deferred.

### `safety-valve-relief` - Local Closure

- Safety/formula correction: updated API 520 Part I to 10th Edition and API 521 to current 7th; gas/fire now require downstream absolute pressure and reject noncritical flow rather than misusing the critical equation.
- Correction-chain completion: added gas/fire Kc and liquid Kw/Kc to the actual area equations and outputs; coefficient/source warnings remain mandatory.
- UI/action correction: all controls accept decimals and the shared input builder clears stale state for every edit; mode changes also reset state and use the active brand token. Result, source/danger warnings, trace, history, favorite, and back remain wired.
- Local evidence: three modes, exact/noncritical gas, Kw/Kc, backpressure and invalid regressions plus `audit_safety_valve_relief_contract.ps1`; API 23 signed assemble and Hypium passed (`lines=75.61%`, `functions=63.98%`, `branches=70.32%`). Phone acceptance is deferred.

### `prv-sizing` - Local Closure

- Product/safety correction: renamed the tool as pressure-reducing control-valve Cv sizing and added a danger warning that it is not pressure-relief-device sizing.
- Formula/property completion: all phase properties and FL/xT are explicit; both liquid and compressible branches report critical P2/reachability and use inclusive exact boundaries.
- UI/action correction: phase changes now install coherent complete defaults; all controls accept decimals, invalid optional text reaches validation, and every edit clears stale state. Result, source/warnings, trace, history, favorite, and back remain wired.
- Local evidence: all phases, exact/choked/unreachable, explicit properties and invalid regressions plus `audit_prv_sizing_contract.ps1`; API 23 signed assemble and Hypium passed (`lines=75.68%`, `functions=63.76%`, `branches=70.69%`). The full valve/control module is locally closed. Phone acceptance is deferred.

### `heat-conduction` - Local Closure

- Physical-boundary correction: zero dT is now a valid zero-duty state; positive/negative/zero direction is explicit while Fourier plane-wall resistance remains deterministic.
- Property integrity: added mean material temperature, preset/k mismatch validation, custom-on-k-edit behavior, source status, and preset temperature-exceedance warning.
- UI/action correction: all controls accept decimals and every material/input edit clears stale state. Result, source/warnings, trace, history, favorite, and back remain wired.
- Local evidence: reference/insulation/signed/zero/material-temperature/property-mismatch/flux-boundary/invalid regressions plus `audit_heat_conduction_contract.ps1`; API 23 signed assemble and Hypium passed (`lines=75.70%`, `functions=63.76%`, `branches=70.79%`). Phone acceptance is deferred.

### `exchanger-area` - Local Closure

- Formula audit: verified W/kW normalization and `A=Q/(U*LMTD*Ft)` with explicit effective temperature difference.
- Boundary/source audit: Ft is constrained to `(0,1]`; low-Ft, U-range, preliminary-design, and invalid-input warnings are deterministic.
- UI/action audit: decimal controls, preset/unit/input stale-state clearing, result/source/warnings/trace, history, favorite, and back are wired; removed a duplicate root height modifier in the local closure pass.
- Local evidence: W/kW, correction-factor, U-range, low-Ft, and invalid regressions; `bash scripts/ai/check.sh` passed API 23 compile/package/sign and Hypium (`lines=75.98%`, `functions=63.92%`, `branches=71.04%`). Phone acceptance is deferred.

### `ntu-effectiveness` - Local Closure

- Formula audit: verified parallel, counter, 1-2 shell-and-tube, and both-unmixed cross-flow correlations, including `Cr->0` and `Cr≈1` handling.
- Semantic audit: `Cmin/Cmax/Cr/NTU`, effectiveness, maximum heat-duty coefficient, and actual heat-duty coefficient are distinct W/K outputs; no missing temperature difference is presented as a heat duty.
- UI/action audit: four arrangement buttons and four decimal inputs clear stale output; result/source/warnings/trace, history, favorite, and back are wired; removed the duplicate root height modifier.
- Local evidence: all four arrangement, Cr-near-one, low/high NTU, arrangement warning, and invalid regressions; API 23 build/sign and Hypium are covered by the default repository gate. Phone acceptance is deferred.

### `insulation-thickness` - Local Closure

- Formula audit: verified the plane-wall resistance chain, zero-thickness branch, actual heat-loss/surface-temperature outputs, and explicit exclusion of pipe diameter from the formula.
- Boundary/source audit: material preset source, empty/positive pipe diameter, hot-surface, material-temperature, very-thick, and invalid-input behavior are explicit.
- UI/action audit: all six numeric controls accept decimals; material/input edits clear stale output; optional empty diameter now maps to `undefined` instead of numeric zero; result/source/warnings/trace, history, favorite, and back are wired; removed the duplicate root height modifier.
- Local evidence: rock-wool, glass-wool, zero-thickness, hot-surface/material-limit, and invalid regressions; API 23 build/sign and Hypium are covered by the default repository gate. Phone acceptance is deferred.

### `ht-coefficient-lookup` - Local Closure

- Data/semantics audit: verified seven U reference combinations, min/max/typical outputs, partial source status, reference-only scope, gas-side limiting warning, and steam-condensing assumption warning.
- UI/action audit: default query, explicit query/history, range selector, stale-result clearing on range change, result/source/warnings/trace, favorite, and back are wired; removed the duplicate root height modifier.
- Local evidence: water-water, steam-water, gas-side, formatting, and invalid regressions; API 23 build/sign and Hypium are covered by the default repository gate. Phone acceptance is deferred.

### `fin-tube-ht` - Local Closure

- Formula audit: verified effective outer h, inner-area resistance chain, wall resistance, outer resistance conversion, `U_i`, and corrected `U_o=U_i/(Ao/Ai)` basis.
- Boundary/source audit: zero wall resistance, fin-efficiency/area-ratio thresholds, fouling omission, high wall resistance, and invalid inputs are covered.
- UI/action audit: five decimal controls clear stale output; result/source/warnings/trace, history, favorite, and back are wired; removed the duplicate root height modifier.
- Local evidence: default, zero-wall, warning, formatting, and invalid regressions; API 23 build/sign and Hypium are covered by the default repository gate. Phone acceptance is deferred.

### `heat-loss` - Local Closure

- Formula audit: verified plane-wall conduction/convection resistance, heat-flux and total-W/kW outputs, and outside-surface temperature.
- Boundary/source audit: rock-wool/aerogel presets, high-flux, hot-surface, material-temperature, radiation omission, plane-wall scope, and invalid inputs are covered.
- UI/action audit: six decimal controls and material selection clear stale output; result/source/warnings/trace, history, favorite, and back are wired; removed the duplicate root height modifier.
- Local evidence: rock-wool, aerogel, high-flux, material-limit, formatting, and invalid regressions; API 23 build/sign and Hypium are covered by the default repository gate. Phone acceptance is deferred.

### `lmtd-correction` - Local Closure

- Formula audit: verified Bowman one-shell factor, R=1 limit, two-shell sqrt(F1) approximation, cross-flow approximations, base/corrected LMTD, and arithmetic-limit handling.
- Boundary/source audit: P/R/temperature-crossing limits, low Ft, high P, extreme R, and partial approximation warnings are explicit.
- UI/action audit: type selector and four decimal temperature controls clear stale output; result/source/warnings/trace, history, favorite, and back are wired; removed the duplicate root height modifier.
- Local evidence: default, R=1, two-shell, cross-flow, low-Ft/R-edge, formatting, and invalid regressions; API 23 build/sign and Hypium are covered by the default repository gate. Phone acceptance is deferred.

### `radiation-ht` - Local Closure

- Formula audit: verified Stefan-Boltzmann gray-body heat flux, total duty, equivalent h_rad, parallel/enclosure/general effective-emissivity formulas, and Kelvin conversion.
- Boundary/source audit: emissivity/view-factor fractions, absolute-zero/hot-cold ordering, high temperature/flux/duty, low emissivity/view factor, and geometry approximation warnings are covered.
- UI/action audit: geometry mode and all active decimal controls clear stale output; result/source/warnings/trace, history, favorite, and back are wired; removed the duplicate root height modifier.
- Local evidence: parallel, enclosure, general view-factor, low-emissivity/view-factor, formatting/helper, and invalid regressions; API 23 build/sign and Hypium are covered by the default repository gate. Phone acceptance is deferred.

### `saturated-steam` - Local Closure

- Data/formula audit: verified pressure/temperature query modes, adjacent-point interpolation, latent heat derived from enthalpy difference, vapor specific volume, and near-critical warnings.
- Boundary/source audit: absolute-pressure semantics, table bounds, invalid mode/value, interpolation status, and critical/low-latent-heat warnings are explicit.
- UI/action audit: mode changes and decimal query-value edits clear stale output; explicit query writes history; result/source/warnings/trace, favorite, and back are wired.
- Local evidence: nominal, decimal interpolation, temperature reverse query, critical boundary, formatting, and invalid regressions; API 23 build/sign and Hypium are covered by the default repository gate. Phone acceptance is deferred.

### `superheated-steam` - Local Closure

- Formula audit: verified pressure interpolation to saturation, constant-Cp superheat h/s estimate, saturated-boundary specific volume, and ideal-gas superheated v/rho estimate.
- Boundary/source audit: absolute-pressure/table limits, absolute-zero, below-saturation, low-superheat, high-pressure/high-superheat, and near-critical approximation warnings are explicit.
- UI/action audit: both decimal inputs clear stale output; result/source/warnings/trace, history, favorite, and back are wired; removed the duplicate root height modifier.
- Local evidence: nominal, saturated boundary, high-pressure, formatting, and invalid regressions; API 23 build/sign and Hypium are covered by the default repository gate. Phone acceptance is deferred.

### `steam-consumption` - Local Closure

- Formula audit: verified Q/enthalpy/efficiency units, enthalpy drop, theoretical and actual kg/h, t/h conversion, and scope assumptions.
- Boundary/source audit: efficiency and enthalpy-drop limits, low-efficiency/low-drop/large-consumption warnings, and invalid inputs are covered.
- UI/action audit: four decimal inputs clear stale output; result/source/warnings/trace, history, favorite, and back are wired; removed the duplicate root height modifier.
- Local evidence: default, 100%-efficiency, warning, formatting, and invalid regressions; API 23 build/sign and Hypium are covered by the default repository gate. Phone acceptance is deferred.

### `lmtd-calc` - Local Closure

- Formula audit: verified counter-flow and parallel-flow terminal mappings, logarithmic LMTD, AMTD comparison, and the near-equal arithmetic-limit branch.
- Boundary audit: positive terminal differences, monotonic hot/cold profiles, temperature crossing, small approach, and AMTD approximation warnings are covered.
- UI/action audit: all four temperature controls accept decimals; flow mode and inputs clear stale output; result/source/warnings/trace, history, favorite, and back are wired; removed the duplicate root height modifier.
- Local evidence: counter/parallel/equal/near-equal/small-approach/invalid regressions; `bash scripts/ai/check.sh` is the repository verification baseline. Phone acceptance is deferred.

### `condensate-load` - Local Closure

- Formula audit: verified steady `m=Q*3600/hfg`, design load-factor multiplication, kg/h to t/h conversion, and explicit heat-duty/latent-heat units.
- Boundary/source audit: positive finite inputs, load-factor upper scope, low/high factor, unusual latent heat, large load, and steam-trap sizing limitations are covered.
- UI/action audit: three decimal controls clear stale output; result/source/warnings/trace, history, favorite, and back remain wired; removed the duplicate root `.height('100%')` modifier.
- Local evidence: default, factor-one, warning, formatting, and invalid regressions; API 23 build/sign and Hypium are covered by the repository gate. Phone acceptance is deferred.
