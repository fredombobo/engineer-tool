# Runtime Smoke Plan — 2.1.0 / 56 Tools

## 当前结论

Status: not passed; waiting for a signable package and HarmonyOS 6.1 device.

- API 23 ArkTS 编译和未签名 HAP 打包已通过；
- 当前 `hdc list targets` 为 `[Empty]`；
- 2.1.0 未完成真机安装、56 工具回归和工业蓝截图采集；
- 旧版 50/55 工具证据仅为历史记录，不能替代本次验收。

## 第一阶段：审核问题专项回归

在 HarmonyOS 6.1、API 23 或 24、简体中文环境逐项验证：

1. 清除应用数据后冷启动，只出现华为平台托管隐私声明，不出现应用自建隐私弹窗；
2. 管道规格速查：`DN` 与 `NPS` 点击后均有工业蓝底、白字、勾选及边框反馈；
3. 水力坡度：矩形、梯形、圆形、求流量、求坡度均逐项显示选中反馈；
4. 管件局部阻力：每个管件及压降参数按钮在“已启用/已停用”间切换；
5. 串并联管道：串联、并联均显示选中反馈，并联计算可正常出结果。

专项截图保存在 `assets/appgallery/screenshots/review-evidence-2.1.0/`。

## 第二阶段：全量回归

- 路由矩阵：56/56 搜索、打开、返回和收藏入口；
- 计算矩阵：56/56 默认有效输入、主结果、工程警告、公式追踪和历史记录；
- 状态：历史、收藏、最近使用、主题切换和清理动作；
- 主题：工业蓝、莓紫灰、夜间即时切换及冷启动持久化；
- 版本与素材：2.1.0 / 3、56 工具、1024px 图标和 5 张 1080x1920 工业蓝截图。

## 回归命令模板

```powershell
powershell -ExecutionPolicy Bypass -File scripts/ai/smoke_device_tool_routes.ps1 `
  -Target "<hdc-target>" -StartIndex 0 -Limit 56

powershell -ExecutionPolicy Bypass -File scripts/ai/smoke_device_tool_calculations.ps1 `
  -Target "<hdc-target>" -StartIndex 0 -Limit 56
```

完成后把设备型号、系统/API、包 SHA-256、每个矩阵结果和截图路径写入 `runtime-smoke-results.md`。
