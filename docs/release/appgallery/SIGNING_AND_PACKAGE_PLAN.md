# 签名与打包计划（本地实施清单）

## 当前状态

- Bundle：`engineering.tool.calculationb`
- 版本：`2.0.0 / 2`
- Release Profile：`C:\Users\13818\Downloads\工程常用大工具包BRelease.p7b`
- Profile 类型：`release / app_gallery`
- 发布证书：`孙永波(1945935012742303361), Release`
- Profile 有效期：2026-05-09 至 2029-05-09

## 已找到的本地 Release 私钥

- 私钥容器：`D:\Codex\hongqiao-gym-plan-harmony\signing\shangqi-renlian-harmony-release.p12`
- 发布证书链：`D:\Codex\hongqiao-gym-plan-harmony\signing\harmony-release-certificate.cer`
- 本地密码与 alias 配置：同目录私有 properties 文件，仅供本机签名使用。
- 私钥没有复制到当前仓库，密码、alias 值和私钥内容没有写入文档或聊天。

虽然私钥文件来自另一项目目录，但发布证书属于同一开发者账号，可跨该账号下应用复用。已进行密码解锁和公钥核对：

- P12 包含私钥：是。
- P12 公钥 SHA-256：与 `工程常用大工具包BRelease.p7b` 内嵌发布证书完全一致。
- Release 证书序列号：`63E45B8CADD1E7874CEF956D9FD8`。
- Release 证书 SHA-1：`E747163DCBE8A791ACE542E26919E83874C1CAE4`。

## 正式上传包

`artifacts/release-appgallery/engineering-tool-2.0.0-release-signed-20260719.app`

- SHA-256：`E48F346A4DF14138DFED0F30A4190FCA6AEA74FD7CED41034DF6880B841BA728`
- 外层 APP：Release 证书摘要验签通过。
- 内层 HAP：Release Profile、代码签名和摘要验签通过。
- Bundle：`engineering.tool.calculationb`。
- 版本：`2.0.0 / 2`。
- API：compatible 23，target 23。
- Profile：外层、内层与原始 `工程常用大工具包BRelease.p7b` 哈希一致。

## 禁止上传

- `build/outputs/default/engineer-tool-default-signed.app`：旧候选，实际由 Development 证书签名。
- `build/outputs/default/engineer-tool-default-unsigned.app`：未签名。
- 当前仓库中的 HAP：AGC 软件包管理窗口要求 APP。

## 安全规则

- 不把 `.p12`、密码 properties、私钥或签名密码复制到当前仓库或 Git。
- 不在聊天、截图、日志或提交记录中展示密码。
- 正式上传前核对最终 APP 的 SHA-256，避免误选旧包。
