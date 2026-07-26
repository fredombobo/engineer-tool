# Runtime Smoke Plan

## 当前结论

Status: passed.

- 真机：`192.168.0.102:43859`，HarmonyOS API 23。
- 安装包：使用包含该设备 UDID 的 DevEco debug profile 构建。
- 路由矩阵：50/50 通过。
- 计算矩阵：50/50 通过，覆盖主动作、结果、公式追踪、收藏恢复和边缘滑动返回。
- 状态与主题持久化：通过。
- 详细证据：`runtime-smoke-results.md`、`artifacts/device-route-smoke/`、`artifacts/device-calculation-smoke/`。

## 回归命令

```powershell
powershell -ExecutionPolicy Bypass -File scripts/ai/smoke_device_tool_routes.ps1 `
  -Target "192.168.0.102:43859" -StartIndex 0 -Limit 50

powershell -ExecutionPolicy Bypass -File scripts/ai/smoke_device_tool_calculations.ps1 `
  -Target "192.168.0.102:43859" -StartIndex 0 -Limit 50
```

## 再测触发条件

- 任一计算域函数、默认输入、主动作或 FormulaTrace 修改：重跑全 50 计算矩阵。
- AppShell、搜索、分类折叠、收藏或返回逻辑修改：重跑全 50 路由矩阵。
- Preferences 结构修改：重跑历史/收藏/最近使用/免责持久化测试。
- 主题或共享控件修改：重跑青绿/莓紫灰/夜间即时切换和冷启动截图。
- 恢复 `tablet` 设备声明前：新增平板布局、交互和截图验收。
