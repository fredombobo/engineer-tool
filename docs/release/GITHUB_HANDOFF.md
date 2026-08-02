# GitHub 跨电脑接续说明

## 版本身份

- 应用：工程计算工具箱
- Bundle：`engineering.tool.calculationb`
- 版本：`2.1.0 / 3`
- SDK：HarmonyOS API 23
- 设备类型：`phone`、`tablet`

## GitHub 分支

`debug/v2.1.0-source` 与 `release/v2.1.0-source` 使用同一份已验证源码快照。两个分支均不包含证书、私钥、Profile、密码或本机路径。

- Debug：在目标电脑使用 DevEco Studio 自动调试签名，重新绑定目标真机后构建并安装 HAP。
- Release：在目标电脑配置与本应用 Release Profile 匹配的外置 Release P12、证书和密码，然后通过 DevEco/Hvigor 构建正式 `.app`。

## 已完成验证

- 56 款工具已接入。
- 调节阀 Cv 支持空气、氮气、氧气、氢气、氯气，以及干气、相对湿度、额外饱和蒸汽和组合含湿模式。
- 气体温度使用摄氏度输入；压力使用绝对压力。
- 华为审核指出的 NPS、水力坡度、管件启停、并联高亮问题已在真机复测。
- AppScope、Ability 与启动窗口使用同一套 1024×1024 分层图标资源。
- 应用不再显示自建首次隐私弹窗，避免与 AppGallery 托管隐私声明重复。

## 禁止事项

- 不要把 `.p12`、`.p7b`、`.cer`、密码 properties 或自动签名配置提交到 Git。
- 不要把 debug HAP 上传到 AppGallery。
- Release `.app` 必须验证外层 APP 和内层 HAP 的签名、Profile 与摘要后才能上传。
- 两个源码分支不是两个不同功能版本，不应继续制造代码分叉；后续功能修改应先合并到同一源码，再分别执行 debug/release 签名流程。
