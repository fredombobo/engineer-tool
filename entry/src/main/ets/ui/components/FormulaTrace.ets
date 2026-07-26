import { AppColors, AppSpacing } from '../theme/Tokens';
import { ActionButton } from './ActionButton';

@Component
export struct FormulaTrace {
  trace: string[] = [];
  @State expanded: boolean = true;

  build() {
    Column({ space: AppSpacing.sm }) {
      Row() {
        Text('公式追踪')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppColors.textPrimary)
        Blank()
        ActionButton({
          label: this.expanded ? '收起' : '展开',
          buttonHeight: 28,
          onAction: () => {
            this.expanded = !this.expanded;
          }
        })
      }
      .width('100%')

      if (this.expanded) {
        ForEach(this.trace, (line: string, index: number) => {
          Text(`${index + 1}. ${line}`)
            .fontSize(13)
            .fontColor(AppColors.textPrimary)
            .width('100%')
            .padding(AppSpacing.sm)
            .backgroundColor(AppColors.surfaceSubtle)
            .borderRadius(4)
        }, (line: string, index: number) => `${index}-${line}`)
      }
    }
    .width('100%')
    .padding(AppSpacing.lg)
    .backgroundColor(AppColors.surface)
    .borderRadius(8)
    .border({ width: 1, color: AppColors.border })
  }
}
