# AppGallery 提交核对清单

## 已通过

- 应用名：工程计算工具箱
- Bundle：`engineering.tool.calculationb`
- 版本：`2.0.0` / `2`
- V1 设备范围：`default` 手机，API 23
- 55 个工具已路由；本地合同、Hypium 和 API 23 构建门已通过
- APP 容器信息正确：Bundle、版本、EntryAbility、API 23 均匹配
- Release Profile 校验通过：`release` / `app_gallery`，Bundle 与版本匹配
- 正式隐私政策已发布：
  `https://agreement-drcn.hispace.dbankcloud.cn/index.html?lang=zh&agreementId=1997433805203320704`
- 未声明敏感系统权限，未接入登录、广告、云同步或远程埋点
- 应用图标、上架文案、隐私标签工作表和五张竖屏真机截图已准备

## 当前阻塞

- Release 私钥阻塞已解决：本机 D 盘找到与 Profile 发布证书公钥完全匹配的 `.p12`，并已完成真实签名验证。
- 正式可上传 APP 已生成：`artifacts/release-appgallery/engineering-tool-2.0.0-release-signed-20260719.app`。
- 用户已要求停止继续真机计算矩阵；现有 55 工具计算矩阵只执行到 23/55，不再把它描述为 55/55 已通过。

## 禁止上传

- `build/outputs/default/engineer-tool-default-signed.app`：当前为开发证书签名，不可用于正式上架。
- `build/outputs/default/engineer-tool-default-unsigned.app`：未签名，禁止上传。
- `entry/build/default/outputs/default/entry-default-signed.hap`：AGC 当前窗口要求 APP，不应上传 HAP。

## 允许上传

- `artifacts/release-appgallery/engineering-tool-2.0.0-release-signed-20260719.app`
- 上传前 SHA-256 应为 `E48F346A4DF14138DFED0F30A4190FCA6AEA74FD7CED41034DF6880B841BA728`。

## 最终操作

1. 在 AGC 软件包管理选择“测试和正式上架”。
2. 上传允许上传列表中的唯一正式 APP。
3. 等待 AGC 软件包基础合法检测通过。
4. 在版本信息选择该软件包，完成应用信息、截图、隐私标签和隐私协议选择。
5. 全部字段复核后再提交审核。
