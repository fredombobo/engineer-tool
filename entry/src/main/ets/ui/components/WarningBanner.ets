import { CalcWarning } from '../../domain/core/Models';
import { AppColors, AppSpacing } from '../theme/Tokens';

@Component
export struct WarningBanner {
  warnings: CalcWarning[] = [];

  private colorFor(level: string): string {
    if (level === 'danger') {
      return AppColors.danger;
    }
    if (level === 'warning') {
      return AppColors.warning;
    }
    return AppColors.info;
  }

  private backgroundFor(level: string): string {
    if (level === 'danger') {
      return AppColors.dangerSurface;
    }
    if (level === 'warning') {
      return AppColors.warningSurface;
    }
    return AppColors.surfaceSubtle;
  }

  build() {
    if (this.warnings.length > 0) {
      Column({ space: AppSpacing.sm }) {
        Text('工程警告')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppColors.textPrimary)
        ForEach(this.warnings, (warning: CalcWarning) => {
          Row() {
            Text(warning.level.toUpperCase())
              .fontSize(11)
              .fontColor('#FFFFFF')
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .backgroundColor(this.colorFor(warning.level))
              .borderRadius(4)
            Text(warning.message)
              .fontSize(14)
              .fontColor(AppColors.textPrimary)
              .margin({ left: AppSpacing.sm })
              .layoutWeight(1)
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)
          .padding(AppSpacing.md)
          .backgroundColor(this.backgroundFor(warning.level))
          .borderRadius(6)
        }, (warning: CalcWarning) => warning.code)
      }
      .width('100%')
    }
  }
}
