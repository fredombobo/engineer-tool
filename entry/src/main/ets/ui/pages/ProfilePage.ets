import { AppColors, AppSpacing } from '../theme/Tokens';
import { appStateStore } from '../../storage/AppStateStore';
import { AppColorTokens } from '../theme/Tokens';
import { AppThemeId, getThemeLabel } from '../theme/Tokens';
import { applyAppTheme, getAppThemeColors } from '../theme/Tokens';
import { confirmDestructiveAction } from '../components/DestructiveActionDialog';
import { LegalDocumentPage } from './LegalDocumentPage';
import { ActionButton } from '../components/ActionButton';

@Component
export struct ProfilePage {
  @Prop disclaimerAccepted: boolean = false;
  @Prop theme: AppThemeId = 'teal';
  onAcceptDisclaimer: () => void = () => {};
  onThemeChange: (themeId: AppThemeId) => void = () => {};
  @State legalDocument: string = '';
  @State selectedTheme: AppThemeId = 'teal';

  aboutToAppear(): void {
    this.selectedTheme = this.theme;
  }

  private clearAllLocalData(): void {
    appStateStore.clearHistory();
    appStateStore.clearFavorites();
    appStateStore.clearRecentTools();
  }

  private themeOptions(): AppThemeId[] {
    return ['teal', 'berryGray', 'night'];
  }

  private backgroundForTheme(): string {
    return getAppThemeColors(this.selectedTheme).background;
  }

  private colors(): AppColorTokens {
    return getAppThemeColors(this.selectedTheme);
  }

  build() {
    if (this.legalDocument !== '') {
      LegalDocumentPage({
        documentType: this.legalDocument,
        onBack: () => this.legalDocument = ''
      })
    } else {
      Scroll() {
      Column({ space: AppSpacing.lg }) {
        Text('我的')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.colors().textPrimary)
          .width('100%')

        Column({ space: AppSpacing.md }) {
          Text('免责声明')
            .fontSize(17)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.colors().textPrimary)
          Text(
            '本应用提供工程计算工具，结果仅用于工程分析辅助，不能替代正式设计复核与资质机构审签。'
            + ' 你应在具备资质的工程决策流程中使用，并对最终设计方案的安全性负责。'
          )
            .fontSize(14)
            .fontColor(this.colors().textSecondary)
          ActionButton({
            label: this.disclaimerAccepted ? '已同意免责声明' : '请先同意免责声明',
            theme: this.selectedTheme,
            buttonHeight: 40,
            isEnabled: !this.disclaimerAccepted,
            onAction: () => this.onAcceptDisclaimer()
          })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding(AppSpacing.lg)
        .backgroundColor(this.colors().surface)
        .borderRadius(8)
        .border({ width: 1, color: this.colors().border })

        Column({ space: AppSpacing.md }) {
          Text('合规与隐私说明')
            .fontSize(17)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.colors().textPrimary)
          Text('隐私原则：不上传任何用户计算历史、收藏、最近使用和设备标识；所有数据默认仅本地保存。')
            .fontSize(14)
            .fontColor(this.colors().textSecondary)
          Text('当前版本：已接入 50 款工程计算工具，提供本地状态持久化（历史、收藏、最近使用、免责声明）。')
            .fontSize(14)
            .fontColor(this.colors().textSecondary)
          Row({ space: AppSpacing.md }) {
            ActionButton({
              label: '隐私政策',
              theme: this.selectedTheme,
              buttonHeight: 36,
              onAction: () => this.legalDocument = 'privacy'
            })
            ActionButton({
              label: '工程免责声明',
              theme: this.selectedTheme,
              buttonHeight: 36,
              onAction: () => this.legalDocument = 'disclaimer'
            })
          }
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding(AppSpacing.lg)
        .backgroundColor(this.colors().surface)
        .borderRadius(8)
        .border({ width: 1, color: this.colors().border })

        Column({ space: AppSpacing.md }) {
          Text('主题外观')
            .fontSize(17)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.colors().textPrimary)
          Text('可选青绿浅色、莓紫灰（#A51482）和夜间模式；选择后立即生效并保存在本机。')
            .fontSize(14)
            .fontColor(this.colors().textSecondary)
          Row({ space: AppSpacing.sm }) {
            ForEach(this.themeOptions(), (themeId: AppThemeId) => {
              ActionButton({
                label: getThemeLabel(themeId),
                theme: this.selectedTheme,
                tone: this.selectedTheme === themeId ? 'primary' : 'secondary',
                buttonHeight: 36,
                onAction: () => {
                  applyAppTheme(themeId);
                  this.onThemeChange(themeId);
                  // Trigger this component's render only after shared colors are updated.
                  this.selectedTheme = themeId;
                }
              })
            }, (themeId: AppThemeId) => themeId)
          }
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding(AppSpacing.lg)
        .backgroundColor(this.colors().surface)
        .borderRadius(8)
        .border({ width: 1, color: this.colors().border })

        Column({ space: AppSpacing.md }) {
          Text('本地数据管理')
            .fontSize(17)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.colors().textPrimary)
          Row({ space: AppSpacing.md }) {
            ActionButton({
              label: '清空历史',
              theme: this.selectedTheme,
              tone: 'danger',
              buttonHeight: 36,
              onAction: () => confirmDestructiveAction(
                this.getUIContext(),
                '清空计算历史',
                '将删除本机保存的全部计算历史，此操作无法恢复。',
                () => appStateStore.clearHistory()
              )
            })
            ActionButton({
              label: '清空收藏',
              theme: this.selectedTheme,
              tone: 'danger',
              buttonHeight: 36,
              onAction: () => confirmDestructiveAction(
                this.getUIContext(),
                '清空收藏',
                '将删除本机保存的全部收藏工具，此操作无法恢复。',
                (): void => { appStateStore.clearFavorites(); }
              )
            })
            ActionButton({
              label: '清空最近使用',
              theme: this.selectedTheme,
              tone: 'danger',
              buttonHeight: 36,
              onAction: () => confirmDestructiveAction(
                this.getUIContext(),
                '清空最近使用',
                '将删除本机保存的最近使用工具列表，此操作无法恢复。',
                (): void => { appStateStore.clearRecentTools(); }
              )
            })
          }
          ActionButton({
            label: '清空全部本地数据',
            theme: this.selectedTheme,
            tone: 'danger',
            buttonHeight: 40,
            onAction: () => confirmDestructiveAction(
              this.getUIContext(),
              '清空全部本地数据',
              '将删除历史、收藏和最近使用列表，此操作无法恢复。',
              () => this.clearAllLocalData()
            )
          })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding(AppSpacing.lg)
        .backgroundColor(this.colors().surface)
        .borderRadius(8)
        .border({ width: 1, color: this.colors().border })
      }
      .width('100%')
      .padding(AppSpacing.lg)
      }
      .width('100%')
      .height('100%')
      .align(Alignment.TopStart)
      .backgroundColor(this.backgroundForTheme())
    }
  }
}
