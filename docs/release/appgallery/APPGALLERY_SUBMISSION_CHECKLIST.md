# AppGallery 2.1.0 提交核对清单

## 已通过

- 应用名：工程计算工具箱
- APP ID：`6917610375217378989`
- Bundle：`engineering.tool.calculationb`
- 版本：`2.1.0` / `3`
- 设备范围：`default` 手机，API 23
- 56 个工具已路由；本地合同、审核修复审计和 API 23 ArkTS 构建已通过
- 已移除应用自建的首次启动隐私同意门禁，保留“我的”页法律文本入口
- 管道规格、水力坡度、管件局部阻力和串并联管道已改为响应式选中/启停组件
- 包内图标源已升级为 `1024 x 1024` 工业蓝资源
- 未声明敏感系统权限，未接入登录、广告、云同步或远程埋点
- 正式隐私政策地址：
  `https://agreement-drcn.hispace.dbankcloud.cn/index.html?lang=zh&agreementId=1997433805203320704`

## 当前阻塞

- 已找回与工程计算工具箱 Release Profile 公钥匹配的原始 `.p12`；尚未完成 DevEco 正式签名配置、APP 构建和双层验签。
- Profile schema version: `2.0.0 / 2`；这是 Provision Profile 格式版本，不与 AppScope 的应用版本 `2.1.0 / 3` 比较。
- 2.1.0 工业蓝真机截图尚未采集；旧版莓紫/夜间截图与当前包不一致，禁止复用。
- 2.1.0 的 56 工具真机回归和本轮审核四项专项交互验证尚未完成。

## 已知可用证书材料

- Release Profile：release / app_gallery，Bundle 匹配，有效期至 2029-05-09，格式版本为 `2.0.0 / 2`。
- 加密备份内的 Release P12 含私钥，已验证公钥与 Profile 内分发证书匹配；材料继续保存在仓库外受限目录。
- `engineering-tool-release2.cer` 属于另一把 Release 公钥，当前不得与上述 Profile/P12 混用。
- 新 Development 证书已反查到本机同源 CSR/P12；当前 Debug Profile 选用了另一张证书，必须在 AGC 重新生成并选择正确 Development 证书后才能真机安装和截图。

## 禁止上传

- 任何 `unsigned.hap` 或使用其他应用/其他证书签名的包；
- 历史 `2.0.0 / 2` APP，包括曾被审核拒绝的包；
- `assets/appgallery/screenshots/upload-ready-1080x1920/` 中的旧版截图；
- 设计稿、合成图或与 2.1.0 不同提交构建的截图。

## 允许上传

- 当前无允许上传的软件包。
- 完成 DevEco 正式签名构建和 `verify-app` 后，在此登记唯一正式 APP 的绝对路径和 SHA-256。

## 最终操作

1. 使用已匹配的 Release Profile/P12 生成并验证 2.1.0 正式 APP；
2. 在 HarmonyOS 6.1 / API 23 或 24 真机完成 56 工具冒烟及四项审核回归；
3. 从同一包采集 5 张工业蓝 `1080 x 1920` 上架截图和专项审核证据；
4. 确认 AGC 已启用标准化隐私声明托管，冷启动仅出现平台托管声明；
5. 运行 `scripts/release/check_appgallery_readiness.ps1`，所有提交门禁通过后再上传。
