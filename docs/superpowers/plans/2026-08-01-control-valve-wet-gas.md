# 调节阀 Cv 湿气工况 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 为鸿蒙“调节阀 Cv 计算”增加空气、氮气、氧气、氢气、氯气的摄氏温度、绝对压力和四种含湿工况，并让 Cv 与气体大小头共用经过质量守恒校验的气体物性核心。

**Architecture:** 新建无 UI 依赖的 `gas_condition` 领域模块，集中提供纯气体 Peng–Robinson/Sutherland 物性、饱和蒸气压和湿气混合物质量衡算。大小头保留现有外部输入和双模型结构，并按审查发现的声速单位、参考面积、级间密度和显式阻塞状态问题重建工程黄金值；Cv 气体分支改用共享模块输出的总质量流量、密度、分子量、比热比和压缩因子，液体与蒸汽分支保持原公式。

**Tech Stack:** HarmonyOS ArkTS、ArkUI、Hypium、DevEco Studio 6.1/Hvigor、PowerShell 静态审计、HDC 真机调试、AppGallery Release 签名链。

---

## 文件结构

- Create: `entry/src/main/ets/domain/shared/gas_condition/GasConditionTypes.ets` — 共享气体、含湿模式、输入和物性输出类型。
- Create: `entry/src/main/ets/domain/shared/gas_condition/GasCondition.ets` — 纯气体物性、饱和压、质量守恒和混合物计算。
- Create: `entry/src/ohosTest/ets/domain/shared/gas_condition/GasCondition.test.ets` — 共享核心的干气、湿气、冷凝边界测试。
- Modify: `entry/src/ohosTest/ets/test/List.test.ets` — 注册共享核心测试。
- Modify: `entry/src/main/ets/domain/tools/gas_reducer_pressure_drop/GasReducerPressureDropTypes.ets` — 让大小头输出类型复用共享物性结构。
- Modify: `entry/src/main/ets/domain/tools/gas_reducer_pressure_drop/GasReducerPressureDrop.ets` — 删除私有气体/混合物算法，调用共享核心。
- Modify: `entry/src/ohosTest/ets/domain/tools/gas_reducer_pressure_drop/GasReducerPressureDrop.test.ets` — 用独立工程公式重建干气/湿气、Mach、阻塞和级间密度黄金值。
- Modify: `entry/src/main/ets/domain/tools/control_valve_cv/ControlValveCvTypes.ets` — 增加气体身份、摄氏温度、含湿输入与混合物输出。
- Modify: `entry/src/main/ets/domain/tools/control_valve_cv/ControlValveCvData.ets` — 增加氮气并把五种气体预设接到共享气体 ID。
- Modify: `entry/src/main/ets/domain/tools/control_valve_cv/ControlValveCv.ets` — 校验湿气输入并把混合物物性用于 Cv。
- Modify: `entry/src/main/ets/ui/pages/ControlValveCvPage.ets` — 增加摄氏温度和四种含湿模式的条件式 UI。
- Modify: `entry/src/ohosTest/ets/domain/tools/control_valve_cv/ControlValveCv.test.ets` — 新增五气体、四模式、警告和回归测试。
- Modify: `scripts/ai/audit_control_valve_cv_contract.ps1` — 静态锁定气体 ID、摄氏温度、含湿 UI 和共享核心调用。
- Modify: `scripts/ai/audit_gas_reducer_pressure_drop_contract.ps1` — 删除错误湿气常量检查，锁定共享核心和质量守恒回归。
- Update after device verification: `assets/appgallery/screenshots/upload-ready-2.1.0-industrial-blue-1080x1920/` — 用新 Cv 湿气页面替换一张信息量较低的旧截图，仍保持 5 张。

### Task 1: 建立共享气体工况核心

**Files:**
- Create: `entry/src/main/ets/domain/shared/gas_condition/GasConditionTypes.ets`
- Create: `entry/src/main/ets/domain/shared/gas_condition/GasCondition.ets`
- Create: `entry/src/ohosTest/ets/domain/shared/gas_condition/GasCondition.test.ets`
- Modify: `entry/src/ohosTest/ets/test/List.test.ets`

- [ ] **Step 1: 写共享核心失败测试并注册测试套件**

在新测试文件中写入以下完整用例：

```ts
import { describe, expect, it } from '@ohos/hypium';
import { buildGasMixture, gasProperty, saturationPressureKPa } from '../../../../../main/ets/domain/shared/gas_condition/GasCondition';

function expectClose(actual: number, expected: number, tolerance: number = 1e-8): void {
  expect(Math.abs(actual - expected) <= tolerance * Math.max(Math.abs(expected), 1)).assertTrue();
}

export default function gasConditionTest() {
  describe('gasCondition', () => {
    it('provides air and nitrogen properties in Celsius conditions', 0, () => {
      const air = gasProperty('air', 20, 500);
      const nitrogen = gasProperty('nitrogen', 20, 500);
      expectClose(air.molarMassKgPerMol, 0.0289652, 1e-10);
      expectClose(nitrogen.molarMassKgPerMol, 0.0280134, 1e-10);
      expect(air.density > 0).assertTrue();
      expect(nitrogen.z > 0).assertTrue();
    });

    it('keeps dry mass and balances relative-humidity plus extra steam', 0, () => {
      const dry = buildGasMixture({ gasId: 'air', temperatureC: 25, pressureKPaAbs: 500,
        dryMassFlowKgH: 100, humidityMode: 'dry' });
      const wet = buildGasMixture({ gasId: 'air', temperatureC: 25, pressureKPaAbs: 500,
        dryMassFlowKgH: 100, humidityMode: 'both', relativeHumidity: 0.5, extraSteamKgH: 0.05 });
      expectClose(dry.totalMassFlowKgH, 100);
      expectClose(wet.totalMassFlowKgH,
        wet.dryMassFlowKgH + wet.relativeHumidityWaterKgH + wet.extraSteamKgH);
      expect(wet.waterMoleFraction > 0).assertTrue();
      expect(wet.totalMassFlowKgH > dry.totalMassFlowKgH + 0.05).assertTrue();
    });

    it('allows 100 percent RH but rejects supersaturated combined steam', 0, () => {
      const saturated = buildGasMixture({ gasId: 'nitrogen', temperatureC: 25, pressureKPaAbs: 101.325,
        dryMassFlowKgH: 100, humidityMode: 'saturated-rh', relativeHumidity: 1 });
      expectClose(saturated.waterPartialPressureKPa, saturationPressureKPa(25), 1e-8);
      let rejected = false;
      try {
        buildGasMixture({ gasId: 'nitrogen', temperatureC: 25, pressureKPaAbs: 101.325,
          dryMassFlowKgH: 100, humidityMode: 'both', relativeHumidity: 1, extraSteamKgH: 1 });
      } catch (error) {
        rejected = `${error}`.indexOf('冷凝') >= 0;
      }
      expect(rejected).assertTrue();
    });
  });
}
```

在 `List.test.ets` 导入 `gasConditionTest`，并在 `testsuite()` 中、工具测试之前调用 `gasConditionTest();`。

- [ ] **Step 2: 运行测试并确认因模块不存在而失败**

Run:

```powershell
$node='C:\Program Files\Huawei\DevEco Studio\tools\node\node.exe'
$hvigor='C:\Program Files\Huawei\DevEco Studio\tools\hvigor\bin\hvigorw.js'
$env:DEVECO_SDK_HOME='C:\Program Files\Huawei\DevEco Studio\sdk'
$started=[datetime]::UtcNow
& $node $hvigor --no-daemon --mode module -p module=entry -p product=default test --analyze=normal
if ($LASTEXITCODE -eq 0) { powershell -NoProfile -ExecutionPolicy Bypass -File scripts/ai/verify_hypium_results.ps1 -NotBeforeUtc $started }
```

Expected: FAIL，错误明确指出 `domain/shared/gas_condition/GasCondition` 或其导出不存在。

- [ ] **Step 3: 定义共享类型并实现最小正确物性模型**

`GasConditionTypes.ets` 必须导出以下接口，名称不得在后续任务中改写：

```ts
export type GasConditionGasId = 'air' | 'nitrogen' | 'oxygen' | 'hydrogen' | 'chlorine' | 'water';
export type DryGasId = 'air' | 'nitrogen' | 'oxygen' | 'hydrogen' | 'chlorine';
export type GasHumidityMode = 'dry' | 'saturated-rh' | 'extra-steam' | 'both';

export interface GasMixtureInput {
  gasId: DryGasId;
  temperatureC: number;
  pressureKPaAbs: number;
  dryMassFlowKgH: number;
  humidityMode: GasHumidityMode;
  relativeHumidity?: number;
  extraSteamKgH?: number;
}

export interface GasProperty {
  id: GasConditionGasId;
  name: string;
  molarMassKgPerMol: number;
  density: number;
  viscosityPaS: number;
  specificHeat: number;
  thermalConductivity: number;
  z: number;
  gamma: number;
}

export interface GasMixtureComponent {
  id: GasConditionGasId;
  moleFraction: number;
  molarMassKgPerMol: number;
}

export interface GasMixtureProperty {
  temperatureC: number;
  pressureKPaAbs: number;
  molarMass: number;
  density: number;
  viscosityPaS: number;
  specificHeat: number;
  thermalConductivity: number;
  z: number;
  gamma: number;
  dryMassFlowKgH: number;
  relativeHumidityWaterKgH: number;
  extraSteamKgH: number;
  totalMassFlowKgH: number;
  saturationPressureKPa: number;
  waterPartialPressureKPa: number;
  waterMoleFraction: number;
  components: GasMixtureComponent[];
}
```

`GasCondition.ets` 迁移大小头中现有 `solvePrZ`、Peng–Robinson 和 Sutherland 实现，新增空气和氮气卡片，并按以下质量衡算实现 `buildGasMixture`：

```ts
const WATER_MOLAR_MASS_KG_PER_MOL = 0.01801528;

const dryProperty = gasProperty(input.gasId, input.temperatureC, input.pressureKPaAbs);
const dryKmolH = input.dryMassFlowKgH / (dryProperty.molarMassKgPerMol * 1000);
const saturation = saturationPressureKPa(input.temperatureC);
const rh = input.humidityMode === 'saturated-rh' || input.humidityMode === 'both' ?
  (input.relativeHumidity as number) : 0;
const rhPartialPressure = saturation * rh;
if (rhPartialPressure >= input.pressureKPaAbs) {
  throw new Error('水蒸气分压达到混合物绝对压力，已进入两相风险');
}
const rhWaterKmolH = dryKmolH * rhPartialPressure / (input.pressureKPaAbs - rhPartialPressure);
const extraSteamKgH = input.humidityMode === 'extra-steam' || input.humidityMode === 'both' ?
  (input.extraSteamKgH as number) : 0;
const extraWaterKmolH = extraSteamKgH / (WATER_MOLAR_MASS_KG_PER_MOL * 1000);
const waterKmolH = rhWaterKmolH + extraWaterKmolH;
const totalKmolH = dryKmolH + waterKmolH;
const waterMoleFraction = waterKmolH / totalKmolH;
const waterPartialPressureKPa = waterMoleFraction * input.pressureKPaAbs;
if (waterPartialPressureKPa > saturation * (1 + 1e-9)) {
  throw new Error('总水蒸气分压超过当前温度饱和蒸气压，存在冷凝/两相风险');
}
const relativeHumidityWaterKgH = rhWaterKmolH * WATER_MOLAR_MASS_KG_PER_MOL * 1000;
const totalMassFlowKgH = input.dryMassFlowKgH + relativeHumidityWaterKgH + extraSteamKgH;
```

`gasCard` 必须使用以下完整常数；列依次为 `MW kg/mol, Tc K, Pc kPa, ω, Cp J/(kg·K), λ W/(m·K), μ0 Pa·s, S K, γ`：

```text
air       0.0289652  132.50  3770.0   0.0350  1005   0.0241  1.716e-5  111   1.400
nitrogen  0.0280134  126.20  3395.8   0.0372  1040   0.0242  1.663e-5  111   1.400
oxygen    0.0319988  154.58  5043.0   0.0222   918   0.0240  1.920e-5  127   1.395
hydrogen  0.00201588  33.18  1296.0  -0.2160 14300   0.1680  8.760e-6   72   1.405
chlorine  0.070906   417.00  7990.0   0.0690   480   0.0089  1.330e-5  250   1.340
water     0.01801528 647.10 22064.0   0.3440  1860   0.0250  1.300e-5 1064   1.330
```

混合物只生成干气与合并后的水蒸气两个组分；摩尔分数由各自 `kmol/h` 除以总 `kmol/h`。`molarMass`、`z`、`gamma`、导热率和黏度按摩尔分数加权，`specificHeat` 按质量分数加权，密度使用 `ρ=P×1000×MWmix/(Zmix×R×(T°C+273.15))`。所有公开函数先校验 `0–100 °C`、正绝对压力、正干气流量、RH `0–1` 和非负额外蒸汽。

- [ ] **Step 4: 运行测试确认共享核心通过**

Run:

```powershell
$node='C:\Program Files\Huawei\DevEco Studio\tools\node\node.exe'
$hvigor='C:\Program Files\Huawei\DevEco Studio\tools\hvigor\bin\hvigorw.js'
$env:DEVECO_SDK_HOME='C:\Program Files\Huawei\DevEco Studio\sdk'
$started=[datetime]::UtcNow
& $node $hvigor --no-daemon --mode module -p module=entry -p product=default test --analyze=normal
if ($LASTEXITCODE -eq 0) { powershell -NoProfile -ExecutionPolicy Bypass -File scripts/ai/verify_hypium_results.ps1 -NotBeforeUtc $started }
```

Expected: 新增 `gasCondition` 三个用例 PASS，Hypium 结果无 assertion failure。

- [ ] **Step 5: 提交共享核心**

```powershell
git add entry/src/main/ets/domain/shared/gas_condition entry/src/ohosTest/ets/domain/shared/gas_condition entry/src/ohosTest/ets/test/List.test.ets
git commit -m "feat: add shared wet-gas condition model"
```

### Task 2: 让气体大小头复用共享核心并修正湿气质量衡算

**Files:**
- Modify: `entry/src/main/ets/domain/tools/gas_reducer_pressure_drop/GasReducerPressureDropTypes.ets`
- Modify: `entry/src/main/ets/domain/tools/gas_reducer_pressure_drop/GasReducerPressureDrop.ets`
- Modify: `entry/src/ohosTest/ets/domain/tools/gas_reducer_pressure_drop/GasReducerPressureDrop.test.ets`

- [ ] **Step 1: 先把错误湿气黄金值改成质量守恒失败测试**

先以四组干气冻结向量隔离湿气质量错误。在质量审查发现旧向量包含声速和缩径参考面积错误后，必须进一步按独立公式重建干气、湿气和两级向量，不得恢复旧数值。湿气质量回归核心为：

```ts
const dryResult = calculate(baseInput());
const humidResult = calculate(humid);
expectClose(oxygenResult.outputs.totalDeltaP, 0.0008151899181711997);
expectClose(humidResult.outputs.massFlowKgH,
  humidResult.outputs.mixture.dryMassFlowKgH +
  humidResult.outputs.mixture.relativeHumidityWaterKgH +
  humidResult.outputs.mixture.extraSteamKgH);
expect(humidResult.outputs.massFlowKgH > dryResult.outputs.massFlowKgH + 0.5).assertTrue();
expect(humidResult.outputs.massFlowKgH < 20).assertTrue();
expect(humidResult.warnings.find((warning) => warning.code === 'WET_GAS_ESTIMATE') !== undefined).assertTrue();
```

- [ ] **Step 2: 运行测试确认旧私有算法失败质量守恒断言**

Run:

```powershell
$node='C:\Program Files\Huawei\DevEco Studio\tools\node\node.exe'
$hvigor='C:\Program Files\Huawei\DevEco Studio\tools\hvigor\bin\hvigorw.js'
$env:DEVECO_SDK_HOME='C:\Program Files\Huawei\DevEco Studio\sdk'
$started=[datetime]::UtcNow
& $node $hvigor --no-daemon --mode module -p module=entry -p product=default test --analyze=normal
if ($LASTEXITCODE -eq 0) { powershell -NoProfile -ExecutionPolicy Bypass -File scripts/ai/verify_hypium_results.ps1 -NotBeforeUtc $started }
```

Expected: FAIL，旧结果仍约为 `1206 kg/h`，触发 `< 20` 或质量守恒断言。

- [ ] **Step 3: 删除私有物性实现并适配共享输出**

在大小头文件导入：

```ts
import { buildGasMixture, gasProperty as sharedGasProperty } from '../../shared/gas_condition/GasCondition';
import { GasMixtureProperty, GasProperty } from '../../shared/gas_condition/GasConditionTypes';
```

类型文件用别名保持现有消费者名称：

```ts
import { GasMixtureComponent, GasMixtureProperty, GasProperty } from '../../shared/gas_condition/GasConditionTypes';
export type GasReducerGasProperty = GasProperty;
export type GasReducerMixtureComponent = GasMixtureComponent;
export type GasReducerMixtureProperty = GasMixtureProperty;
```

同时把 `GasReducerGasId` 收窄为 `'chlorine' | 'hydrogen' | 'oxygen'`；水蒸气只作为共享混合物内部组分，不再伪装成大小头可选干气，因此 `buildGasMixture` 能直接接收 `input.gas`。

从 `GasReducerPressureDrop.ets` 删除 `GasCard`、`MixtureComponentMoles`、`solvePrZ`、本地 `saturationPressureKPa` 和本地 `buildGasMixture`。保留兼容包装：

```ts
export function gasProperty(gas: GasReducerGasId, temperatureC: number,
  pressureKPaAbs: number): GasReducerGasProperty {
  return sharedGasProperty(gas, temperatureC, pressureKPaAbs);
}
```

将 `mixtureForFlow` 改成真实干气质量基准：

```ts
function mixtureForFlow(input: GasReducerInput, pressureKPaAbs: number): GasReducerMixtureProperty {
  const dry = sharedGasProperty(input.gas, input.temperatureC, pressureKPaAbs);
  const dryMass = dryMassFlowKgH(input, dry);
  return buildGasMixture({
    gasId: input.gas,
    temperatureC: input.temperatureC,
    pressureKPaAbs,
    dryMassFlowKgH: dryMass,
    humidityMode: input.humidityMode,
    relativeHumidity: input.relativeHumidity,
    extraSteamKgH: input.extraSteamKgH
  });
}
```

同时把干气流量换算函数的第二参数从旧混合物类型改成纯气体物性，避免为了取 MW/密度而伪造混合物：

```ts
function dryMassFlowKgH(input: GasReducerInput, dryProperty: GasReducerGasProperty): number {
  if (input.flowBasis === 'mass-kg-h') return input.flow;
  if (input.flowBasis === 'Nm3h-dry') {
    const standardTemperatureK = (input.standardTemperatureC === undefined ? 0 : input.standardTemperatureC) + 273.15;
    return input.flow * STANDARD_PRESSURE_KPA * dryProperty.molarMassKgPerMol * 1000 /
      (R_KPA * standardTemperatureK);
  }
  return input.flow * dryProperty.density;
}
```

计算主流程把 `mixture.massFlowKgH` 全部替换为 `mixture.totalMassFlowKgH`，输出兼容字段 `GasReducerOutput.massFlowKgH` 仍写入总质量流量。

- [ ] **Step 4: 运行大小头回归**

Run:

```powershell
$node='C:\Program Files\Huawei\DevEco Studio\tools\node\node.exe'
$hvigor='C:\Program Files\Huawei\DevEco Studio\tools\hvigor\bin\hvigorw.js'
$env:DEVECO_SDK_HOME='C:\Program Files\Huawei\DevEco Studio\sdk'
$started=[datetime]::UtcNow
& $node $hvigor --no-daemon --mode module -p module=entry -p product=default test --analyze=normal
if ($LASTEXITCODE -eq 0) { powershell -NoProfile -ExecutionPolicy Bypass -File scripts/ai/verify_hypium_results.ps1 -NotBeforeUtc $started }
```

Expected: 修正后的干气基准总压降为 `0.00038478982072831514 kPa`，湿气总质量为 `10.554973184787638 kg/h`、总压降为 `0.0004601869398754843 kPa`；两级局部密度、有限 `choked` 状态、两相风险、单位错配和几何校验均 PASS。

- [ ] **Step 5: 提交大小头重构**

```powershell
git add entry/src/main/ets/domain/tools/gas_reducer_pressure_drop entry/src/ohosTest/ets/domain/tools/gas_reducer_pressure_drop
git commit -m "fix: share balanced wet-gas model with reducer"
```

### Task 3: 扩展 Cv 输入与预设契约

**Files:**
- Modify: `entry/src/main/ets/domain/tools/control_valve_cv/ControlValveCvTypes.ets`
- Modify: `entry/src/main/ets/domain/tools/control_valve_cv/ControlValveCvData.ets`
- Modify: `entry/src/ohosTest/ets/domain/tools/control_valve_cv/ControlValveCv.test.ets`

- [ ] **Step 1: 写五种气体预设和摄氏输入失败测试**

把以下用例加入 `ControlValveCv.test.ets`：

```ts
it('exposes five fixed gas presets with Celsius wet-gas defaults', 0, () => {
  const gasPresets = getMediaPresets().filter((preset: ControlValveMediaPreset) => preset.phase === 'gas');
  expect(gasPresets.length).assertEqual(5);
  expect(gasPresets.find((preset) => preset.gasId === 'air') !== undefined).assertTrue();
  expect(gasPresets.find((preset) => preset.gasId === 'nitrogen') !== undefined).assertTrue();
  expect(gasPresets.find((preset) => preset.gasId === 'oxygen') !== undefined).assertTrue();
  expect(gasPresets.find((preset) => preset.gasId === 'hydrogen') !== undefined).assertTrue();
  expect(gasPresets.find((preset) => preset.gasId === 'chlorine') !== undefined).assertTrue();
  expect(gasPresets.every((preset: ControlValveMediaPreset) =>
    preset.temperatureC === 20 && preset.humidityMode === 'dry')).assertTrue();
});
```

同时把 `getMediaPresets` 加入测试函数导入，并把 `ControlValveMediaPreset` 加入类型导入。

- [ ] **Step 2: 运行测试确认缺少新字段和氮气预设**

Run:

```powershell
$node='C:\Program Files\Huawei\DevEco Studio\tools\node\node.exe'
$hvigor='C:\Program Files\Huawei\DevEco Studio\tools\hvigor\bin\hvigorw.js'
$env:DEVECO_SDK_HOME='C:\Program Files\Huawei\DevEco Studio\sdk'
$started=[datetime]::UtcNow
& $node $hvigor --no-daemon --mode module -p module=entry -p product=default test --analyze=normal
if ($LASTEXITCODE -eq 0) { powershell -NoProfile -ExecutionPolicy Bypass -File scripts/ai/verify_hypium_results.ps1 -NotBeforeUtc $started }
```

Expected: FAIL，类型或断言指出 `gasId`、`temperatureC`、`humidityMode`/氮气预设缺失。

- [ ] **Step 3: 增加稳定契约并更新预设**

在类型文件导入 `DryGasId` 和 `GasHumidityMode`，并扩展接口：

```ts
export interface ControlValveCvInput {
  phase: FluidPhase;
  flow: number;
  p1: number;
  p2: number;
  t1: number;
  temperatureC?: number;
  gasId?: DryGasId;
  humidityMode?: GasHumidityMode;
  relativeHumidityPercent?: number;
  extraSteamKgH?: number;
  sg?: number;
  mw?: number;
  k?: number;
  superheat?: number;
  pc?: number;
  pv?: number;
  fl?: number;
  xT?: number;
  mediumId?: string;
}
```

`ControlValveMediaPreset` 增加可选 `temperatureC`、`gasId`、`humidityMode`。五种气体预设统一 `temperatureC: 20`、`t1: 293.15`、`humidityMode: 'dry'`；新增 `nitrogen_20c`，并把空气 MW 调整为 `28.9652`。液体和蒸汽预设原值不动。

- [ ] **Step 4: 运行预设测试并确认通过**

Run:

```powershell
$node='C:\Program Files\Huawei\DevEco Studio\tools\node\node.exe'
$hvigor='C:\Program Files\Huawei\DevEco Studio\tools\hvigor\bin\hvigorw.js'
$env:DEVECO_SDK_HOME='C:\Program Files\Huawei\DevEco Studio\sdk'
$started=[datetime]::UtcNow
& $node $hvigor --no-daemon --mode module -p module=entry -p product=default test --analyze=normal
if ($LASTEXITCODE -eq 0) { powershell -NoProfile -ExecutionPolicy Bypass -File scripts/ai/verify_hypium_results.ps1 -NotBeforeUtc $started }
```

Expected: 五种气体预设用例和现有测试全部 PASS，提交点保持可编译。

- [ ] **Step 5: 提交契约和预设**

```powershell
git add entry/src/main/ets/domain/tools/control_valve_cv/ControlValveCvTypes.ets entry/src/main/ets/domain/tools/control_valve_cv/ControlValveCvData.ets entry/src/ohosTest/ets/domain/tools/control_valve_cv/ControlValveCv.test.ets
git commit -m "feat: define Cv wet-gas presets and inputs"
```

### Task 4: 把湿气混合物真正用于 Cv 计算

**Files:**
- Modify: `entry/src/main/ets/domain/tools/control_valve_cv/ControlValveCv.ets`
- Modify: `entry/src/ohosTest/ets/domain/tools/control_valve_cv/ControlValveCv.test.ets`

- [ ] **Step 1: 写干气、四种含湿模式、氯气警告和校验测试**

新增帮助函数和测试：

```ts
function gasInput(gasId: DryGasId = 'air'): ControlValveCvInput {
  return { phase: 'gas', gasId, flow: 100, p1: 500, p2: 450, t1: 293.15,
    temperatureC: 20, humidityMode: 'dry', xT: 0.72 };
}

it('uses shared dry-air properties in Cv', 0, () => {
  const result = calculate(gasInput());
  expect(Number(result.outputs.upstreamDensity.toFixed(3))).assertEqual(5.960);
  expect(Number(result.outputs.cv.toFixed(3))).assertEqual(2.225);
  expect(result.outputs.totalMassFlowKgH).assertEqual(100);
  expect(result.outputs.waterMoleFraction).assertEqual(0);
});

it('applies RH, extra steam, and combined humidity to Cv mass and properties', 0, () => {
  const dry = calculate(gasInput());
  const rhInput = gasInput();
  rhInput.humidityMode = 'saturated-rh';
  rhInput.relativeHumidityPercent = 50;
  const extraInput = gasInput();
  extraInput.humidityMode = 'extra-steam';
  extraInput.extraSteamKgH = 0.1;
  const bothInput = gasInput();
  bothInput.humidityMode = 'both';
  bothInput.relativeHumidityPercent = 50;
  bothInput.extraSteamKgH = 0.1;
  const rh = calculate(rhInput);
  const extra = calculate(extraInput);
  const both = calculate(bothInput);
  expect(rh.outputs.waterMoleFraction > 0).assertTrue();
  expect(extra.outputs.totalMassFlowKgH > 100).assertTrue();
  expect(both.outputs.totalMassFlowKgH > rh.outputs.totalMassFlowKgH).assertTrue();
  expect(both.outputs.totalMassFlowKgH > extra.outputs.totalMassFlowKgH).assertTrue();
  expect(both.outputs.cv !== dry.outputs.cv).assertTrue();
});

it('supports nitrogen and warns for wet chlorine', 0, () => {
  const nitrogen = calculate(gasInput('nitrogen'));
  const chlorineInput = gasInput('chlorine');
  chlorineInput.humidityMode = 'saturated-rh';
  chlorineInput.relativeHumidityPercent = 20;
  const chlorine = calculate(chlorineInput);
  expect(nitrogen.outputs.cv > 0).assertTrue();
  expect(chlorine.warnings.find((warning) => warning.code === 'WET_CHLORINE_CORROSION') !== undefined).assertTrue();
});

it('rejects invalid Celsius, RH percent, and supersaturated extra steam', 0, () => {
  const invalidTemperature = gasInput();
  invalidTemperature.temperatureC = 101;
  const invalidRh = gasInput();
  invalidRh.humidityMode = 'saturated-rh';
  invalidRh.relativeHumidityPercent = 101;
  expect(validate(invalidTemperature).errors.find((issue) => issue.field === 'temperatureC') !== undefined).assertTrue();
  expect(validate(invalidRh).errors.find((issue) => issue.field === 'relativeHumidityPercent') !== undefined).assertTrue();
  const supersaturated = gasInput();
  supersaturated.humidityMode = 'extra-steam';
  supersaturated.extraSteamKgH = 100;
  let rejected = false;
  try { calculate(supersaturated); } catch (error) { rejected = `${error}`.indexOf('冷凝') >= 0; }
  expect(rejected).assertTrue();
});
```

测试文件补充导入 `DryGasId`。

- [ ] **Step 2: 运行测试确认气体分支仍使用 MW/K 理想气体旧路径**

Run:

```powershell
$node='C:\Program Files\Huawei\DevEco Studio\tools\node\node.exe'
$hvigor='C:\Program Files\Huawei\DevEco Studio\tools\hvigor\bin\hvigorw.js'
$env:DEVECO_SDK_HOME='C:\Program Files\Huawei\DevEco Studio\sdk'
$started=[datetime]::UtcNow
& $node $hvigor --no-daemon --mode module -p module=entry -p product=default test --analyze=normal
if ($LASTEXITCODE -eq 0) { powershell -NoProfile -ExecutionPolicy Bypass -File scripts/ai/verify_hypium_results.ps1 -NotBeforeUtc $started }
```

Expected: FAIL，原因是新字段未进入校验/计算，或输出缺少混合物字段。

- [ ] **Step 3: 接入共享混合物、输出和公式追踪**

`inputFromPreset` 复制 `temperatureC`、`gasId`、`humidityMode`。气体校验要求 `gasId`、`temperatureC`、`humidityMode`，RH 页面值校验为 `0–100`，额外蒸汽为非负有限值；液体和蒸汽继续校验现有 `t1`、MW、k。

本任务同时在 `ControlValveCvOutput` 增加以下非可选字段，确保所有分支类型完整：

```ts
totalMassFlowKgH: number;
mixtureMolarMassGPerMol: number;
waterMoleFraction: number;
compressibilityFactor: number;
mixtureGamma: number;
```

输出赋值规则固定为：气体写共享混合物的五个对应值；蒸汽写 `input.flow`、蒸汽 MW、`waterMoleFraction=1`、`compressibilityFactor=1` 和蒸汽 k；液体写 `input.flow`，其余四项写 `0`。结果卡只在气体分支展示这些混合物字段，因而非气体中性值不会误导用户。

气体分支按以下入口构建混合物：

```ts
const mixture = buildGasMixture({
  gasId: input.gasId as DryGasId,
  temperatureC: input.temperatureC as number,
  pressureKPaAbs: input.p1,
  dryMassFlowKgH: input.flow,
  humidityMode: input.humidityMode as GasHumidityMode,
  relativeHumidity: input.relativeHumidityPercent === undefined ? undefined :
    input.relativeHumidityPercent / 100,
  extraSteamKgH: input.extraSteamKgH
});
```

把 `calculateCompressible` 扩展为接收 `massFlowKgH`、`upstreamDensity` 和前置 trace。Cv 公式必须使用：

```ts
const cv = massFlowKgH /
  (GAS_STEAM_N6 * yExpansion * Math.sqrt(xCalc * input.p1 * upstreamDensity));
```

气体调用传入 `mixture.totalMassFlowKgH`、`mixture.density`、`mixture.gamma`；蒸汽调用仍用 `input.flow` 和现有理想气体密度。气体 trace 依次加入：

```ts
`T = ${formatValue(input.temperatureC as number, 2)} °C + 273.15 = ${formatValue((input.temperatureC as number) + 273.15, 2)} K`,
`Psat = ${formatValue(mixture.saturationPressureKPa, 4)} kPa`,
`Pw = ${formatValue(mixture.waterPartialPressureKPa, 4)} kPa`,
`Wtotal = Wdry + Wrh + Wextra = ${formatValue(mixture.totalMassFlowKgH, 4)} kg/h`,
`MWmix = ${formatValue(mixture.molarMass * 1000, 5)} g/mol, Z=${formatValue(mixture.z, 5)}, k=${formatValue(mixture.gamma, 5)}`
```

`normalizedInputs` 和 `formatInputSummary` 对气体显示 `°C`、气体 ID、含湿模式；液体/蒸汽保留 K。`format` 的 secondary 在气体时追加总质量流量、混合物分子量、水蒸气摩尔分数、Z 和混合物比热比。

- [ ] **Step 4: 增加湿氯警告并保留危险介质警告**

警告构造直接按 `gasId` 判断，不再因用户修改压力/流量而丢失介质危险性：

```ts
if (input.phase === 'gas' && input.gasId === 'chlorine' && input.humidityMode !== 'dry') {
  warnings.push({ level: 'danger', code: 'WET_CHLORINE_CORROSION',
    message: '湿氯腐蚀风险显著，必须专项复核阀体/内件/填料材质、泄漏等级、干燥与事故处置措施。' });
}
```

空气和氮气不显示危险介质警告；氧气、氢气、氯气继续显示各自原有安全提示。

把旧气体测试输入迁移为 `gasInput()`：阻塞流用 `p2=100`，xT 对比只修改 `xT`。删除“自定义 MW/k 与危险预设分离”用例，替换为“修改流量和压力后 `gasId='chlorine'` 仍保留危险警告”；缺参校验由“缺 MW”改为“缺 gasId/temperatureC”。这样固定五气体契约与测试一致，液体和蒸汽测试不改。

- [ ] **Step 5: 运行 Cv 与全套 Hypium 回归**

Run:

```powershell
$node='C:\Program Files\Huawei\DevEco Studio\tools\node\node.exe'
$hvigor='C:\Program Files\Huawei\DevEco Studio\tools\hvigor\bin\hvigorw.js'
$env:DEVECO_SDK_HOME='C:\Program Files\Huawei\DevEco Studio\sdk'
$started=[datetime]::UtcNow
& $node $hvigor --no-daemon --mode module -p module=entry -p product=default test --analyze=normal
if ($LASTEXITCODE -eq 0) { powershell -NoProfile -ExecutionPolicy Bypass -File scripts/ai/verify_hypium_results.ps1 -NotBeforeUtc $started }
```

Expected: 新增湿气用例 PASS；干空气新记录为 `rho=5.960 kg/m³, Cv=2.225`；液体 `11.56` 和蒸汽 `13.165` 回归继续 PASS。

- [ ] **Step 6: 提交 Cv 领域实现**

```powershell
git add entry/src/main/ets/domain/tools/control_valve_cv/ControlValveCv.ets entry/src/ohosTest/ets/domain/tools/control_valve_cv/ControlValveCv.test.ets
git commit -m "feat: calculate Cv from balanced wet-gas properties"
```

### Task 5: 更新 Cv 鸿蒙页面

**Files:**
- Modify: `entry/src/main/ets/ui/pages/ControlValveCvPage.ets`
- Modify: `scripts/ai/audit_control_valve_cv_contract.ps1`

- [ ] **Step 1: 先扩展静态审计使旧页面失败**

在审计脚本读取共享模块，并加入以下断言：

```powershell
$gasCondition = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'entry\src\main\ets\domain\shared\gas_condition\GasCondition.ets')
Assert-Contains $types 'relativeHumidityPercent?: number' 'RH percent input'
Assert-Contains $types 'extraSteamKgH?: number' 'extra steam input'
Assert-Contains $data "gasId: 'nitrogen'" 'nitrogen preset'
Assert-Contains $domain 'buildGasMixture({' 'shared mixture call'
Assert-Contains $domain "code: 'WET_CHLORINE_CORROSION'" 'wet chlorine warning'
Assert-Contains $page "'°C'" 'Celsius gas temperature UI'
Assert-Contains $page "'相对湿度'" 'relative humidity UI'
Assert-Contains $page "'额外饱和蒸汽'" 'extra steam UI'
Assert-Contains $page 'this.relativeHumidityText' 'conditional RH state'
Assert-Contains $gasCondition 'totalMassFlowKgH = input.dryMassFlowKgH +' 'mass balance'
```

删除旧的 `CUSTOM_MEDIUM_PROPERTIES`、`preset integrity` 和“修改任何预设参数就清除介质 ID”断言，因为气体改为固定气体 ID，危险性由 `gasId` 保持。

- [ ] **Step 2: 运行静态审计确认页面字段缺失**

Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/ai/audit_control_valve_cv_contract.ps1
```

Expected: FAIL，至少缺少 Celsius、相对湿度或额外蒸汽页面字段。

- [ ] **Step 3: 实现气体专属状态和输入转换**

新增状态：

```ts
@State gasIndex: number = 0;
@State humidityIndex: number = 0;
@State temperatureCText: string = '20';
@State relativeHumidityText: string = '50';
@State extraSteamText: string = '0.2';
```

新增映射方法：

```ts
private gasLabels(): string[] {
  return ['空气', '氮气 N₂', '氧气 O₂', '氢气 H₂', '氯气 Cl₂'];
}

private gasId(): DryGasId {
  if (this.gasIndex === 1) return 'nitrogen';
  if (this.gasIndex === 2) return 'oxygen';
  if (this.gasIndex === 3) return 'hydrogen';
  if (this.gasIndex === 4) return 'chlorine';
  return 'air';
}

private humidityMode(): GasHumidityMode {
  if (this.humidityIndex === 1) return 'saturated-rh';
  if (this.humidityIndex === 2) return 'extra-steam';
  if (this.humidityIndex === 3) return 'both';
  return 'dry';
}

private humidityLabels(): string[] {
  return ['干气', '相对湿度', '额外饱和蒸汽', '相对湿度 + 额外饱和蒸汽'];
}
```

气体 `inputFromState()` 写入 `gasId: this.gasId()`、`temperatureC`、`humidityMode`，RH 从页面百分数原值写入 `relativeHumidityPercent`；只在相关模式写额外蒸汽。液体/蒸汽继续从 `t1Text` 读取 K。`applyPreset()` 按预设 `gasId` 同步 `gasIndex`，同步 `temperatureCText` 和 `humidityIndex=0`；从液体/蒸汽切换到气体时默认空气、20 °C、干气。

- [ ] **Step 4: 实现条件式 ArkUI 并防止结果过期**

工艺参数中，气体把流量标签改为“干气质量流量”，温度输入改为：

```ts
if (this.phase === 'gas') {
  this.numberInput('气体温度', this.temperatureCText, '°C', 'temperatureC', (value: string) => {
    this.temperatureCText = value;
    this.markPresetModified();
  })
} else {
  this.numberInput('上游温度 T1', this.t1Text, 'K', 't1', (value: string) => {
    this.t1Text = value;
    this.markPresetModified();
  })
}
```

气体参数卡隐藏可手填 MW/k，先用以下选择器显示固定五气体，再保留 xT 并加入含湿 Select：

```ts
this.selector('气体', this.gasLabels(), this.gasIndex, (index: number) => {
  this.gasIndex = index;
  this.markPresetModified();
})
```

RH 模式显示 `0–100 %` 输入，额外/组合模式显示 `kg/h` 输入。每次 Select 或 TextInput 变化都调用 `clearResult()`。`recalculate()` 用 `try/catch` 把共享核心的冷凝拒绝显示在 `calculation` 字段。

- [ ] **Step 5: 运行页面静态审计和 ArkTS 编译**

Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/ai/audit_control_valve_cv_contract.ps1
$node='C:\Program Files\Huawei\DevEco Studio\tools\node\node.exe'
$hvigor='C:\Program Files\Huawei\DevEco Studio\tools\hvigor\bin\hvigorw.js'
$env:DEVECO_SDK_HOME='C:\Program Files\Huawei\DevEco Studio\sdk'
& $node $hvigor --no-daemon --mode module -p product=default assembleHap --analyze=normal
```

Expected: contract audit PASS；`CompileArkTS`、`PackageHap` 成功，无 ArkTS 严格类型错误。

- [ ] **Step 6: 提交页面和审计**

```powershell
git add entry/src/main/ets/ui/pages/ControlValveCvPage.ets scripts/ai/audit_control_valve_cv_contract.ps1
git commit -m "feat: add Celsius wet-gas controls to Cv page"
```

### Task 6: 更新大小头审计并完成全仓验证

**Files:**
- Modify: `scripts/ai/audit_gas_reducer_pressure_drop_contract.ps1`

- [ ] **Step 1: 更新审计契约**

删除以下旧断言：

```powershell
Assert-Contains $domain 'vaporPressure >= pressureKPaAbs' 'two-phase rejection gate'
Assert-Contains $tests '1.2953907874416046' 'humid frozen golden vector'
```

替换为：

```powershell
Assert-Contains $domain 'buildGasMixture({' 'shared gas mixture call'
Assert-Contains $domain 'mixture.totalMassFlowKgH' 'balanced mixture mass flow'
Assert-Contains $tests 'relativeHumidityWaterKgH' 'humid mass balance regression'
Assert-Contains $tests 'massFlowKgH < 20' 'unit-scale regression guard'
Assert-Contains $tests 'rejects two-phase-risk humidity input' 'two-phase regression'
```

- [ ] **Step 2: 运行两个定向审计和全仓检查**

Run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/ai/audit_control_valve_cv_contract.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/ai/audit_gas_reducer_pressure_drop_contract.ps1
bash scripts/ai/check.sh
```

Expected: 两个定向审计 PASS；全仓静态审计、50 工具覆盖、Hypium、`assembleHap` 全部 PASS。

- [ ] **Step 3: 检查工作区和提交审计变化**

```powershell
git diff --check
git status --short
git add scripts/ai/audit_gas_reducer_pressure_drop_contract.ps1
git commit -m "test: audit shared wet-gas mass balance"
```

只提交本计划涉及的文件；不得捎带用户原有未提交改动。

### Task 7: 真机调试五种气体和审核场景

**Files:**
- Output: `entry/build/default/outputs/default/entry-default-signed.hap`
- Update: `docs/release/appgallery/runtime-smoke-results.md`

- [ ] **Step 1: 用本机 debug 签名生成可安装 HAP**

通过 DevEco 的本地 debug signing 配置构建，不把 profile、证书、P12 或密码写入仓库。构建后立即确认：

```powershell
Get-Item entry/build/default/outputs/default/entry-default-signed.hap | Select-Object FullName,Length,LastWriteTime
Get-FileHash entry/build/default/outputs/default/entry-default-signed.hap -Algorithm SHA256
git diff --exit-code -- build-profile.json5
```

Expected: signed HAP 时间为本次构建；`build-profile.json5` 无待提交签名信息。

- [ ] **Step 2: 连接手机、安装并启动**

使用执行时手机显示的无线调试地址；当前已知地址只作首选探测：

```powershell
$hdc=(Get-ChildItem 'C:\Program Files\Huawei\DevEco Studio\sdk' -Recurse -Filter hdc.exe | Sort-Object FullName -Descending | Select-Object -First 1).FullName
& $hdc tconn 192.168.0.100:43859
& $hdc list targets
& $hdc install -r entry/build/default/outputs/default/entry-default-signed.hap
& $hdc shell aa start -a EntryAbility -b engineering.tool.calculationb
```

Expected: 目标在线、`install bundle successfully`、`start ability successfully`。

- [ ] **Step 3: 逐项真机验收**

在工业蓝主题下人工执行并记录：

1. 五种气体均可选择，氮气不缺失。
2. 温度字段显示 `°C`，输入 `20` 不被当成 `20 K`。
3. 干气隐藏 RH/蒸汽字段；其余三种模式只显示对应字段。
4. RH 输入 `50%`、额外蒸汽 `0.2 kg/h` 和组合模式均能计算且结果不同。
5. 组合结果显示总质量流量、MW、密度、水蒸气摩尔分数、Z、k 和完整公式追踪。
6. 湿氯显示专项腐蚀 danger 警告；氢气/氧气保留危险介质警告。
7. RH `101%`、温度 `101 °C`、过量蒸汽分别被拒绝且错误文字可见。
8. 液体和蒸汽代表算例仍能计算。
9. 审核指出的 NPS、高光、启用/停用文字、串并联高光以及单隐私托管弹窗继续正常。

- [ ] **Step 4: 写入不含敏感信息的真机结果并提交**

在 `runtime-smoke-results.md` 增加日期、设备型号/API、HAP SHA256、上述 9 项 PASS/FAIL 和截图文件名，不写无线调试口令、签名密码或私钥路径。

```powershell
git add docs/release/appgallery/runtime-smoke-results.md
git commit -m "docs: record wet-gas Cv device verification"
```

### Task 8: 更新上架截图并生成正式 Release APP

**Files:**
- Update: `assets/appgallery/screenshots/upload-ready-2.1.0-industrial-blue-1080x1920/`
- Output: `build/outputs/default/engineer-tool-default-signed.app`
- Update: `docs/release/appgallery/APPGALLERY_SUBMISSION_CHECKLIST.md`

- [ ] **Step 1: 采集并处理 Cv 湿气截图**

截图应选择“空气、20 °C、500/450 kPa(abs)、50% RH + 0.1 kg/h 额外饱和蒸汽”的结果状态，画面同时包含工业蓝页面、输入单位、Cv 主结果和至少三项混合物结果。用现有脚本统一到 1080×1920：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/release/prepare_appgallery_screenshots.ps1
Get-ChildItem assets/appgallery/screenshots/upload-ready-2.1.0-industrial-blue-1080x1920 -File |
  Select-Object Name,Length
```

Expected: 仍为 5 张 PNG/JPG，每张 1080×1920、单张不超过 AppGallery 限制，无调试悬浮窗、个人信息或错误提示。

- [ ] **Step 2: 运行上架预检**

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/release/check_appgallery_readiness.ps1
```

Expected: 功能、隐私、图标、截图、bundle `engineering.tool.calculationb`、版本 `2.1.0/3` 无 FAIL；签名项在正式构建前至少保持已验证状态。

- [ ] **Step 3: 使用已核验的外置 Release 链构建 APP**

只使用已经匹配 AppGallery release profile 的外置 `ReleaseProfile.p7b`、`ReleaseCertificate.cer` 和 `ReleaseKey.p12`。不得使用不匹配的 `engineering-tool-release2.cer`，不得把任何密码或材料复制进 Git。通过 DevEco 本地 release signing 配置后执行：

```powershell
$node='C:\Program Files\Huawei\DevEco Studio\tools\node\node.exe'
$hvigor='C:\Program Files\Huawei\DevEco Studio\tools\hvigor\bin\hvigorw.js'
$env:DEVECO_SDK_HOME='C:\Program Files\Huawei\DevEco Studio\sdk'
& $node $hvigor --no-daemon --mode project -p product=default assembleApp --analyze=normal
```

Expected: `build/outputs/default/engineer-tool-default-signed.app` 新生成，`CompileArkTS`、`PackageApp`、`SignApp` 成功。

- [ ] **Step 4: 验签、哈希并恢复无密钥工作区**

使用 `hap-sign-tool verify-app` 验证 APP，并再次运行本地签名材料检查脚本确认 profile 为 `release/app_gallery`、bundle 匹配、证书与 P12 私钥匹配。随后恢复仓库无密钥签名配置，并执行：

```powershell
Get-Item build/outputs/default/engineer-tool-default-signed.app | Select-Object FullName,Length,LastWriteTime
Get-FileHash build/outputs/default/engineer-tool-default-signed.app -Algorithm SHA256
git diff --exit-code -- build-profile.json5
rg -n "storePassword|keyPassword|ReleaseKey\.p12|ReleaseProfile\.p7b" -- AppScope entry build-profile.json5
```

Expected: 验签通过；APP bundle/version 正确；`build-profile.json5` 无差异；仓库不含密码、P12 或 profile 路径。

- [ ] **Step 5: 完成提交清单并提交截图/文档**

在清单记录最终 APP 文件名、大小、SHA256、5 张截图、真机结果和“平台隐私托管已启用、应用内无第二隐私弹窗”。

```powershell
git add assets/appgallery/screenshots/upload-ready-2.1.0-industrial-blue-1080x1920 docs/release/appgallery/APPGALLERY_SUBMISSION_CHECKLIST.md
git commit -m "release: prepare wet-gas Cv AppGallery assets"
git status --short
```

Expected: 只剩用户原有的无关工作区修改；正式 `.app` 不提交 Git，只作为待上传产物交付路径和 SHA256。
