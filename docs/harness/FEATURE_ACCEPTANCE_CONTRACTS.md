# Feature Acceptance Contracts

## Mandatory Contract For Every Tool

Every tool must independently pass the following contract before it is marked accepted: typed default input; deterministic pure-domain calculation; invalid/boundary validation; explicit units and source status; result card, trace, and warnings; correct history/favorite behavior; ArkTS regression; API 23 build; and a phone flow covering entry, valid calculation, one invalid case, and back navigation. A contract is closed only when its evidence is recorded in `PAGE_AUDIT.md`.

## Unit Converter V2

### Functional Contract

- Categories: length, area, volume, mass, mass flow, actual volume flow, standard volume flow, velocity, pressure, temperature, temperature difference, density, dynamic viscosity, kinematic viscosity, thermal conductivity, heat-transfer coefficient, power, energy, and force.
- Selecting a category immediately replaces both unit selectors with that category's defaults; no unit from the previous category may remain visible or be used in a calculation.
- Decimal input is accepted. Temperature difference permits signed values; absolute temperature rejects below-zero Kelvin equivalents; non-negative categories reject negative values.
- Exchange converts the displayed source value to the former target unit, swaps both unit selectors, swaps pressure input/output bases, immediately refreshes the result, and does not add a history record.
- Pressure has explicit source and target gauge/absolute bases. SI pressure is always displayed as absolute Pa. Standard volume flow is a separate category and warns that conversion to actual volume flow requires temperature, pressure, and compressibility correction.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| `1 m -> mm` | `1000 mm`, SI `1 m` |
| `36 km/h -> m/s` | `10 m/s` |
| `1 m2 -> mm2` | `1000000 mm2` |
| `3.6 t/h -> kg/s` | `1 kg/s` |
| `25 degC -> K` | `298.15 K` |
| `10 degC temperature difference -> degF` | `18 degF` |
| `1 MPa(g) -> kPa(a)` at `101.325 kPa` | `1101.325 kPa(a)` |
| `60 NL/min -> Nm3/h` | `3.6 Nm3/h` plus standard-state warning |
| Exchange after `1 m -> mm` | source `1000 mm`, target `m`, result `1 m`, no new history item |

### Phone Acceptance

- On a real API 23 phone, switch `长度 -> 速度 -> 压力`; verify the two selects show only units from the selected category.
- Enter and calculate the velocity, pressure, and exchange cases above; verify result, SI secondary value, trace, warning, favorite toggle/restore, and one history item for an explicit calculation.

## Contract Lifecycle

Before auditing a new tool, add its tool-specific cases below this document using the same sections. Do not bulk-mark tools accepted based solely on shared UI coverage.

## Pipe Diameter Calculation V2

### Functional Contract

- The three modes solve the same full-pipe relation `Q = v * pi * D^2 / 4`: flow plus velocity to diameter, diameter plus velocity to flow, and flow plus diameter to velocity.
- The page accepts decimal inputs in `m3/h`, `mm`, and `m/s`; mode changes show only the two required inputs, clear stale result/error state, and preserve no hidden input as a calculation dependency.
- All successful modes show the primary answer plus flow, diameter, velocity, area, formula trace, source, warning area, history record, favorite behavior, and back navigation.
- Any calculated velocity below `0.3 m/s` warns about settling/layering. Any calculated velocity above `5 m/s`, including velocity reverse mode, warns about vibration and erosion risk.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| `Q=10 m3/h`, `v=1.5 m/s -> D` | `D=48.56 mm` |
| `D=100 mm`, `v=1.5 m/s -> Q` | `Q=42.41 m3/h` |
| `Q=10 m3/h`, `D=100 mm -> v` | `v=0.35 m/s` |
| `Q=10 m3/h`, `D=20 mm -> v` | `v=8.84 m/s` plus high-velocity warning |
| Missing/zero required input | field validation and no result/history write |

### Phone Acceptance

- On an unlocked API 23 phone, enter a decimal flow or velocity, calculate all three modes, and verify each expected primary result, all secondary values, trace, and warning behavior.
- Verify mode switching hides inactive input fields, favorite toggles/restores, an explicit calculation appears in history, and back returns to 首页.

## Concentration Converter V2

### Functional Contract

- Supports `wt%`, `vol%`, `mol/L`, `g/L`, `ppm`, and Baumé. The reviewed relationships are `wt%=c*M*100/rho` and `c=wt%*rho/(100*M)`.
- Every numeric field accepts decimals. Changing concentration, density, molar mass, medium, unit, or common-concentration selection clears stale result state.
- Unit exchange converts the displayed value to the former target unit, swaps selectors, renders the reverse result without history write, and preserves density/molar mass/medium context.
- `vol%` and Baumé paths always emit estimate warnings; custom media is marked as user-supplied/source-required.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| `1 mol/L` HCl, `rho=1000`, `M=36.46 -> wt%` | `3.646 wt%` |
| `31 wt%` HCl, `rho=1153`, `M=36.46 -> mol/L` | `9.803 mol/L` |
| `10 g/L` NaOH, `rho=1000`, `M=40 -> mol/L` | `0.25 mol/L` |
| `1000 ppm -> g/L` at `rho=1000` | `1 g/L` |
| `vol%` / Baumé conversion | estimate warning |
| invalid density, molar mass, unit, or `Be >= 145` | validation and no result/history write |

### Phone Acceptance

- On an unlocked API 23 phone, use a decimal concentration, select a medium and common concentration, calculate the HCl case, perform unit exchange, and verify reverse result, estimate warnings, favorite/history/back actions.

## Media Property Query V2

### Functional Contract

- Supports water, saturated steam, sulfuric acid, hydrochloric acid, NaCl solution, NaOH solution, chlorine, hydrogen, oxygen, and air. The property selector must show only properties actually supported by the selected table.
- Temperature and concentration controls accept decimal input. Selecting media, property, temperature, or concentration clears any previously rendered result until the user explicitly queries again.
- Pure-domain lookup uses one-dimensional linear interpolation for temperature-only tables and bilinear interpolation for solution temperature-concentration tables. A missing interpolation corner is a calculation/data error, never a silent nearest-point substitution.
- Solution media require concentration. Out-of-table temperature or concentration produces an explicit linear-extrapolation warning. Hazardous media retain their mandatory hazard warning.
- Gas values have an explicit pressure basis. Current gas tables are 1 atm data and must warn that density is not pressure-corrected. Saturated steam exposes only fields supplied by the table.
- Calculation errors must render an in-page error with no history write or stale result. A successful explicit query writes exactly one history record; favorite and back actions remain available.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| Water, `20 degC`, density | `998.2 kg/m3` |
| Water, `22.5 degC`, density | `997.6 kg/m3` by one-dimensional interpolation |
| NaOH, `25 degC`, `28 wt%`, density | `1300 kg/m3` by bilinear interpolation |
| NaCl, `20 degC`, `300 g/L`, viscosity | `1.76 mPa.s` |
| Chlorine, `20 degC`, density | `2.988 kg/m3` plus `PRESSURE_BASIS` warning |
| Solution without concentration or steam viscosity request | validation error and no result/history write |

### Phone Acceptance

- On an unlocked API 23 phone, query water and NaOH using the cases above. Verify decimal entry, primary result, interpolation label, source, trace, and warning banner.
- Change a query condition after a result and confirm the old result disappears. Then query chlorine to verify the 1 atm warning, toggle favorite, check one history item, and return to 首页.

## Pipe Specification Lookup V2

### Functional Contract

- Uses the typed, source-marked GB/T 17395, HG/T 20553, and ASME B36.10M/B36.19M tables. Standard changes reset DN/NPS and schedule selectors so a stale value from another standard cannot be queried.
- Supports exact DN and NPS lookup plus optional schedule filtering. DN must be a positive integer. NPS normalization accepts a quoted value, optional case-insensitive `NPS` prefix, spaces in fractional sizes, and `in`/`inch`/`inches` suffixes.
- Result records expose DN, NPS, schedule, outside diameter, wall thickness, and inside diameter in millimetres. All matched schedules remain in the domain output; the result card may show a bounded preview only when the total count remains explicit.
- Unsupported standards, search modes, and schedules fail validation. A valid query with no data match returns zero records and an explicit `NO_MATCH` warning instead of fabricating a nearest size.
- Selector changes clear stale result state. A successful explicit query creates one history record; favorite and back actions remain available and theme-aware.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| GB, DN50, all schedules | 3 records; Sch40 `OD=60.3`, `WT=3.91`, `ID=52.48 mm` |
| ASME, NPS 2, Sch40 | DN50; `OD=60.33`, `WT=3.91 mm` |
| HG, DN100, Sch40 | `OD=108`, `WT=4`, `ID=100 mm` |
| GB, `NPS 1 1/2 in`, Sch40 | DN40, NPS `1-1/2"` |
| DN `0` or `50.5`, unsupported schedule | validation error and no result/history write |
| Valid DN `999` | zero records plus `NO_MATCH` warning |

### Phone Acceptance

- On an unlocked API 23 phone, switch GB/HG/ASME and DN/NPS modes and confirm dependent selectors reset to values supported by the selected standard.
- Run the GB DN50, ASME NPS 2, and HG DN100 cases. Verify dimensions, source, trace, no-match warning, favorite/history behavior, and back navigation.

## Gas Density V2

### Functional Contract

- Calculates ideal-gas density using `rho=P*M/(R*T)`, `R=8.314462618 J/(mol*K)`, absolute temperature in kelvin, absolute pressure in `kPa(abs)`, and molar mass in `g/mol`.
- Built-in air, nitrogen, oxygen, hydrogen, carbon-dioxide, chlorine, and water-vapor presets own their molar mass. A conflicting caller/UI value must not change the selected preset's physical identity. Only the custom preset accepts editable molar mass and retains `source_required` status.
- All engineering inputs accept decimals. Any preset/input edit clears stale output; a successful explicit calculation writes one history record.
- Pressure above `2 MPa` warns that a real-gas equation or compressibility factor is required. Temperature below `200 K` warns about liquefaction/phase proximity. Pressure away from 1 atm warns against directly reusing 1-atm property tables.
- Temperature above `2000 K` or pressure above `50 MPa`, non-positive absolute temperature/pressure, and invalid custom molar mass fail validation.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| Air, `293.15 K`, `101.325 kPa(abs)` | `1.204 kg/m3` using preset `M=28.97` |
| Hydrogen, same state | `0.0838 kg/m3` |
| Oxygen, same state | `1.330 kg/m3` |
| Air selected with conflicting `M=44.01` | still `1.204 kg/m3`, output `M=28.97` |
| Custom `M=44.01`, same state | `1.830 kg/m3` plus custom-source warning |
| Nitrogen, `190 K`, `200 kPa(abs)` | low-temperature and non-standard-pressure warnings |
| `T=2001 K` or `P=50001 kPa(abs)` | hard-scope validation error |

### Phone Acceptance

- On an unlocked API 23 phone, switch between a built-in gas and custom gas. Verify preset molar mass is read-only, custom molar mass is editable, and all three numeric controls accept decimals.
- Run air, custom, high-pressure, and low-temperature cases; verify result, units, absolute-pressure label, trace, warnings, stale-result clearing, favorite/history, and back navigation.

## Solution Preparation V2

### Functional Contract

- Dilution mode follows `C1*V1=C2*V2` and supports solving final volume from target concentration, final concentration from target volume, or checking both supplied targets against the available source solute.
- When both target concentration and target volume are provided, the actual final concentration is calculated from source material balance. A relative mismatch above `0.1%` emits `MATERIAL_BALANCE_MISMATCH`; the tool never reports an inconsistent requested concentration as achieved.
- Mixing mode follows `Cmix=(CA*VA+CB*VB)/(VA+VB)`. A zero-concentration solvent stream is valid, but both streams cannot be zero concentration.
- Concentration units and volume units must each be internally consistent. Volumes are assumed additive; contraction, heat release, and density change remain explicit assumptions/source boundaries.
- All eight controls accept decimals. Mode/input edits clear stale results; mode actions follow the selected theme. Successful explicit calculations write one history record.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| `C1=1`, `V1=100`, `Ct=0.5` | `V2=200`, diluent `100`, factor `2` |
| `C1=1`, `V1=100`, `Vt=500` | `C2=0.2`, diluent `400` |
| Above source plus `Ct=0.5`, `Vt=200` | balance check, zero relative error, no warning |
| Above source plus `Ct=0.5`, `Vt=500` | actual `C2=0.2` plus mismatch warning |
| `CA=1`, `VA=50`, `CB=2`, `VB=50` | `Cmix=1.5`, volume `100` |
| `CA=10`, `VA=10`, solvent `CB=0`, `VB=90` | `Cmix=1` |
| target concentration not lower, target volume not greater, or both mix concentrations zero | validation error |

### Phone Acceptance

- On an unlocked API 23 phone, run all three dilution solve modes and the mixing case with decimal values. Verify actual balance result, mismatch warning, trace, assumptions, and units.
- Edit an input after calculation and switch modes; verify stale result disappears. Verify favorite/history behavior and back navigation.

## pH Calculator V2

### Functional Contract

- Supports strong acid, strong base, weak monoprotic acid, weak monobasic base, and buffer modes at `25 degC`, with `Kw=1e-14` and explicit limitations for activity, ionic strength, temperature, and polyprotic chemistry.
- Strong modes include water autoionization. Weak modes solve the monotonic material/charge balance including `Kw`; they must approach neutral pH for ultra-dilute solute instead of crossing to the physically wrong side of pH 7.
- Weak acid accepts exactly one of Ka or pKa; weak base accepts exactly one of Kb or pKb. Ambiguous dual input fails validation. Editing one representation in the UI clears the other.
- Buffer mode follows Henderson-Hasselbalch and warns when `[A-]/[HA]` is outside `0.1..10`. Both conjugate concentrations must be positive.
- Numeric controls accept decimals. Any mode/input edit clears stale output. Successful explicit calculations write one history record.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| Strong acid `0.1 mol/L` | `pH=1`, `pOH=13` |
| Strong base `0.01 mol/L` | `pH=12`, `pOH=2` |
| Weak acid `C=0.1`, `Ka=1.8e-5` | `pH=2.88` |
| Weak base `C=0.1`, `Kb=1.8e-5` | `pH=11.12` |
| Weak acid/base `C=1e-12` | approximately neutral (`pH=7.0000`) plus water warning |
| Buffer `pKa=4.76`, equal acid/base | `pH=4.76` |
| Buffer ratio `0.01` | `BUFFER_RATIO_OUT_OF_RANGE` warning |
| Ka+pKa or Kb+pKb together | ambiguity validation error |

### Phone Acceptance

- On an unlocked API 23 phone, run all five modes, including a decimal Ka/pKa workflow and ultra-dilute case. Verify alternate-constant fields clear each other and stale results clear after edits.
- Verify pH/pOH, ion concentrations, method, trace, applicability warnings, favorite/history behavior, and back navigation.

## Standard DN Recommendation V2

### Functional Contract

- Uses source-marked GB/HG/ASME pipe records and recommends the record with actual inside diameter `ID >= calculated ID` and minimum positive ID margin, after optional schedule filtering.
- Calculated ID accepts decimals and must be within `(0,1000] mm`. Optional design flow is truly optional only when blank; a supplied non-finite or non-positive value must fail validation rather than being treated as absent.
- With flow and a selected medium, actual velocity is calculated from the candidate inside diameter. The result warns when velocity is outside the selected engineering range, ID margin exceeds 20%, or no standard record can satisfy the required ID.
- Standard changes reset schedule selection. Standard, schedule, medium, calculated ID, and flow changes clear stale results. Successful explicit calculations write one history record.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| GB, all schedules, calculated `ID=48.56 mm` | DN50 Sch80, actual `ID=49.22 mm` |
| GB Sch40, same ID | DN50 Sch40, actual `ID=52.48 mm` |
| GB Sch40, same ID, water flow `100 m3/h` | velocity out-of-range warning |
| GB Sch40, calculated `ID=11 mm` | ID margin over 20% warning |
| GB calculated `ID=900 mm` | no match plus danger warning |
| supplied flow `-1`, ID `0`, or unsupported schedule | validation error |

### Phone Acceptance

- On an unlocked API 23 phone, switch standards/schedules and verify dependent selection reset. Run the two DN50 cases with decimal ID and optional blank flow.
- Run velocity, margin, and no-match cases; verify candidate dimensions, actual velocity, source, trace, warnings, stale-result clearing, favorite/history, and back navigation.

## Reynolds Number V2

### Functional Contract

- Supports dynamic-viscosity input `Re=rho*v*D/mu` and kinematic-viscosity input `Re=v*D/nu`. Dynamic mode requires positive density and dynamic viscosity; kinematic mode requires positive kinematic viscosity and does not depend on density.
- Velocity is `m/s`, diameter is entered as `mm` and normalized to metres, dynamic viscosity is `Pa*s`, and kinematic viscosity is `m2/s`. Presets populate physically paired density/viscosity values and both paths must produce equivalent Reynolds numbers.
- Regime thresholds are exact: `Re < 2300` laminar, `2300 <= Re < 4000` transitional, and `Re >= 4000` turbulent.
- Turbulent values below `10000` emit a transition-proximity info warning; values above `1e6` emit a very-high-Re warning.
- Basis/input/preset edits clear stale result state. All engineering controls accept decimals; successful explicit calculations write one history record.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| Water `rho=998.2`, `v=1.5`, `D=0.1`, `mu=0.001002` | `Re=149431`, turbulent |
| Same state using `nu=mu/rho` | same `Re=149431` |
| `Re=2300` | transitional |
| `Re=4000` | turbulent plus low-turbulent warning |
| `Re=3000` | transitional |
| viscous case `Re=17` | laminar |
| invalid dynamic or kinematic viscosity | validation error |

### Phone Acceptance

- On an unlocked API 23 phone, switch dynamic/kinematic modes and presets. Verify density appears only for dynamic mode and viscosity labels/units change correctly.
- Run equivalent water cases and exact threshold cases; verify regime, trace equation, warnings, stale-result clearing, favorite/history, and back navigation.

## Velocity Reference V2

### Functional Contract

- Exposes all 18 reviewed medium/condition velocity records shared with Standard DN velocity checks. Default query returns and displays all 18 records, not an undocumented truncated subset.
- Media and condition selector values are validated against the data-derived option lists. Unknown values fail validation.
- Media and condition filters combine conjunctively. A valid combination with no record returns zero results and an explicit `NO_MATCH` warning.
- Every result shows minimum, maximum, and recommended velocity in `m/s`, with Crane TP 410 / chemical-process design handbook source and verified status.
- Filter changes clear stale result. Successful explicit queries write one history record; favorite and back actions remain available.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| all media/all conditions | 18 records displayed |
| water/all conditions | 5 records |
| all media/`DN<=50` | 2 records |
| unknown media or condition | validation error |
| oil/`DN<=50` | zero records plus `NO_MATCH` warning |

### Phone Acceptance

- On an unlocked API 23 phone, query all records and verify the complete list is scrollable. Filter water and a single condition and verify counts/ranges.
- Run a valid no-match combination; verify warning, source, trace, stale-result clearing, favorite/history, and back navigation.

## Pipe Pressure Drop V2

### Functional Contract

- Uses Darcy-Weisbach for straight-pipe loss, `f=64/Re` for laminar flow, and Colebrook fixed-point iteration for non-laminar flow. Roughness and inside diameter are both entered in millimetres before forming relative roughness.
- Total pressure change is `friction + local K + rho*g*elevation`, in kPa. Positive elevation is a pressure requirement; sufficiently negative elevation may produce net pressure gain and must be labeled with `NET_PRESSURE_GAIN`.
- Outputs expose velocity, Reynolds number, friction factor, straight loss, local loss, elevation term, total pressure change, liquid head, and pressure grade with consistent units.
- Transitional flow, high velocity, high unit pressure drop, and net pressure gain have explicit warnings. Invalid positive fields, negative roughness, and negative local-K sum fail validation; signed elevation is allowed.
- All eight controls accept decimals and edits clear stale output. Successful calculations write one history record.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| water `Q=10 m3/h`, `D=100 mm`, `L=100 m` | `v=0.354 m/s`, `Re=35234`, total `1.493 kPa` |
| same plus `K=3`, elevation `+5 m` | local loss positive, elevation `48.96 kPa` |
| viscous low-flow case | laminar and `f=64/Re` |
| transition case around `Re=3000` | `TRANSITIONAL_FLOW` warning |
| same base with elevation `-5 m` | negative total plus `NET_PRESSURE_GAIN` info |
| zero viscosity or negative roughness/K | validation error |

### Phone Acceptance

- On an unlocked API 23 phone, use a roughness preset and then manually enter decimal roughness. Run base, local/elevation, laminar, and descending-line cases.
- Verify all pressure components, head conversion, trace, warnings, stale-result clearing, favorite/history, and back navigation.

## Fitting Resistance V2

### Functional Contract

- Provides 21 reviewed fitting/valve records and sums `K_i*n_i` plus `(Le/D)_i*n_i`. Fitting quantity must be a positive integer.
- Corrected conservative data remain mandatory: fully open globe valve `K=8, Le/D=340`; lift check valve `K=8, Le/D=400`, both partial-source with vendor-review warning.
- Optional hydraulic mode requires diameter, density, and velocity together. It calculates `Le=sum(Le/D)*D`, dynamic pressure `rho*v2/2`, and local loss `DeltaP=sumK*rho*v2/2` in kPa. With hydraulic mode off, it returns K and Le/D plus `K_ONLY` info.
- All three fitting rows have working type selection, quantity, and enable/disable actions. Hydraulic toggle and every field/selector edit clear stale output.
- High total K and high velocity warnings remain explicit. Successful calculations write one history record.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| two long-radius elbows + one open gate valve | `sumK=0.65`, `sumLe/D=36` |
| above, `D=100 mm`, `rho=1000`, `v=2` | `Le=3.6 m`, dynamic `2000 Pa`, loss `1.3 kPa` |
| one open globe valve | `K=8`, `Le/D=340`, corrected-data warning |
| one lift check valve | `K=8`, `Le/D=400`, corrected-data warning |
| two globe valves at `v=6 m/s` | high-resistance and high-velocity warnings |
| unknown type, incomplete hydraulics, zero/fractional quantity | validation error |

### Phone Acceptance

- On an unlocked API 23 phone, exercise each of the three fitting row type/quantity/enable controls and the hydraulic toggle; verify every action changes the next calculation and clears stale output.
- Run K-only, base hydraulic, corrected-valve, and high-warning cases; verify K, Le/D, equivalent length, pressure loss, source, trace, favorite/history, and back navigation.

## Gravity Flow V2

### Functional Contract

- Solves `H=[f*(L/D)+sumK]*v2/(2g)` by bounded bisection, with Darcy-Weisbach, `64/Re` laminar factor, Colebrook turbulent factor, and explicit local resistance.
- Uses the five migrated medium property tables with temperature/concentration interpolation. Missing interpolation grid points fail explicitly; they never fall back to another concentration.
- Head, diameter, length, roughness, and local K have explicit units and ranges. Medium temperature/concentration must remain inside the bundled table range.
- Convergence is bounded to 80 iterations and requires relative head residual below `1e-6`. Non-convergence, zero local K, dominant local loss, low velocity, and high velocity have warnings.
- All seven controls accept decimals and edits clear stale output. Successful calculations write one history record.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| water, `H=5 m`, `D=100 mm`, `L=100 m`, `K=1.5` | `Q=62.713 m3/h`, `v=2.218 m/s`, converged |
| same with `K=0` | `Q=65.333 m3/h` plus no-local-loss info |
| NaOH `28 wt%`, `30 degC` | interpolated positive properties and convergence |
| short line with `K=100` | local-loss-dominant warning |
| acid concentration outside table or negative K | validation error |

### Phone Acceptance

- On an unlocked API 23 phone, switch all five media and verify concentration units/ranges. Run water with/without K and a decimal NaOH interpolation case.
- Verify flow, velocity, Re, factor, loss split, convergence, warnings, stale-result clearing, source, trace, favorite/history, and back navigation.

## Hydraulic Gradient V2

### Functional Contract

- Uses Manning uniform-flow relation `v=(1/n)*R^(2/3)*i^(1/2)` and `Q=A*v`, with both known-slope-to-flow and known-flow-to-slope targets.
- Supports rectangular, trapezoidal, and partially or fully wetted circular sections. Geometry must expose area, wetted perimeter, hydraulic radius, and top width; circular depth may equal but never exceed diameter.
- Rectangular geometry uses `A=b*h`, `P=b+2h`; trapezoidal geometry uses `A=(b+m*h)*h`, `P=b+2h*sqrt(1+m2)`; circular geometry uses the central-angle segment relation.
- All engineering controls accept decimals. Selecting a material/channel preset applies its shape and Manning n; manually changing shape or n changes the selector state to `自定义`. Every preset, shape, target, or input edit clears stale result/error state.
- Non-positive or non-finite required values, invalid shape/target, negative trapezoid side slope, and circular depth above diameter fail validation. Low/high velocity and steep slope retain explicit engineering warnings.
- Source and roughness presets remain `partial` verification status. Successful explicit calculations render result, trace, assumptions, warning area, and one history record; favorite and back actions remain wired.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| trapezoid `b=2 m`, `h=1 m`, `m=1.5`, `n=0.013`, `i=0.001` | `A=3.5 m2`, `P=5.6056 m`, `R=0.6244 m`, `v=1.777 m/s`, `Q=6.2195 m3/s` |
| rectangle `b=2 m`, `h=1 m`, `n=0.013`, `Q=5 m3/s` | `v=2.5 m/s`, `i=0.002662` |
| circular `d=1 m`, `h=0.5 m`, `n=0.013`, `i=0.001` | half-full `A=0.3927 m2`, `P=1.5708 m`, `R=0.25 m`, top width `1 m`, `Q=0.3791 m3/s` |
| circular `d=1 m`, `h=1 m` | full boundary `A=0.7854 m2`, `P=3.1416 m`, `R=0.25 m`, top width `0 m` |
| calculate Q at a slope, then solve slope with that Q and unchanged geometry | original slope recovered within numeric precision |
| `h>d`, non-finite n, invalid shape/target, or missing positive target input | validation error and no result/history write |
| very low velocity or `i>0.02` | corresponding `LOW_VELOCITY` / `STEEP_SLOPE` warning |

### Phone Acceptance

- On an unlocked API 23 phone, select a trapezoidal preset, calculate the first case, then manually switch through rectangular and circular shapes. Verify the selector displays `自定义`, fields follow the active geometry, and stale output disappears.
- Exercise both calculation targets and half/full circular boundaries with decimal input. Verify result geometry, warnings, trace/source, favorite/history behavior, and back navigation.

## Pipe Wall Thickness V2

### Functional Contract

- Supports current `ASME B31.3-2024` and `GB/T 20801.1-2025`; the obsolete `GB/T 20801.3-2020` must not be presented as current. The official national-standard status source is `https://openstd.samr.gov.cn/bzgk/std/newGbInfo?hcno=02B92F024E3208D2CEA17BDF0F2743A0`.
- Straight-pipe internal-pressure thickness is `t=P*D/[2*(S*quality*W+P*Y)]`. Quality factor (`E` for ASME, `Phi` for GB), weld-joint strength reduction `W`, and `Y` are independent inputs; the `P*Y` term remains inside the outer factor 2.
- Design/minimum thickness adds corrosion allowance `C` and other thickness allowance `A`. Required nominal thickness compensates manufacturing negative tolerance as `(t+C+A)/(1-mill)` and rounds upward to 0.01 mm.
- The rounded value is a mathematical minimum requirement, not a selected purchasable pipe schedule. Every result emits `STANDARD_SIZE_NOT_SELECTED`; the product standard/schedule must be selected separately.
- `t>D/6` and `P/(S*quality*W)>0.385` emit out-of-scope warnings requiring full code checks. External pressure/vacuum, bending, branches, loads, fatigue, thermal stress, and code-specific minimum walls are explicitly outside this tool.
- All nine controls accept decimals; standard/input edits clear stale result/error state. Factors are in `(0,1]`, allowances are non-negative, mill tolerance is `[0,1)`, and positive dimensions/pressure/stress are required.
- Successful explicit calculations render result, trace, source/assumptions, warnings, one history record, favorite behavior, and back navigation.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| ASME default `P=1.6`, `D=114.3`, `S=137.9`, `E=W=1`, `Y=0.4`, `C=1.5`, `A=0`, `mill=0.125` | `t=0.660 mm`, design thickness `2.160 mm`, required nominal `2.47 mm` |
| current GB `P=10`, `D=200`, `S=120`, `Phi=0.9`, `W=0.8`, `Y=0.4`, `C=1`, `A=0.5`, `mill=0.125` | `t=11.0619 mm`, design thickness `12.5619 mm`, required nominal `14.36 mm` |
| high pressure/thick-wall case | `THICK_WALL_CHECK_REQUIRED` and `FORMULA_SCOPE_EXCEEDED` warnings |
| any successful case | `STANDARD_SIZE_NOT_SELECTED` info |
| `W>1`, factor `<=0`, negative allowance, `mill>=1`, or non-finite required input | validation error and no result/history write |

### Phone Acceptance

- On an unlocked API 23 phone, switch between both current standards and enter decimal values for all fields. Verify the formula trace includes the outer `2*(...)`, W, both allowances, and manufacturing compensation.
- Run both deterministic cases and one out-of-scope case. Verify warning semantics, stale-result clearing, source, favorite/history behavior, and back navigation; confirm no screen claims an actual Schedule has been selected.

## Pipe Series/Parallel V2

### Functional Contract

- Uses Darcy-Weisbach per segment, `f=64/Re` for laminar flow, and Colebrook iteration otherwise. Every segment includes inside diameter in m, length in m, roughness in mm, and optional non-negative local-loss sum K.
- Segment head is `h=f*(L/D)*v2/(2g)+K*v2/(2g)`; the result separately exposes friction and local components.
- Series mode applies total flow to every segment and sums segment heads. Its equivalent K is explicitly referenced to the first segment diameter and velocity.
- Parallel mode solves positive branch flows whose sum equals total flow and whose branch heads are equal. Convergence requires relative flow change below `1e-8`, relative head spread below `1e-6`, and absolute flow-balance error below `1e-10 m3/s`, within 80 iterations.
- Parallel mode exposes operating-point equivalent resistance `H/Qtotal2` but does not display an arbitrary equivalent K based on the first branch diameter.
- Two segments are mandatory and a third segment is controlled by a real switch. All numeric fields accept decimals; mode, third-segment switch, and every field edit clear stale result/error state.
- Zero local K values emit `NO_LOCAL_LOSS`; transition, high velocity, non-convergence, and flow-balance errors remain explicit. Node/junction K is never auto-invented.
- Successful explicit calculations render segment flows, velocities, Re, f, loss split, convergence evidence, source/assumptions, warnings, one history record, favorite behavior, and back navigation.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| series default, both `K=0` | total head `4.7048 m`; segment 1 velocity `1.592 m/s`; segment 2 head `3.638 m` |
| same series with `K1=2`, `K2=1` | local heads `0.2582 m`, `0.4080 m`; total `5.3711 m` |
| parallel default | converged; head `0.4805 m`; branch 1 flow `0.03277 m3/s`; branch 2 share `0.3445`; relative spread `<1e-6`; flow error `<1e-10` |
| three unequal parallel branches with K | all flows positive, sum equals input total, relative head spread `<1e-6` |
| low-flow/high-viscosity series case | laminar `f=64/Re` plus `NO_LOCAL_LOSS` info |
| fewer than two segments, zero viscosity, negative roughness/K, invalid mode or non-finite value | validation error and no result/history write |

### Phone Acceptance

- On an unlocked API 23 phone, run the two series cases and both parallel cases. Verify the loss split, flow sum, equal-head evidence, convergence values, and absence of parallel equivalent K.
- Toggle the third branch on/off and switch series/parallel after a result; verify fields and stale-state behavior. Verify decimal entry, warnings, source/trace, favorite/history, and back navigation.

## Water Hammer V2

### Functional Contract

- Direct positive surge follows Joukowsky `deltaP=rho*a*deltaV`, where `deltaV` is a strictly positive velocity-reduction magnitude. The tool does not accept a signed change and silently take its absolute value.
- Auto wave speed uses `a=sqrt[(K/rho)/(1+(K/Ep)*(D/t)*Cs)]`. Manual mode uses the supplied positive wave speed and does not require or validate auto-only K, D, t, Ep, or Cs inputs.
- The UI must not expose a Poisson-ratio input that has no term in the selected wave-speed equation. Cs is explicitly the combined pipe-constraint correction coefficient.
- Built-in fluid and pipe presets own their physical properties. Editing density/K or Ep changes the corresponding selector to `自定义`; custom properties emit a source-required warning.
- Direct closure is `tclose<=2L/a`. A slower closure uses the simplified linear Michaud ratio `(2L/a)/tclose`; the trace and warning must label this as an estimate, not a full transient simulation.
- Maximum transient pressure is `P0+effective deltaP` using the same pressure basis as P0. The UI warns not to mix gauge and absolute pressure.
- The model explicitly excludes negative surge, pump-trip behavior, friction damping, vapor-column separation/cavitation, branches, anchors, and surge-device dynamics.
- All active controls accept decimals; preset/mode/input edits clear stale result/error state. Successful calculations render wave speed, direct/effective pressure and head, critical time, wave period, Pmax, trace/source/warnings, one history record, favorite behavior, and back navigation.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| water 20 C, steel, `D=0.5 m`, `t=0.008 m`, `Cs=1`, `deltaV=2 m/s`, `L=100 m`, instant closure | `a=1150.9 m/s`, direct/effective `2.2976 MPa`, head `234.6 m`, critical time `0.1738 s` |
| same with `tclose=1 s`, `P0=0.4 MPa` | slow closure; ratio `0.1738`, effective `0.3993 MPa`, Pmax `0.7993 MPa` |
| manual `a=1200 m/s`, same rho/deltaV/L | direct `2.39568 MPa`, critical time `0.1667 s` |
| manual custom `rho=1000`, `a=1000`, `deltaV=1.5`, `P0=0.5` with auto-only values zero | valid; direct `1.5 MPa`, Pmax `2.0 MPa`, custom-source warning |
| built-in preset with conflicting caller property values | preset density/K/Ep remain authoritative |
| negative/zero velocity reduction, invalid auto Cs, negative closure/P0, or invalid manual wave speed | validation error and no result/history write |

### Phone Acceptance

- On an unlocked API 23 phone, run direct, slow-closure, and manual cases. Verify auto-only fields disappear in manual mode and no unused Poisson control exists.
- Edit a built-in fluid/pipe property and verify the selector changes to `自定义`. Verify P0 basis note, positive/negative-surge limitation, decimal input, stale-state clearing, trace/source/warnings, favorite/history, and back navigation.

## Pump Power V2

### Functional Contract

- Converts `Q` from m3/h to m3/s and calculates hydraulic power `Ph=rho*g*Q*H/1000`, shaft power `Ps=Ph/eta`, and required driver output `Pm=Ps*safetyFactor` in kW.
- Efficiency and safety factor may be user supplied. Blank fields use the reviewed project configuration tables; every automatic value is labeled as an estimate and requires pump-curve/project-basis review.
- Estimated efficiency table boundaries are 10/20/50/100/200/500/1000/2000 m3/h. Estimated safety-factor boundaries are 3.7/7.5/22/55 kW shaft power, then 1.10 above 55 kW.
- The motor output series is source-marked to IEC 60072-1:2022. Selection returns the smallest listed output not below the calculated requirement.
- If required output exceeds the 1000 kW table ceiling, the tool must not recommend 1000 kW. It shows the calculated requirement, an explicit out-of-range status, and a danger warning requiring manufacturer selection.
- Density/flow/head are positive finite values; efficiency is `(0,100]`; safety factor is `>=1`. All five controls accept decimals and edits clear stale result/error state.
- Successful calculations render the complete power chain, estimate/input sources, grade margin, trace/source/warnings, one history record, favorite behavior, and back navigation.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| `rho=1000`, `Q=100 m3/h`, `H=50 m`, auto | `Ph=13.625`, `Ps=20.037`, factor `1.25`, requirement `25.046`, recommendation `30 kW`, eta `68%` |
| `rho=1000`, `Q=36`, `H=20`, eta `60%`, factor `1.2` | `Ph=1.962`, `Ps=3.270`, requirement `3.924`, recommendation `4 kW` |
| exact safety-factor boundaries 3.7/7.5/22/55 kW | factors 1.50/1.35/1.25/1.15; above 55 -> 1.10 |
| required motor output `>1000 kW` | recommended value sentinel `0`, primary shows requirement, `MOTOR_POWER_OUT_OF_RANGE` warning |
| invalid density/flow/head, eta `<=0` or `>100`, factor `<1`, or invalid optional text | validation error and no result/history write |

### Phone Acceptance

- On an unlocked API 23 phone, run automatic, explicit, low-efficiency, low-margin, and out-of-range cases. Verify no insufficient motor is presented as recommended.
- Edit every field after a result and verify stale-state clearing. Verify decimal entry, estimate warnings, complete trace/source, favorite/history, and back navigation.

## Pump Head V2

### Functional Contract

- Uses the complete steady incompressible Bernoulli pump-head relation `H=(z2-z1)+(P2-P1)/(rho*g)+hf+hm+(v2^2-v1^2)/(2g)`.
- Elevation and pressure differences are signed outlet-minus-inlet values. Both pressures must use the same gauge or absolute basis; the pressure difference is entered in kPa.
- Friction and local losses are non-negative head losses in metres. Inlet and outlet velocities are independent non-negative m/s values; equal velocities cancel rather than adding an outlet-only velocity head.
- A non-positive total head is allowed as a directional engineering result but emits `NON_POSITIVE_HEAD`; it does not silently clamp to zero.
- All seven inputs accept decimals and every edit clears stale result/error state. Successful calculations expose every head component, trace/source/warnings, one history record, favorite behavior, and back navigation.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| `dz=10 m`, `dP=98.1 kPa`, water, `hf=2`, `hm=1`, `v1=0`, `v2=2` | pressure head `10 m`, velocity difference `0.204 m`, total `23.204 m` |
| `v1=v2=3 m/s` with losses `2+1 m` and no static/pressure difference | velocity difference `0`, total `3 m` |
| `v1=4`, `v2=2`, no other terms | velocity difference/total `-0.6116 m` plus non-positive warning |
| negative dz/dP with valid density | signed contribution retained |
| zero density, negative loss, negative velocity, or non-finite signed input | validation error and no result/history write |

### Phone Acceptance

- On an unlocked API 23 phone, run the three cases above and verify the trace uses outlet-minus-inlet signs and both velocity fields.
- Verify the same-pressure-basis note, decimal and signed input, stale-state clearing, warnings, result/source, favorite/history, and back navigation.

## Head Pressure V2

### Functional Contract

- Converts liquid head and pressure difference using `P=rho*g*H` and `H=P/(rho*g)` with head in m, pressure in kPa, density in kg/m3, and `g=9.81 m/s2`.
- Input value is a non-negative magnitude; zero is valid in both directions. Density must be positive and finite; unsupported modes fail validation.
- Pressure output is shown consistently in kPa, bar, and MPa. This is a pressure difference conversion, so gauge/absolute basis does not change the result as long as endpoints use the same basis.
- Density outside 500..2000 kg/m3 emits a unit/property review warning rather than silently rejecting a possible specialized liquid.
- Both controls accept decimals. Mode/value/density changes clear stale result/error state; explicit conversion writes one history record and preserves favorite/back actions.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| water `H=10 m` | `98.1 kPa`, `0.981 bar`, `0.0981 MPa` |
| water `P=98.1 kPa` | `10 m` |
| `rho=998.2`, `H=10 m` | `97.923 kPa` |
| `H=0` or `P=0` | valid zero output |
| `H=12.345`, `rho=850`, then reverse output pressure | returns `12.345 m` within numeric precision |
| negative value, zero/NaN density, or unsupported mode | validation error and no result/history write |

### Phone Acceptance

- On an unlocked API 23 phone, run water, non-water, zero, and round-trip cases. Verify all three pressure units and decimal entry.
- Switch modes and edit both fields after a result; verify stale-state clearing, density warning, trace/source, favorite/history, and back navigation.

## NPSHa V2

### Functional Contract

- Calculates `NPSHa=(P1-Pv)/(rho*g)+z-hf`, with pressures in kPa(abs), density in kg/m3, and head terms in m.
- `P1` specifically means the upstream vessel free-surface absolute pressure with negligible surface velocity. Pump-suction-flange pressure must not be entered while also adding `z` and subtracting `hf`, because that double-counts the suction line.
- Positive `z` means the upstream liquid level is above the pump inlet; negative `z` represents suction lift. Friction loss is non-negative. `Pv` must be below `P1`.
- Built-in media presets authoritatively provide density and vapor pressure at their stated reference temperature, currently 20 degC. A built-in preset at any other temperature fails validation; editing either property changes the selector to custom.
- Custom density and vapor pressure are accepted only as source-required engineering data and emit `CUSTOM_PROPERTY_SOURCE_REQUIRED`. Built-in reference values remain `partial` and emit a source-review notice.
- NPSHr is optional. Without it, the tool calculates NPSHa but must not claim a safe condition. With NPSHr, this preliminary tool uses a conservative dual criterion: absolute margin `NPSHa-NPSHr >= 1.0 m` and ratio `NPSHa/NPSHr >= 1.3` must both pass.
- All active fields accept decimals. Preset/input edits clear stale result and errors. Successful calculation renders components, both margin metrics, trace/source/warnings, one history record, favorite behavior, and back navigation.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| water 20 degC, `P1=101.3`, `z=2`, `hf=1`, `NPSHr=3` | pressure head `10.345 m`, vapor head `0.239 m`, NPSHa `11.106 m`, both criteria pass |
| custom `rho=1000`, `Pv=0`, `P1=112.815`, `NPSHr=10` | NPSHa `11.5 m`; absolute criterion passes but ratio `1.15` fails; unsafe |
| custom `rho=1000`, `Pv=0`, `P1=27.468`, `NPSHr=2` | NPSHa `2.8 m`; ratio `1.4` passes but absolute margin `0.8 m` fails; unsafe |
| built-in water with conflicting typed density/Pv | domain normalizes to `998.2 kg/m3` and `2.34 kPa(abs)` |
| custom properties at 40 degC | calculation allowed with source-required warning |
| built-in water at 30 degC, unknown preset, `Pv>=P1`, negative loss, or non-positive NPSHr | validation error and no result/history write |
| NPSHr blank | NPSHa result plus `NO_NPSHR`; safety remains false |

### Phone Acceptance

- In the final consolidated API 23 phone pass, run the water reference and both split-criterion cases. Verify neither one-criterion-only case displays a safe status.
- Switch presets, edit density/Pv to trigger custom state, enter decimals and negative `z`, and verify temperature guard, stale-state clearing, trace/source/warnings, favorite/history, and back navigation.

## Pump Affinity V2

### Functional Contract

- Applies the same-pump affinity laws `Q2/Q1=N2/N1`, `H2/H1=(N2/N1)^2`, and `P2/P1=(N2/N1)^3`.
- Supports four target modes: enter target speed directly, or enter target flow, target head, or target pump shaft power and solve the required speed ratio/target speed.
- `P1` and `P2` are pump shaft/absorbed power at homologous operating points, not motor nameplate power. All source values and the selected target value must be positive finite values.
- The estimate assumes unchanged pump geometry, medium properties, and approximately unchanged efficiency. It is a homologous point, not the actual system operating point; a real duty point requires the pump curve and system curve intersection.
- Any speed increase emits `OVERSPEED_REVIEW`. An absolute speed change above 20% emits `LARGE_SPEED_CHANGE`; exactly 20% is the documented reference boundary and does not emit that warning.
- The formula source remains `partial` because the imported project's API 610 / ISO 9906 citation was not independently tied to a clause. The equations are deterministic but final selection requires manufacturer curve review.
- All five source/target numeric controls accept decimals. Target-mode/input edits clear stale result/errors. Calculation renders target speed/flow/head/power, ratios, trace/source/warnings, one history record, favorite behavior, and back navigation.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| `Q1=100`, `H1=50`, `P1=22`, `N1=2950`, target speed `1480` | ratio `0.5017`, `Q2=50.169`, `H2=12.585`, `P2=2.778` |
| same base at `N1=1000`, target flow `120` | `N2=1200`, `H2=72`, `P2=38.016` |
| same base, target head `72` | ratio `1.2`, `N2=1200`, `Q2=120`, `P2=38.016` |
| same base, target shaft power `38.016` | ratio `1.2`, `N2=1200`, `Q2=120`, `H2=72` |
| unchanged speed or target speed `800` from `1000` | no `LARGE_SPEED_CHANGE`; unchanged outputs at ratio 1 |
| target speed `1201` from `1000` | `OVERSPEED_REVIEW`, `LARGE_SPEED_CHANGE`, and `AFFINITY_ESTIMATE` |
| non-positive/non-finite source or target, unsupported mode | validation error and no result/history write |

### Phone Acceptance

- In the final consolidated API 23 phone pass, execute all four target modes and verify the target label/unit changes with the selector and the calculated target speed is visible.
- Verify decimal entry, exact/over-20% boundaries, overspeed and estimate warnings, stale-state clearing, trace/source, favorite/history, and back navigation.

## Fan Power V2

### Functional Contract

- Uses matched fan total pressure rise `DeltaPt` and fan total efficiency. Air power is `Pair=Q*DeltaPt/3600/1000` for Q in m3/h, pressure in Pa, and result in kW; static pressure and static efficiency must not be mixed into this total-pressure path.
- Separates the power chain to prevent double counting: fan shaft power `Pfan=Pair/etaTotal`, transmission input power `Pdrive=Pfan/etaTransmission`, and required motor output `Pmotor=Pdrive*safetyFactor`.
- Transmission efficiency and safety factor are optional; omitted values use the reference-project 98% and 1.15 defaults and emit explicit default-source warnings. These selection factors remain `partial` and require project review.
- The performance terminology/source references current `GB/T 1236-2017` and `ANSI/AMCA 210-25 / ASHRAE 51-25`. Motor output grades reuse the verified IEC 60072-1:2022 project table.
- Motor selection returns the smallest listed output not below the calculated requirement. Above the 1000 kW table ceiling it returns no grade, displays the calculated required output, and emits `MOTOR_POWER_OUT_OF_RANGE`; it never fabricates a rounded standard grade.
- Flow/pressure are positive finite values; efficiencies are `(0,100]`; safety factor is `>=1`. All five controls accept decimals and edits clear stale result/errors.
- Successful calculation exposes all four power stages, source/basis/default warnings, grade margin when available, trace/source, one history record, favorite behavior, and back navigation.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| `Q=5000`, `DeltaPt=1200`, `etaTotal=75%`, `etaTransmission=98%`, factor `1.15` | air `1.667`, fan shaft `2.222`, transmission input `2.268`, required motor `2.608`, recommendation `3 kW` |
| same case with optional values blank | same 98%/1.15 values plus both default-source warnings |
| grade requests `0.36`, `2.61`, `1000`, `1000.01 kW` | `0.37`, `3`, `1000`, then no grade sentinel `0` |
| calculated requirement above 1000 kW | primary shows calculated requirement, no fabricated recommendation, danger warning |
| total efficiency 45% / 91% | low-efficiency / unusually-high-efficiency warning |
| zero/non-finite pressure or flow, efficiency outside `(0,100]`, transmission outside `(0,100]`, factor below 1 | validation error and no result/history write |

### Phone Acceptance

- In the final consolidated API 23 phone pass, run the default, blank-option, low/high-efficiency, and over-range cases. Verify the four distinct power stages and no false standard grade.
- Verify total-pressure/total-efficiency wording, decimal and blank optional input, stale-state clearing, source/default warnings, trace, favorite/history, and back navigation.

## NPSH Margin V2

### Functional Contract

- Calculates absolute margin `DeltaNPSH=NPSHa-NPSHr`, margin percentage `DeltaNPSH/NPSHr*100`, and ratio `NPSHa/NPSHr`.
- Uses the same conservative preliminary safety contract as the NPSHa tool: absolute margin at least 1.0 m and ratio at least 1.3 must both pass. A one-criterion-only case is `monitor`, never safe.
- NPSHa may be zero and is then classified unsafe; NPSHr, speed, and flow must be positive finite values. NPSHa/NPSHr values must correspond to the same flow, speed, impeller, and medium duty.
- Calculates the metric-convention suction-specific-speed screening value `S=N[rpm]*sqrt(Qeff[m3/s])/NPSHr[m]^0.75`. For a double-suction pump only this screening calculation uses one-side flow `Qeff=Q/2`; the NPSH margin itself is unchanged.
- The imported 252 screening threshold remains `partial` and is not presented as a hard API 610 acceptance limit. Every result states the displayed SI input convention and requires manufacturer-definition/curve review.
- All four numeric inputs accept decimals; the double-suction action and every input edit clear stale result/errors. Successful calculation renders both safety criteria, effective flow, screening value, trace/source/warnings, one history record, favorite behavior, and back navigation.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| `NPSHa=5`, `NPSHr=3`, `N=2950`, `Q=0.05`, single suction | margin `2 m`, `66.667%`, ratio `1.667`, S `289.378`, safe plus high-S screening warning |
| same case, double suction | `Qeff=0.025`, S `204.621` (`1/sqrt(2)` of single), unchanged margin/safe state |
| `NPSHa=11.5`, `NPSHr=10` | absolute margin passes, ratio `1.15` fails; not safe |
| `NPSHa=2.8`, `NPSHr=2` | ratio `1.4` passes, absolute margin `0.8 m` fails; not safe |
| `NPSHa=5.2`, `NPSHr=4` | margin `1.2 m`, ratio `1.3`; both inclusive criteria pass |
| `NPSHa=0`, positive other inputs | valid calculation, margin negative, unsafe danger warning |
| negative NPSHa, non-positive NPSHr/speed/flow, or non-finite input | validation error and no result/history write |

### Phone Acceptance

- In the final consolidated API 23 phone pass, run single/double suction, both split-criterion cases, exact ratio boundary, zero NPSHa, and high-S screening cases.
- Verify the double-suction action changes only Qeff/S, decimal entry, stale-state clearing, partial-source wording, warnings, trace, favorite/history, and back navigation.

## Vertical Tank V2

### Functional Contract

- Calculates only a vertical cylindrical straight shell: `A=pi*(D/2)^2`, `Vtotal=A*H`, and `Vliquid=A*h`. D is internal diameter; H is straight-shell internal height; h is measured from the straight-shell bottom tangent line.
- Explicitly excludes heads, cone bottoms, skirts, internals, and dead volume. Liquid level may be 0 through H inclusive.
- Calculates fill ratio, freeboard height/volume, and inventory mass from a positive same-duty density.
- Optional concentration is a mass fraction in wt%. If omitted, active-component mass is not calculated and displays `--`; the tool must not assume 100 wt%. Explicit 0 wt% produces zero active mass.
- High/low informational boundaries are strictly above 90% and below 10%; exactly 90%/10% do not trigger those warnings. High-level warning is not a substitute for process safe-fill limits.
- All five inputs accept decimals and edits clear stale result/errors. Successful calculation renders geometry/inventory/optional active mass, trace/source/warnings, one history record, favorite behavior, and back navigation.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| `D=4`, `H=10`, `h=6`, `rho=1000`, `50 wt%` | area `12.566`, total `125.664 m3`, liquid `75.398 m3`, freeboard `4 m/50.265 m3`, inventory `75.398 t`, active `37.699 t` |
| concentration blank | inventory calculated; active mass undefined/`--` plus `ACTIVE_MASS_NOT_CALCULATED` |
| `h=0`, concentration 0 | zero liquid/inventory/active mass |
| `h=H` | zero freeboard and 100% fill |
| fill 10% / 90% | no low/high warning; 9.9% / 90.1% triggers respective warning |
| level above H, non-positive D/H/density, negative level, concentration outside 0..100 | validation error and no result/history write |

### Phone Acceptance

- In the final consolidated API 23 phone pass, run nominal, concentration blank/zero, empty/full, and warning-boundary cases. Verify active mass is never invented.
- Verify straight-shell labels/scope, decimal and blank input, stale-state clearing, result/source/warnings, trace, favorite/history, and back navigation.

## Horizontal Tank V2

### Functional Contract

- Accepts internal diameter D, straight-cylinder tangent-to-tangent length L, bottom-measured liquid height h, density, and head type in mm/kg/m3. The tank must be horizontal; tilt, internals, nozzles, supports, and dead volume are excluded.
- Cylinder liquid area uses the exact circular-segment equation. Empty and full boundaries are explicit.
- A standard 2:1 ellipsoidal head uses full half-ellipsoid volume and the analytic fill fraction `F=0.5+0.75u-0.25u^3`, `u=(h-R)/R`. The former shortcut `(2/3)*depth*circularSegmentArea` is prohibited because it overstates quarter-diameter head liquid volume by about 25%.
- Ellipsoidal/no-head paths are geometry-verified. Dished-head results remain `partial`: without actual crown radius, knuckle radius, and straight-flange dimensions, the tool estimates them as 1.10 times the ellipsoidal-head volume and emits a warning.
- Head geometry source is updated from obsolete GB/T 25198-2010 to current GB/T 25198-2023.
- Calculates cylinder/head/full/liquid/freeboard volume, fill ratio, and inventory mass. All four numeric fields accept decimals; head/input edits clear stale result/errors; selector is theme-aware.
- Successful calculation renders components, dynamic source status, approximation/warning state, trace, one history record, favorite behavior, and back navigation.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| D 2000, L 5000, h 1000, 2:1 ellipsoidal | cylinder `7.854`, one head `0.524`, liquid `8.901`, total `17.802 m3`, fill 50% |
| same tank at h 500 | circular area `0.614185 m2`, one head `0.163625`, liquid `3.398173`, fill `19.088%` |
| ellipsoidal h 500 plus h 1500 | liquid volumes sum to full total volume |
| half-full dished approximation | one head `0.576`, total `18.012 m3`, source `partial`, warning present |
| half-full no-head | liquid `7.854`, total `15.708 m3` |
| h 0 / h D | zero liquid / zero freeboard and fill 1 |
| h above D, invalid geometry/density/head type | validation error and no result/history write |

### Phone Acceptance

- In the final consolidated API 23 phone pass, run ellipsoidal half/quarter/complement, dished, no-head, empty/full, and invalid cases. Verify the corrected quarter-level head value.
- Verify current-standard/source status, dished warning, decimal input, theme selector, stale-state clearing, trace, favorite/history, and back navigation.

## Spherical Tank V2

### Functional Contract

- Models an ideal spherical internal surface with internal diameter D and bottom-measured vertical liquid height h from 0 through D inclusive.
- Calculates total volume `4/3*pi*R^3`, spherical-cap liquid volume `pi*h^2*(3R-h)/3`, empty volume, fill ratio, and inventory mass from positive same-duty density.
- Calculates total geometric inner area `4*pi*R^2`, liquid-wetted inner area `2*pi*R*h`, and dry inner area as their difference. Areas exclude attachments and do not include the liquid free surface.
- Excludes internals, nozzles, supports, attachments, and dead volume. Source remains `partial` because no dedicated imported engineering-review entry exists, despite deterministic geometry identities.
- High/low level warnings use liquid volume ratio. All three controls accept decimals and edits clear stale result/errors.
- Successful calculation renders volume/mass/area components, source/warnings, trace, one history record, favorite behavior, and back navigation.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| D 10, h 5, rho 800 | total `523.599`, liquid/empty `261.799 m3`, 50%, inventory `209.44 t`, total area `314.16 m2`, wet/dry each `157.08 m2` |
| h 0 | zero liquid/wetted area; dry area equals total |
| h D | liquid equals total, zero empty/dry area; wet area equals total |
| h 2.5 plus h 7.5 | liquid volumes sum to total; wetted areas sum to total; low wet equals high dry |
| h above D, negative/non-finite h, non-positive/non-finite D or density | validation error and no result/history write |

### Phone Acceptance

- In the final consolidated API 23 phone pass, run empty, quarter, half, three-quarter, full, warning, and invalid cases. Verify both area outputs and complement behavior.
- Verify scope/source wording, decimal input, stale-state clearing, result/warnings, trace, favorite/history, and back navigation.

## Rectangular Tank V2

### Functional Contract

- Models a level-bottom rectangular internal volume with constant horizontal area: `A=L*W`, `Vtotal=A*H`, and `Vliquid=A*h`.
- Internal length/width/height and bottom-measured liquid level are in m; level may be 0 through H inclusive. Density is positive and same-duty.
- Calculates empty volume, freeboard height `H-h`, fill ratio, and inventory mass. Rounded corners, sloped bottoms, internals, nozzles, supports, and dead volume are excluded.
- Source remains `partial` because the imported engineering review has no dedicated entry, although the linear geometry is deterministic.
- High/low notices apply strictly above 90% and below 10%. All five controls accept decimals and edits clear stale result/errors.
- Successful calculation renders area/volume/freeboard/mass, source/warnings, trace, one history record, favorite behavior, and back navigation.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| L 5, W 3, H 4, h 2, rho 1000 | area `15 m2`, total `60`, liquid/empty `30 m3`, freeboard `2 m`, fill 50%, inventory `30 t` |
| h 0 / h H | zero liquid and freeboard H / full liquid and zero freeboard |
| fill exactly 10% / 90% | no low/high warning; values just outside trigger warnings |
| level above H, negative/non-finite level, non-positive/non-finite dimensions or density | validation error and no result/history write |

### Phone Acceptance

- In the final consolidated API 23 phone pass, run nominal, empty/full, exact/outside warning boundaries, decimal, and invalid cases.
- Verify scope/source, freeboard height/volume, stale-state clearing, result/warnings, trace, favorite/history, and back navigation.

## Tank Wall Thickness V2

### Functional Contract

- Preliminary single-layer internal-pressure cylindrical-shell calculation using current GB/T 150.3-2024 internal-diameter form `delta=Pc*Di/(2*[sigma]t*phi-Pc)`.
- Requires positive calculation pressure/internal diameter/allowable stress, weld coefficient `(0,1]`, finite design temperature, non-negative corrosion allowance C2 and material negative-deviation allowance C1, and a non-empty material identifier.
- Allowable stress must correspond to the identified material, design temperature, thickness range, and current GB/T 150.2/project basis. The app does not infer or certify it.
- Enforces the displayed preliminary formula scope `Pc<=0.4*[sigma]t*phi`. Positive denominator alone is not sufficient.
- Calculates pressure thickness, design thickness `delta+C2`, required minimum nominal thickness `delta+C2+C1`, then selects the smallest adequate internal-table plate thickness.
- If the requirement exceeds the 100 mm table ceiling, returns no listed recommendation and displays the calculated required minimum; it must not round an arbitrary integer into a standard grade.
- Source remains partial and every result requires certified pressure-vessel design review including external loads/pressure, heads, supports, openings, fatigue, testing, manufacture, and regulatory requirements.
- Seven numeric fields accept decimals and material text edits also clear stale state. Successful calculation renders the full addition chain, source/warnings/trace, one history record, favorite behavior, and back navigation.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| Pc 1.6, Di 2000, 20 degC, stress 185, phi .85, C2 2, C1 .3, Q345R | denominator `312.9`, delta `10.227`, design `12.227`, required nominal `12.527`, listed plate `14 mm` |
| low phi 0.6 | low-weld-efficiency warning plus mandatory certified/source warnings |
| Pc 4, Di 10000, stress 120, phi .85, C2 20, C1 .5 | required `220.5 mm`, no listed grade sentinel `0`, primary shows requirement, over-table warning |
| Pc 50, stress 100, phi 1 | denominator positive but formula-scope validation fails |
| invalid temperature, phi, allowances, material, pressure/diameter/stress | validation error and no result/history write |

### Phone Acceptance

- In the final consolidated API 23 phone pass, run nominal, low-phi, over-table, formula-scope, and invalid traceability cases. Verify no false standard recommendation.
- Verify current formula/source, temperature/material/addition labels, decimal input, stale-state clearing, warnings/trace, favorite/history, and back navigation.

## Control Valve Cv V2

### Functional Contract

- Provides preliminary Cv estimates for liquid, gas, and steam under installed conditions using ANSI/ISA-75.01.01-2012, which remains listed in ISA's current standards catalog. Source status remains `partial` and the result is not a final valve selection.
- All pressures are absolute kPa. Flow is mass flow in kg/h; liquid volumetric flow is derived from `rho=SG*1000`, while gas/steam upstream density uses the documented ideal-gas approximation.
- Liquid sizing uses `Cv=Q*sqrt(SG/dPcalc)*11.56`. When valid Pv/Pc are supplied, `FF=0.96-0.28*sqrt(Pv/Pc)` and `dPmax=FL^2*(P1-FF*Pv)` limit the sizing pressure drop.
- Gas/steam sizing uses `Cv=W/(2.73*Y*sqrt(xcalc*P1*rho1))`, `Fk=k/1.4`, and the user-entered `xT`; choked flow limits `xcalc` to `Fk*xT`.
- `FL` and `xT` are mandatory `(0,1]` valve-specific inputs. Preset values are only preliminary defaults and every result warns that final values must come from the candidate valve/manufacturer data.
- Selecting a preset records its source-scoped identity. Editing any numeric field or switching phase displays `自定义`, removes `mediumId`, clears stale output, and prevents a hazardous-medium warning from being attached to mismatched manual properties.
- Optional non-empty Pv/Pc/k/superheat text that is not numeric must fail validation rather than silently becoming absent. All controls accept decimals.
- Successful calculation renders Cv, pressure-drop/choke diagnostics, active FL or xT, source/warnings/trace, one history record, favorite behavior, and back navigation.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| water W 10000, P1 600, P2 500, SG 1, Pv 2.34, Pc 22064, FL .9 | `Q=10 m3/h`, non-choked, `Cv=11.560` |
| air W 100, P1 500, P2 450, T 300, MW 29, k 1.4, xT .72 | `rho1=5.813`, `Y=0.9537`, `Cv=2.253` |
| air P2 100, xT .72 / .50 | both choked; `xcalc=.72` / `.50`; lower xT requires larger Cv |
| water P2 0, FL .9 / .5 | both liquid-choked; lower FL produces lower available dP and larger Cv |
| chlorine preset then unchanged calculation | hazardous-medium warning present |
| chlorine preset followed by any manual edit | custom-property warning present and stale hazardous-preset identity absent |
| FL 0 or above 1; xT 0 or above 1; non-finite optional properties; P2>=P1 | validation error and no result/history write |

### Phone Acceptance

- In the final consolidated API 23 phone pass, run liquid/gas/steam, both choked branches, custom-edit/preset integrity, decimal, and invalid-coefficient cases.
- Verify preset/custom display, stale-state clearing, source/vendor warnings, result/trace, favorite/history, and back/swipe navigation.

## Choked Flow V2

### Functional Contract

- Determines gas/steam control-valve choking with `x=(P1-P2)/P1`, `Fk=k/1.4`, and inclusive criterion `x>=Fk*xT`, following the imported verified formula and current ISA listing of ANSI/ISA-75.01.01-2012.
- P1 must be positive absolute kPa; P2 may be zero as a mathematical limiting case and must remain below P1. `xT` is mandatory in `(0,1]` and must come from the actual valve construction/travel.
- Heat-capacity ratio `k` must be finite in `(1,2]`. Built-in values are partial-status typical properties and must be checked at actual temperature, pressure, and phase.
- A non-custom gas preset requires its exact preset k value. Editing k in the UI automatically selects `自定义`; domain calls with a mismatched preset identity fail validation so hazardous-gas warnings cannot be attached to unrelated properties.
- Reports signed ratio margin `Fk*xT-x`, theoretical critical downstream pressure `P2,crit=P1*(1-Fk*xT)`, and whether that threshold is physically reachable with non-negative P2.
- If `Fk*xT>1`, no non-negative P2 can meet the criterion; result is non-choked with an explicit input-review warning rather than a false choke state.
- All controls accept decimals and every preset/input edit clears stale output. Successful calculation renders status/thresholds, source/warnings/trace, one history record, favorite behavior, and back navigation.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| air P1 500, P2 450, xT .72, k 1.4 | `x=.1`, `Fk=1`, `xcrit=.72`, `P2,crit=140`, margin `.62`, non-choked |
| same input P2 140 | exact boundary, margin 0, choked |
| same input P2 100 | `x=.8`, margin `-.08`, choked warning |
| same input P2 150 | margin `.02`, near-choke warning |
| P2 0 | limiting `x=1`, accepted and choked for default air case |
| custom k 2, xT 1 | `xcrit=1.4286`, negative theoretical P2, unreachable and non-choked warning |
| air identity with k 1.35; unknown gas; k<=1 or >2; xT outside `(0,1]`; P2>=P1 | validation error and no result/history write |

### Phone Acceptance

- In the final consolidated API 23 phone pass, run nominal, exact/near/choked, P2 zero, custom k, unreachable, mismatch, and invalid cases.
- Verify gas selector switches to custom on k edit, stale-state clearing, decimal entry, source/warnings/trace, favorite/history, and back/swipe navigation.

## Orifice Meter V2

### Functional Contract

- Supports known-orifice-to-upstream-volume-flow and known-upstream-volume-flow-to-orifice modes for single-phase, full-pipe, steady/subsonic service using current ISO 5167-1:2022 and ISO 5167-2:2022 scope. The old 2003 edition is withdrawn.
- Requires pipe inside diameter 50 through 1000 mm, positive dP/upstream absolute pressure/density/dynamic viscosity, positive downstream absolute pressure, and gas k in `(1,2]`.
- Uses the Reader-Harris/Gallagher coefficient for corner, flange, and D-D/2 taps. The downstream correction uses `M2'=2L2'/(1-beta)` and pipes below 71.12 mm receive the standard small-pipe term.
- Gas expansibility uses explicit upstream absolute pressure. Input density and output volume must correspond to the same upstream temperature/pressure basis.
- Permanent pressure loss uses the coefficient-aware ISO relation, not the former `(1-beta^2)/(1+beta^2)` shortcut.
- Both iterative modes report iteration count and convergence. Non-converged, beta outside 0.1..0.75, or Re below 5000 results are visibly `source_required`; they must not appear as in-scope ISO results.
- All controls accept decimals; every mode/phase/tap/input edit clears stale output. Successful calculation renders flow/diameter, beta/C/epsilon/Re/loss/convergence, source/warnings/trace, one history record, favorite behavior, and back navigation.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| liquid D 100, d 50, dP 10, rho 1000, mu .001, D-D/2 | beta `.5`, C `.60708`, Q `19.820 m3/h`, Re `70099`, permanent loss `7.318 kPa`, converged |
| reverse same duty with Q 40 | d `67.659 mm`, beta `.6766`, C `.61438`; forward round trip returns `40.000 m3/h` |
| gas D 100, d 50, dP 50, P1 500, rho 5.8, mu .000018, k 1.4 | epsilon `.97313`, upstream volume `562.953 m3/h`, density-basis warning |
| D 50, d 25 liquid | small-pipe term active, C `.61171`, Q `4.993 m3/h` |
| beta .8 or Re below 5000 | warning and `source_required` |
| D below 50 or above 1000; d>=D; P1<=dP; gas k outside `(1,2]`; non-positive properties | validation error and no result/history write |

### Phone Acceptance

- In the final consolidated API 23 phone pass, run both modes, all three tap types, liquid/gas, small-pipe, beta/Re out-of-scope, and invalid cases.
- Verify current-standard text, upstream basis, convergence/source status, decimal entry, stale-state clearing, result/warnings/trace, favorite/history, and back/swipe navigation.

## Safety Valve Relief V2

### Functional Contract

- Provides only preliminary critical-gas/steam, liquid, and pool-fire relief area estimates using API 520 Part I 10th Edition and API 521 7th Edition; API 521 8th is still in development.
- This tool does not select the controlling relief scenario. A qualified pressure-relief study must establish credible causes, accumulation/overpressure, set pressure, relieving conditions, inlet/outlet losses, disposal system, reaction/two-phase behavior, and local regulatory basis.
- Gas/fire paths require P1 and P2 as relieving-condition absolute pressures and prove `P2/P1 <= (2/(k+1))^(k/(k-1))`. Noncritical gas is rejected because the subcritical equation is not implemented.
- Critical gas area applies `A=W*sqrt(TZ/M)/(C*Kd*P1*Kb*Kc)`, with k in `(1,2]`, explicit certified/vendor Kd/Kb/Kc, and traceable relieving T/Z/M.
- Liquid area applies `A=196.3*Q*sqrt(SG/dP)/(Kd*Kw*Kc)`. Kw is an explicit input; the tool does not derive it from viscosity/Reynolds and warns when left at 1.
- Fire mode uses `Qfire=43.2*F*Aw^0.82 kW` and `Wfire=Qfire*3600/L`, then only the proven critical-gas area path. F/Aw/L must match the reviewed fire scenario.
- All controls accept decimals and every mode/input edit clears stale output. Successful calculation renders area, corrections/critical ratios/fire values, source/danger warnings/trace, one history record, favorite behavior, and back navigation.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| gas W 500, M 29, T 323, Z 1, k 1.4, P1 1000, P2 200, Kd .975, Kb/Kc 1 | C `.02703`, critical ratio `.5283`, actual `.2`, area `63.310 mm2` |
| same gas P2 600 | noncritical validation error; no critical-formula result |
| exact P2/P1 critical boundary | accepted as critical |
| liquid Q 10, rho 1000, P1 1000, P2 200, Kd .62, Kw/Kc 1 | dP 800, SG 1, area `111.940 mm2`, Kw basis warning |
| same liquid Kw .8, Kc .8 | area `174.906 mm2` |
| fire Aw 50, F 1, L 2257 plus default gas properties/P1/P2 | heat `1068 kW`, mass `1703.8 kg/h`, area `215.730 mm2` |
| P2>=P1; k outside `(1,2]`; coefficients outside `(0,1]`; non-positive duty/properties | validation error and no result/history write |

### Phone Acceptance

- In the final consolidated API 23 phone pass, run gas critical/exact/noncritical, liquid default/corrected, fire, coefficient boundaries, and invalid cases.
- Verify downstream pressure is present for gas/fire, current editions, all correction factors, decimal input, stale-state clearing, danger warnings/trace, favorite/history, and back/swipe navigation.

## Pressure-Reducing Control Valve Cv V2

### Functional Contract

- Sizes the required Cv at one operating point for a pressure-reducing control valve. It is explicitly not a pressure safety/relief valve calculation and must never be used for overpressure protection.
- Uses current-listed ANSI/ISA-75.01.01-2012 with the reviewed liquid SI factor 11.56 and compressible N6 2.73. Source remains `partial` and final selection requires manufacturer curves.
- Every phase requires explicit same-duty properties. Liquid requires SG/Pv/Pc/FL; gas/steam requires MW/k/Z/xT. No missing property silently falls back inside validation/calculation.
- Liquid uses `dPmax=FL^2*(P1-FF*Pv)` and inclusive blocked-flow boundary. Gas/steam uses `Fk*xT` and inclusive choke boundary; both report theoretical critical outlet pressure and reachability.
- k is in `(1,2]`, FL/xT in `(0,1]`, P1/P2 absolute, and all positive properties are validated. FL/xT must come from the candidate valve construction/travel.
- Steam density remains an ideal-gas approximation and visibly requires certified steam properties near saturation/high pressure.
- All controls accept decimals; phase change installs complete phase-specific starting values and all edits clear stale output. Successful calculation renders Cv/critical diagnostics, source/danger warnings/trace, one history record, favorite behavior, and back navigation.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| gas W 500, P1 800, P2 400, T 323, MW 29, k 1.4, Z 1, xT .72 | Cv `4.054`, Y `.7685`, P2,crit `224`, non-choked, not-relief-device warning |
| same gas P2 224 / 100 | exact boundary choked / choked Cv `3.893` |
| steam T 453, MW 18.015, k 1.33, Z 1, xT .70 | Cv `6.247`, critical `.665`, steam approximation warning |
| liquid W 500, P1 800, P2 400, SG 1, Pv 0, Pc 22100, FL .9 | dPmax `648`, P2,crit `152`, Cv `.289`, non-choked |
| same liquid P2 152 | exact blocked-flow boundary, choked |
| custom gas k 2, xT 1, P2 0 | critical ratio above 1, negative theoretical P2, unreachable/non-choked warning |
| missing phase property/FL/xT; invalid pressure; k/FL/xT range; Pv>=Pc | validation error and no result/history write |

### Phone Acceptance

- In the final consolidated API 23 phone pass, run all phases, exact/choked/unreachable, missing/invalid property, and decimal cases.
- Verify the unambiguous reducing-control-valve name, anti-relief misuse warning, phase defaults, stale-state clearing, result/source/warnings/trace, favorite/history, and back/swipe navigation.

## Heat Conduction V2

### Functional Contract

- Computes one-dimensional steady plane-wall conduction with signed `Q=k*A*dT/delta`, heat flux, total thermal resistance, conductance, and explicit heat-flow direction.
- k/A/delta must be positive and finite. dT may be positive, negative, or exactly zero; zero returns zero heat flow rather than validation failure.
- Mean material temperature is mandatory, finite, and not below absolute zero. It provides a visible basis for selecting k but does not make k temperature-dependent.
- Built-in material presets are partial-status typical values. A preset identity requires its exact k; editing k in the UI displays custom material and removes the preset identity.
- A mean temperature above the preset reference maximum produces a danger warning. Formal work requires grade/manufacturer k at the actual mean temperature.
- Formula scope excludes multilayer, cylindrical/spherical, contact/fouling resistance, transient conduction, convection, and radiation.
- All controls accept decimals and every material/input edit clears stale output. Successful calculation renders signed duty/flux/direction/resistance, source/warnings/trace, one history record, favorite behavior, and back navigation.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| k 45, A 2, dT 100, delta .01 | Q `900000 W`, q `450000 W/m2`, R `.00011111 K/W` |
| k .04, A 10, dT 50, delta .1 | Q `200 W`, q `20`, R `.25`, UA `4` |
| dT -10 / 0 | signed reverse Q `-50 W` / zero duty with direction label |
| polyurethane preset, mean 121 degC | preset-temperature danger warning |
| preset carbon steel with k 40 | material-property mismatch validation error |
| heat flux exactly 20000 / above | no warning / high-flux warning |
| non-positive k/A/delta, non-finite dT, mean below -273.15 degC, unknown material | validation error and no result/history write |

### Phone Acceptance

- In the final consolidated API 23 phone pass, run preset/custom, positive/negative/zero duty, temperature exceedance, warning boundary, decimal, and invalid cases.
- Verify custom display, mean temperature, stale-state clearing, signed result/source/warnings/trace, favorite/history, and back/swipe navigation.

## Convection Heat Transfer V2

### Functional Contract

- Computes steady convection with signed `Q=h*A*dT`, `q=h*dT`, `R=1/(h*A)`, and `UA=h*A`; `dT` means surface temperature minus bulk-fluid temperature.
- h and A must be positive and finite. dT may be positive, negative, or exactly zero; zero returns a valid zero-duty state and an explicit no-net-transfer direction.
- h source is explicit: a preset typical value remains `partial`, while any manual h is `source_required` until a correlation, test, or vendor source is recorded outside this V1 input model.
- A `preset_typical` identity requires a known preset and its exact typical h. Manual h may retain a known process class solely for range comparison; unknown preset IDs are rejected.
- Built-in h ranges are broad reference ranges with partial source status. Values outside the selected process range warn; boiling and condensing selections always require a dedicated phase-change review.
- The high-heat-flux warning is strict above `50000 W/m2`, not at the boundary. Real design must address geometry, Re/Pr/Nu, properties, flow regime, radiation, wall/fouling resistance, and phase-change limits.
- All controls accept decimals, every input/preset edit and the direction-reversal action clear stale output, and successful calculation renders signed duty/flux/direction/resistance/source/warnings/trace plus one history record.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| manual h 50, A 2, dT 80, forced-air class | Q `8000 W`, q `4000 W/m2`, R `.01 K/W`, status `source_required` |
| natural-air preset h 10, A 5, dT 20 | Q `1000 W`, q `200`, R `.02`, status `partial` |
| dT -10 / 0 | reverse signed duty / valid zero duty with explicit direction labels |
| preset forced-air with h 50 / unknown preset ID | preset-property mismatch / unknown-preset validation error |
| boiling or condensing preset | danger warning requiring dedicated phase-change correlation and limits |
| heat flux exactly 50000 / above | no high-flux warning / high-flux warning |
| non-positive h/A or non-finite dT | validation error and no result/history write |

### Phone Acceptance

- In the final consolidated API 23 phone pass, run preset/manual, in/out-of-range, positive/negative/zero duty, phase-change, warning-boundary, decimal, and invalid cases.
- Verify the `反转温差方向` action, manual h source display, stale-state clearing, signed result/source/warnings/trace, favorite/history, and back/swipe navigation.

## Exchanger Area V2

### Functional Contract

- Computes preliminary heat-exchanger area with `A=Q/(U*LMTD*Ft)`; `Q` accepts W or kW and is normalized to W before calculation.
- `U`, `LMTD`, and `Ft` are explicit inputs. `Ft` must be in `(0,1]`; the effective temperature difference is always shown as `LMTD*Ft`.
- U presets carry a partial source status and a reference range. A value outside the selected range warns without silently replacing the user's value.
- Every numeric field accepts decimals; changing the U preset, heat-duty unit, or any input clears stale result/error state. Successful calculation writes one history record and exposes favorite, back, result, source, warnings, and formula trace actions.
- This is a preliminary sizing estimate. It does not calculate LMTD from terminal temperatures or replace thermal/hydraulic/mechanical exchanger design review.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| `Q=100 kW`, `U=500`, `LMTD=30 K`, `Ft=1` | `A=6.667 m2`, normalized duty `100000 W` |
| `Q=60000 W`, `U=1000`, `LMTD=20 K`, `Ft=.8` | `A=3.750 m2`, effective dT `16 K` |
| `U=100` with gas-gas preset | `U_OUTSIDE_PRESET_RANGE` warning |
| `Ft=.7` | `LOW_LMTD_CORRECTION_FACTOR` warning |
| `Q<=0`, `U<=0`, `LMTD<=0`, `Ft<=0` or `Ft>1` | validation error and no result/history write |

### Phone Acceptance

- On an unlocked API 23 phone, run both W/kW cases, change the U preset and Ft, then verify the old result clears before recalculation.
- Verify the area, normalized duty, effective temperature difference, source status, range/Ft warnings, formula trace, favorite/history, and back navigation.

## NTU Effectiveness V2

### Functional Contract

- Supports parallel-flow, counter-flow, 1-2 shell-and-tube, and cross-flow with both sides unmixed NTU-effectiveness correlations.
- Computes `Cmin`, `Cmax`, `Cr=Cmin/Cmax`, `NTU=U*A/Cmin`, effectiveness, and both maximum/actual heat-duty coefficients in W/K. The page must not label the latter as an actual heat duty because inlet temperature difference is intentionally not an input.
- Counter-flow uses the `Cr->0` and `Cr≈1` limits to avoid numerical singularity. Arrangement-specific and source-scope assumptions remain visible.
- Positive finite capacity rates, U, and area are required. Low/high NTU, near-one Cr, arrangement-correlation, and out-of-range effectiveness warnings are explicit.
- Every numeric input and arrangement action accepts decimals/clears stale state. Successful calculation writes one history record and exposes result, source, formula trace, warnings, favorite, and back actions.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| counter, `Ch=5000`, `Cc=8000`, `U=500`, `A=20` | `Cr=.625`, `NTU=2`, effectiveness `74.866%`, actual coefficient `3743.298 W/K` |
| same inputs, parallel | effectiveness `59.152%` and parallel-flow warning |
| same inputs, 1-2 shell-and-tube / both-unmixed cross-flow | effectiveness `65.562%` / `70.665%`, arrangement warning |
| counter with `Cr=1`, `NTU=1` | effectiveness `50%`, Cr-near-one warning |
| `NTU<.2` / `NTU>5` | low-NTU / high-NTU warning |
| non-positive capacity/U/area or unsupported arrangement | validation error and no result/history write |

### Phone Acceptance

- On an unlocked API 23 phone, run all four arrangements, the `Cr=1` case, low/high NTU cases, and an invalid input.
- Verify effectiveness, Cr/NTU, W/K labels, arrangement/source warnings, formula trace, stale-result clearing, favorite/history, and back navigation.

## Insulation Thickness V2

### Functional Contract

- Estimates single-layer plane-wall insulation thickness from `delta=k*(dT/qmax-1/h)`, clamping the required insulation resistance and thickness to zero when bare external convection already meets the heat-loss limit.
- Reports required/actual thermal loss, surface temperature, convection/insulation/total resistance, and material source status. The optional pipe diameter is displayed for context and must not be silently inserted into the plane-wall formula.
- Built-in material `k` values are partial-status references. Exceeding a material temperature limit warns; surface temperature above `60 degC` warns about contact safety; thickness above `200 mm` warns about space/assumption review.
- Empty optional pipe diameter is valid; a non-empty diameter must be positive. All six numeric controls accept decimals and clear stale output on edit/material change. Successful calculation writes one history record and exposes result, source, warnings, trace, favorite, and back actions.
- The model excludes cylindrical radial conduction, radiation unless folded into h, multilayer systems, thermal bridges, and product/installation selection.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| rock wool `k=.044`, `T=150/25`, `h=10`, `qmax=100` | thickness `50.6 mm`, surface `35 degC`, pipe-diameter-scope warning when D is supplied |
| glass wool same target | thickness `46.0 mm`, surface `35 degC`, preset source warning |
| `T=50/25`, `h=10`, `qmax=500` | thickness `0`, actual loss `250 W/m2`, `NO_INSULATION_REQUIRED` |
| polyurethane `T=150`, `qmax=500` | hot-surface and material-temperature-limit warnings |
| empty D / positive D | empty accepted without D warning; positive D accepted with plane-wall scope warning |
| non-positive k/h/qmax/D or inner temperature not above ambient | validation error and no result/history write |

### Phone Acceptance

- On an unlocked API 23 phone, run the rock-wool, zero-thickness, hot-surface/material-limit, empty-D, and invalid cases.
- Verify decimal entry, optional-D behavior, thickness/surface result, warnings/source/trace, stale-result clearing, favorite/history, and back navigation.

## Heat-Transfer Coefficient Lookup V2

### Functional Contract

- Looks up partial-status reference ranges for overall U by heat-transfer combination and returns minimum, maximum, typical, note, and source status.
- Supports water-water, water-oil, water-air finned, steam-water, steam-oil, steam-air finned, and gas-gas combinations. Gas/air-side limiting and steam-condensing assumptions are explicit warnings.
- The lookup is reference-only; it does not replace the full resistance network, fouling, fin-efficiency, phase-change, geometry, or vendor-data review.
- The initial page may show the default query, but changing the combination clears the old result; only the explicit query button writes one history record. Result, source, warnings, trace, favorite, and back actions remain available.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| water-water | range `800..1700`, typical `1200 W/(m2*K)`, reference-only warning |
| steam-water | typical `2000 W/(m2*K)` and condensing-assumption warning |
| water-air finned or gas-gas | gas-side-limiting warning |
| format gas-gas result | typical `20 W/(m2*K)` and `status=partial` source |
| missing or unknown range id | validation error and no result/history write |

### Phone Acceptance

- On an unlocked API 23 phone, query water-water and steam-water, switch to an air/gas combination, and verify the old result clears until query is pressed again.
- Verify min/max/typical values, notes, source/warnings/trace, one history item for the explicit query, favorite, and back navigation.

## Fin-Tube Heat Transfer V2

### Functional Contract

- Computes effective outer convection `h_eff=h_o*eta_fin`, the inner-area resistance chain, `U_i=1/R_total,i`, and the corrected outer-area basis `U_o=U_i/(A_o/A_i)`.
- Requires positive finite `h_o`, `h_i`, and `A_o/A_i`; fin efficiency is in `(0,1]`; wall resistance is finite and non-negative.
- Outputs both area bases and each resistance contribution. Fouling/contamination, contact resistance, fin temperature distribution, tube-row geometry, bypass, and air-side pressure drop remain explicit scope warnings.
- Low fin efficiency, high area ratio, high wall resistance, and area-basis consistency warnings are deterministic. All five numeric controls accept decimals and clear stale output; successful calculation writes one history record and exposes result/source/warnings/trace, favorite, and back actions.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| `h_o=80`, `h_i=3000`, `eta=.85`, `Ao/Ai=15`, `Rwall=.0002` | `h_eff=68`, `U_i=660.622`, `U_o=44.041 W/(m2*K)` |
| `Rwall=0`, `h_o=100`, `h_i=1000`, `eta=.8`, `Ao/Ai=10` | `U_i=444.444`, `U_o=44.444 W/(m2*K)` |
| `eta=.45`, `Ao/Ai=45` | low-fin-efficiency and high-area-ratio warnings |
| formatted default case | primary `660.6 W/(m2*K)`, source `status=partial` |
| non-positive h/area ratio, eta outside `(0,1]`, or negative wall resistance | validation error and no result/history write |

### Phone Acceptance

- On an unlocked API 23 phone, run the default, zero-wall-resistance, low-efficiency/high-area-ratio, and invalid cases.
- Verify Ui/Uo basis labels, effective h, resistance trace, warnings/source, decimal entry, stale-result clearing, favorite/history, and back navigation.

## Heat Loss V2

### Functional Contract

- Computes single-layer plane-wall steady heat loss with `R_cond=delta/k`, `R_conv=1/h`, `q=(T_inner-T_ambient)/(R_cond+R_conv)`, and `Q=q*A`.
- Reports heat flux, total heat loss in W and kW, outer surface temperature, each resistance, and material source status. The model requires the inner temperature to exceed ambient.
- Rock wool, glass wool, aluminium-silicate fiber, polyurethane, calcium silicate, and aerogel presets carry reference temperature limits. Radiation is not solved separately and must remain a visible scope warning.
- Hot surface, high heat flux, large total heat loss, and material-temperature-limit warnings are deterministic. All six numeric controls accept decimals and clear stale output; successful calculation writes one history record and exposes result/source/warnings/trace, favorite, and back actions.
- The model excludes cylindrical radial conduction, multilayer/thermal bridges, protection layers, contact resistance, and temperature-dependent k unless separately modeled.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| rock wool `T=150/25`, `k=.044`, `delta=.05`, `h=10`, `A=10` | `Q=1011 W`, `q=101.103 W/m2`, surface `35.11 degC` |
| aerogel same temperatures/geometry | `Q=434.4 W`, `q=43.436 W/m2`, surface `29.34 degC` |
| high-temperature/high-flux case | hot-surface and high-flux warnings |
| polyurethane at `T_inner=180 degC` | material-temperature-limit warning |
| non-positive k/delta/h/area or inner temperature not above ambient | validation error and no result/history write |

### Phone Acceptance

- On an unlocked API 23 phone, run rock wool, aerogel, high-flux/hot-surface, material-limit, and invalid cases.
- Verify Q W/kW, q, surface temperature, resistance trace, source/warnings, decimal input, stale-result clearing, favorite/history, and back navigation.

## LMTD Correction V2

### Functional Contract

- Computes counter-flow base LMTD from `P=(Tc,out-Tc,in)/(Th,in-Tc,in)` and `R=(Th,in-Th,out)/(Tc,out-Tc,in)`, then applies a Bowman-style one-shell/two-tube-pass correction factor `Ft`.
- Supports one shell/two tube passes, two shell/four tube passes via the documented `sqrt(F1)` reference approximation, and both-mixed/one-mixed cross-flow reference approximations.
- Handles `R=1` analytically, reports P/R, terminal differences, base LMTD, Ft, corrected LMTD, source status, and whether the arithmetic LMTD limit was used.
- Requires positive terminal differences, `0<P<1`, `R>0`, `P*R<1`, and a finite Ft in `(0,1]`. Low Ft, high P, extreme R, and approximation scope warnings remain visible.
- All temperature/type controls accept decimals and clear stale output. Successful calculation writes one history record and exposes result/source/warnings/trace, favorite, and back actions.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| one shell, `Th=150->90`, `Tc=30->70 degC` | `P=.3333`, `R=1.5`, `Ft=.9105`, base LMTD `69.521 K`, corrected `63.298 K` |
| R=1 limit, `Th=120->80`, `Tc=20->60 degC` | `Ft=.9209`, base LMTD `60 K`, corrected `55.256 K` |
| two shell/four tube approximation | `Ft=.9542` for the default case and approximation warning |
| both-mixed / one-mixed cross-flow | `Ft=.9167` / `.9600` and cross-flow warning |
| low Ft and extreme R case | low-Ft and extreme-R warnings |
| invalid profile, P/R boundary, temperature crossing, unsupported type | validation error and no result/history write |

### Phone Acceptance

- On an unlocked API 23 phone, run one-shell, R=1, two-shell, both cross-flow types, low-Ft, and invalid-profile cases.
- Verify P/R, Ft, base/corrected LMTD, source/approximation warnings, trace, decimal input, stale-result clearing, favorite/history, and back navigation.

## Radiation Heat Transfer V2

### Functional Contract

- Computes gray-body radiation with `q=sigma*eps_eff*(T_hot^4-T_cold^4)`, `Q=q*A`, and `h_rad=q/(T_hot-T_cold)` using absolute Kelvin temperatures internally.
- Supports parallel gray plates, a small object in a large enclosure, and general equal-area view-factor approximation. Effective emissivity and view factor are explicit outputs.
- Requires finite temperatures above absolute zero, hot surface above cold surface, emissivities in `(0,1]`, positive area, and for general mode a view factor in `(0,1]`.
- General geometry, enclosure assumptions, low emissivity/view factor, high surface temperature, high radiation flux, large duty, and low h_rad remain explicit warnings. The model excludes participating gases, multiple-surface reflection networks, occlusion, and convection coupling.
- All active numeric controls and geometry mode changes accept decimals and clear stale output. Successful calculation writes one history record and exposes result/source/warnings/trace, favorite, and back actions.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| parallel plates `300/50 degC`, eps `.9/.9`, `A=2` | eps_eff `.8182`, `q=4500.590 W/m2`, `Q=9001.181 W`, `h_rad=18.002` |
| enclosure same temperatures, eps hot `.9`, cold `.5` | eps_eff `.9`, `Q=9901.299 W`, enclosure assumption warning |
| general mode eps `.8/.7`, `F12=.6`, `A=3` | eps_eff `.4264`, `Q=7036.456 W`, general-geometry warning |
| eps `.18`, `F12=.2` | low-emissivity and low-view-factor warnings |
| formatted default | primary `9001.2 W`, effective-emissivity secondary present |
| cold hotter, below absolute zero, invalid emissivity/area/mode/view factor | validation error and no result/history write |

### Phone Acceptance

- On an unlocked API 23 phone, run parallel, enclosure, general-view-factor, low-emissivity/view-factor, high-temperature, and invalid cases.
- Verify Kelvin-based trace, q/Q/h_rad, effective emissivity, geometry warnings/source, decimal input, stale-result clearing, favorite/history, and back navigation.

## Saturated Steam V2

### Functional Contract

- Supports saturated-steam lookup by absolute pressure in MPa or saturation temperature in degC using the typed IAPWS/IF97 reference-table subset.
- Interpolates all displayed properties between adjacent table points and derives latent heat consistently as `h_vap-h_liq`; interpolation range and source status are visible.
- Reports saturation pressure/temperature, liquid/vapor enthalpy, latent heat, liquid/vapor density, vapor specific volume, interpolation interval, formula trace, and warnings.
- Pressure and temperature bounds are hard validated; pressure is absolute and the table is a preliminary reference, especially near `22.064 MPa / 373.95 degC`.
- Mode changes and query-value edits clear stale output; decimal input, explicit query/history, result/source/warnings/trace, favorite, and back actions are required.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| pressure `0.1 MPa` | `Ts=99.6 degC`, `r=2257.5 kJ/kg`, vapor density `0.590 kg/m3` |
| pressure `0.15 MPa` | `Ts=109.9 degC`, `h_liq=461.1`, `h_vap=2691.0`, `r=2229.9 kJ/kg`, interpolation warning |
| temperature `100 degC` | `Ps=0.1019 MPa`, interpolation warning |
| pressure `22 MPa` | near-critical and low-latent-heat warnings |
| invalid mode, pressure below `.001`/above `22.064`, temperature outside `6.97..373.95 degC` | validation error and no result/history write |

### Phone Acceptance

- On an unlocked API 23 phone, run pressure `0.1`, decimal `0.15`, temperature `100`, critical-near, and invalid-boundary cases.
- Verify mode/unit labels, stale-result clearing while editing, interpolation trace, enthalpy/latent-heat consistency, source/warnings, favorite/history, and back navigation.

## Superheated Steam V2

### Functional Contract

- Supports superheated-steam property estimation from absolute pressure in kPa(abs) and temperature in degC. Saturation temperature and saturated-vapor enthalpy are interpolated from the bundled saturated table.
- Validates pressure within `1..22064 kPa(abs)`, temperature above absolute zero and at or above the pressure-specific saturation temperature, and temperature no higher than the V1 `800 degC` scope.
- Uses the explicit constant-Cp approximation for superheat enthalpy/entropy and ideal-gas `v=R*T/P` only when materially superheated; the saturated boundary uses saturated-vapor specific volume.
- Reports saturation temperature, superheat, h, s, v, density, saturated-vapor h, interpolation/source status, trace, and approximation warnings. High pressure, high superheat, near saturation, and near-critical behavior remain visible limitations.
- Both decimal inputs clear stale output. Successful calculation writes one history record and exposes result/source/warnings/trace, favorite, and back actions.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| `P=500 kPa(abs)`, `T=200 degC` | `Tsat=151.8 degC`, superheat `48.2 K`, `h=2849.3 kJ/kg`, `v=.436717 m3/kg` |
| `P=500 kPa(abs)`, `T=151.8 degC` | saturated-boundary classification, superheat `0 K`, `v=.374532 m3/kg`, low-superheat warning |
| `P=5000 kPa(abs)`, `T=350 degC` | high-pressure ideal-gas warning |
| pressure below/above table, T below saturation, T above `800 degC` | validation error and no result/history write |

### Phone Acceptance

- On an unlocked API 23 phone, run the default, saturated-boundary, high-pressure, decimal, below-saturation, and out-of-range cases.
- Verify absolute-pressure units, Tsat/superheat/h/s/v/rho, approximation source/warnings/trace, stale-result clearing, favorite/history, and back navigation.

## Steam Consumption V2

### Functional Contract

- Computes steady heat-balance steam consumption with `deltaH=h1-h2`, theoretical `m=Q*3600/deltaH`, and actual `m_actual=m/eta`, where Q is kW, enthalpy is kJ/kg, and eta is entered as a percentage.
- Requires positive heat load, positive inlet steam enthalpy, finite condensate enthalpy, efficiency in `(0,100]`, and a strictly positive enthalpy drop.
- Reports enthalpy drop, theoretical/actual kg/h, actual t/h, efficiency, source, formula trace, and explicit scope limitations for start-up, distribution loss, traps, flash steam, leakage, and margin.
- Low enthalpy drop, low efficiency, and large consumption warnings are deterministic. All four numeric inputs accept decimals and clear stale output; successful calculation writes one history record and exposes result/source/warnings/trace, favorite, and back actions.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| `Q=100 kW`, `h1=2746`, `h2=419`, `eta=90%` | deltaH `2327 kJ/kg`, theory `154.7 kg/h`, actual `171.9 kg/h`, `.1719 t/h` |
| same with `eta=100%` | actual equals theoretical `154.7 kg/h` |
| deltaH `400 kJ/kg`, eta `60%` | low-enthalpy and low-efficiency warnings |
| Q<=0, h1<=0, non-finite h2, eta<=0/>100, or h1<=h2 | validation error and no result/history write |

### Phone Acceptance

- On an unlocked API 23 phone, run default, 100% efficiency, low-deltaH/low-efficiency, decimal, and invalid cases.
- Verify kg/h and t/h outputs, deltaH/eta trace, scope/source/warnings, stale-result clearing, favorite/history, and back navigation.

## LMTD Calculation V2

### Functional Contract

- Supports counter-flow and parallel-flow terminal differences using temperatures in degC; both terminal differences must be strictly positive after the selected flow mapping.
- Computes `LMTD=(dT1-dT2)/ln(dT1/dT2)` and uses the arithmetic mean only when the terminal differences are within `0.01 K`, avoiding unstable logarithmic cancellation.
- Reports both terminal differences, LMTD, AMTD, terminal ratio, and AMTD relative error. A small approach and a large AMTD approximation error are explicit warnings.
- Every temperature and flow-mode control accepts decimals and clears stale results on edit. Successful calculation writes one history record and exposes result, source, formula trace, warnings, favorite, and back actions.
- The result is for basic parallel/counter-flow terminal temperature analysis; multi-pass and cross-flow exchangers require a separate Ft correction.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| counter-flow `150->90`, `30->70 degC` | `dT1=80 K`, `dT2=60 K`, `LMTD=69.521 K` |
| parallel-flow same temperatures | `dT1=120 K`, `dT2=20 K`, `LMTD=55.811 K`, AMTD warning |
| equal counter-flow terminal differences | arithmetic-limit result `LMTD=60 K`, zero AMTD error |
| terminal differences within `0.01 K` | arithmetic-limit branch is used and trace states that choice |
| minimum terminal difference `<5 K` | `SMALL_TERMINAL_DIFFERENCE` warning |
| hot side not cooling, cold side not heating, temperature crossing, or unsupported flow | validation error and no result/history write |

### Phone Acceptance

- On an unlocked API 23 phone, run counter-flow, parallel-flow, equal/near-equal terminal cases, and a temperature-crossing invalid case.
- Verify flow switching, decimal input, stale-result clearing, terminal differences, LMTD/AMTD values, warnings, trace/source, favorite/history, and back navigation.

## Condensate Load V2

### Functional Contract

- Computes steady condensate load from heat duty `m_run=Q*3600/hfg` and design load `m_design=m_run*K`, with Q in kW, hfg in kJ/kg, and output in kg/h and t/h.
- Requires finite positive heat load, latent heat, and load factor; load factors above `3.0` are rejected as outside the V1 sizing scope.
- Reports operating/design load, formula trace, source status, and explicit limitations for start-up, traps, flash steam, backpressure, and equipment grouping.
- Low/high load-factor, unusual latent-heat, and large-load warnings are deterministic. Decimal input edits clear stale output; successful calculation writes one history record and exposes result/source/warnings/trace, favorite, and back actions.
- This is a steady heat-duty estimate, not a complete steam-trap or condensate-return sizing calculation.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| `Q=100 kW`, `hfg=2257 kJ/kg`, `K=1.5` | operating `159.5 kg/h`, design `239.3 kg/h`, `0.2393 t/h` |
| same inputs with `K=1` | design equals operating `159.5 kg/h` |
| `hfg=900`, `K=2.5` | unusual-latent-heat and high-load-factor warnings |
| `K<1`, design load `>10000 kg/h` | low-load-factor and large-load warnings where applicable |
| Q/hfg/K non-positive, non-finite, or K `>3` | validation error and no result/history write |

### Phone Acceptance

- On an unlocked API 23 phone, run default, `K=1`, decimal values, high-factor/unusual-hfg, large-load, and invalid cases.
- Verify kg/h and t/h outputs, K/hfg trace, source/scope warnings, stale-result clearing, favorite/history, and back navigation.

## Pipe Thermal Expansion V1

### Functional Contract

- Computes uniform free axial movement with `epsilon=alpha*dT` and `dL=L*epsilon`; length is entered in m, alpha in `x10^-6/K`, and movement is reported in mm.
- Computes a fully restrained axial stress screen with `sigma=-E*epsilon` under a tension-positive convention, plus a linearly reduced screen `sigma_screen=R*sigma` for `R` in `0..1`.
- The optional allowable stress produces `abs(sigma_screen)/S_allowable`; the app does not provide a code/material allowable value.
- Material presets are generic partial-source references. Editing alpha or E switches the UI to a custom material identity; preset values outside their stated temperature range produce a warning.
- Every input action clears stale output. Successful calculation exposes signed result, source status, warnings, formula trace, history, favorite, back button, and shared edge-swipe return.
- The tool is a preliminary displacement/stress screen only. It must not output universal loop dimensions or claim ASME B31 flexibility compliance.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| carbon steel `L=100 m`, `20->100 degC`, `alpha=12`, `E=200 GPa`, `R=0.5`, `S=138 MPa` | `dT=80 K`, strain `0.00096`, `dL=96 mm`, full stress `-192 MPa`, screened stress `-96 MPa`, ratio `0.695652` |
| same with `R=0` | movement remains `96 mm`, screened stress is `0`, full stress remains an upper-bound reference |
| `L=100 m`, `100->50 degC`, `R=1` | `dL=-60 mm`, full/screened stress `+120 MPa`, contraction warning |
| zero temperature difference | zero movement/stress and status `无热位移` |
| full restraint with `S=138 MPa` | `ALLOWABLE_STRESS_EXCEEDED` warning |
| invalid length/temperature/alpha/E/restraint/allowable/material or preset mismatch | validation error and no result/history write |

### Phone Acceptance

- After all newly added tools are locally closed, run default, free/partial/full restraint, heating, cooling, zero-dT, decimal, preset/custom, out-of-range and invalid cases on the API 23 phone.
- Verify signed values, optional allowable behavior, source/scope warnings, stale-result clearing, favorite/history persistence, button back, and edge-swipe return.

## Humid Air Properties V1

### Functional Contract

- Accepts dry-bulb temperature in degC, relative humidity in percent, and absolute pressure in kPa(a).
- Computes saturation/vapor pressure, humidity ratio and g/kg moisture content, dew/frost point, moist-air enthalpy, specific volume, density, and degree of saturation from one internally consistent ASHRAE/PsychroLib equation set.
- Uses the ice saturation branch below the water triple point and labels subzero output as frost-point region.
- Requires `Tdb=-40..80 degC`, `RH=1..100%`, `P=20..200 kPa(a)`, and `p_ws<P`; invalid states produce no result/history write.
- Decimal edits clear stale output. Successful calculation exposes source status, scope warnings, formula trace, history, favorite, button back and shared edge-swipe return.
- This is a state-point screening tool, not wet-bulb metrology, HVAC process/equipment sizing, comfort or high-pressure humidity analysis.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| `25 degC`, `50% RH`, `101.325 kPa(a)` | `p_ws≈3.1692 kPa`, `W≈0.009881 kg/kg_da`, moisture `≈9.881 g/kg_da`, dew point `≈13.864 degC`, enthalpy `≈50.322 kJ/kg_da`, density `≈1.177 kg/m3` |
| `25 degC`, `100% RH`, standard pressure | dew point equals dry bulb and degree of saturation equals 1 |
| same T/RH at lower pressure | humidity ratio and specific volume increase; nonstandard-pressure warning |
| subzero dry bulb/RH state | finite frost-point result and `FROST_POINT_REGION` warning |
| RH `>=90%`, RH `<=20%`, or T `>50 degC` | deterministic near-saturation, dry-air, or high-temperature warning |
| non-finite/out-of-range T/RH/P or `p_ws>=P` | validation error and no result/history write |

### Phone Acceptance

- After all newly added tools are locally closed, run default, saturated, low-RH, subzero, high-temperature, altitude/low-pressure, decimal and invalid states on the API 23 phone.
- Verify units and pressure basis, frost-point wording, source/scope warnings, stale-result clearing, favorite/history persistence, button back and edge-swipe return.

## Three-Phase Power V1

### Functional Contract

- Supports balanced `current -> power` and `useful output power -> current` modes using line-to-line RMS voltage, PF and efficiency.
- Reports electrical input kW, useful output kW, kVA, kvar, PF angle and current from one reversible power chain.
- Uses user-entered one-way line length and per-phase R/X for the concentrated-end-load voltage-drop approximation and line loss.
- The voltage-drop limit is an input, not a universal code default. Drop at/above source voltage is rejected; limit exceedance, low PF/efficiency, high current/loss and omitted impedance produce explicit warnings.
- Decimal edits and mode switching clear stale output. Successful calculation exposes source/scope, formula trace, history, favorite, button back and shared edge-swipe return.
- No cable sizing, ampacity, protection, short-circuit, harmonic/unbalance or regulatory approval is claimed.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| `400 V`, `100 A`, `PF=.9`, `eta=92%`, `L=50 m`, `R=.4`, `X=.08 ohm/km` | `S=69.282 kVA`, `P_in=62.354 kW`, `P_out=57.366 kW`, `dU≈3.420 V`, line loss `0.600 kW` |
| inverse mode with `P_out=57.366 kW` | current returns to approximately `100 A` |
| `PF=1` | reactive power and PF angle are zero |
| low PF and long/high-impedance line | low-PF and voltage-drop-limit warnings |
| zero length or zero R/X | zero drop plus `VOLTAGE_DROP_NOT_MODELED` warning |
| invalid mode/ranges or drop >= source voltage | validation error and no result/history write |

### Phone Acceptance

- After all newly added tools are locally closed, run both modes, unity/low PF, 100%/low efficiency, zero/normal/excessive drop, decimal and invalid states on the API 23 phone.
- Verify input/output power distinction, line-voltage wording, R/X units, warnings, stale-result clearing, favorite/history persistence, button back and edge-swipe return.

## Pump System Curve V1

### Functional Contract

- Builds `H_p=H0-aQ^2` from shutoff and one pump reference point and `H_sys=Hstatic+kQ^2` from static head and one system reference point at the same flow.
- Solves the positive-flow intersection analytically and reports flow, head, hydraulic power and shaft power using user-entered density/efficiency.
- Rejects non-descending pump curves, non-rising system curves, invalid values and `H0<=Hstatic`.
- Warns on far extrapolation, high static-head fraction and low assumed efficiency; every result states the quadratic screening boundary.
- Decimal edits clear stale output; successful calculation exposes source/trace/warnings/history/favorite/back/swipe actions.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| `H0=60 m`, `Qref=100 m3/h`, `Hp_ref=45 m`, `Hstatic=10 m`, `Hsys_ref=35 m`, rho `998`, eta `75%` | `a=.0015`, `k=.0025`, `Qop=111.803 m3/h`, `Hop=41.25 m`, shaft `16.717 kW` |
| `Hsys_ref=Hp_ref` | operating point equals the shared reference point |
| intersection far from Qref and high static fraction | deterministic extrapolation/static-head warnings |
| density/efficiency change only | flow/head unchanged; power changes |
| invalid curve directions or `H0<=Hstatic` | validation error and no result/history write |

### Phone Acceptance

- After all added tools are locally closed, run default, shared-reference, extrapolated, high-static, low-efficiency and invalid cases.
- Verify curve coefficients, units, warnings, stale-result clearing, history/favorite persistence, button back and edge-swipe return.

## Compressed Air Receiver V1

### Functional Contract

- Supports available standard storage, receiver sizing, and isolated pressure-decay leak modes using one reversible ideal-gas equation.
- Requires absolute high/low pressure and explicit standard temperature/pressure; outputs use `Sm3` tied to that entered state.
- Applies gas/standard Kelvin temperature correction and rejects invalid pressure order, mode-specific missing values and out-of-range temperatures/pressures.
- States isothermal, isolated-system and known-effective-volume assumptions; no pressure-vessel or compressor design claim.
- Mode/input edits clear stale output; result exposes source/trace/warnings/history/favorite/back/swipe actions.

### Deterministic Acceptance Cases

| Case | Expected result |
| --- | --- |
| `V=1 m3`, `800->600 kPa(a)`, gas/std `20 degC`, std `101.325 kPa(a)` | `1.973847 Sm3` available storage |
| demand `2 Sm3/min` for `60 s` over same pressure band | required receiver `1.01325 m3` |
| same 1 m3 system decays over `120 s` | leak `0.986923 Sm3/min` |
| changed gas or standard temperature | ideal-gas correction applied and custom-standard warning |
| reversed pressure or missing mode input | validation error and no result/history write |

### Phone Acceptance

- After local completion, test all three modes, custom standard state, large pressure swing, decimal and invalid cases.
- Verify absolute-pressure labels, Sm3 basis, mode-specific fields, warnings, stale state, history/favorite and both back actions.
