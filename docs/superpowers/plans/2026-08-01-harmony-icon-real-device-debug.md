# HarmonyOS Icon and Real-Device Debug Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace the low-quality calculator icon with a tasteful berry-pink layered HarmonyOS icon, build a side-by-side debug HAP, and install and verify it on the user's phone.

**Architecture:** Generate one polished foreground mark with the built-in image generator, remove its chroma-key background, and use the existing release asset script to compose deterministic 1024px foreground/background/store assets. Point AppScope, Ability, and start-window icon references at one layered media resource. Build with a temporary debug-only bundle/signing configuration, install through HDC, capture evidence, then restore production metadata and remove signing secrets from tracked files.

**Tech Stack:** HarmonyOS Stage model, ArkTS/ArkUI, DevEco Studio/Hvigor, Harmony layered-image resources, PowerShell/System.Drawing, built-in image generation, hap-sign-tool, HDC.

---

### Task 1: Freeze the icon and metadata contract

**Files:**
- Modify: `scripts/ai/audit_appgallery_review_fixes.ps1`
- Test: `scripts/ai/audit_appgallery_review_fixes.ps1`

- [ ] **Step 1: Add a failing layered-icon contract**

Require `entry/src/main/resources/base/media/app_icon.json`, `app_icon_foreground.png`, and `app_icon_background.png`; require AppScope and EntryAbility to use `$media:app_icon`; require both PNG layers to be 1024x1024.

```powershell
$layeredIcon = Join-Path $root 'entry\src\main\resources\base\media\app_icon.json'
$foreground = Join-Path $root 'entry\src\main\resources\base\media\app_icon_foreground.png'
$background = Join-Path $root 'entry\src\main\resources\base\media\app_icon_background.png'
Assert-FileExists $layeredIcon 'layered app icon descriptor'
Assert-PngSize $foreground 1024 1024 'layered icon foreground'
Assert-PngSize $background 1024 1024 'layered icon background'
```

- [ ] **Step 2: Run the audit and verify it fails**

Run:

```powershell
& .\scripts\ai\audit_appgallery_review_fixes.ps1
```

Expected: FAIL because the packaged layered JSON and PNG files do not yet exist.

- [ ] **Step 3: Commit the contract after the implementation passes**

```powershell
git add scripts/ai/audit_appgallery_review_fixes.ps1
git commit -m "test: require layered HarmonyOS app icon"
```

### Task 2: Generate and process the new icon

**Files:**
- Create: `assets/appgallery/icons/app_icon_mark_source.png`
- Modify: `scripts/release/generate_appgallery_assets.ps1`
- Replace: `assets/appgallery/icons/app_icon_1024.png`
- Replace: `assets/appgallery/icons/app_icon_216.png`
- Replace: `assets/appgallery/icons/app_icon_foreground_1024.png`
- Replace: `assets/appgallery/icons/app_icon_background_1024.png`

- [ ] **Step 1: Generate the foreground mark**

Use the built-in image generator with this production prompt:

```text
Use case: logo-brand
Asset type: HarmonyOS engineering calculator app icon foreground mark
Primary request: Create a distinctive premium geometric symbol for “工程计算工具箱”, combining precision engineering, pipe/flange geometry, measurement, and calculation in one simple mark.
Style: crisp vector-friendly mobile app icon, restrained industrial design, strong silhouette at 48px, no text, no letters, no calculator keypad cliché.
Composition: centered single mark, symmetrical and compact, generous 18% safe margin, no elements touching edges.
Palette: porcelain white and brushed-silver main mark with one restrained warm copper accent; do not use purple or neon colors.
Background: perfectly flat solid #ff00ff chroma-key background, uniform with no texture, shadow, gradient, reflection, or floor.
Avoid: words, numbers, formulas, plus-sign badge, clipart, cartoon style, excessive detail, watermark, cast shadow.
```

Expected: a centered, legible, tasteful mark on a uniform magenta background.

- [ ] **Step 2: Remove the chroma key and validate transparency**

Run the bundled imagegen helper against the generated source and save the transparent result as `assets/appgallery/icons/app_icon_mark_source.png`.

Expected: RGBA PNG, transparent corners, no magenta fringe, visible subject area between 25% and 70% of the canvas.

- [ ] **Step 3: Replace procedural artwork with deterministic compositing**

Update `generate_appgallery_assets.ps1` to:

- create a mature berry-pink background with restrained radial depth and a subtle engineering grid;
- keep the generated mark inside the HarmonyOS safe zone;
- generate a transparent 1024px foreground layer;
- generate an opaque 1024px background layer;
- composite the 1024px store icon and derive the 216px preview with high-quality bicubic interpolation.

The script must use these stable colors:

```powershell
$deepBerry = [System.Drawing.ColorTranslator]::FromHtml('#5A153A')
$rose = [System.Drawing.ColorTranslator]::FromHtml('#D94F8A')
$grid = [System.Drawing.Color]::FromArgb(26, 190, 218, 245)
$copper = [System.Drawing.ColorTranslator]::FromHtml('#D99545')
```

- [ ] **Step 4: Generate and inspect all four assets**

Run:

```powershell
& .\scripts\release\generate_appgallery_assets.ps1
```

Expected: all PNGs exist, 1024px files are exactly 1024x1024, the preview is 216x216, and the mark remains legible at 108px.

### Task 3: Package the layered icon resource

**Files:**
- Delete: `entry/src/main/resources/base/media/app_icon.svg`
- Create: `entry/src/main/resources/base/media/app_icon.json`
- Create: `entry/src/main/resources/base/media/app_icon_foreground.png`
- Create: `entry/src/main/resources/base/media/app_icon_background.png`
- Verify: `AppScope/app.json5`
- Verify: `entry/src/main/module.json5`

- [ ] **Step 1: Add the layered descriptor**

```json
{
  "layered-image": {
    "background": "$media:app_icon_background",
    "foreground": "$media:app_icon_foreground"
  }
}
```

- [ ] **Step 2: Copy the generated layers into packaged resources**

Copy `app_icon_foreground_1024.png` and `app_icon_background_1024.png` to the corresponding packaged media paths without changing dimensions.

- [ ] **Step 3: Verify all icon references**

Expected references:

```json5
"icon": "$media:app_icon"
"startWindowIcon": "$media:app_icon"
```

- [ ] **Step 4: Run the icon/review audit**

Run:

```powershell
& .\scripts\ai\audit_appgallery_review_fixes.ps1
```

Expected: PASS for hosted privacy flow, reactive controls, and 1024px layered icon resources.

- [ ] **Step 5: Commit the icon implementation**

```powershell
git add assets/appgallery/icons entry/src/main/resources/base/media scripts/release/generate_appgallery_assets.ps1 scripts/ai/audit_appgallery_review_fixes.ps1
git commit -m "feat: redesign layered engineering toolbox icon"
```

### Task 4: Build a same-code side-by-side debug HAP

**Files:**
- Temporarily modify, then restore: `AppScope/app.json5`
- Temporarily modify, then restore: `build-profile.json5`
- Output: `entry/build/default/outputs/default/entry-default-signed.hap`

- [ ] **Step 1: Verify the debug device connection**

Run:

```powershell
& 'C:\Program Files\Huawei\DevEco Studio\sdk\default\openharmony\toolchains\hdc.exe' tconn 192.168.0.102:43859
& 'C:\Program Files\Huawei\DevEco Studio\sdk\default\openharmony\toolchains\hdc.exe' list targets
```

Expected: `192.168.0.102:43859` appears as a target. If not, report the connection blocker and do not claim phone testing.

- [ ] **Step 2: Use a temporary debug-only identity**

Set the temporary bundle name to `engineering.tool.calculationb.debug` so the production installation remains untouched. Inject debug signing only from the workstation signing directory; never copy passwords or private keys into Git.

- [ ] **Step 3: Build and verify the HAP**

Run the project Hvigor wrapper for a clean debug assembly, then verify the signed HAP with `hap-sign-tool verify-app`.

Expected: build exit code 0; verified profile is debug; bundle name is `engineering.tool.calculationb.debug`; target device UDID is present.

### Task 5: Install, smoke-test, capture evidence, and restore metadata

**Files:**
- Create: `assets/appgallery/screenshots/qa-evidence-2.1.0-berry-pink/`
- Restore: `AppScope/app.json5`
- Restore: `build-profile.json5`

- [ ] **Step 1: Install and launch the debug HAP**

```powershell
& $hdc install -r $signedHap
& $hdc shell aa start -a EntryAbility -b engineering.tool.calculationb.debug
```

Expected: install succeeds and the app launches without replacing `engineering.tool.calculationb`.

- [ ] **Step 2: Verify the installed icon and first screen**

Use Computer Use and HDC screenshots to confirm the launcher/recent-task icon matches the new mark and the home screen opens with 56 tools.

- [ ] **Step 3: Verify the four reviewer interactions**

Check and capture:

- pipe specification NPS selection highlight;
- hydraulic-gradient shape/solve-mode highlight;
- fitting-resistance enabled/disabled text and selected state;
- series/parallel mode highlight.

Expected: every tap causes a visible state change and no page becomes blank or unresponsive.

- [ ] **Step 4: Verify the new gas reducer entry**

Open “气体大小头压降”, calculate the default dry-gas case, and capture the result, warning, and formula trace.

- [ ] **Step 5: Restore production metadata**

Restore `engineering.tool.calculationb`, remove temporary `signingConfigs` and `signingConfig`, and scan tracked files:

```powershell
rg -n "storePassword|keyPassword|signingConfigs|engineering\.tool\.calculationb\.debug" AppScope build-profile.json5 entry
git diff --check
```

Expected: no signing password, private-key path, debug bundle name, or debug signing block remains in tracked production metadata.

- [ ] **Step 6: Run final verification**

```powershell
& .\scripts\ai\audit_tool_coverage.ps1
& .\scripts\ai\audit_appgallery_review_fixes.ps1
& .\scripts\ai\audit_gas_reducer_pressure_drop_contract.ps1
```

Expected: all audits pass and the real-device screenshots exist.
