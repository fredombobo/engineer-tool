# 签名与打包计划（2.1.0）

## 当前工程

- APP ID：`6917610375217378989`
- Bundle：`engineering.tool.calculationb`
- 版本：`2.1.0 / 3`
- API：compatible 23，target 23

## 已核验材料

`C:\Users\13818\Downloads\工程常用大工具包BRelease.p7b` 的 CMS 内容已本地解析：

- 类型：`release`
- 分发类型：`app_gallery`
- APP ID 与 Bundle：匹配本应用
- 有效期：2026-05-09 至 2029-05-09
- Profile schema version: `2.0.0 / 2`

这里的 `2.0.0 / 2` 是 Provision Profile 格式版本，不是应用版本；应用版本仍由 `AppScope/app.json5` 的 `2.1.0 / 3` 控制。该 Profile 可用于本次发布，前提是证书、P12、Bundle、有效期和分发类型均匹配。

## 当前阻塞

- 已从加密备份恢复与 Release Profile 分发证书公钥匹配的原始 `.p12` 私钥；
- 新下载的 `engineering-tool-release2.cer` 使用另一把公钥，不得与当前 Release Profile/P12 混用；
- 新下载的 Development 证书与本机 `default_lifespan_...csr/.p12` 同源，但当前工程 Debug Profile 仍内嵌另一张 Development 证书；需在 AGC 重新生成 Debug Profile，并明确选择该 Development 证书及目标真机；
- 尚未在 DevEco 安全签名配置中完成当前 Release Profile、匹配证书和 P12 的接入及正式 APP 构建；
- 正式 APP 的外层和内层签名尚未完成 `verify-app` 复核。

## 恢复流程

1. 使用已经通过公钥匹配的 Release Profile、应用证书和 P12；
2. 保持 profile、证书、keystore 和密码配置位于仓库外的本机安全目录；
3. 通过 DevEco Studio Signing Configs 配置密码，不把秘密写入 Git；
4. 构建正式 APP，并使用 `hap-sign-tool verify-app` 检查外层 APP、内层 HAP、profile、证书和摘要；
5. 在提交清单登记唯一正式 APP 的绝对路径及 SHA-256。

真机调试另行使用重新生成的 Debug Profile、对应 Development 证书和本机同源 Debug P12，不得使用 Release P12 代替。

## 禁止上传

- 历史 `engineering-tool-2.0.0-release-signed-20260719.app`；
- 任何 debug/development 证书签名包；
- 任何 unsigned HAP/APP；
- 使用其他应用私钥或与 profile 公钥不匹配的包。

## 安全规则

- 不把 `.p12`、密码 properties、私钥或签名密码复制到当前仓库或 Git；
- 不在聊天、截图、日志或提交记录中展示密码；
- 正式上传前核对版本、Bundle、证书、profile 和 SHA-256，避免误选旧包。
