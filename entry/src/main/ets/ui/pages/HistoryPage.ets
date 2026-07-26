import { HistoryRecord } from '../../domain/core/Models';
import { AppColors, AppSpacing } from '../theme/Tokens';
import { AppThemeId } from '../theme/Tokens';
import { getAppThemeColors } from '../theme/Tokens';
import { appStateStore } from '../../storage/AppStateStore';
import { confirmDestructiveAction } from '../components/DestructiveActionDialog';
import { ActionButton } from '../components/ActionButton';

@Component
export struct HistoryPage {
  @Prop theme: AppThemeId = 'teal';

  private backgroundForTheme(): string {
    return getAppThemeColors(this.theme).background;
  }
  @Prop records: HistoryRecord[] = [];
  @State searchQuery: string = '';
  @Link activeToolId: string;

  private openTool(toolId: string): void {
    appStateStore.addRecentTool(toolId);
    this.activeToolId = toolId;
  }

  private filteredRecords(): HistoryRecord[] {
    const query = this.searchQuery.trim().toLowerCase();
    if (query.length === 0) {
      return this.records;
    }
    return this.records.filter((record: HistoryRecord) => {
      return record.toolName.toLowerCase().includes(query) ||
        record.toolId.toLowerCase().includes(query) ||
        record.inputSummary.toLowerCase().includes(query) ||
        record.resultSummary.toLowerCase().includes(query);
    });
  }

  build() {
    Scroll() {
      Column({ space: AppSpacing.lg }) {
        Row() {
          Column({ space: AppSpacing.xs }) {
            Text('历史')
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor(AppColors.textPrimary)
            Text(`${this.filteredRecords().length} / ${this.records.length} 条历史`)
              .fontSize(13)
              .fontColor(AppColors.textSecondary)
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
          ActionButton({
            label: '清空历史',
            tone: 'danger',
            buttonHeight: 32,
            isEnabled: this.records.length > 0,
            onAction: () => confirmDestructiveAction(
              this.getUIContext(),
              '清空计算历史',
              '将删除本机保存的全部计算历史，此操作无法恢复。',
              () => appStateStore.clearHistory()
            )
          })
        }
        .width('100%')

        Row() {
          TextInput({ text: this.searchQuery, placeholder: '搜索历史（工具名、ID、输入摘要、结果摘要）' })
            .height(38)
            .layoutWeight(1)
            .backgroundColor(AppColors.surface)
            .border({ width: 1, color: AppColors.border })
            .borderRadius(8)
            .fontColor(AppColors.textPrimary)
            .placeholderColor(AppColors.textTertiary)
            .onChange((value: string) => this.searchQuery = value)
          if (this.searchQuery.trim().length > 0) {
            ActionButton({
              label: '清空',
              buttonHeight: 32,
              onAction: () => this.searchQuery = ''
            })
          }
        }

        if (this.filteredRecords().length === 0) {
          Text('未找到命中的历史记录')
            .fontSize(15)
            .fontColor(AppColors.textSecondary)
            .width('100%')
            .padding(AppSpacing.lg)
            .backgroundColor(AppColors.surface)
            .borderRadius(8)
        } else {
          ForEach(this.filteredRecords(), (record: HistoryRecord) => {
            Row({ space: AppSpacing.md }) {
              Column({ space: AppSpacing.sm }) {
                Text(record.toolName)
                  .fontSize(16)
                  .fontColor(AppColors.textPrimary)
                Text(record.inputSummary)
                  .fontSize(13)
                  .fontColor(AppColors.textSecondary)
                  .maxLines(2)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                Text(record.resultSummary)
                  .fontSize(15)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(AppColors.brand)
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              ActionButton({
                label: '打开',
                tone: 'primary',
                buttonHeight: 32,
                onAction: () => this.openTool(record.toolId)
              })

              ActionButton({
                label: '删除',
                tone: 'danger',
                buttonHeight: 32,
                onAction: () => appStateStore.removeHistoryRecord(record.id)
              })
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)
            .padding(AppSpacing.lg)
            .backgroundColor(AppColors.surface)
            .borderRadius(8)
            .border({ width: 1, color: AppColors.border })
          }, (record: HistoryRecord) => record.id)
        }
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
