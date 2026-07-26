import { FormattedSecondaryResult } from '../../domain/core/Models';
import { AppColors, AppSpacing } from '../theme/Tokens';

@Component
export struct ResultCard {
  label: string = '计算结果';
  value: string = '';
  unit: string = '';
  statusText: string = '';
  secondary: FormattedSecondaryResult[] = [];
  source: string = '';

  build() {
    Column({ space: AppSpacing.md }) {
      Row() {
        Text(this.label)
          .fontSize(15)
          .fontColor(AppColors.textSecondary)
        Blank()
        if (this.statusText.length > 0) {
          Text(this.statusText)
            .fontSize(12)
            .fontColor(AppColors.brandDark)
            .padding({ left: 8, right: 8, top: 3, bottom: 3 })
            .backgroundColor(AppColors.accentSurface)
            .borderRadius(4)
        }
      }
      .width('100%')

      Row({ space: AppSpacing.sm }) {
        Text(this.value)
          .fontSize(32)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.textPrimary)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(this.unit)
          .fontSize(18)
          .fontColor(AppColors.textSecondary)
      }
      .width('100%')
      .alignItems(VerticalAlign.Bottom)

      ForEach(this.secondary, (item: FormattedSecondaryResult) => {
        Row() {
          Text(item.label)
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
          Blank()
          Text(`${item.value} ${item.unit}`)
            .fontSize(14)
            .fontColor(AppColors.textPrimary)
        }
        .width('100%')
      }, (item: FormattedSecondaryResult) => item.label)

      if (this.source.length > 0) {
        Text(this.source)
          .fontSize(12)
          .fontColor(AppColors.textTertiary)
      }
    }
    .width('100%')
    .padding(AppSpacing.lg)
    .backgroundColor(AppColors.accentSurface)
    .borderRadius(8)
    .border({ width: 1, color: AppColors.accentBorder })
  }
}
