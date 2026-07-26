import { AppColors, AppSpacing } from '../theme/Tokens';
import { ActionButton } from '../components/ActionButton';

@Component
export struct LegalDocumentPage {
  @Prop documentType: string = 'privacy';
  onBack: () => void = () => {};

  private isPrivacyPolicy(): boolean {
    return this.documentType === 'privacy';
  }

  @Builder
  private PrivacyPolicyContent() {
    Column({ space: AppSpacing.lg }) {
      this.Section('\u6570\u636E\u8303\u56F4', '\u672C\u5E94\u7528\u4EC5\u5728\u5F53\u524D\u8BBE\u5907\u4FDD\u5B58\u5386\u53F2\u3001\u6536\u85CF\u3001\u6700\u8FD1\u4F7F\u7528\u548C\u514D\u8D23\u58F0\u660E\u786E\u8BA4\u72B6\u6001\u3002')
      this.Section('\u4F5C\u7528\u4E0E\u5B58\u50A8', '\u672C\u5730\u6570\u636E\u7528\u4E8E\u5E38\u7528\u5DE5\u5177\u5165\u53E3\u3001\u5386\u53F2\u56DE\u770B\u548C\u514D\u8D23\u58F0\u660E\u72B6\u6001\u8BB0\u5FC6\uFF0C\u4E0D\u4F1A\u4E0A\u4F20\u5230\u4E91\u7AEF\u3002')
      this.Section('\u6743\u9650\u4E0E\u5171\u4EAB', '\u5F53\u524D\u7248\u672C\u4E0D\u58F0\u660E\u654F\u611F\u6743\u9650\uFF0C\u4E0D\u63A5\u5165\u767B\u5F55\u3001\u5E7F\u544A\u3001\u4E91\u540C\u6B65\u6216\u7B2C\u4E09\u65B9\u5206\u6790\u670D\u52A1\u3002')
      this.Section('\u7528\u6237\u63A7\u5236', '\u4F60\u53EF\u4EE5\u5728\u5386\u53F2\u3001\u6536\u85CF\u548C\u6211\u7684\u9875\u9762\u6E05\u7406\u672C\u5730\u6570\u636E\uFF1B\u6570\u636E\u4E0D\u5728\u8BBE\u5907\u4E4B\u95F4\u540C\u6B65\u3002')
      this.Section('\u5904\u7406\u8005\u4E0E\u8054\u7CFB\u65B9\u5F0F', '\u4E2A\u4EBA\u4FE1\u606F\u5904\u7406\u8005\uFF1A\u5B59\u6C38\u6CE2\u3002\u9690\u79C1\u8054\u7CFB\u90AE\u7BB1\uFF1A13818004994@139.com\u3002')
      this.Section('\u653F\u7B56\u66F4\u65B0', '\u5982\u529F\u80FD\u3001\u6743\u9650\u6216\u4FE1\u606F\u5904\u7406\u65B9\u5F0F\u53D1\u751F\u91CD\u5927\u53D8\u5316\uFF0C\u6211\u4EEC\u5C06\u66F4\u65B0\u9690\u79C1\u653F\u7B56\u5E76\u4F9D\u6CD5\u5C65\u884C\u544A\u77E5\u4E49\u52A1\u3002')
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  private EngineeringDisclaimerContent() {
    Column({ space: AppSpacing.lg }) {
      this.Section('\u5DE5\u7A0B\u53C2\u8003', '\u8BA1\u7B97\u7ED3\u679C\u4EC5\u4F9B\u5DE5\u7A0B\u6280\u672F\u53C2\u8003\uFF0C\u4E0D\u6784\u6210\u6700\u7EC8\u8BBE\u8BA1\u590D\u6838\u3001\u8BBE\u5907\u9009\u578B\u6216\u6295\u8FD0\u7ED3\u8BBA\u3002')
      this.Section('\u4F7F\u7528\u8FB9\u754C', '\u6B63\u5F0F\u8BBE\u8BA1\u548C\u5173\u952E\u5DE5\u7A0B\u51B3\u7B56\u5E94\u7ED3\u5408\u89C4\u8303\u3001\u73B0\u573A\u6821\u9A8C\u3001\u8BBE\u5907\u8D44\u6599\u548C\u4E13\u4E1A\u4EBA\u5458\u590D\u6838\u3002')
      this.Section('\u7528\u6237\u8D23\u4EFB', '\u4F7F\u7528\u8005\u548C\u6240\u5C5E\u7EC4\u7EC7\u5E94\u5BF9\u8F93\u5165\u6570\u636E\u3001\u8BA1\u7B97\u9002\u7528\u6027\u3001\u73B0\u573A\u6761\u4EF6\u548C\u6700\u7EC8\u5DE5\u7A0B\u51B3\u7B56\u8D1F\u8D23\u3002')
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  private Section(title: string, body: string) {
    Column({ space: AppSpacing.xs }) {
      Text(title)
        .fontSize(17)
        .fontWeight(FontWeight.Medium)
        .fontColor(AppColors.textPrimary)
      Text(body)
        .fontSize(14)
        .fontColor(AppColors.textSecondary)
        .textAlign(TextAlign.Start)
        .lineHeight(22)
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .padding(AppSpacing.lg)
    .backgroundColor(AppColors.surface)
    .borderRadius(8)
    .border({ width: 1, color: AppColors.border })
  }

  build() {
    Scroll() {
      Column({ space: AppSpacing.lg }) {
        Row({ space: AppSpacing.md }) {
          ActionButton({
            label: '\u8FD4\u56DE',
            buttonHeight: 36,
            onAction: () => this.onBack()
          })
          Text(this.isPrivacyPolicy() ? '\u9690\u79C1\u653F\u7B56' : '\u5DE5\u7A0B\u514D\u8D23\u58F0\u660E')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
        }
        .width('100%')

        Text('\u5DE5\u7A0B\u8BA1\u7B97\u5DE5\u5177\u7BB1\u0020\u0032\u002E\u0030\u002E\u0030')
          .fontSize(13)
          .fontColor(AppColors.textSecondary)
          .width('100%')

        if (this.isPrivacyPolicy()) {
          this.PrivacyPolicyContent()
        } else {
          this.EngineeringDisclaimerContent()
        }
      }
      .width('100%')
      .padding(AppSpacing.lg)
    }
    .width('100%')
    .height('100%')
    .align(Alignment.TopStart)
    .backgroundColor(AppColors.background)
  }
}
