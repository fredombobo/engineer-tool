# Runtime Smoke Results

## 2026-08-02 2.1.0 Wet-Gas Cv Regression and Reviewer-Fix Recheck

Status: debug/runtime passed; formal release APP blocked on the encrypted Release signing-backup password.

- Device: HUAWEI Mate 60 Pro (`ALN-AL10`), HarmonyOS/OpenHarmony `6.1.0.115`, API 23, target `192.168.0.100:43859`.
- Production-identity debug HAP `entry/build/default/outputs/default/entry-default-signed.hap` was rebuilt from the current source, passed signing-block, code-sign and SHA-256 digest verification, and its debug Profile contains the connected phone UDID. SHA-256: `1E6B1BA9711F7764B3D9CC6A771F4C9ABF1931413B046874814F8B772EC2476B`.
- The HAP installed and launched as `engineering.tool.calculationb`; the home screen reports `56 / 56` tools.
- Regression fixed and rechecked: changing a gas preset no longer resets the selected humidity mode behind the Select UI. After selecting `相对湿度 + 额外饱和蒸汽` and then `氯气 Cl₂`, the same humidity mode and its two inputs remain visible and are used by the calculation.
- Wet-chlorine phone vector: `W=10000 kg/h`, `P1=600 kPa(abs)`, `P2=500 kPa(abs)`, `20 °C`, `RH=50%`, extra saturated steam `0.2 kg/h`, `xT=0.72`; result `Cv=91.745`, wet-gas total mass flow `10005.1502 kg/h`, `MWmix=70.799 g/mol`, water mole fraction `0.2023%`, `Z=0.92319`, and `k=1.34`.
- Both `氯气为剧毒腐蚀性介质` and `湿氯气具有强腐蚀风险` DANGER warnings render below the wet-chlorine result.
- Reviewer interaction recheck passed on this exact HAP: checked/highlighted `NPS`; checked/highlighted hydraulic `矩形 + 求坡度` and `圆形 + 求流量`; fitting label/color changed from `已启用` to `已停用`; checked/highlighted `并联`.
- Fresh Hypium result: build successful; line coverage `77.81%`, function coverage `66.36%`, branch coverage `71.49%`. The wet-gas source contract and AppGallery reviewer-fix audit also pass.
- Evidence is stored outside the release package under `artifacts/qa-evidence-2.1.0-wet-gas-20260802/` (`54` through `80` are the post-fix install and reviewer recheck).
- DevEco's temporary automatic debug-signing paths/password fields were removed from `build-profile.json5` after installation; production metadata is restored and no local signing-material references remain in tracked configuration.
- Formal release signing remains incomplete: the encrypted Release backup rejected the supplied candidate password, so no `2.1.0 / 3` Release `.app` has been generated or approved for upload.

## 2026-08-01 2.1.0 / 56-Tool Reviewer-Fix Acceptance

Status: passed.

Scope: AppGallery reviewer-reported interactions and the new gas-reducer tool; this is not a replacement for a future full 56-tool calculation matrix.

- Device: HUAWEI Mate 60 Pro (`ALN-AL10`), HarmonyOS/OpenHarmony `6.1.0.115`, phone target at `192.168.0.100:43859`.
- The signed side-by-side debug HAP (`engineering.tool.calculationb.debug`, version `2.1.0 / 3`) passed `hap-sign-tool verify-app`, installed through HDC, launched successfully, and declares both `phone` and `tablet` device types.
- Reviewer interaction 1 passed: Pipe Spec Lookup changes from checked/highlighted `DN` to checked/highlighted `NPS`.
- Reviewer interaction 2 passed: Hydraulic Gradient visibly highlights each section (`矩形 / 梯形 / 圆形`) and target (`求流量 / 求坡度`); evidence includes trapezoid/flow, rectangle/slope, and circle/flow states.
- Reviewer interaction 3 passed: Fitting Resistance toggles the visible label and color between `已启用` and `已停用`.
- Reviewer interaction 4 passed: Pipe Series/Parallel visibly highlights checked `并联` and changes the explanatory text.
- The new Gas Reducer Pressure Drop route opens and calculates with defaults. Model B returns `0.079 Pa`, outlet pressure `121.325 kPa(a)`, mass flow `8.994 kg/h`, and dual-model deviation `4.76%` with `模型一致`; warning and formula trace are rendered.
- The layered 1024 px berry-pink icon is visible on the real launcher at app-icon size. The in-app engineering UI remains industrial blue for readability.
- Runtime evidence is under `assets/appgallery/screenshots/qa-evidence-2.1.0-berry-pink/`.
- Static audits also pass for hosted-privacy flow, reactive reviewer controls, the 1024 px layered icon, all 56 registered tools, and the gas-reducer safety/dual-model contract. Because the platform-hosted privacy declaration is injected by AppGallery rather than this side-loaded debug package, its production cold-start display still requires a post-upload store build check; the app no longer contains the duplicate custom first-launch gate.

## 2026-07-18 55-Tool Expansion Package

Status: partially passed by explicit user stop.

- Exact 55-tool debug HAP installed and launched on `192.168.0.102:43859`.
- Route/search/open/back/favorite-entry matrix passed `55/55`.
- Calculation/result/FormulaTrace/favorite-restore/swipe matrix passed `23/55`, then was stopped at the user's request. No current-package calculation claim is made for the remaining 32 tools.
- Previous 50/50 evidence below remains historical evidence for the earlier package, not a substitute for the unfinished 55-tool calculation matrix.

## 2026-07-18 Final API 23 Phone Acceptance

Status: passed.

- Device: `192.168.0.102:43859`; `engineering.tool.calculationb` installs, cold-starts, and remains running.
- Current debug package route matrix: `Device route smoke passed: 50/50 tools`; evidence is under `artifacts/device-route-smoke/`.
- Current debug package calculation matrix: `Device calculation smoke passed: 50/50 tools`; every page executed its primary action, rendered a result and FormulaTrace, restored favorite state, and returned with the edge swipe. Evidence is under `artifacts/device-calculation-smoke/`.
- Steam reference results passed: saturated `99.6 degC / 2257.5 kJ/kg / 0.59 kg/m3`; superheated `151.8 degC / 48.2 K / 2849.3 kJ/kg / 0.4367 m3/kg`; consumption `171.9 / 154.7 kg/h`; condensate `159.5 / 239.3 kg/h`.
- History search/delete/confirmed clear/restart persistence, favorite search/clear/persistence, recent-tool clear, disclaimer persistence, and local privacy/disclaimer pages passed on device.
- Teal, berry-gray `#A51482`, and night themes switch and persist. Night mode explicitly themes 57 TextInputs, 43 Select menus/arrows, cards, actions, and the bottom tab labels.
- Final screenshots include `20260718-phone-home-night-final.jpeg`, `20260718-phone-unit-converter-night-result-final.jpeg`, and four steam result pages under `assets/appgallery/screenshots/`.
- Local gate passed 50 tool contracts, API 23 ArkTS build/package/sign, and Hypium (`75.95%` lines, `63.85%` functions, `71.04%` branches).
- Explicit release build passed. `hap-sign-tool verify-app` reported release profile, code-sign success, valid digest, and verify-app success.
- Runtime acceptance is complete. The remaining AppGallery blocker is the external public privacy-policy URL.

## 2026-07-18 当前调试包真机验收

Status: partially passed, not passed.

- 当前真机：`192.168.0.102:43859`，UDID `EBEB91D5D68E7512F88C90FB736F3FEEA8000FDC0DD05248997BBC150772DAFB`。
- 已找到 DevEco 自动签名生成且包含该 UDID 的 debug profile、证书和私钥库；使用该材料构建的 `engineering.tool.calculationb` debug HAP 已通过 `hap-sign-tool verify-app`，并在真机安装、启动成功。
- 当前调试包的 50 工具搜索/打开/返回/收藏入口矩阵通过：`Device route smoke passed: 50/50 tools`。证据位于 `artifacts/device-route-smoke/`。
- 四个蒸汽工具完整计算闭环通过，包含收藏切换与恢复、结果、公式追踪和滑动返回：
  - `saturated-steam`: `99.6 degC`, `2257.5 kJ/kg`, `0.59 kg/m3`；
  - `superheated-steam`: `151.8 degC`, `48.2 K`, `2849.3 kJ/kg`, `0.4367 m3/kg`；
  - `steam-consumption`: `171.9 kg/h`, `154.7 kg/h`；
  - `condensate-load`: `159.5 kg/h`, `239.3 kg/h`。
- 50 工具完整计算矩阵已完成索引 `0..13` 共 14 个工具；每个均有真机默认有效输入计算、结果状态、公式追踪、收藏切换/恢复和滑动返回证据，位于 `artifacts/device-calculation-smoke/`。
- 中断原因：真机前台先被切换到其他应用，随后 Wi-Fi HDC 目标转为 `Offline`；`192.168.0.102` 当前无法从开发机访问。索引 `14..45` 尚未运行，索引 `46..49` 的蒸汽工具已经单独通过。
- 本地复核：`bash scripts/ai/check.sh` 通过 50 工具合同、API 23 CompileArkTS/PackageHap/SignHap 和 Hypium；覆盖率为 lines `75.98%`、functions `63.92%`、branches `71.04%`。
- 结论：真实设备与可信 debug 安装链已经闭环，但全 50 工具计算矩阵、历史清理、主题持久化、免责声明持久化和最终截图尚未全部完成，不能把运行门禁标为 passed。

## 2026-07-11 真实设备连接更新

Status: not passed.

- `hdc tconn 192.168.0.102:43859` 成功，`hdc list targets` 返回该真实设备。
- 尝试安装现有 `entry-default-signed.hap` 返回 `9568322`：`signature verification failed due to not trusted app source`。
- 结论：HDC/Wi-Fi 连接已通过，但该设备尚未信任当前 HAP 的签名来源，不能将其视为安装或运行冒烟通过。
- 后续动作：在 DevEco Studio/AGC 为 `engineering.tool.calculationb` 选择或创建包含该设备的 debug profile，并使用与 profile 匹配的本地 keystore/private key 重新构建 debug HAP；安装成功后再执行四个蒸汽工具和全部 50 个工具的冒烟。

## 2026-07-11 已安装版本的局部 UI 冒烟

Status: partially observed, not passed.

- 真机已安装并可启动 `engineering.tool.calculationb`，版本 `2.0.0 / 2`，应用信息显示为 debug provision。
- 首页截图确认显示“50 / 50 个工具”、搜索框、模块折叠、全部展开和底部四栏导航：`artifacts/runtime/engineering-tools-home-20260711.png`。
- 搜索 `saturated-steam` 返回唯一匹配项，蒸汽系统自动展开，且“饱和蒸汽性质”入口可用：`artifacts/runtime/engineering-tools-steam-search-safe-20260711.png`。
- 饱和蒸汽工具页已打开，默认 `0.1 MPa(abs)` 输入、工程警告、收藏、返回和查询按钮均渲染：`artifacts/runtime/engineering-tools-saturated-steam-opened-20260711.png`。
- 未完成：用户在查询结果前切换了手机前台，因此没有把查询结果、公式追踪、历史新增或其余 3 个蒸汽工具标记为通过。

## 2026-07-10 结论更新

Status: blocked by missing runtime target (Previewer / Emulator / Device).

Latest evidence:

- `bash scripts/ai/check.sh`：通过，50 工具静态覆盖通过，CompileArkTS / PackageHap / SignHap / BUILD SUCCESSFUL。
- `powershell -ExecutionPolicy Bypass -File scripts/release/check_appgallery_readiness.ps1`：
  - `pass=17 warn=0 fail=2`
  - 通过项：名称、Bundle、权限、工具覆盖、ICON、截图、package artifact、隐私策略与标签、上架文档。
  - 失败项：
    - `runtime smoke evidence`（`not passed`）
    - `Previewer/emulator/device smoke`（`[Empty]`）
- `build-profile.json5` 与 release profile 已对齐：
  - `C:\Users\13818\Downloads\工程常用大工具包BRelease.p7b` 与工程 bundle `engineering.tool.calculationb` 对应；
  - `release signing config (default)` 已移入 release 流程。
- `scripts/release/inspect_harmony_signing_materials.ps1 -ProfilePath "C:\Users\13818\Downloads\工程常用大工具包BRelease.p7b" -CertificatePath "C:\Users\13818\.ohos\config\default_hongmeng_p9vf7Oam1SSE1X1-g7FDk2nvnlGW-UeV2zO2eZr3vx0=.cer" -KeystorePath "C:\Users\13818\.ohos\config\default_hongmeng_p9vf7Oam1SSE1X1-g7FDk2nvnlGW-UeV2zO2eZr3vx0=.p12"`：
  - PASS: profile type/release/bundle 匹配，证书链可解析；
  - WARN: 该次校验未显式锁定期望 version 参数，建议在 release 阶段固定 `versionName` 与 `versionCode`。
- 终端连接与安装前置：
  - `hdc list targets`：`[Empty]`
  - `hdc tconn 192.168.0.101:43859`：`Connect failed`
  - `hdc tconn 192.168.0.104:43859`：`Connect failed`

## 未完成项

1. 提供可连接的 DevEco Previewer / 模拟器 / 真实设备，并按 `RUNTIME_SMOKE_PLAN.md` 完成以下两阶段冒烟：
   - 先跑 4 个蒸汽工具：
     - `saturated-steam`
     - `superheated-steam`
     - `steam-consumption`
     - `condensate-load`
   - 再跑 50 工具全部：`FEATURES.json` 中每条工具的 smoke 场景至少一次；
2. 将上述冒烟截图与结果写入此文件，补齐 AppGallery 提交流程要求。
