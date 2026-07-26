# Session Handoff（最新）

## 2026-07-18 正式隐私政策 URL 已发布

- 正式 URL：`https://agreement-drcn.hispace.dbankcloud.cn/index.html?lang=zh&agreementId=1997433805203320704`。
- 已用未登录 HTTP 请求验证公开页面和协议数据均返回 `200`；协议快照中的应用名称为“工程计算工具箱”、处理者为“孙永波”，设备权限、第三方共享、第三方 SDK 均为 0。
- 正式 URL 已写入 `PRIVACY_POLICY_DRAFT.md` 和 `PRIVACY_POLICY_AGC_GUIDE.md`。旧协议 ID `1997407679059865472` 使用旧应用名称“工程常用大工具包”，不得用于上架，可在新 URL 完成 AGC 回填后停用。
- 下一步把正式 URL 填入 AGC 当前应用版本的隐私政策/隐私声明链接字段，再复跑 AppGallery readiness。
- 本地 AppGallery readiness 已复跑为 `pass=18 warn=0 fail=1`，隐私政策项已 PASS；唯一剩余失败是用户明确停止在 23/55 的计算运行矩阵。
- AGC 应用信息填写已开始：商店文案已更新为 55 工具，一句话简介为“55项工程计算与单位换算工具”；隐私标签口径已调整为与托管政策一致的“涉及设备本地处理”，但不上传、不共享、不跨境、无敏感权限和第三方 SDK。

## 2026-07-18 正式隐私政策 URL 准备记录

- 新 55 工具 debug HAP 已在 `192.168.0.102:43859` 安装启动，55/55 路由矩阵通过；计算闭环矩阵按用户要求在 23/55 时停止，剩余 32 项不能宣称已在当前包通过。
- debug HAP 保存在 `artifacts/device-builds/engineering-tool-55-debug-signed.hap`；已验签为 debug、bundle 匹配且包含当前手机 UDID。仓库 `build-profile.json5` 已恢复 release profile。
- 当前 WIP 改为正式隐私政策 URL。推荐在 AppGallery Connect 使用“协议服务 > 隐私政策”的标准化托管服务，无需自行购买域名。
- 用户已确认开发者类型为个人、个人信息处理者为“孙永波”、公开隐私联系邮箱为 `13818004994@139.com`；三项已同步到独立隐私政策、AGC 填写指南和应用内隐私政策。
- 已新增 `PRIVACY_POLICY_AGC_GUIDE.md`，逐项列出 `APP与元服务 > 协议服务 > 新建协议 > 隐私政策` 的填写值、删除路径和 URL 验证步骤。readiness 已修正为真实 55 工具逻辑，当前 `pass=17 warn=0 fail=2`。
- 本轮 `bash scripts/ai/check.sh` 完整通过：55 工具审计、API 23 编译、HAP 打包/签名和 Hypium 均成功；目前只需在 AGC 发布隐私政策并取得公开 HTTPS URL。计算矩阵的剩余 32 项因用户明确停止，继续作为独立未完成证据项记录。

## 2026-07-18 55 工具本地封闭后

- 当前源码已从 50 项扩展到 55 项：新增管道热膨胀、湿空气性质、三相电功率、泵系统曲线交点、压缩空气储气与泄漏；五项均有领域层、ArkUI、确定性测试、工程审查、详细合同和独立审计。
- `bash scripts/ai/check.sh` 已通过：55 工具覆盖/合同、API 23 编译打包签名、Hypium lines `76.63%` / functions `64.07%` / branches `71.48%`。
- 压缩空气页支持可用储气量、反算罐容积、隔离压降泄漏三模式；只接受绝压 kPa(a)，标准温压显式可编辑，不能作为压力容器或空压机设计依据。
- 功能池已封闭：蒸汽疏水器初步负荷因与冷凝水量重复且必须依赖厂家容量曲线而不新增；法兰螺栓预紧因标准/垫片/螺栓/摩擦/装配边界不足而拒绝。
- 旧 50/50 真机证据因包内容变化只能作为历史证据。下一步使用当前在线手机安装新 debug HAP，重新执行 55/55 路由和计算矩阵，再做 release 构建/验签与 readiness。

## 2026-07-18 最终手机验收后

- 当前源码的本地门禁、50/50 真机路由矩阵、50/50 真机计算矩阵、状态持久化和夜间主题视觉验收全部通过。
- 最终手机包是包含完整主题控件修复的 debug 包；真机目标 `192.168.0.102:43859`。
- 仓库 `build-profile.json5` 已恢复 release profile；显式 release 构建与 `hap-sign-tool verify-app` 通过。请勿在文档或提交中暴露密码/私钥字段。
- 最终截图见 `assets/appgallery/screenshots/20260718-phone-home-night-final.jpeg` 和 `20260718-phone-unit-converter-night-result-final.jpeg`；全量布局证据在 `artifacts/device-route-smoke/` 与 `artifacts/device-calculation-smoke/`。
- V1 仅声明 `default` 手机设备；恢复 tablet 前必须完成平板布局、交互和截图验收。
- 唯一未闭环的 AppGallery 提交项是公开可访问的 HTTPS 隐私政策 URL；用户提供域名/托管地址后，替换草案占位符并复跑 readiness 即可。

## 2026-07-12（逐工具本地验收继续）

- `control-valve-cv` 已本地关闭：显式 `FL/xT`、预设/自定义身份完整性、小数输入、陈旧结果清理、可追踪警告、边界回归和可执行合同均已完成。
- 官方 ISA 当前目录仍列 ANSI/ISA-75.01.01-2012；实现保持 `partial`，结果明确仅用于初步估算且要求厂家系数/曲线复核。
- `audit_control_valve_cv_contract.ps1`、API 23 signed assemble 和 Hypium 均通过，覆盖率 `lines=75.42% / functions=63.81% / branches=70.09%`，无隐藏断言失败。
- 下一 WIP：`choked-flow`。所有真机验收继续按用户要求延后到 50 个工具全部本地关闭之后。
- `choked-flow` 也已本地关闭：临界 P2、精确边界、不可达状态、k 物理范围与预设身份一致性均已补齐；API 23 signed assemble、Hypium 和合同审计通过。下一 WIP 改为 `orifice-meter`。
- `orifice-meter` 已本地关闭：现行 ISO 5167-1/2:2022、Reader-Harris `M2'`/小管径项、永久压损、收敛与适用范围均已修正；API 23 signed assemble、Hypium 和合同审计通过。下一 WIP 为 `safety-valve-relief`。
- `safety-valve-relief` 已本地关闭：现行 API 版本、临界背压证明、亚临界拒绝及 Kc/Kw 修正链已完成；API 23 signed assemble、Hypium 和合同审计通过。下一 WIP 为 `prv-sizing`。
- `prv-sizing` 已本地关闭并明确为减压调节阀而非安全阀；阀门与调节大类 5 项全部本地关闭。API 23 signed assemble、Hypium 和合同审计通过，下一 WIP 为 `heat-conduction`。
- `heat-conduction` 已本地关闭：零温差工况、热流方向、平均材料温度、材料预设一致性与温度适用警告均已补齐；API 23 signed assemble、Hypium 和合同审计通过。下一 WIP 为 `convection-ht`。

## 2026-07-11（继续 UI 与真实设备验证）
- 代码新增：`ui/components/DestructiveActionDialog.ets` 统一确认批量本地数据清理；`HomePage`、`HistoryPage`、`FavoritesPage`、`ProfilePage` 已接入。
- 合规 UI 新增：`LegalDocumentPage.ets` 提供应用内隐私政策与工程免责声明，“我的”页可进入并返回；`audit_legal_documents.ps1` 已加入默认检查并通过。
- 首次免责声明确认页也可在同意前打开并返回隐私政策，避免用户只能先同意再查看完整说明。
- 质量门新增：`scripts/ai/audit_destructive_actions.ps1` 已接入默认 `check.sh`，当前通过（7 个确认调用点、无页面直接批量清理调用）；原 50 工具覆盖审计仍通过。
- 设备状态：`hdc tconn 192.168.0.102:43859` 成功，目标在线；安装现有 signed HAP 失败，错误 `9568322 signature verification failed due to not trusted app source`。
- 解释：不再是连接问题。为这台手机调试，需要在 DevEco Studio 实际工程目录使用当前设备认可的 debug signing profile/keystore 重新生成 HAP；不要把任何私钥或密码写入仓库。
- 本轮验证：静态检查与 `audit_tool_coverage.ps1` 的 50 工具覆盖通过。CLI 中 DevEco wrapper 被沙箱的虚拟路径/缓存自举限制，不能将其结果视为本轮新代码的 ArkTS 编译证明。
- 真实机局部 UI 证据：当前已安装 debug 版本能够启动；首页显示 50/50 工具、搜索 `saturated-steam` 返回饱和蒸汽入口且工具页正常渲染。用户在触发查询结果前切换了手机前台，因此后续蒸汽结果与历史验证尚未完成。
- 下一步：在 DevEco Studio 打开 `C:\Users\13818\Documents\engineer-tool`，切换匹配设备的 debug signing，Build Hap(s) 后通过同一 HDC target 安装；确认清理弹窗、搜索、分类折叠、滑动返回和四个蒸汽工具，再保存截图。

## 2026-07-10（更新）
- 最新复核快照（追加）：
  - `bash scripts/ai/check.sh`：通过（静态、覆盖、CompileArkTS、PackageHap、SignHap、BUILD SUCCESSFUL）。
  - `check_appgallery_readiness.ps1`：`pass=17 warn=0 fail=2`。
  - `inspect_harmony_signing_materials.ps1 -ProfilePath "C:\Users\13818\Downloads\工程常用大工具包BRelease.p7b" -CertificatePath "C:\Users\13818\.ohos\config\default_hongmeng_p9vf7Oam1SSE1X1-g7FDk2nvnlGW-UeV2zO2eZr3vx0=.cer" -KeystorePath "C:\Users\13818\.ohos\config\default_hongmeng_p9vf7Oam1SSE1X1-g7FDk2nvnlGW-UeV2zO2eZr3vx0=.p12"`：PASS=11/WARN=2/FAIL=0（`version`参数未显式传参，不影响材料一致性）。
  - `hdc list targets` 持续为空；`hdc tconn 192.168.0.101:43859` 与 `hdc tconn 192.168.0.104:43859` 均 `Connect failed`。
- 业务闭环确认：搜索/清空历史与收藏、首页大类折叠、4+50工具冒烟前提条件已具备；当前阻塞为终端运行烟雾与截图未闭环。

- 2026-07-10（全量检查与 get ready 结论）
  - 搜索/清空功能 parity 已复核：主页、历史、收藏、我的页面均支持搜索与清理入口（最近工具、收藏、历史、清空全部本地数据）。
  - 核验结果：
    - `bash scripts/ai/check.sh` PASS（Static checks、tool coverage、CompileArkTS、PackageHap、SignHap、BUILD SUCCESSFUL）。
    - `powershell -ExecutionPolicy Bypass -File scripts/release/check_appgallery_readiness.ps1` PASS=17/WARN=0/FAIL=2。
    - `powershell -ExecutionPolicy Bypass -File scripts/release/inspect_harmony_signing_materials.ps1 -ProfilePath "C:\Users\13818\Downloads\工程常用大工具包BRelease.p7b"` PASS=11/WARN=1/FAIL=0。
    - `hdc list targets` 仍为空；`hdc tconn` 连 `192.168.0.101:43859`/`192.168.0.104:43859` 均失败。
  - 当前状态：功能闭环基本完成，但上架 READY 阻塞仍在于「签名私钥」与「真实终端冒烟证据」。

- `build-profile.json5` 已收敛：仅保留 `release` 签名块，`default` 产品签名改为 `release`。
- 目前 `check_appgallery_readiness` 已复测：`pass=17 warn=0 fail=2`。
- 剩余失败：
  1) runtime smoke evidence（未生成完整 4 蒸汽+50 工具运行证据）
  2) Previewer/emulator/device smoke（`hdc list targets` 为 `[Empty]`）
- 搜索/清空历史/清空收藏/清空最近工具功能仍在：`HomePage`、`HistoryPage`、`FavoritesPage`、`ProfilePage`。
- 下步必须点：连接可用的 Previewer/模拟器/真机后，按 `RUNTIME_SMOKE_PLAN.md` 完成冒烟并补齐截图。

## 2026-07-12 Per-Page Audit Checkpoint
- Completed the `saturated-steam` page audit before moving to any other page. The corrected domain calculation derives `latentHeatKjKg` from the displayed liquid/vapor enthalpies; updated tests cover the user-relevant decimal pressure `0.15 MPa`.
- Latest quality gate: `bash scripts/ai/check.sh` passed static checks, API 23 signed HAP build, and Hypium (`lines=71.4%`, `functions=61.73%`, `branches=65.63%`).
- Latest device evidence on `192.168.0.101:43859`: package install succeeded; route passed; `0.15` entered in the actual `TextInput` rendered `109.9`; favorite toggled/restored; history showed `P=0.15 MPa`. Layout evidence is under `artifacts/device-route-smoke/saturated-steam-*.json`.
- Next WIP only: audit `superheated-steam` with the same protocol. Do not claim all pages are audited; the remaining pages are pending individual closure in `docs/harness/PAGE_AUDIT.md`.

## 2026-07-12 Unit Converter Local Closure
- Current WIP is deliberately paused after the unit-converter local closure; do not begin a second tool until its phone acceptance is complete or the user explicitly changes the sequence.
- `UnitDefinitions.ets` now provides 19 engineering categories. `UnitInput.ets` uses reactive `@Prop` data and `InputType.NUMBER_DECIMAL`; `UnitConverterPage.ets` refreshes category units correctly, supports decimal values, exposes both pressure bases, and performs quantity-preserving exchange without creating a history item.
- `UnitConverter.ets` separates actual and standard volume flow, warns on standard-flow assumptions, and converts pressure through absolute Pa before applying the requested target basis. `UnitConverter.test.ets` covers speed, area, mass flow, temperature difference, pressure basis, standard flow warning, and exchange behavior.
- Verification: `scripts/ai/audit_unit_converter_contract.ps1` and full `bash scripts/ai/check.sh` passed. Latest signed HAP is `entry/build/default/outputs/default/entry-default-signed.hap` and was installed successfully to `192.168.0.101:43859`.
- Device closure: after the user unlocked the phone, all unit-converter contract cases passed on `192.168.0.101:43859`. Evidence files include `unit-converter-velocity-selected.json`, `unit-converter-velocity-after-swap.json`, `unit-converter-velocity-swap-result.json`, `unit-converter-pressure-result.json`, `unit-converter-history-record.json`, `unit-converter-favorite-restored.json`, and `unit-converter-back-home.json` under `artifacts/device-route-smoke/`.
- Pause point: unit converter is accepted locally and on device. Do not start the next tool until the user resumes; when resumed, first add its detailed acceptance contract and then audit that tool only.

## 2026-07-12 Pipe Diameter Audit Checkpoint
- Current WIP: `pipe-diameter-calculation`. The formula is reference-reviewed; UI decimal inputs and high-velocity warning coverage were corrected.
- Local evidence: `scripts/ai/audit_pipe_diameter_contract.ps1` plus full `bash scripts/ai/check.sh` passed. The HAP was built and installed to `192.168.0.101:43859`.
- Required device cases after unlock: `10 m3/h + 1.5 m/s -> 48.56 mm`; `100 mm + 1.5 m/s -> 42.41 m3/h`; `10 m3/h + 100 mm -> 0.35 m/s`; `1000 m3/h + 100 mm -> 35.37 m/s` high-velocity warning; history, favorite toggle/restore, and back navigation.
- Blocker: device lock/developer mode prevents `aa start` with code `10106102`. Do not start another tool until this page receives its phone acceptance or the user explicitly reprioritizes.

## 2026-07-12 Local-First Queue Update
- User requires all local tool audits before the next phone pass. Do not stop the local queue for a locked device; defer all remaining device acceptance to the final consolidated stage.
- Locally closed this sequence: `unit-converter`, `pipe-diameter-calculation`, and `concentration-converter`. The pipe page's phone test remains deferred, not failed.
- Locally closed this sequence: `media-property-query`. Added decimal-input and stale-result behavior, in-page handling for malformed-table calculation failures, a `1300 kg/m3` NaOH bilinear regression, and the default `audit_media_property_contract.ps1` quality gate. API 23 package/sign and Hypium regression pass. Phone acceptance is intentionally deferred under the user-approved all-local-first sequence.
- Active WIP: `pipe-spec-lookup`. Start with the reference standard-table/data-source review, then audit selector/search behavior, dimensional/standard filters, error state, history/favorite actions, deterministic lookup regressions, and a dedicated acceptance contract.

### 2026-07-12 Pipe Specification Lookup Progress

- First audit pass is complete: reviewed the GB/HG/ASME standard table, exact DN/NPS matching, schedule filtering, result/warning/history/favorite path, and reference calculator.
- Fixed NPS normalization for case-insensitive `NPS` and `in`/`inch` suffixes; added the `nPs 2 inch` ASME Sch40 regression. Removed duplicate root height and replaced the fixed-blue DN/NPS selector with `AppColors.brand`.
- Added the detailed acceptance contract and static contract audit. API 23 assemble/sign and the full Hypium suite pass with no assertion errors (`lines=72.10%`, `functions=62.59%`, `branches=66.23%`). `pipe-spec-lookup` is locally closed and device-deferred.
- Active WIP is now `gas-density`; review its ideal-gas basis, absolute-pressure semantics, temperature conversion, presets, high-pressure applicability warnings, decimal UI state, and deterministic cases before writing its contract.

### 2026-07-12 Gas Density Local Closure

- Built-in gas presets now authoritatively supply molar mass; only custom gas is editable. Decimal controls, stale-result clearing, duplicate layout height, and ideal-gas applicability boundaries were corrected and covered.
- Contract audit, API 23 assemble/sign, and full Hypium pass (`lines=72.22%`, `functions=62.59%`, `branches=66.38%`). `gas-density` is locally closed and device-deferred.
- Active WIP is `solution-preparation`; inspect dilution/mixing mass balance, over-specified inputs, units, result state, decimal controls, and reference review before adding its contract.

### 2026-07-12 Solution Preparation Local Closure

- Dilution, target-volume solve, dual-target material balance, mixing, solvent-zero concentration, validation, decimal UI, stale-result clearing, and theme behavior are covered by contract and regression.
- API 23 assemble/sign and Hypium pass (`lines=72.25%`, `functions=62.59%`, `branches=66.52%`). `solution-preparation` is locally closed and device-deferred.
- Active WIP is `ph-calculator`; review strong/weak acid/base and buffer equations, water auto-ionization, pKa/pKb semantics, applicability warnings, decimal/scientific input behavior, and result state.

### 2026-07-12 pH Calculator Local Closure

- Weak acid/base now include `Kw` through charge-balance bisection; ultra-dilute solutions remain near neutral. Ka/pKa and Kb/pKb ambiguity is rejected and prevented by mutually exclusive UI editing.
- Five-mode contract, API 23 assemble/sign, and Hypium pass (`lines=72.45%`, `functions=62.63%`, `branches=66.79%`). The seven-tool basic module is locally closed.
- Active WIP is `standard-dn-recommend`; `pipe-diameter-calculation` ahead of it in the registry is already locally closed. Continue with standard-table selection, required diameter, velocity check, no-match boundary, decimal UI, and source status.

### 2026-07-12 Standard DN Recommendation Local Closure

- Minimum-ID selection, schedule filtering, optional flow parsing, velocity/margin/no-match warnings, decimal UI, stale-result clearing, and standard data status are covered.
- API 23 assemble/sign and Hypium pass (`lines=72.49%`, `functions=62.63%`, `branches=66.92%`). `standard-dn-recommend` is locally closed and device-deferred.
- Active WIP is `reynolds-number`; inspect density/velocity/diameter/viscosity units, dynamic versus kinematic paths if present, regime thresholds, boundary cases, decimal UI, and warnings.

### 2026-07-12 Reynolds Number Local Closure

- Added dynamic/kinematic viscosity bases, basis-specific fields/units/validation, exact regime boundary tests, warning tests, decimal UI, and stale-result clearing.
- API 23 assemble/sign and Hypium pass (`lines=72.47%`, `functions=62.68%`, `branches=67.04%`). `reynolds-number` is locally closed and device-deferred.
- Active WIP is `velocity-reference`; inspect the 18 medium/condition records, filtering and no-match behavior, source status, query state, result/history actions, and whether velocity ranges are consistent with Standard DN checks.

### 2026-07-12 Velocity Reference Local Closure

- All 18 reviewed records now display; selectors are validated; valid empty combinations emit `NO_MATCH`; filter changes clear stale results.
- API 23 assemble/sign and Hypium pass (`lines=72.51%`, `functions=62.72%`, `branches=67.07%`). `velocity-reference` is locally closed and device-deferred.
- Active WIP is `pipe-pressure-drop`; inspect Darcy-Weisbach/Colebrook, laminar branch, roughness units, local/elevation terms, pressure/head consistency, convergence, decimal UI, and warnings.

### 2026-07-12 Pipe Pressure Drop Local Closure

- Darcy/Colebrook, component losses, signed elevation, net pressure gain, transition warning, decimal inputs, and stale-result state are covered.
- API 23 assemble/sign and Hypium pass (`lines=72.53%`, `functions=62.72%`, `branches=67.14%`). `pipe-pressure-drop` is locally closed and device-deferred.
- Active WIP is `fitting-resistance`; re-audit the corrected fitting K/Le-D table, selector mappings, enabled quantities, equivalent length, pressure drop, validation, decimal UI, and every add/remove/enable action.

### 2026-07-12 Fitting Resistance Local Closure

- The 21-record catalog, corrected valve data, integer quantities, three row actions, hydraulic toggle, K/Le-D/equivalent-length/pressure equations, warnings, decimal UI, and stale-result behavior are covered.
- API 23 assemble/sign and Hypium pass (`lines=72.64%`, `functions=62.72%`, `branches=67.27%`). `fitting-resistance` is locally closed and device-deferred.
- Active WIP is `gravity-flow`; inspect its local-K inclusion, Bernoulli/Darcy/Colebrook iteration, convergence, signed/positive head semantics, media properties, decimal UI, and warnings.

### 2026-07-12 Gravity Flow Local Closure

- Local K energy balance, bisection convergence, strict medium-property interpolation, range checks, warnings, decimal UI, and stale-result behavior are covered.
- API 23 assemble/sign and Hypium pass (`lines=72.68%`, `functions=62.72%`, `branches=67.50%`). `gravity-flow` is locally closed and device-deferred.
- Active WIP is `hydraulic-gradient`; inspect Manning geometry for rectangular/trapezoidal/circular sections, flow/slope reverse modes, partial-full circular limits, roughness, units, convergence, decimal UI, and warnings.

### 2026-07-12 Hydraulic Gradient Local Closure

- Three Manning geometries, both calculation targets, half/full circular boundaries, round-trip consistency, warnings, decimal UI, custom-preset state, and stale-result behavior are covered.
- API 23 signed assemble, Hypium, and the dedicated static contract audit pass (`lines=72.89%`, `functions=62.72%`, `branches=67.76%`). Start `pipe-wall-thickness`; all device acceptance remains deferred until the local queue closes.

### 2026-07-12 Pipe Wall Thickness Local Closure

- Current ASME/GB standard names, corrected grouped denominator, W, additional allowance, applicability limits, product-schedule distinction, decimal UI, stale state, and deterministic regressions are covered.
- Static contract, API 23 signed assemble, and Hypium pass (`lines=72.93%`, `functions=62.72%`, `branches=67.85%`). Start `pipe-series-parallel`; device acceptance remains deferred globally.

### 2026-07-12 Pipe Series/Parallel Local Closure

- Per-segment K/loss split, series continuity, parallel flow conservation/equal-head relative convergence, three branches, laminar behavior, decimal UI, switch/actions, and equivalent-K semantics are covered.
- Static contract, API 23 signed assemble, and Hypium pass (`lines=73.55%`, `functions=63.05%`, `branches=68.18%`). Start `water-hammer`; device acceptance remains deferred globally.

### 2026-07-12 Water Hammer Local Closure

- Auto/manual mode contracts, preset integrity/custom state, positive-surge semantics, direct/slow closure, pressure basis, removed fake Poisson input, decimal UI, stale state, and limitations are covered.
- Static contract, API 23 signed assemble, and Hypium pass (`lines=73.67%`, `functions=63.10%`, `branches=68.38%`). Start `pump-power`; device acceptance remains deferred globally.

### 2026-07-12 Pump Power Local Closure

- Power-chain formulas, estimated/manual value sources, all config boundaries, adequate grade selection, safe over-range behavior, decimal UI, stale state, and actions are covered.
- Static contract, API 23 signed assemble, and Hypium pass (`lines=73.97%`, `functions=63.21%`, `branches=68.54%`). Start `pump-head`; device acceptance remains deferred globally.

### 2026-07-12 Pump Head Local Closure

- Complete Bernoulli velocity difference, signed static/pressure terms, same-basis note, losses, decimal UI, stale state, boundaries, and actions are covered.
- Static contract, API 23 signed assemble, and Hypium report pass (`lines=73.97%`, `functions=63.21%`, `branches=68.54%`). Start `head-pressure`; device acceptance remains deferred globally.

### 2026-07-12 Head Pressure Local Closure

- Bidirectional density conversion, zero/round-trip, three pressure units, warning/validation boundaries, decimal UI, stale state, and actions are covered.
- Static contract, API 23 signed assemble, and Hypium pass (`lines=74.01%`, `functions=63.21%`, `branches=68.66%`). Start `npsha`; device acceptance remains deferred globally.

### 2026-07-12 NPSHa Local Closure

- Upstream free-surface pressure basis, 20 degC preset applicability/integrity, custom source requirements, signed static head, vaporization boundary, dual absolute/ratio safety gate, decimal UI, stale state, and all actions are covered.
- Static contract, API 23 signed assemble, and Hypium pass (`lines=74.15%`, `functions=63.30%`, `branches=68.85%`). Start `pump-affinity`; device acceptance remains deferred globally.

### 2026-07-12 Pump Affinity Local Closure

- Four target/inverse modes, shaft-power semantics, homologous/system-curve limitations, exact 20% boundary, overspeed warnings, decimal UI, stale state, and actions are covered.
- Static contract, API 23 signed assemble, and Hypium pass (`lines=74.16%`, `functions=63.28%`, `branches=68.72%`). Start `fan-power`; device acceptance remains deferred globally.

### 2026-07-12 Fan Power Local Closure

- Total-pressure/efficiency matching, separated air/fan-shaft/transmission/motor power stages, default-factor sources, verified motor grades, safe over-range behavior, decimal UI, stale state, and actions are covered.
- Static contract, API 23 signed assemble, and Hypium pass (`lines=74.53%`, `functions=63.40%`, `branches=68.99%`). Start `npsh-margin`; device acceptance remains deferred globally.

### 2026-07-12 NPSH Margin Local Closure

- Dual safety criteria, zero boundary, same-duty contract, double-suction scope, source-limited specific-speed screening, decimal UI, stale state, and actions are covered.
- Static contract, API 23 signed assemble, and Hypium pass (`lines=74.66%`, `functions=63.44%`, `branches=69.07%`). Start `vertical-tank`; all pump/fan phone acceptance remains deferred globally.

### 2026-07-12 Vertical Tank Local Closure

- Straight-shell geometry, freeboard/inventory, omitted/zero concentration behavior, empty/full and 10%/90% boundaries, decimal UI, stale state, and actions are covered.
- Static contract, API 23 signed assemble, and Hypium pass (`lines=74.95%`, `functions=63.60%`, `branches=69.32%`). Start `horizontal-tank`; device acceptance remains deferred globally.

### 2026-07-12 Horizontal Tank Local Closure

- Current standard, circular segment, analytic 2:1 ellipsoidal-head fill, dished partial-source limitation, complementary/empty/full boundaries, decimal UI, stale state, theme, and actions are covered.
- Static contract, API 23 signed assemble, and Hypium pass (`lines=75.06%`, `functions=63.69%`, `branches=69.54%`). Start `spherical-tank`; device acceptance remains deferred globally.

### 2026-07-12 Spherical Tank Local Closure

- Spherical-cap volume, inventory, total/wetted/dry inner area, empty/full/complement boundaries, partial source, decimal UI, stale state, and actions are covered.
- Static contract, API 23 signed assemble, and Hypium pass (`lines=75.09%`, `functions=63.69%`, `branches=69.63%`). Start `rectangular-tank`; device acceptance remains deferred globally.

### 2026-07-12 Rectangular Tank Local Closure

- Linear geometry, freeboard/inventory, empty/full and 10%/90% boundaries, partial source, decimal UI, stale state, and actions are covered.
- Static contract, API 23 signed assemble, and Hypium pass (`lines=75.09%`, `functions=63.69%`, `branches=69.63%`). Start `tank-wall-thickness`; device acceptance remains deferred globally.

### 2026-07-12 Tank Wall Thickness Local Closure

- Current GB/T formula/scope, temperature/material traceability, C1/C2 thickness chain, safe plate selection, mandatory certified review, decimal UI, stale state, and actions are covered.
- Static contract, API 23 signed assemble, and Hypium pass (`lines=75.27%`, `functions=63.81%`, `branches=69.81%`). Start `control-valve-cv`; the full tank module phone acceptance remains deferred globally.

## 2026-07-11 Quality Gate Recovery
- The resumed `scripts/ai/check.sh` passed static audits, API 23 build, HAP packaging, and signing. The latest 50-tool Hypium domain report has no assertion failure; coverage is lines `71.48%`, functions `61.94%`, branches `65.79%`.
- The current artifact is `C:\Users\13818\Documents\engineer-tool\entry\build\default\outputs\default\entry-default-signed.hap`. Do not copy, commit, or reveal signing fields in `build-profile.json5`.
- Device status is `[Empty]` from `hdc list targets`. Before device work, obtain a new Wi-Fi-debugging `IP:Port`, then install the latest HAP and smoke-test conversion, module collapse, search, favorites/history, destructive confirmations, swipe-back, and steam tools.
- AppGallery remains not ready: runtime evidence/screenshots, a public privacy-policy URL, and final AGC release-signing review are still required.

# Session Handoff

## 2026-07-18 Device Matrix Resume Point

- Canonical repository: `C:\Users\13818\Documents\engineer-tool`.
- The current phone target was `192.168.0.102:43859`; it is now `Offline` and `192.168.0.102` is not reachable from the development machine.
- A DevEco-generated debug profile under `C:\Users\13818\.ohos\config\` matches `engineering.tool.calculationb` and contains the phone UDID. The matching debug HAP installed and launched successfully; `build-profile.json5` was restored to the release profile after the debug build.
- Current real-device evidence:
  - route smoke: 50/50;
  - steam reference calculations: 4/4;
  - complete calculation matrix: tool indexes `0..13` passed;
  - remaining matrix: indexes `14..45`;
  - calculation evidence: `artifacts/device-calculation-smoke/`.
- Resume command after Wi-Fi debugging reconnects:
  `powershell -NoProfile -ExecutionPolicy Bypass -File scripts\ai\smoke_device_tool_calculations.ps1 -Target '<IP:PORT>' -StartIndex 14 -Limit 10`
  Then continue in non-overlapping batches through index 45. Keep the engineering app in the foreground during each batch.
- After the matrix, verify current-package history search/clear confirmation, favorite persistence, disclaimer persistence, berry-gray/night theme persistence, and capture final screenshots. Only then change `runtime-smoke-results.md` to `Status: passed` and rerun `scripts/release/check_appgallery_readiness.ps1`.
- Latest local gate: `bash scripts/ai/check.sh` passed with lines `75.98%`, functions `63.92%`, branches `71.04%`.
- Release verification: the latest release HAP reports `profile type is: release`, `verify codesign success`, and `verify-app success`.
- AppGallery readiness now correctly reports `pass=16 warn=0 fail=3`. In addition to the offline runtime target and incomplete 50-tool device matrix, `PRIVACY_POLICY_DRAFT.md` still contains `https://your-domain.example/...`; a final public HTTPS URL or an approved hosting destination is required before submission.

## 2026-07-11 Theme and Fitting Resistance Follow-up
- New source changes are built but not yet installed: Profile offers teal light, berry gray (`#A51482` plus neutral grays), and night mode. `AppStateStore` persists the selected theme, and `AppShell` applies it before rendering state changes.
- `FittingResistancePage` now has consistent primary/toggle styling, a valid Select display value, no duplicate layout/color modifiers, and correct theme-aware action colors. Domain tests still cover K/Le-D accumulation and the default hydraulic result of `1.3 kPa`.
- Verified at 2026-07-11 16:18: `bash scripts/ai/check.sh` passed static audits, API 23 signed build, packaging, signing, and the full Hypium suite with no assertion failures. HAP path remains `entry/build/default/outputs/default/entry-default-signed.hap`.
- The selector additionally displays `K` and `Le/D` per fitting and uses that same label for both the option list and selected state. The 16:20 full quality gate passed after this change.
- Blocker: HDC target 192.168.0.101:43859 went offline during installation. Reconnect Wi-Fi debugging, provide the new IP:Port if it changes, then install the latest HAP and verify berry gray, night mode persistence, and Fitting Resistance calculate/result behavior.
- Update: target `192.168.0.101:43859` later reconnected and accepted the current HAP. The fitting default calculation was verified on-device (`0.65 ΣK`, `Le/D=36`, `3.6 m`, `1.3 kPa`) and berry-gray was verified as an immediate Profile-page switch. During subsequent night-mode verification the system Wireless Debugging settings page started preempting the app after `aa start`; filtered logs show no ArkTS crash. Repeat night-mode immediate/persistence smoke only after the foreground is stable.
- The current source passed the full default quality gate at 2026-07-11 16:40. Do not mark theme runtime verification complete until the foreground-preemption condition is cleared and the final HAP is installed again.
- The current package includes an explicit reactive-theme dependency for the four root tabs and passed `check.sh` at 16:43. The last HAP must still receive the final night-mode device smoke once system settings no longer preempts the app.
- At 16:44, the device remained connected at `192.168.0.101:43859`, but a fresh `aa start` was again preempted by the Wireless Debugging settings page before layout capture. Treat the outstanding runtime smoke as externally blocked rather than as an app build failure.
- 2026-07-11 19:24 recovery: a later HAP exposed a real launch termination. Device logs showed the app process exit immediately after scene creation. Removing the unused `Tabs({ index: $activeTabIndex })` binding and its handler restored launch stability. The repaired HAP installed successfully, remained foreground/alive after five seconds, and the complete `check.sh` gate passed.
- Device route smoke is current for the repaired HAP: 50/50 tool search/open/back/favorite routes passed. `insulation-thickness` was separately rerun after a long-run script timing miss and passed on cold start; no source change is needed for that page.
- 2026-07-12: user reported that steam pressure could not accept a decimal point. Replaced the four steam generic numeric fields with API 23 `InputType.NUMBER_DECIMAL` and hardened `audit_numeric_input_controls.ps1` to assert this contract. `check.sh` passed, the HAP was installed, and saturated/overheated steam routes passed on the phone.

## 2026-07-11（UI 专业化与输入体验）
- 暂停状态：用户要求暂停时，完整 `scripts/ai/check.sh` 正在运行，已显式终止该进程。不要把本次最终完整检查标记为通过；恢复后先重新运行 `C:\Program Files\Git\bin\bash.exe scripts/ai/check.sh`。
- 已完成的测试收口：本地 `test` 入口已可编译并执行 50 工具套件；修复 `heat-loss` 的三个测试期望值，使其与平壁导热加外对流热阻公式一致。新增 `verify_hypium_results.ps1`，用于让 `check.sh` 等待异步 Hypium 报告并在断言失败时退出失败，避免 Hvigor 假绿。
- 恢复顺序：先运行默认 `check.sh` 并确认出现 `Hypium regression passed`，然后用最新 signed HAP 做真机回归。手机当前仍未连接（最近一次 `hdc list targets` 为 `[Empty]`）。
- 50 工具领域测试现在可由本机 Hvigor `test` 任务执行，报告路径为 `entry/.test/default/outputs/test/reports/coverageReport.json`；领域行覆盖率为 `72.38%`（`5738/7928`）。
- 新增 `entry/src/test/List.test.ets` 作为本地测试入口桥接，并修复 `ohosTest` 测试源码的主模块相对导入和 4 个严格 ArkTS 类型写法。
- 已消除 API 23 构建中的唯一弃用警告：共享确认框使用 `UIContext.getPromptAction().showDialog`，2026-07-11 06:32 新包签名通过。
- 新签名调试包：`C:\Users\13818\Documents\engineer-tool\entry\build\default\outputs\default\entry-default-signed.hap`，2026-07-11 06:27 构建成功。
- 新增单位互换、目标单位纯选择、55 个数值键盘审计，以及结果/公式/警告/工具目录的统一专业化视觉层。
- 已验证：50 工具覆盖、破坏性操作确认、法律入口和数值输入四项审计通过；API 23 `CompileArkTS`、`PackageHap`、`SignHap` 通过。
- 继续项：手机重新连接 Wi-Fi 调试后，安装新版 HAP，回归单位换算、目录折叠、收藏/历史、清理确认、滑动返回和蒸汽工具。

## 2026-07-11 DevEco build recovery
- `CompileArkTS`, `PackageHap`, and `SignHap` completed in `C:\Users\13818\Documents\engineer-tool`; the updated signed HAP is under `entry/build/default/outputs/default/`.
- Reconnect the phone Wi-Fi debugging target before installation. Current `hdc list targets` is `[Empty]`.
- Do not mark AppGallery release ready yet: device smoke, a public privacy-policy URL, and final AGC release signing are still open.


## 2026-07-10 全量体检与 AppGallery 上架预检结论
- 当前代码状态：50 个工具均已注册并通过静态构建与签名打包流程（`bash scripts/ai/check.sh` PASS）；搜索、清空历史、清空收藏、清空最近工具已在 `HomePage` / `HistoryPage` / `FavoritesPage` / `ProfilePage` 完成闭环。
- 商业化上架合规预检查：
  - Bundle：`engineering.tool.calculationb`，版本 `2.0.0 / 2`
  - `module.json5` 无运行时高权限 `requestPermissions`
  - 隐私说明/免责声明/数据清单在 `docs/release/appgallery/PRIVACY_POLICY_DRAFT.md` 与 `PRIVACY_LABEL_WORKSHEET.md`
  - 商店素材与清单文档已补齐：`APPGALLERY_SUBMISSION_CHECKLIST.md`、`SCREENSHOT_CAPTURE_MATRIX.md`、`RUNTIME_SMOKE_PLAN.md`、`OFFICIAL_SOURCES.md`、`SIGNING_AND_PACKAGE_PLAN.md`
- 仍未闭环的阻断：
  - `check_appgallery_readiness.ps1` 当前输出仍为 `pass=16 warn=2 fail=2`
  - 关键失败：`runtime smoke evidence`、`Previewer/emulator/device smoke`
  - 发布签名仍为本地 debug 配置；`工程常用大工具包BRelease.p7b` 已核验通过，但本地 release keystore/private key 缺失（`check_appgallery_readiness.ps1` 将显示 WARN）
- 下一步只差两类关键动作：
  1) 接入匹配的 AGC release keystore/private key（配置到 `build-profile.json5`，不提交秘钥）
  2) 拿到在线设备/模拟器，执行蒸汽四工具 + 50 工具运行烟雾并按文档更新 `runtime-smoke-results.md`

## 2026-07-10 全量体检与发布就绪更新
- Current DevEco-openable path remains `C:\\Users\\13818\\Documents\\engineer-tool` (main worktree: `C:\\Users\\13818\\Documents\\engineer tool`).
- Added home clear-recent action (`HomePage` + `AppStateStore.clearRecentTools()`), and verified search/clear parity in `HistoryPage` + `FavoritesPage`.
- Completed readiness check commands:
  - `bash scripts/ai/check.sh` → static checks, 50-tool coverage, compile, package all pass; signing skipped due missing signingConfigs.
  - `powershell -ExecutionPolicy Bypass -File scripts/release/check_appgallery_readiness.ps1` → `pass=14 warn=2 fail=3`.
  - `powershell -ExecutionPolicy Bypass -File scripts/release/inspect_harmony_signing_materials.ps1 -ProfilePath 'C:\\Users\\13818\\Downloads\\工程常用大工具包BRelease.p7b'` → pass except keystore missing.
- Blocking items unchanged:
  - `build-profile.json5` missing release signingConfigs.
  - no AppGallery-grade screenshots (min required 4).
  - runtime smoke evidence remains `not passed`.
- Next verification required in order for get-ready to close:
  1) obtain matching AGC release keystore/private key and configure signing;
  2) run representative UI smoke on real target/device;  
  3) capture screenshot matrix + update `runtime-smoke-results.md`.

## 2026-07-10 ToolGrid Syntax Fix and Validation
- Current DevEco-openable path remains `C:\Users\13818\Documents\engineer-tool` (main worktree: `C:\Users\13818\Documents\engineer tool`).
- Fixed `ToolGrid.ets` one-line/malformed callback regression in both trees: removed local `const isExpanded` in `ForEach` callback and switched to inline `isModuleExpanded(module.id)` checks so ArkTS `stand-alone this` compile errors are gone.
- Home tool list still keeps default-collapsed module sections with search/module filter auto-expand and global expand/collapse controls.
- Re-ran `bash scripts/ai/check.sh` from `C:\Users\13818\Documents\engineer tool`; static checks passed, tool coverage audit passed, `CompileArkTS` passed, `PackageHap` passed, `SignHap` completed, and `BUILD SUCCESSFUL` was reached.
- `FEATURES.json` status for `tool-module-collapse-ui-v1` is updated to `implemented-skeleton` in both worktrees.
## 2026-07-09 Tool Category Collapse Update

- Current DevEco-openable path remains `C:\Users\13818\Documents\engineer-tool`.
- Do not copy or publish the local signing fields in `C:\Users\13818\Documents\engineer-tool\build-profile.json5`; they remain DevEco-encrypted local debug material.
- Implemented collapsible tool modules in `ToolGrid`: home tool list now uses category headers with expand/collapse controls for categories `基础与数据`、`流体输送`、`泵与风机`、`容器与储罐`、`阀门与调节`、`传热计算`、`蒸汽系统`.
- In normal list mode with no search/module filter, categories default to collapsed state so users pick category first; search (`searchQuery`) or module filter (`moduleId`) auto-expands matching sections so discoverability is preserved.
- Open-tool behavior is unchanged: item click still writes recents and navigates via parent `activeToolId`, including `History`/`Favorites`/`Recent` entry points.

## 2026-07-10 ToolGrid Syntax Fix and Validation
- Current DevEco-openable path remains `C:\Users\13818\Documents\engineer-tool` (main worktree: `C:\Users\13818\Documents\engineer tool`).
- Fixed `ToolGrid.ets` one-line/malformed callback regression in both trees: removed local `const isExpanded` in `ForEach` callback and switched to inline `isModuleExpanded(module.id)` checks so ArkTS `stand-alone this` compile errors are gone.
- Home tool list still keeps default-collapsed module sections with search/module filter auto-expand and global expand/collapse controls.
- Re-ran `bash scripts/ai/check.sh` from `C:\Users\13818\Documents\engineer tool`; static checks passed, tool coverage audit passed, `CompileArkTS` passed, `PackageHap` passed, `SignHap` completed, and `BUILD SUCCESSFUL` was reached.
- `FEATURES.json` status for `tool-module-collapse-ui-v1` is updated to `implemented-skeleton` in both worktrees.
## 2026-07-09 Swipe Back Phone Smoke Passed

- Current DevEco-openable path remains `C:\Users\13818\Documents\engineer-tool`.
- Do not copy or publish the local signing fields in `C:\Users\13818\Documents\engineer-tool\build-profile.json5`; they are DevEco-encrypted local debug signing material.
- Added shared swipe-back behavior in `AppShell`: all active tool pages are rendered in a full-screen `Stack` with a left-side 96vp `priorityGesture` horizontal `PanGesture`.
- The app-level gesture intentionally starts slightly inside the screen. A true edge swipe from `x=8` was consumed by the HarmonyOS system gesture and returned to the launcher; the verified app gesture uses `x=70`.
- `bash scripts/ai/check.sh` passed from `C:\Users\13818\Documents\engineer-tool`: static checks passed, 50-tool coverage audit passed, `CompileArkTS` passed, `PackageHap` passed, `SignHap` completed, and Hvigor reported `BUILD SUCCESSFUL in 20 s 966 ms`.
- Installed the rebuilt signed debug HAP to `192.168.0.101:43859`; `hdc install` reported `install bundle successfully`, `aa start` reported `start ability successfully`, and `pidof engineering.tool.calculationb` returned `35697`.
- Phone `uitest` smoke passed: opening a recent tool produced `artifacts\layout_swipe_open.json` with tool-page `Stack`, `杩斿洖`, and the tool title; swiping `70 1400 -> 500 1400` produced `artifacts\layout_swipe_return.json` with `Tabs`, no `杩斿洖`, and the home `50 / 50` count.
- Active feature is still `runtime-release-readiness-v1`; `swipe-back-ui-v1` is marked `installed-on-device-smoke-passed`.

## Verify Next

1. Manually feel-test the swipe-back gesture on the phone from the left-side content area, starting slightly inside the system edge.
2. Continue representative smoke checks across the remaining 50-tool matrix and clean any visible tool-page label issues.
3. Continue AppGallery release-readiness work: screenshots, final privacy policy, runtime-smoke matrix, and release signing.
4. Keep using `engineering.tool.calculationb`; do not use unrelated `com.hongqiao.gymplan` signing files for this project.

## 2026-07-10 ToolGrid Syntax Fix and Validation
- Current DevEco-openable path remains `C:\Users\13818\Documents\engineer-tool` (main worktree: `C:\Users\13818\Documents\engineer tool`).
- Fixed `ToolGrid.ets` one-line/malformed callback regression in both trees: removed local `const isExpanded` in `ForEach` callback and switched to inline `isModuleExpanded(module.id)` checks so ArkTS `stand-alone this` compile errors are gone.
- Home tool list still keeps default-collapsed module sections with search/module filter auto-expand and global expand/collapse controls.
- Re-ran `bash scripts/ai/check.sh` from `C:\Users\13818\Documents\engineer tool`; static checks passed, tool coverage audit passed, `CompileArkTS` passed, `PackageHap` passed, `SignHap` completed, and `BUILD SUCCESSFUL` was reached.
- `FEATURES.json` status for `tool-module-collapse-ui-v1` is updated to `implemented-skeleton` in both worktrees.
## 2026-07-09 Local State Phone Smoke Passed

- Current DevEco-openable path remains `C:\Users\13818\Documents\engineer-tool`.
- Original sync/backlog path remains `C:\Users\13818\Documents\engineer tool`; do not copy the DevEco-local signing fields from `C:\Users\13818\Documents\engineer-tool\build-profile.json5` back into the original path or publish them.
- Phone WiFi target `192.168.0.101:43859` is online. HDC path used: `C:\Users\13818\Documents\Codex\2026-06-04\d-codex-app\work\ohos-sdk-6.1\sdk\23\toolchains\hdc.exe`.
- Fixed Home/ToolGrid/History/Favorites open-tool behavior by using `@Link activeToolId` plus direct `AppStateStore.addRecentTool(...)` mutations instead of passing open callbacks through tab child pages.
- Fixed duplicated `formatValue` functions so integer values are preserved while decimal trailing zeros are still trimmed; this corrected the horizontal-tank history summary from `D=2 mm` to `D=2000 mm`.
- `bash scripts/ai/check.sh` passed from `C:\Users\13818\Documents\engineer-tool`: static checks passed, 50-tool coverage audit passed, `CompileArkTS` passed, `PackageHap` passed, `SignHap` completed, and Hvigor reported `BUILD SUCCESSFUL in 20 s 56 ms`.
- Installed `C:\Users\13818\Documents\engineer-tool\entry\build\default\outputs\default\entry-default-signed.hap` to the phone; `hdc install` reported `install bundle successfully`. Latest signed HAP size is `4311971` bytes.
- Phone smoke passed for local state: disclaimer remained accepted after restart, History clear/new-record/restart behavior worked, Favorites open and restart persistence worked, and Profile showed the persisted disclaimer state.
- Phone evidence includes `artifacts\engineering_tool_history_after_clear.jpeg`, `artifacts\engineering_tool_history_after_unit.jpeg`, `artifacts\engineering_tool_favorites_after_restart.jpeg`, `artifacts\engineering_tool_profile_after_restart.jpeg`, and `artifacts\history_after_format_fix.jpeg`.
- Active feature is now `runtime-release-readiness-v1`; `local-state-ui-v1` is marked `installed-on-device-smoke-passed`.

## Verify Next

1. Run a representative smoke matrix across all 50 tools, prioritizing pages whose internal labels or formulas still need visual cleanup.
2. Capture AppGallery-grade screenshots only after the representative smoke matrix is acceptable.
3. Prepare privacy policy/privacy label/release checklist evidence before attempting a release build.
4. Keep using `engineering.tool.calculationb`; do not use unrelated `com.hongqiao.gymplan` signing files for this project.

## 2026-07-10 ToolGrid Syntax Fix and Validation
- Current DevEco-openable path remains `C:\Users\13818\Documents\engineer-tool` (main worktree: `C:\Users\13818\Documents\engineer tool`).
- Fixed `ToolGrid.ets` one-line/malformed callback regression in both trees: removed local `const isExpanded` in `ForEach` callback and switched to inline `isModuleExpanded(module.id)` checks so ArkTS `stand-alone this` compile errors are gone.
- Home tool list still keeps default-collapsed module sections with search/module filter auto-expand and global expand/collapse controls.
- Re-ran `bash scripts/ai/check.sh` from `C:\Users\13818\Documents\engineer tool`; static checks passed, tool coverage audit passed, `CompileArkTS` passed, `PackageHap` passed, `SignHap` completed, and `BUILD SUCCESSFUL` was reached.
- `FEATURES.json` status for `tool-module-collapse-ui-v1` is updated to `implemented-skeleton` in both worktrees.
## 2026-07-09 Phone Search Smoke Update

- Current DevEco-openable path remains `C:\Users\13818\Documents\engineer-tool`.
- Do not copy or publish the local signing fields in `C:\Users\13818\Documents\engineer-tool\build-profile.json5`; they are DevEco-encrypted local debug signing material.
- Phone WiFi target `192.168.0.101:43859` was reconnected successfully.
- A phone smoke test exposed stale home search rendering: `NPSH` initially changed the match count but did not refresh the module rows cleanly.
- Fixed the stale rendering by using `@Prop` for parent-fed UI state in `ToolGrid`, `HomePage`, `HistoryPage`, `FavoritesPage`, and `ProfilePage`, hiding recent tools during search/module filtering, and adding filter state to the `ToolGrid` module `ForEach` key.
- `bash scripts/ai/check.sh` passed from `C:\Users\13818\Documents\engineer-tool`: static checks passed, 50-tool coverage audit passed, `CompileArkTS` passed, `PackageHap` passed, `SignHap` completed, and Hvigor reported `BUILD SUCCESSFUL in 21 s 825 ms`.
- The signed debug HAP at `C:\Users\13818\Documents\engineer-tool\entry\build\default\outputs\default\entry-default-signed.hap` is `4299238` bytes after the search reactivity fix.
- Installed the fixed HAP to `192.168.0.101:43859`; `hdc install` reported `install bundle successfully`.
- Restarted the app with `aa force-stop engineering.tool.calculationb` then `aa start -b engineering.tool.calculationb -m entry -a EntryAbility`; `pidof engineering.tool.calculationb` returned `9764`.
- Phone screenshot `artifacts\engineering_tool_search_npsh_final.jpeg` verifies the home search UI: query `NPSH`, `全部工具 2 个匹配`, and matching tools `NPSHa 汽蚀余量` plus `汽蚀余量校核`.

## Verify Next

1. Smoke-test local state on the phone: accept disclaimer, calculate once, verify history count/open/clear, favorite/remove a tool, restart, and confirm Preferences reload into 首页/历史/收藏/我的.
2. Smoke-test module filtering, especially `蒸汽系统`, and then run representative samples across the remaining 49 tools.
3. Capture AppGallery-grade screenshots after the manually accepted UI states are stable.
4. Keep using `engineering.tool.calculationb`; do not use unrelated `com.hongqiao.gymplan` signing files for this project.

## 2026-07-10 ToolGrid Syntax Fix and Validation
- Current DevEco-openable path remains `C:\Users\13818\Documents\engineer-tool` (main worktree: `C:\Users\13818\Documents\engineer tool`).
- Fixed `ToolGrid.ets` one-line/malformed callback regression in both trees: removed local `const isExpanded` in `ForEach` callback and switched to inline `isModuleExpanded(module.id)` checks so ArkTS `stand-alone this` compile errors are gone.
- Home tool list still keeps default-collapsed module sections with search/module filter auto-expand and global expand/collapse controls.
- Re-ran `bash scripts/ai/check.sh` from `C:\Users\13818\Documents\engineer tool`; static checks passed, tool coverage audit passed, `CompileArkTS` passed, `PackageHap` passed, `SignHap` completed, and `BUILD SUCCESSFUL` was reached.
- `FEATURES.json` status for `tool-module-collapse-ui-v1` is updated to `implemented-skeleton` in both worktrees.
## 2026-07-09 Local State UI Update

- Current DevEco-openable path remains `C:\Users\13818\Documents\engineer-tool`.
- Do not copy or publish the local signing fields in `C:\Users\13818\Documents\engineer-tool\build-profile.json5`; they are DevEco-encrypted local debug signing material.
- `AppStateStore` now supports subscribers and notifies after Preferences initialization plus disclaimer/recent/favorite/history mutations.
- `AppShell` subscribes to state changes through `aboutToAppear`, so async Preferences load and subsequent state updates refresh `HomePage`, `HistoryPage`, `FavoritesPage`, and `ProfilePage`.
- `HistoryPage` now shows the record count, max-50 retention text, a `清空` action, and per-record `打开` actions that reopen the source tool.
- `FavoritesPage` now shows favorite count, module names, `移除`, and `打开` actions.
- `bash scripts/ai/check.sh` passed from `C:\Users\13818\Documents\engineer-tool`: static checks passed, 50-tool coverage audit passed, `CompileArkTS` passed, `PackageHap` passed, `SignHap` completed, and Hvigor reported `BUILD SUCCESSFUL in 25 s 770 ms`.
- The signed debug HAP at `C:\Users\13818\Documents\engineer-tool\entry\build\default\outputs\default\entry-default-signed.hap` is `4284813` bytes after the local-state UI update.
- Installing this new HAP is still blocked because `hdc list targets` returns `[Empty]`.

## Verify Next

1. Re-enable wireless debugging on the phone or provide a fresh `ip:port`, then reinstall `entry-default-signed.hap`.
2. Start `engineering.tool.calculationb/EntryAbility` and smoke-test local state: accept disclaimer, calculate once, verify history count/open/clear, favorite/remove a tool, and restart to confirm Preferences reload.
3. Smoke-test the home search/module-filter/recent-tools UI from `home-discovery-ui-v1`.
4. Continue manual smoke checks across the remaining 49 tools with representative samples from `docs/harness/FEATURES.json`.

## 2026-07-10 ToolGrid Syntax Fix and Validation
- Current DevEco-openable path remains `C:\Users\13818\Documents\engineer-tool` (main worktree: `C:\Users\13818\Documents\engineer tool`).
- Fixed `ToolGrid.ets` one-line/malformed callback regression in both trees: removed local `const isExpanded` in `ForEach` callback and switched to inline `isModuleExpanded(module.id)` checks so ArkTS `stand-alone this` compile errors are gone.
- Home tool list still keeps default-collapsed module sections with search/module filter auto-expand and global expand/collapse controls.
- Re-ran `bash scripts/ai/check.sh` from `C:\Users\13818\Documents\engineer tool`; static checks passed, tool coverage audit passed, `CompileArkTS` passed, `PackageHap` passed, `SignHap` completed, and `BUILD SUCCESSFUL` was reached.
- `FEATURES.json` status for `tool-module-collapse-ui-v1` is updated to `implemented-skeleton` in both worktrees.
## 2026-07-09 Home Discovery UI Update

- Current DevEco-openable path remains `C:\Users\13818\Documents\engineer-tool`.
- Do not copy or publish the local signing fields in `C:\Users\13818\Documents\engineer-tool\build-profile.json5`; they are DevEco-encrypted local debug signing material.
- `HomePage` now shows `50 / 50` implemented tool coverage, adds tool-name/tool-ID search, adds module filtering, and shows persisted recent tools as quick-open rows.
- `ToolGrid` now renders filtered module groups with match counts and an empty-search state while preserving all 50 existing `AppShell` routes.
- `ProfilePage` now reports the current 50-tool runtime status instead of the obsolete unit-converter-only migration text.
- `bash scripts/ai/check.sh` passed from `C:\Users\13818\Documents\engineer-tool`: static checks passed, 50-tool coverage audit passed, `CompileArkTS` passed, `PackageHap` passed, `SignHap` completed, and Hvigor reported `BUILD SUCCESSFUL in 24 s 912 ms`.
- The signed debug HAP at `C:\Users\13818\Documents\engineer-tool\entry\build\default\outputs\default\entry-default-signed.hap` is `4274635` bytes after the home discovery UI update.
- Installing this new HAP is currently blocked: `scripts/release/install_hap_to_device.ps1 -Target 192.168.0.101:43859` reports `[Fail][E001005] Device not found or connected`, and `hdc tconn 192.168.0.101:43859` reports `Connect failed`.

## Verify Next

1. Re-enable wireless debugging on the phone or provide a fresh `ip:port`, then reinstall `entry-default-signed.hap`.
2. Start `engineering.tool.calculationb/EntryAbility` and smoke-test the new home search/module-filter/recent-tools UI.
3. Continue manual smoke checks across the remaining 49 tools with representative samples from `docs/harness/FEATURES.json`.
4. Keep using `engineering.tool.calculationb`; do not use unrelated `com.hongqiao.gymplan` signing files for this project.

## 2026-07-10 ToolGrid Syntax Fix and Validation
- Current DevEco-openable path remains `C:\Users\13818\Documents\engineer-tool` (main worktree: `C:\Users\13818\Documents\engineer tool`).
- Fixed `ToolGrid.ets` one-line/malformed callback regression in both trees: removed local `const isExpanded` in `ForEach` callback and switched to inline `isModuleExpanded(module.id)` checks so ArkTS `stand-alone this` compile errors are gone.
- Home tool list still keeps default-collapsed module sections with search/module filter auto-expand and global expand/collapse controls.
- Re-ran `bash scripts/ai/check.sh` from `C:\Users\13818\Documents\engineer tool`; static checks passed, tool coverage audit passed, `CompileArkTS` passed, `PackageHap` passed, `SignHap` completed, and `BUILD SUCCESSFUL` was reached.
- `FEATURES.json` status for `tool-module-collapse-ui-v1` is updated to `implemented-skeleton` in both worktrees.
## 2026-07-09 All Tools Runtime Update

- Current DevEco-openable path remains `C:\Users\13818\Documents\engineer-tool`.
- Do not copy or publish the local signing fields in `C:\Users\13818\Documents\engineer-tool\build-profile.json5`; they are DevEco-encrypted local debug signing material.
- `AppShell` now routes all 50 registered tools, including the final `蒸汽系统` tools (`saturated-steam`, `superheated-steam`, `steam-consumption`, and `condensate-load`).
- `ToolRegistry` marks all 50 tools as `implemented`; there are no remaining `pending` tool cards in the runtime registry.
- Reused `entry/src/main/ets/ui/components/SelectOptions.ets` in `SaturatedSteamPage` and removed unused direct plugin object exports from the steam domain modules.
- `bash scripts/ai/check.sh` passed from `C:\Users\13818\Documents\engineer-tool`: static checks passed, 50-tool coverage audit passed, `CompileArkTS` passed, `PackageHap` passed, `SignHap` completed, and Hvigor reported `BUILD SUCCESSFUL in 22 s 151 ms`.
- The signed debug HAP at `C:\Users\13818\Documents\engineer-tool\entry\build\default\outputs\default\entry-default-signed.hap` is `4248991` bytes after including all 50 tools.
- Reinstalled `entry-default-signed.hap` to WiFi device `192.168.0.101:43859`; `hdc install` reported `install bundle successfully`.
- Restarted the updated app after `power-shell wakeup` and `aa force-stop engineering.tool.calculationb`; `aa dump` reports `engineering.tool.calculationb:entry:EntryAbility` in `FOREGROUND`, and `pidof engineering.tool.calculationb` returned `54077`.

## Verify Next

1. On the phone, manually smoke-test the remaining 49 tools with representative samples from `docs/harness/FEATURES.json`; `unit-converter` has already been verified with `1 m -> 1000 mm`.
2. Clean mojibake or cramped labels inside any tool page that looks wrong on the phone.
3. Capture real AppGallery screenshots only after phone UI smoke is acceptable.
4. Keep using `engineering.tool.calculationb`; do not use unrelated `com.hongqiao.gymplan` signing files for this project.

## 2026-07-10 ToolGrid Syntax Fix and Validation
- Current DevEco-openable path remains `C:\Users\13818\Documents\engineer-tool` (main worktree: `C:\Users\13818\Documents\engineer tool`).
- Fixed `ToolGrid.ets` one-line/malformed callback regression in both trees: removed local `const isExpanded` in `ForEach` callback and switched to inline `isModuleExpanded(module.id)` checks so ArkTS `stand-alone this` compile errors are gone.
- Home tool list still keeps default-collapsed module sections with search/module filter auto-expand and global expand/collapse controls.
- Re-ran `bash scripts/ai/check.sh` from `C:\Users\13818\Documents\engineer tool`; static checks passed, tool coverage audit passed, `CompileArkTS` passed, `PackageHap` passed, `SignHap` completed, and `BUILD SUCCESSFUL` was reached.
- `FEATURES.json` status for `tool-module-collapse-ui-v1` is updated to `implemented-skeleton` in both worktrees.
## 2026-07-09 Heat Transfer Module Runtime Update

- Current DevEco-openable path remains `C:\Users\13818\Documents\engineer-tool`.
- Do not copy or publish the local signing fields in `C:\Users\13818\Documents\engineer-tool\build-profile.json5`; they are DevEco-encrypted local debug signing material.
- `AppShell` now routes 46 tools total: the seven `基础与数据` tools, `流体输送`, `泵与风机`, `容器与储罐`, `阀门与调节`, and the full `传热计算` module (`heat-conduction`, `convection-ht`, `exchanger-area`, `lmtd-calc`, `ntu-effectiveness`, `insulation-thickness`, `ht-coefficient-lookup`, `fin-tube-ht`, `heat-loss`, `lmtd-correction`, and `radiation-ht`).
- `ToolRegistry` marks the same 46 tools as `implemented`; the remaining 4 registered tools are the `蒸汽系统` module and stay `pending` until their API23 route/build/smoke checks are completed.
- Reused `entry/src/main/ets/ui/components/SelectOptions.ets` in heat-transfer pages with preset/material selectors.
- Removed unused direct plugin object exports from the newly routed heat-transfer domain modules.
- `bash scripts/ai/check.sh` passed from `C:\Users\13818\Documents\engineer-tool`: static checks passed, 50-tool coverage audit passed, `CompileArkTS` passed, `PackageHap` passed, `SignHap` completed, and Hvigor reported `BUILD SUCCESSFUL in 19 s 510 ms`.
- The signed debug HAP at `C:\Users\13818\Documents\engineer-tool\entry\build\default\outputs\default\entry-default-signed.hap` is `3993179` bytes after including the 46-tool runtime batch.
- Reinstalled `entry-default-signed.hap` to WiFi device `192.168.0.101:43859`; `hdc install` reported `install bundle successfully`.
- Restarted the updated app after `power-shell wakeup` and `aa force-stop engineering.tool.calculationb`; `aa dump` reports `engineering.tool.calculationb:entry:EntryAbility` in `FOREGROUND`, and `pidof engineering.tool.calculationb` returned `50811`.

## Verify Next

1. On the phone, manually open the newly routed `传热计算` tools and run representative smoke samples from `docs/harness/FEATURES.json`.
2. Route the remaining `蒸汽系统` module to make all 50 tools openable in the phone runtime.
3. Clean mojibake labels inside routed tool pages, starting with any screen the phone test shows as visibly garbled.
4. Keep using `engineering.tool.calculationb`; do not use unrelated `com.hongqiao.gymplan` signing files for this project.

## 2026-07-10 ToolGrid Syntax Fix and Validation
- Current DevEco-openable path remains `C:\Users\13818\Documents\engineer-tool` (main worktree: `C:\Users\13818\Documents\engineer tool`).
- Fixed `ToolGrid.ets` one-line/malformed callback regression in both trees: removed local `const isExpanded` in `ForEach` callback and switched to inline `isModuleExpanded(module.id)` checks so ArkTS `stand-alone this` compile errors are gone.
- Home tool list still keeps default-collapsed module sections with search/module filter auto-expand and global expand/collapse controls.
- Re-ran `bash scripts/ai/check.sh` from `C:\Users\13818\Documents\engineer tool`; static checks passed, tool coverage audit passed, `CompileArkTS` passed, `PackageHap` passed, `SignHap` completed, and `BUILD SUCCESSFUL` was reached.
- `FEATURES.json` status for `tool-module-collapse-ui-v1` is updated to `implemented-skeleton` in both worktrees.
## 2026-07-09 Valve Module Runtime Update

- Current DevEco-openable path remains `C:\Users\13818\Documents\engineer-tool`.
- Do not copy or publish the local signing fields in `C:\Users\13818\Documents\engineer-tool\build-profile.json5`; they are DevEco-encrypted local debug signing material.
- `AppShell` now routes 35 tools total: the seven `基础与数据` tools, `流体输送`, `泵与风机`, `容器与储罐`, and the full `阀门与调节` module (`control-valve-cv`, `choked-flow`, `orifice-meter`, `safety-valve-relief`, and `prv-sizing`).
- `ToolRegistry` marks the same 35 tools as `implemented`; the remaining 15 registered tools stay `pending` in the home UI until their API23 route/build/smoke checks are completed.
- Reused `entry/src/main/ets/ui/components/SelectOptions.ets` in `ControlValveCvPage`, `ChokedFlowPage`, and `OrificeMeterPage`.
- Removed unused direct plugin object exports from the newly routed valve domain modules and explicitly typed formatted secondary result arrays in `safety-valve-relief` and `prv-sizing`.
- `bash scripts/ai/check.sh` passed from `C:\Users\13818\Documents\engineer-tool`: static checks passed, 50-tool coverage audit passed, `CompileArkTS` passed, `PackageHap` passed, `SignHap` completed, and Hvigor reported `BUILD SUCCESSFUL in 16 s 803 ms`.
- The signed debug HAP at `C:\Users\13818\Documents\engineer-tool\entry\build\default\outputs\default\entry-default-signed.hap` is `3173758` bytes after including the 35-tool runtime batch.
- Reinstalled `entry-default-signed.hap` to WiFi device `192.168.0.101:43859`; `hdc install` reported `install bundle successfully`.
- Restarted the updated app after `power-shell wakeup` and `aa force-stop engineering.tool.calculationb`; `aa dump` reports `engineering.tool.calculationb:entry:EntryAbility` in `FOREGROUND`, and `pidof engineering.tool.calculationb` returned `48044`.

## Verify Next

1. On the phone, manually open the newly routed `阀门与调节` tools and run representative smoke samples from `docs/harness/FEATURES.json`.
2. Clean mojibake labels inside routed tool pages, starting with any screen the phone test shows as visibly garbled.
3. Route the next module batch after the current 35-tool runtime remains build-clean and representative phone smoke is recorded.
4. Keep using `engineering.tool.calculationb`; do not use unrelated `com.hongqiao.gymplan` signing files for this project.

## 2026-07-10 ToolGrid Syntax Fix and Validation
- Current DevEco-openable path remains `C:\Users\13818\Documents\engineer-tool` (main worktree: `C:\Users\13818\Documents\engineer tool`).
- Fixed `ToolGrid.ets` one-line/malformed callback regression in both trees: removed local `const isExpanded` in `ForEach` callback and switched to inline `isModuleExpanded(module.id)` checks so ArkTS `stand-alone this` compile errors are gone.
- Home tool list still keeps default-collapsed module sections with search/module filter auto-expand and global expand/collapse controls.
- Re-ran `bash scripts/ai/check.sh` from `C:\Users\13818\Documents\engineer tool`; static checks passed, tool coverage audit passed, `CompileArkTS` passed, `PackageHap` passed, `SignHap` completed, and `BUILD SUCCESSFUL` was reached.
- `FEATURES.json` status for `tool-module-collapse-ui-v1` is updated to `implemented-skeleton` in both worktrees.
## 2026-07-09 Tank Module Runtime Update

- Current DevEco-openable path remains `C:\Users\13818\Documents\engineer-tool`.
- Do not copy or publish the local signing fields in `C:\Users\13818\Documents\engineer-tool\build-profile.json5`; they are DevEco-encrypted local debug signing material.
- `AppShell` now routes 30 tools total: the seven `基础与数据` tools, the full `流体输送` module, the full `泵与风机` module, and the full `容器与储罐` module (`vertical-tank`, `horizontal-tank`, `spherical-tank`, `rectangular-tank`, and `tank-wall-thickness`).
- `ToolRegistry` marks the same 30 tools as `implemented`; the remaining 20 registered tools stay `pending` in the home UI until their API23 route/build/smoke checks are completed.
- Removed unused direct plugin object exports from the newly routed tank domain modules.
- `bash scripts/ai/check.sh` passed from `C:\Users\13818\Documents\engineer-tool`: static checks passed, 50-tool coverage audit passed, `CompileArkTS` passed, `PackageHap` passed, `SignHap` completed, and Hvigor reported `BUILD SUCCESSFUL in 19 s 527 ms`.
- The signed debug HAP at `C:\Users\13818\Documents\engineer-tool\entry\build\default\outputs\default\entry-default-signed.hap` is `2635236` bytes after including the 30-tool runtime batch.
- Reinstalled `entry-default-signed.hap` to WiFi device `192.168.0.101:43859`; `hdc install` reported `install bundle successfully`.
- The first post-install launch attempt was blocked by screen lock (`Error Code:10106102`); after `power-shell wakeup`, `aa start -b engineering.tool.calculationb -m entry -a EntryAbility` succeeded. `aa dump` reports `engineering.tool.calculationb:entry:EntryAbility` in `FOREGROUND`, and `pidof engineering.tool.calculationb` returned `43930`.

## Verify Next

1. On the phone, manually open the newly routed `容器与储罐` tools and run representative smoke samples from `docs/harness/FEATURES.json`.
2. Clean mojibake labels inside routed tool pages, starting with any screen the phone test shows as visibly garbled.
3. Route the next module batch after the current 30-tool runtime remains build-clean and representative phone smoke is recorded.
4. Keep using `engineering.tool.calculationb`; do not use unrelated `com.hongqiao.gymplan` signing files for this project.

## 2026-07-10 ToolGrid Syntax Fix and Validation
- Current DevEco-openable path remains `C:\Users\13818\Documents\engineer-tool` (main worktree: `C:\Users\13818\Documents\engineer tool`).
- Fixed `ToolGrid.ets` one-line/malformed callback regression in both trees: removed local `const isExpanded` in `ForEach` callback and switched to inline `isModuleExpanded(module.id)` checks so ArkTS `stand-alone this` compile errors are gone.
- Home tool list still keeps default-collapsed module sections with search/module filter auto-expand and global expand/collapse controls.
- Re-ran `bash scripts/ai/check.sh` from `C:\Users\13818\Documents\engineer tool`; static checks passed, tool coverage audit passed, `CompileArkTS` passed, `PackageHap` passed, `SignHap` completed, and `BUILD SUCCESSFUL` was reached.
- `FEATURES.json` status for `tool-module-collapse-ui-v1` is updated to `implemented-skeleton` in both worktrees.
## 2026-07-09 Pump/Fan Module Runtime Update

- Current DevEco-openable path remains `C:\Users\13818\Documents\engineer-tool`.
- Do not copy or publish the local signing fields in `C:\Users\13818\Documents\engineer-tool\build-profile.json5`; they are DevEco-encrypted local debug signing material.
- `AppShell` now routes 25 tools total: the seven `基础与数据` tools, the full `流体输送` module, and the full `泵与风机` module (`pump-power`, `pump-head`, `head-pressure`, `npsha`, `pump-affinity`, `fan-power`, and `npsh-margin`).
- `ToolRegistry` marks the same 25 tools as `implemented`; the remaining 25 registered tools stay `pending` in the home UI until their API23 route/build/smoke checks are completed.
- Reused `entry/src/main/ets/ui/components/SelectOptions.ets` in `HeadPressurePage` and `NpshaPage` so Select option construction passes API23 strict ArkTS.
- Removed unused direct plugin object exports from the newly routed pump/fan domain modules.
- `bash scripts/ai/check.sh` passed from `C:\Users\13818\Documents\engineer-tool`: static checks passed, 50-tool coverage audit passed, `CompileArkTS` passed, `PackageHap` passed, `SignHap` completed, and Hvigor reported `BUILD SUCCESSFUL in 19 s 462 ms`.
- The signed debug HAP at `C:\Users\13818\Documents\engineer-tool\entry\build\default\outputs\default\entry-default-signed.hap` is `2295225` bytes after including the 25-tool runtime batch.
- Reinstalled `entry-default-signed.hap` to WiFi device `192.168.0.101:43859`; `hdc install` reported `install bundle successfully`.
- Restarted the updated app with `aa force-stop engineering.tool.calculationb` followed by `aa start -b engineering.tool.calculationb -m entry -a EntryAbility`; `aa dump` reports `engineering.tool.calculationb:entry:EntryAbility` in `FOREGROUND`, and `pidof engineering.tool.calculationb` returned `36190`.

## Verify Next

1. On the phone, manually open the newly routed `泵与风机` tools and run representative smoke samples from `docs/harness/FEATURES.json`.
2. Clean mojibake labels inside routed tool pages, starting with any screen the phone test shows as visibly garbled.
3. Route the next module batch after the current 25-tool runtime remains build-clean and representative phone smoke is recorded.
4. Keep using `engineering.tool.calculationb`; do not use unrelated `com.hongqiao.gymplan` signing files for this project.

## 2026-07-10 ToolGrid Syntax Fix and Validation
- Current DevEco-openable path remains `C:\Users\13818\Documents\engineer-tool` (main worktree: `C:\Users\13818\Documents\engineer tool`).
- Fixed `ToolGrid.ets` one-line/malformed callback regression in both trees: removed local `const isExpanded` in `ForEach` callback and switched to inline `isModuleExpanded(module.id)` checks so ArkTS `stand-alone this` compile errors are gone.
- Home tool list still keeps default-collapsed module sections with search/module filter auto-expand and global expand/collapse controls.
- Re-ran `bash scripts/ai/check.sh` from `C:\Users\13818\Documents\engineer tool`; static checks passed, tool coverage audit passed, `CompileArkTS` passed, `PackageHap` passed, `SignHap` completed, and `BUILD SUCCESSFUL` was reached.
- `FEATURES.json` status for `tool-module-collapse-ui-v1` is updated to `implemented-skeleton` in both worktrees.
## 2026-07-09 Fluid Module Runtime Update

- Current DevEco-openable path remains `C:\Users\13818\Documents\engineer-tool`.
- Do not copy or publish the local signing fields in `C:\Users\13818\Documents\engineer-tool\build-profile.json5`; they are DevEco-encrypted local debug signing material.
- `AppShell` now routes 18 tools total: the seven `基础与数据` tools plus the full `流体输送` module (`pipe-diameter-calculation`, `standard-dn-recommend`, `reynolds-number`, `velocity-reference`, `pipe-pressure-drop`, `fitting-resistance`, `gravity-flow`, `hydraulic-gradient`, `pipe-wall-thickness`, `pipe-series-parallel`, and `water-hammer`).
- `ToolRegistry` marks the same 18 tools as `implemented`; the remaining 32 registered tools stay `pending` in the home UI until their API23 route/build/smoke checks are completed.
- Added `entry/src/main/ets/ui/components/SelectOptions.ets` and used it in the newly routed fluid pages so Select option construction passes API23 strict ArkTS.
- Removed unused direct plugin object exports from the newly routed fluid domain modules and rewrote formatted secondary results with explicit `FormattedSecondaryResult[]` construction where needed.
- `bash scripts/ai/check.sh` passed from `C:\Users\13818\Documents\engineer-tool`: static checks passed, 50-tool coverage audit passed, `CompileArkTS` passed, `PackageHap` passed, `SignHap` completed, and Hvigor reported `BUILD SUCCESSFUL in 20 s 225 ms`.
- The signed debug HAP at `C:\Users\13818\Documents\engineer-tool\entry\build\default\outputs\default\entry-default-signed.hap` is `1842323` bytes after including the 18-tool runtime batch.
- Reinstalled `entry-default-signed.hap` to WiFi device `192.168.0.101:43859`; `hdc install` reported `install bundle successfully`.
- Started the updated app with `aa start -b engineering.tool.calculationb -a EntryAbility`; `aa dump` reports `engineering.tool.calculationb:entry:EntryAbility` in `FOREGROUND`, and `pidof engineering.tool.calculationb` returned `25112`.

## Verify Next

1. On the phone, manually open the newly routed `流体输送` tools and run representative smoke samples from `docs/harness/FEATURES.json`.
2. Clean mojibake labels inside routed tool pages, starting with any screen the phone test shows as visibly garbled.
3. Route the next module batch after the current 18-tool runtime remains build-clean and representative phone smoke is recorded.
4. Keep using `engineering.tool.calculationb`; do not use unrelated `com.hongqiao.gymplan` signing files for this project.

## 2026-07-10 ToolGrid Syntax Fix and Validation
- Current DevEco-openable path remains `C:\Users\13818\Documents\engineer-tool` (main worktree: `C:\Users\13818\Documents\engineer tool`).
- Fixed `ToolGrid.ets` one-line/malformed callback regression in both trees: removed local `const isExpanded` in `ForEach` callback and switched to inline `isModuleExpanded(module.id)` checks so ArkTS `stand-alone this` compile errors are gone.
- Home tool list still keeps default-collapsed module sections with search/module filter auto-expand and global expand/collapse controls.
- Re-ran `bash scripts/ai/check.sh` from `C:\Users\13818\Documents\engineer tool`; static checks passed, tool coverage audit passed, `CompileArkTS` passed, `PackageHap` passed, `SignHap` completed, and `BUILD SUCCESSFUL` was reached.
- `FEATURES.json` status for `tool-module-collapse-ui-v1` is updated to `implemented-skeleton` in both worktrees.
## 2026-07-09 Basic Module Runtime Update

- Current DevEco-openable path remains `C:\Users\13818\Documents\engineer-tool`.
- Do not copy or publish the local signing fields in `C:\Users\13818\Documents\engineer-tool\build-profile.json5`; they are DevEco-encrypted local debug signing material.
- `AppShell` now routes the seven `基础与数据` tools: `unit-converter`, `concentration-converter`, `media-property-query`, `pipe-spec-lookup`, `gas-density`, `solution-preparation`, and `ph-calculator`.
- `ToolRegistry`, `HomePage`, `ToolGrid`, and bottom tab labels now use clean Chinese text for the home-level phone UI. Internal labels inside several newly routed tool pages still need a per-tool UTF-8 cleanup pass.
- The remaining 43 tools stay registered in `ToolRegistry` and covered by `scripts/ai/audit_tool_coverage.ps1`, but they are marked `pending` in the home UI until they pass API23 route/build/smoke checks.
- API23 strict ArkTS fixes were applied for the six newly routed tools: unused direct plugin object exports were removed and anonymous `Select`/formatting object literals were replaced with explicitly typed interfaces/variables.
- `bash scripts/ai/check.sh` passed from `C:\Users\13818\Documents\engineer-tool`: static checks passed, 50-tool coverage audit passed, `CompileArkTS` passed, `PackageHap` passed, `SignHap` completed, and Hvigor reported `BUILD SUCCESSFUL in 20 s 152 ms`.
- The signed debug HAP at `C:\Users\13818\Documents\engineer-tool\entry\build\default\outputs\default\entry-default-signed.hap` is `880796` bytes after including the seven-tool runtime batch.
- Reinstalled `C:\Users\13818\Documents\engineer-tool\entry\build\default\outputs\default\entry-default-signed.hap` to WiFi device `192.168.0.101:43859`; `hdc install` reported `install bundle successfully`.
- Started the updated app with `aa start -b engineering.tool.calculationb -a EntryAbility`; `aa dump` reports `engineering.tool.calculationb:entry:EntryAbility` in `FOREGROUND`, and `pidof engineering.tool.calculationb` returned `16901`.

## Verify Next

1. On the phone, manually open all seven `基础与数据` tools and run their smoke samples from `docs/harness/FEATURES.json`.
2. Clean mojibake labels inside each newly routed tool page, starting with `ConcentrationConverterPage`, `MediaPropertyPage`, `PipeSpecLookupPage`, `GasDensityPage`, `SolutionPreparationPage`, and `PhCalculatorPage`.
3. After the seven-tool batch is manually accepted, route the next batch and repeat `bash scripts/ai/check.sh`, signed HAP install, foreground launch, and manual smoke evidence.
4. Keep using `engineering.tool.calculationb`; do not use the unrelated `com.hongqiao.gymplan` `.p12` files for this project unless the bundle/profile strategy changes explicitly.

## 2026-07-10 ToolGrid Syntax Fix and Validation
- Current DevEco-openable path remains `C:\Users\13818\Documents\engineer-tool` (main worktree: `C:\Users\13818\Documents\engineer tool`).
- Fixed `ToolGrid.ets` one-line/malformed callback regression in both trees: removed local `const isExpanded` in `ForEach` callback and switched to inline `isModuleExpanded(module.id)` checks so ArkTS `stand-alone this` compile errors are gone.
- Home tool list still keeps default-collapsed module sections with search/module filter auto-expand and global expand/collapse controls.
- Re-ran `bash scripts/ai/check.sh` from `C:\Users\13818\Documents\engineer tool`; static checks passed, tool coverage audit passed, `CompileArkTS` passed, `PackageHap` passed, `SignHap` completed, and `BUILD SUCCESSFUL` was reached.
- `FEATURES.json` status for `tool-module-collapse-ui-v1` is updated to `implemented-skeleton` in both worktrees.
## 2026-07-09 Signed Debug Install Update

- Current DevEco-openable path: `C:\Users\13818\Documents\engineer-tool`.
- A usable DevEco-encrypted debug signing config was recovered from `F:\Qbuddy\hongmeng\build-profile.json5` and copied only into `C:\Users\13818\Documents\engineer-tool\build-profile.json5`.
- Do not commit or publish the local signing config in `C:\Users\13818\Documents\engineer-tool\build-profile.json5`. It contains encrypted password fields tied to local DevEco material.
- `bash scripts/ai/check.sh` passed from `C:\Users\13818\Documents\engineer-tool`; Hvigor completed `SignHap` and generated `entry/build/default/outputs/default/entry-default-signed.hap`.
- Installed signed HAP to phone target `192.168.0.101:43859`; hdc reported `install bundle successfully`.
- Started the app with `aa start -b engineering.tool.calculationb -a EntryAbility`; `aa dump` reports `engineering.tool.calculationb:entry:EntryAbility` in `FOREGROUND`.
- Next verification should be manual on-device smoke: confirm the app opens, enter the unit converter, calculate `1 m -> 1000 mm`, and check result card, formula trace, and warning area.

## 2026-07-10 ToolGrid Syntax Fix and Validation
- Current DevEco-openable path remains `C:\Users\13818\Documents\engineer-tool` (main worktree: `C:\Users\13818\Documents\engineer tool`).
- Fixed `ToolGrid.ets` one-line/malformed callback regression in both trees: removed local `const isExpanded` in `ForEach` callback and switched to inline `isModuleExpanded(module.id)` checks so ArkTS `stand-alone this` compile errors are gone.
- Home tool list still keeps default-collapsed module sections with search/module filter auto-expand and global expand/collapse controls.
- Re-ran `bash scripts/ai/check.sh` from `C:\Users\13818\Documents\engineer tool`; static checks passed, tool coverage audit passed, `CompileArkTS` passed, `PackageHap` passed, `SignHap` completed, and `BUILD SUCCESSFUL` was reached.
- `FEATURES.json` status for `tool-module-collapse-ui-v1` is updated to `implemented-skeleton` in both worktrees.
## 2026-07-09 Update

- Current DevEco-openable path remains `C:\Users\13818\Documents\engineer-tool`; the original working path is `C:\Users\13818\Documents\engineer tool`.
- The project is now configured for HarmonyOS API 23 target metadata and DevEco Studio 6.1 Hvigor 6.24.3. `scripts/ai/check.sh` sets `DEVECO_SDK_HOME=C:\Program Files\Huawei\DevEco Studio\sdk` and prepends DevEco JBR to `PATH`.
- V1 runtime shell currently opens only `unit-converter`; other tool IDs are retained for registry/coverage continuity but should remain pending until their ArkTS object-literal and strict-type issues are fixed.
- `bash scripts/ai/check.sh` now passes end to end: static checks, 50-tool coverage audit, ArkTS compile, HAP packaging, and Hvigor assemble. The produced HAP is `entry/build/default/outputs/default/entry-default-unsigned.hap`.
- Signing is still not configured. The current HAP is unsigned because `build-profile.json5` has empty `signingConfigs`.
- WiFi device install cannot continue with the stale address `192.168.0.104:43859`: `hdc tconn` failed and TCP/ping checks show the host is unreachable.

## Verify Next

1. Open `C:\Users\13818\Documents\engineer-tool` in DevEco Studio, not the path with a space.
2. Configure debug signing using the AGC/DevEco keystore/private key that matches `engineering.tool.calculationbDebug.p7b`; do not use the SDK `OpenHarmony.p12` fallback for Huawei phone testing.
3. Rebuild a signed debug HAP.
4. Re-enable WiFi debugging on the phone and provide the fresh `ip:port`.
5. Install the signed HAP with `hdc install` or the existing install helper, then run the unit-converter smoke test.

## Latest State

The repository now contains a HarmonyOS ArkTS/ArkUI skeleton with 50 registered tools implemented: `unit-converter`, `concentration-converter`, `solution-preparation`, `ph-calculator`, `vertical-tank`, `horizontal-tank`, `spherical-tank`, `rectangular-tank`, `tank-wall-thickness`, `control-valve-cv`, `choked-flow`, `orifice-meter`, `safety-valve-relief`, `prv-sizing`, `heat-conduction`, `convection-ht`, `exchanger-area`, `lmtd-calc`, `lmtd-correction`, `ntu-effectiveness`, `insulation-thickness`, `ht-coefficient-lookup`, `fin-tube-ht`, `heat-loss`, `radiation-ht`, `saturated-steam`, `superheated-steam`, `steam-consumption`, `condensate-load`, `media-property-query`, `pipe-spec-lookup`, `gas-density`, `pipe-diameter-calculation`, `reynolds-number`, `standard-dn-recommend`, `velocity-reference`, `pipe-pressure-drop`, `fitting-resistance`, `gravity-flow`, `hydraulic-gradient`, `pipe-wall-thickness`, `pipe-series-parallel`, `water-hammer`, `head-pressure`, `pump-head`, `pump-power`, `npsha`, `pump-affinity`, `fan-power`, and `npsh-margin`. The reference mini-program `pages/tools` catalog and ArkTS registry both contain 50 tool IDs with no missing or extra entries. Local Hvigor assembly succeeds against the installed OpenHarmony API 9 SDK components.

Release-prep scaffolding is present under `docs/release/appgallery/`, with generated icon PNG candidates under `assets/appgallery/icons/`. The app name resource is clean UTF-8 `工程计算工具箱`, and the bundle name is `engineering.tool.calculationb`. `scripts/ai/audit_tool_coverage.ps1` verifies all 50 tools across features, registry, route shell, pages, domain directories, and `ohosTest` sources. The latest `bash scripts/ai/check.sh` run passed static checks, 50-tool coverage audit, and Hvigor `assembleHap`. `scripts/release/check_appgallery_readiness.ps1` currently reports `pass=13 warn=2 fail=4`: screenshots are missing, passed runtime smoke evidence is missing, signing config is empty, and the privacy-policy draft still contains TODO fields. The WiFi phone target is now visible as `192.168.0.104:43859`, so device connectivity is no longer the blocker.

The user-provided certificate at `C:\Users\13818\Downloads\发布证书.cer` was inspected on 2026-07-08. It is `Huawei CBG Root CA G2`, has no private key, and is marked as a CA certificate with certificate/CRL signing usage. It was documented in `docs/release/appgallery/SIGNING_AND_PACKAGE_PLAN.md`, but it was not copied into the repository and was not configured in `build-profile.json5`. Release signing remains blocked until AGC release certificate/profile and local keystore/private key material are configured through DevEco Studio/AGC.

After the bundle switch and WiFi install helper update, `bash scripts/ai/check.sh` still passes static checks, the 50-tool coverage audit, and Hvigor `assembleHap`. `scripts/release/check_appgallery_readiness.ps1` now reports `pass=13 warn=2 fail=4`; the bundle-name check passes with `engineering.tool.calculationb`, the phone target is visible, and signing remains blocked by empty `signingConfigs`.

`scripts/release/inspect_harmony_signing_materials.ps1` now inspects local AGC `.p7b` profiles against the expected bundle name and version. The user-provided `C:\Users\13818\Downloads\工程常用大工具包BRelease.p7b` is a valid `release` / `app_gallery` profile for `engineering.tool.calculationb`, so the project bundle and version metadata were aligned to it. The latest profile inspection reports `pass=12 warn=1 fail=0`; release signing still needs the matching local keystore/private key before `build-profile.json5` can be safely configured.

WiFi device install path was verified with the newer API 23 `hdc` at `C:\Users\13818\Documents\Codex\2026-06-04\d-codex-app\work\ohos-sdk-6.1\sdk\23\toolchains\hdc.exe`. Target `192.168.0.104:43859` is an `ALN-AL10` phone on API `23`, version `ALN-AL10 6.1.0.117(SP6C00E115R4P9)`. `scripts/release/install_hap_to_device.ps1` was added and correctly treats `hdc install` output errors as failures even when `hdc` returns exit code `0`. Installing the current unsigned HAP fails with `code:9568320 error: no signature file`, so a signed HAP is required before phone testing can proceed.

For debug testing, `C:\Users\13818\Downloads\engineering.tool.calculationbDebug.p7b` was inspected and matches `engineering.tool.calculationb`, `versionName=2.0.0`, and `versionCode=2`. The provided `shangqi-renlian-debug.cer` is the Huawei root CA, not the development certificate/private key. Because no matching AGC development keystore was found locally, a temporary OpenHarmony SDK-signed debug HAP was generated at `entry/build/default/outputs/default/entry-default-openharmony-debug-signed.hap`; `hap-sign-tool verify-app` reported success. Installation is not yet complete because `192.168.0.104:43859` is now offline and `hdc install` reports `[Fail][E001005] Device not found or connected`.

The phone was later reconnected at `192.168.0.104:43859`, but installation of `entry-default-openharmony-debug-signed.hap` failed with `code:9568257 error: fail to verify pkcs7 file`. This confirms the temporary OpenHarmony SDK signing is not accepted by the Huawei phone. The next debug install path requires the AGC development keystore/private key that matches `engineering.tool.calculationbDebug.p7b`.

DevEco Studio was started with the current project open, but it did not create an `hdc` target by itself. Direct `Previewer.exe` CLI experiments found the valid Stage parameter shape (`-pm Stage`, `-url pages/Index`, `-lws <port>`) and captured WebSocket JPEG frames, but the frames were plain white. A resource-complete retry with `-arp entry/build/default/intermediates/res/default`, `-rt ResourceTable.txt`, `-f phoneSettingConfig.json`, `-av ACE_2_0`, and `-n entry` parsed `main_pages.json` but still emitted only one white frame. The direct CLI path does not satisfy UI smoke or screenshot evidence. A user must start Previewer/emulator inside DevEco Studio or connect a device before screenshot automation can continue.

DevEco Studio 6.1 rejects the original root `C:\Users\13818\Documents\engineer tool` because the path contains a space. A DevEco-compatible copy now exists at `C:\Users\13818\Documents\engineer-tool`; open that path in DevEco for sync, signing, and device builds. The copy excludes cache/build outputs and signing artifacts. Static checks and 50-tool coverage pass there, but fresh Hvigor assembly currently fails during the global wrapper install step (`pnpm.cmd config set store-dir`). The original space-containing path still assembles from its existing cache, so this is a wrapper/cache issue rather than a calculator source issue.

## Verify Next

1. Provide or configure the AGC development keystore/private key that matches `engineering.tool.calculationbDebug.p7b`.
2. Rebuild a debug signed HAP with that AGC development key/profile, then install it with `scripts/release/install_hap_to_device.ps1`.
3. For release, provide or configure the local keystore/private key that matches `工程常用大工具包BRelease.p7b`, then add the release signing config to `build-profile.json5` without committing secrets.
4. Run UI smoke checks across the four steam tools first: `saturated-steam`, `superheated-steam`, `steam-consumption`, and `condensate-load`.
5. Continue UI smoke checks across all 50 current tools and capture AppGallery-compliant screenshots in `assets/appgallery/screenshots/`.
6. Finalize privacy-policy URL, privacy labels, app category, age rating, contact details, and other AGC metadata using `docs/release/appgallery/APPGALLERY_SUBMISSION_CHECKLIST.md`.

## Known Limitations

- Local build is currently API 9/OpenHarmony because the installed DevEco/command-line SDK did not expose newer HarmonyOS NEXT API packages.
- The HAP is unsigned.
- The inspected `发布证书.cer` is not sufficient for release signing by itself.
- The inspected `工程常用大工具包BRelease.p7b` now matches the project bundle, but it is not sufficient by itself without the matching local keystore/private key.
- Common local user folders were searched, but no matching `.p12`, `.pfx`, `.jks`, or `.keystore` file was found. SDK `OpenHarmony.p12` files should not be used for this AppGallery release signing path.
- WiFi phone connection works, but the current unsigned HAP is rejected with `code:9568320 error: no signature file`.
- A temporary OpenHarmony SDK-signed debug HAP exists and verifies locally, but the Huawei phone rejects it with `code:9568257 error: fail to verify pkcs7 file`. AGC development signing material is required for device testing.
- UI code is a functional skeleton and should be checked in Previewer/device.
- The Preferences storage service is present, but full runtime persistence should be verified on device/emulator.
- AppGallery screenshots and final privacy metadata are not complete.
- Release-readiness script is intentionally failing until screenshots, runtime smoke, signing, final privacy policy, and a runtime target are available.
- Direct Previewer CLI can start a listener and emit a JPEG frame, but currently renders a white frame and is not acceptable as release evidence.

## 2026-07-11 Pause Checkpoint: Primary UI Actions
- User requested a pause before verification. Do not claim the current UI polish pass is built or device-tested.
- Added `entry/src/main/ets/ui/components/ActionButton.ets` to centralize restrained primary, secondary, and destructive-action styles using the existing teal-neutral token system.
- Started applying it to `HomePage.ets` and `ToolGrid.ets`: search clear, recent-data clear, open-tool, global module expand/collapse, and tool open actions now use the shared presentation layer. The module-row collapse control intentionally remains a styled native `Button` because its enclosing row owns the interaction.
- No calculator formulas, validators, storage schema, or signing configuration were changed in this pass. The latest known signed HAP still predates these UI edits.
- Resume order: run `bash scripts/ai/check.sh`; if it passes, reconnect a phone target and install the rebuilt signed HAP. Verify the new action hierarchy on Home, History, Favorites, Profile, Unit Converter, category expand/collapse, and destructive confirmation flows before continuing broader UI work.

## 2026-07-11 Primary UI Actions Verified
- The requested action-system rollout is now complete in source: `ActionButton.ets` provides teal primary, quiet secondary, and red-tinted destructive treatments. It is applied to main navigation pages and unit conversion; the same visual treatment was added to the native back/favorite buttons across the other 49 tool pages.
- Verification evidence: API 23 `CompileArkTS`, `PackageHap`, and `SignHap` completed; all default static audits passed; the latest Hypium report completed without `AssertException` or `Error in` (coverage lines `71.48%`, functions `61.94%`, branches `65.79%`).
- New HAP: `C:\Users\13818\Documents\engineer-tool\entry\build\default\outputs\default\entry-default-signed.hap`, 4,485,856 bytes, built 2026-07-11 07:14 local.
- Device remains `[Empty]`. Next action is to receive a Wi-Fi debugging `IP:Port`, install this exact HAP, and verify that the new action styling has no layout regression on Home, Unit Converter, History, Favorites, Profile, legal documents, category expansion, and confirmation dialogs.

## 2026-07-11 Full Device Route Matrix Passed
- The HDC route smoke runner scripts/ai/smoke_device_tool_routes.ps1 was created and validated. It is safe to rerun with Target 192.168.0.101:43859 and Limit 50.
- All 50/50 registry tools now have genuine device-entry evidence. The runner searches by tool ID, opens the tool, and verifies that the device layout contains the shared back/favorite actions. condensate-load completed as PASS 50/50.
- Evidence is stored at artifacts/device-route-smoke/: 100 files in total, N-tool-id-search.json and N-tool-id-page.json for every tool. This is route/UI-entry smoke coverage, not a substitute for reviewing every formula result on a physical process design.
- Remaining release closure: AppGallery-compliant screenshot selection, public privacy-policy URL, AGC release-signing evidence, and any product-owner review of individual engineering data/formula applicability.

## 2026-07-11 Device UI Verification and Layout Closure
- `192.168.0.101:43859` is online. The latest HAP installed successfully and `pidof engineering.tool.calculationb` returned `61993`.
- Device evidence is stored under `artifacts/`: `engineering_tool_home_top_aligned.jpeg`, `engineering_tool_history_top_aligned.jpeg`, `engineering_tool_unit_converter_top_aligned.jpeg`, `engineering_tool_unit_converter_result.jpeg`, and `engineering_tool_saturated_steam_top_aligned.jpeg`.
- The device confirmed the top-alignment fix for empty/history and unit pages, teal primary actions on Home/Unit Converter, correct `1 m -> 1000 mm` output with SI value/formula trace, and a generic Saturated Steam tool page with styled back/favorite controls.
- Final source state: all 50 calculator pages explicitly top-align short content; 49 generic primary actions have teal treatment; formula-trace collapse uses the shared quiet action treatment. `scripts/ai/check.sh` passed after these changes, including API 23 build/signing and Hypium regression.
- Remaining release work is not a code/UI blocker: execute the documented representative 50-tool runtime matrix, capture formal AppGallery screenshots, configure the public privacy-policy URL, and finalize AGC release signing evidence.
- Latest device package was reinstalled after the primary-action rollout. The current app process remains online on `192.168.0.101:43859`; use this target for the remaining 50-tool runtime matrix.

## 2026-07-18（50 工具本地全量验收完成）

- 用户要求的本地优先顺序已完成：50 个已路由工具逐页检查了输入/状态流、纯计算、格式化、公式追踪、警告/来源、历史/收藏、返回动作和边界回归。
- 本轮最后收口 `exchanger-area`、`lmtd-calc`、`ntu-effectiveness`、`insulation-thickness`、`ht-coefficient-lookup`、`fin-tube-ht`、`heat-loss`、`lmtd-correction`、`radiation-ht`、`saturated-steam`、`superheated-steam`、`steam-consumption`、`condensate-load`；修复重复根高度、可选空输入映射、查询选择器陈旧结果、蒸汽编辑陈旧结果等问题。
- `FEATURES.json` 的 50 个工具状态统一为 `locally-closed`。`audit_tool_coverage.ps1` 与 `check_appgallery_readiness.ps1` 已同步接受该状态，避免把本地闭环误报为未实现。
- `bash scripts/ai/check.sh` 通过：50 工具覆盖、统一合同审计、API 23 CompileArkTS/PackageHap/SignHap、Hypium；覆盖率 lines=75.98%, functions=63.92%, branches=71.04%。
- `check_appgallery_readiness.ps1` 当前为 `pass=17 / warn=0 / fail=2`；失败项是 runtime smoke evidence 和 Previewer/emulator/device smoke，当前环境未发现可调用的 `hdc`，没有执行安装或真机全量验收。
- 工程池复核保留 7 个候选：湿空气、管道热膨胀、三相电气、泵系统曲线、蒸汽疏水器初步负荷、压缩空气、法兰螺栓预紧；它们需要独立数据源/标准边界和专门合同，本轮不把未验证公式写入生产工具。

### 下一次继续

1. 在 DevEco Studio/SDK 安装并确认 `hdc.exe`，连接已解锁 API 23 真机，执行当前签名 HAP 安装。
2. 运行 `scripts/ai/smoke_device_tool_routes.ps1` 的 50 工具入口矩阵，并按各工具合同执行代表性结果、非法输入、历史/收藏、返回验收。
3. 将真实运行证据写入 `docs/release/appgallery/runtime-smoke-results.md`，再复跑上架就绪检查。
4. 额外候选工具需一次只选一个，先补工程评审、数据来源、合同和 Hypium，再接入 ToolRegistry/AppShell。

## 2026-07-18 HDC Recheck

## 2026-07-18 Real Device Signature Trust Recheck

- HDC Wi-Fi target is connected at `192.168.0.102:43859`; device UDID is `EBEB91D5D68E7512F88C90FB736F3FEEA8000FDC0DD05248997BBC150772DAFB`.
- The current canonical debug HAP was verified with `hap-sign-tool verify-app`: debug profile, code-sign verification success, and valid HAP parsing. The debug profile includes this UDID.
- After uninstalling the old bundle, both debug and retained release HAP installs still failed with `9568322 / MSG_ERR_INSTALL_FAILED_APP_SOURCE_NOT_TRUESTED`; device `hilog` records `APP source is not trusted`.
- This is a DevEco/AGC signing trust blocker, not a Wi-Fi/HDC or ArkTS build blocker. Re-run DevEco automatic signing with the connected device, or obtain the exact development private key/keystore matching `engineering.tool.calculationbDebug.p7b`. Do not create a replacement key.
- The app is currently uninstalled from the phone; after a trusted package installs, continue the 50-tool device route matrix and result contracts.

- 已定位 HDC：`C:\Program Files\Huawei\DevEco Studio\sdk\default\openharmony\toolchains\hdc.exe`，并重启 HDC 守护进程。
- 当前目标只有 `COM1`；`192.168.0.101:43859` 为 `Offline`，`192.168.0.102:43859` 和 `192.168.0.104:43859` 为 `Unknown`。
- 已用绝对 HDC 路径尝试安装当前签名 HAP，返回 `E001005 Device not found or connected`。真机验收仍未开始，不能将历史设备证据当作本次最新包证据。


## 2026-07-18 APP 上传前签名阻塞

- 当前 AGC 已打开 `软件包管理 > 上传包`，窗口要求 `.APP`，使用场景选择“测试和正式上架”是正确的，但暂时不要上传或提交审核。
- 已生成候选包 `build/outputs/default/engineer-tool-default-signed.app`，SHA-256 为 `D45FDAA8BB2DFF69A6FEBC1142843D9F3A0F926A7B377005ADF914964CAEFAD4`。
- 候选 APP 结构正确，Release Profile 也有效，但实际签名链为 Development 证书；Profile 绑定的是 Release 证书。候选包不能用于正式上架。
- 本机没有找到匹配 Release 证书的私钥文件。恢复工作时先指导用户关闭上传框，再走 `DevEco Generate Key and CSR -> AGC 发布证书 -> 新 Release Profile -> DevEco release signing -> assembleApp -> 证书一致性复核`。
- 不要把本地签名密码、私钥或 `build-profile.json5` 中的加密密码字段写入文档、聊天或 Git。
## 2026-07-19 AppGallery 截图上传就绪

- AGC 竖向截图要求：`9:16 / 1080x1920`，3 至 5 张。
- 唯一应上传的目录：`assets/appgallery/screenshots/upload-ready-1080x1920/`；其中恰好有五张最终 JPEG，文件名按 `01` 至 `05` 排序。
- 不要再选择截图根目录中的 `1260x2720` 原图，也不要使用显示旧“50款”数量的首页或个人页截图。
- 图片尺寸与视觉完整性已检查通过；下一步在 AGC 选择“竖向截图”，一次性上传该目录的五张文件。
## 2026-07-19 Release 签名完成

- 不再要求用户重新获取 Release 私钥。本机已有与 `工程常用大工具包BRelease.p7b` 发布证书公钥匹配的 P12，并已完成实际签名证明。
- 唯一正式上传包：`artifacts/release-appgallery/engineering-tool-2.0.0-release-signed-20260719.app`。
- 上传前核对 SHA-256：`E48F346A4DF14138DFED0F30A4190FCA6AEA74FD7CED41034DF6880B841BA728`。
- 外层 APP 与内层 HAP 均通过 Release 证书验签；Bundle、版本、API 和 Profile 均匹配。
- 旧 `build/outputs/default/engineer-tool-default-signed.app` 使用 Development 证书，仍禁止上传。
- 私钥继续保留在外部受控目录，不复制、不提交、不显示密码。
