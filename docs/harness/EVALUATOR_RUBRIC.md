# Evaluator Rubric

## Pass

- Harness exists and points to the current V1 scope.
- Project has a recognizable HarmonyOS Stage structure.
- `unit-converter` supports length, pressure, temperature, flow, and common engineering unit categories.
- `concentration-converter` supports wt%, mol/L, g/L, ppm, vol%, and Baume conversions, uses the reviewed mol/L to wt% formula, emits estimate warnings for vol% and Baume conversions, and has deterministic checks for HCl, NaOH, ppm, vol%, and Baume cases.
- `solution-preparation` supports dilution by target concentration, dilution by target volume, two-solution mixing, material-balance mismatch warnings when target concentration and target volume are inconsistent, zero-concentration solvent in mix mode, and deterministic validation checks.
- `ph-calculator` supports strong acid, strong base, weak acid, weak base, and buffer calculations at 25 degC, includes water-autoionization correction for very dilute strong acid/base cases, uses exact quadratic equations for weak acid/base, applies Henderson-Hasselbalch for buffers, emits applicability warnings, and has deterministic checks for all modes plus invalid inputs.
- `media-property-query` supports 10 media property tables, one-dimensional temperature interpolation, two-dimensional temperature-concentration interpolation, dynamic property options, hazard warnings, 1 atm gas pressure-basis warnings, and deterministic checks for water, NaCl, NaOH, HCl, chlorine, and saturated steam.
- `gas-density` supports ideal-gas density `rho=P*M/(R*T)`, gas molar-mass presets, absolute pressure in kPa(abs), absolute temperature in K, high-pressure/low-temperature/non-standard-pressure warnings, and deterministic checks for air, hydrogen, oxygen, invalid inputs, and high-pressure warning behavior.
- `pipe-diameter-calculation` supports the three modes: flow+velocity to diameter, diameter+velocity to flow, and flow+diameter to velocity.
- `reynolds-number` supports density, velocity, diameter, viscosity input plus laminar/transitional/turbulent classification.
- `standard-dn-recommend` supports GB/HG/ASME table lookup, schedule filtering, minimum inner-diameter matching, and optional velocity check.
- `pipe-spec-lookup` supports GB/HG/ASME pipe table lookup by DN or NPS, schedule filtering, source status display, warning on no match, and deterministic checks for GB DN50, HG DN100 Sch40, and ASME NPS 2 Sch40.
- `velocity-reference` supports listing 18 verified velocity references plus media and condition filtering.
- `pipe-pressure-drop` supports Darcy-Weisbach pressure drop, laminar/turbulent friction-factor branches, local loss, elevation loss, roughness presets, and pressure-grade warnings.
- `fitting-resistance` supports K/LeD lookup accumulation, corrected globe/lift-check valve K values from engineering review, equivalent length, optional local pressure drop, and data-source warnings.
- `gravity-flow` supports medium-property interpolation, Bernoulli/Darcy-Weisbach/Colebrook gravity-flow solving, local K losses, convergence reporting, and velocity/local-loss warnings.
- `hydraulic-gradient` supports Manning open-channel calculations for rectangular, trapezoidal, and circular sections, including known-slope-to-flow and known-flow-to-slope modes.
- `pipe-wall-thickness` supports ASME B31.3 / GB/T 20801 reference pressure-thickness formula, corrosion allowance, mill-tolerance compensation, and thick-wall applicability warnings.
- `pipe-series-parallel` supports Darcy-Weisbach/Colebrook head-loss calculations, series loss summation, parallel flow allocation by equal head-loss iteration, convergence reporting, and source/local-loss warnings.
- `water-hammer` supports Joukowsky pressure rise, elastic-pipe wave-speed estimate, manual wave-speed mode, critical closure time, slow-closure pressure estimate, fluid/material presets, and transient-pressure warnings.
- `head-pressure` supports density-aware `P=ρgH` and `H=P/(ρg)` conversion with kPa/bar display.
- `pump-head` supports `H=Δz+ΔP/(ρg)+hf+hm+v²/(2g)` with component output, formula trace, density validation, and engineering warnings.
- `pump-power` supports `Ph=ρgQH/1000`, shaft power, config-based efficiency and safety-factor lookup, IEC motor power grade selection, and warnings for low efficiency or out-of-range standard grades.
- `npsha` supports `NPSHa=(P1-Pv)/(ρg)+z-hf`, common media vapor-pressure presets, optional NPSHr safety-margin checks, ratio output, and cavitation warnings.
- `pump-affinity` supports pump affinity laws for flow, head, and power with formula trace and large speed-change warning.
- `fan-power` supports air power, shaft power, motor power, standard motor grade selection, optional mechanical efficiency and safety factor, and low-efficiency warnings.
- `npsh-margin` supports NPSHa-NPSHr margin, margin percentage classification, suction specific speed, double-suction flow correction, and warnings for low margin or high suction specific speed.
- `vertical-tank` supports vertical cylindrical total volume, liquid volume, fill ratio, freeboard volume, inventory mass, optional active component mass, high/low fill warnings, and deterministic checks for calculation and invalid inputs.
- `horizontal-tank` supports horizontal cylinder segment volume, ellipsoidal/dished/no-head options, engineering-review-corrected partial head volume, fill ratio, inventory mass, dished-head approximation warning, and deterministic checks for calculation and invalid inputs.
- `spherical-tank` supports spherical total volume, spherical-cap liquid volume, empty volume, fill ratio, inventory mass, surface area, high/low fill warnings, partial source-status marking, and deterministic checks for calculation and invalid inputs.
- `rectangular-tank` supports rectangular base area, total volume, liquid volume, empty volume, fill ratio, inventory mass, high/low fill warnings, partial source-status marking, and deterministic checks for calculation and invalid inputs.
- `tank-wall-thickness` supports the GB 150 internal-pressure cylindrical shell thickness estimate, corrosion allowance, standard plate thickness up-selection, certified-review warning, partial source-status marking, and deterministic checks for calculation, invalid denominator, low weld efficiency, and above-table rounding.
- `control-valve-cv` supports ISA 75.01.01 liquid/gas/steam Cv calculations, engineering-review-corrected liquid factor 11.56, gas/steam N6=2.73, choked-flow handling, hazardous-medium warnings, and deterministic checks for liquid, gas, steam, choked flow, and invalid inputs.
- `choked-flow` supports ISA 75.01.01 xT coefficient method, `x=(P1-P2)/P1`, `Fk=k/1.4`, `xcrit=Fk*xT`, choked and near-choked warnings, hazardous gas warnings, and deterministic checks for non-choked, choked, k correction, near-choked, and invalid inputs.
- `orifice-meter` supports ISO 5167-2 / Reader-Harris-Gallagher orifice calculations, explicit upstream absolute pressure, gas expansibility, D-D/2/corner/flange tap presets, diameter-to-flow and flow-to-diameter modes, beta/Re warnings, and deterministic checks for liquid, gas, beta correction, and invalid inputs.
- `safety-valve-relief` supports API 520/API 521 preliminary gas, liquid, and fire relief-area calculations, gas coefficient C, back-pressure correction factor, certified-design warnings, liquid correction warnings, fire scenario warnings, and deterministic checks for gas, liquid, fire, back pressure, and invalid inputs.
- `prv-sizing` supports ISA 75.01.01 preliminary liquid/gas/steam Cv calculations, liquid `FL` and `Pv/Pc` blocked-flow handling, gas/steam `N6=2.73`, `Z` density correction, choked-flow warnings, steam density approximation warning, and deterministic checks for gas, liquid, steam, choked flow, and invalid inputs.
- `heat-conduction` supports Fourier one-dimensional steady-state plane-wall conduction, material k presets, heat-flow/heat-flux/thermal-resistance outputs, assumption warnings, high-heat-flux warning, signed heat-flow direction for negative dT, and deterministic checks for metal, insulation, negative direction, and invalid inputs.
- `convection-ht` supports Newton cooling-law convection heat transfer, explicit preset/manual h source status, h preset integrity and range checks, heat-flow/heat-flux/convection-resistance outputs, valid zero duty, signed heat-flow direction, phase-change scope warnings, a working direction-reversal action, and deterministic boundary/invalid checks.
- `exchanger-area` supports `A=Q/(U*LMTD*Ft)`, W/kW heat-duty conversion, U preset ranges, explicit LMTD correction factor, low-Ft warning, U-range warning, and deterministic checks for kW, W, correction factor, range warning, and invalid inputs.
- `lmtd-calc` supports parallel and counter-flow terminal temperature differences, log-mean temperature difference, arithmetic-limit handling when terminal differences are nearly equal, AMTD error reporting, small-approach warnings, and deterministic checks for counter-flow, parallel-flow, equal-temperature-difference, small-approach, and invalid inputs.
- `ntu-effectiveness` supports parallel-flow, counter-flow, 1-2 shell-and-tube, and cross-flow-both-unmixed NTU-effectiveness correlations, Cmin/Cmax/Cr/NTU outputs, heat-duty-per-K output that does not mislabel the missing temperature difference as Qmax, arrangement and NTU warnings, and deterministic checks for all supported flow arrangements, Cr near 1, low/high NTU, and invalid inputs.
- `insulation-thickness` supports plane-wall insulation thickness from a heat-loss limit, insulation material k presets, zero-thickness no-insulation-needed behavior, surface-temperature output, explicit pipe-diameter-not-in-formula warning, material temperature-limit warning, and deterministic checks for default rock wool, glass wool, no-insulation branch, hot-surface/material-limit warnings, and invalid inputs.
- `ht-coefficient-lookup` supports total heat-transfer coefficient U reference-range lookup, min/max/typical outputs, partial source-status marking, reference-only warning, gas-side limiting warning, steam-condensing assumption warning, and deterministic checks for water-water, steam-water, gas-side, formatting, and invalid inputs.
- `fin-tube-ht` supports fin-tube overall heat-transfer coefficient estimation, effective outer h, inner-area resistance-chain output, corrected outer-area basis `U_o=U_i/(A_o/A_i)`, fouling/area-basis/fin-efficiency warnings, and deterministic checks for default values, zero wall resistance, warning behavior, formatting, and invalid inputs.
- `heat-loss` supports single-layer plane-wall heat-loss estimation, material k presets, heat flux, total heat loss, surface-temperature output, plane-wall/radiation/hot-surface/material-limit warnings, and deterministic checks for default rock wool, aerogel preset, high-flux warnings, material-limit warnings, formatting, and invalid inputs.
- `lmtd-correction` supports Bowman-style LMTD correction-factor calculation, R=1 shell-tube limit handling, 2-shell-pass and cross-flow reference approximations, corrected LMTD output, low-Ft/P/R warnings, and deterministic checks for default one-shell, R=1 limit, two-shell approximation, cross-flow approximations, low-Ft warning, formatting, and invalid inputs.
- `radiation-ht` supports Stefan-Boltzmann gray-body radiation heat transfer, parallel-plate/enclosure/general-view-factor modes, effective emissivity, heat flux, heat duty, equivalent radiation heat-transfer coefficient, geometry/emissivity/high-temperature warnings, and deterministic checks for default parallel plates, enclosure mode, general view-factor mode, low-emissivity/low-view-factor warnings, formatting, helper determinism, and invalid inputs.
- Result UI shows primary result, secondary SI value, formula trace, and warnings.
- Static check script reports SDK absence clearly instead of pretending a build ran.

## Fail

- Production code imports from the Codex skill reference path.
- Cloud/WeChat APIs are carried into HarmonyOS code.
- Calculator logic depends on ArkUI components.
- Secrets, private config, or environment files are committed.
