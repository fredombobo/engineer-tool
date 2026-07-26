# Quality Document

## Verification Path

Run the repository checks:

```bash
bash scripts/ai/check.sh
```

Compile and execute the locally configured domain test suite when the DevEco toolchain is available:

```powershell
& "C:\Program Files\Huawei\DevEco Studio\tools\node\node.exe" "C:\Program Files\Huawei\DevEco Studio\tools\hvigor\bin\hvigorw.js" --no-daemon --mode module -p module=entry -p product=default test
```

`entry/src/test/List.test.ets` is only the Hvigor local-test entry bridge. The canonical 50-tool suite remains under `entry/src/ohosTest/ets/`.

The repository check includes `scripts/ai/audit_tool_coverage.ps1`, which verifies all 50 tool IDs across harness features, ArkTS registry, AppShell routes, ArkUI pages, domain directories, and deterministic `ohosTest` sources.

Run the release-readiness check:

```powershell
powershell -ExecutionPolicy Bypass -File scripts/release/check_appgallery_readiness.ps1
```

Install a built HAP over an already-connected `hdc` target:

```powershell
powershell -ExecutionPolicy Bypass -File scripts/release/install_hap_to_device.ps1 -HapPath "<path-to.hap>" -Target "<ip:port-or-target-id>"
```

Inspect externally supplied HarmonyOS signing materials before configuring DevEco signing:

```powershell
powershell -ExecutionPolicy Bypass -File scripts/release/inspect_harmony_signing_materials.ps1 -ProfilePath "<release-profile.p7b>" -ExpectedBundleName "engineering.tool.calculationb"
```

## Quality Gates

- No production import from `.codex` or `CodeBuddy`.
- All 50 registered tools have deterministic calculation test sources.
- All 50 registered tools must pass `scripts/ai/audit_tool_coverage.ps1`.
- Calculator logic has no ArkUI dependency.
- User-facing Chinese text is manually defined in this project.
- DevEco/Hvigor build is run when toolchain is available.
- Record when test sources exist but the local Hvigor toolchain does not expose a runnable test task.
- Release readiness must fail until real screenshots, signing configuration, and Previewer/emulator/device smoke evidence exist.
- Release profile inspection must pass the expected bundle-name check before a profile is configured in `build-profile.json5`.

## Data Quality

Static unit conversion factors, concentration presets, solution-preparation material-balance assumptions, pH equilibrium assumptions, vertical-tank geometry and inventory assumptions, horizontal-tank partial head volume assumptions, spherical-tank geometry assumptions, rectangular-tank geometry assumptions, tank-wall-thickness formula and plate-thickness assumptions, control-valve Cv coefficients and media presets, choked-flow k/xT assumptions, orifice-meter ISO 5167 assumptions, safety-valve relief-area assumptions, PRV Cv assumptions, heat-conduction material k presets, convection h ranges, exchanger U ranges, LMTD temperature-difference assumptions, LMTD correction-factor approximations, NTU-effectiveness correlations, insulation material k presets and plane-wall assumptions, heat-transfer coefficient U reference ranges, fin-tube heat-transfer area-basis assumptions, heat-loss plane-wall/radiation assumptions, radiation heat-transfer emissivity and view-factor assumptions, gas-density molar-mass presets, media-property tables, pipe standard tables, pipe-spec lookup data, velocity reference ranges, roughness presets, fitting K/LeD tables, gravity-flow medium-property interpolation tables, hydraulic-gradient Manning roughness presets, water-hammer fluid/material presets, pump efficiency/safety-factor lookup tables, motor power grades, NPSHa vapor-pressure presets, and NPSH margin check criteria are treated as engineering reference data. Each migrated data table should carry a source and verification status.
