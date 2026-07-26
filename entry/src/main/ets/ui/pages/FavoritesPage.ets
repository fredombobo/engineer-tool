import { findToolById } from '../../data/ToolRegistry';
import { ToolMeta } from '../../domain/core/Models';
import { AppColors, AppSpacing } from '../theme/Tokens';
import { AppThemeId } from '../theme/Tokens';
import { getAppThemeColors } from '../theme/Tokens';
import { appStateStore } from '../../storage/AppStateStore';
import { confirmDestructiveAction } from '../components/DestructiveActionDialog';
import { ActionButton } from '../components/ActionButton';

@Component
export struct FavoritesPage {
  @Prop theme: AppThemeId = 'teal';

  private backgroundForTheme(): string {
    return getAppThemeColors(this.theme).background;
  }
  @Prop favoriteToolIds: string[] = [];
  @State searchQuery: string = '';
  @Link activeToolId: string;

  private favorites(): ToolMeta[] {
    const result: ToolMeta[] = [];
    this.favoriteToolIds.forEach((id: string) => {
      const found = findToolById(id);
      if (found) {
        result.push(found);
      }
    });
    return result;
  }

  private filteredFavorites(): ToolMeta[] {
    const query = this.searchQuery.trim().toLowerCase();
    if (query.length === 0) {
      return this.favorites();
    }
    return this.favorites().filter((tool: ToolMeta) => {
      return tool.id.toLowerCase().includes(query) ||
        tool.name.toLowerCase().includes(query) ||
        (tool.moduleName ?? '').toLowerCase().includes(query);
    });
  }

  private openTool(toolId: string): void {
    appStateStore.addRecentTool(toolId);
    this.activeToolId = toolId;
  }

  build() {
    Scroll() {
      Column({ space: AppSpacing.lg }) {
        Column({ space: AppSpacing.xs }) {
          Text('收藏')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text(`${this.filteredFavorites().length} / ${this.favorites().length} 个收藏`)
            .fontSize(13)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        Row() {
          ActionButton({
            label: '清空收藏',
            tone: 'danger',
            buttonHeight: 32,
            isEnabled: this.favorites().length > 0,
            onAction: () => confirmDestructiveAction(
              this.getUIContext(),
              '清空收藏',
              '将删除本机保存的全部收藏工具，此操作无法恢复。',
              (): void => { appStateStore.clearFavorites(); }
            )
          })
        }

        Row() {
          TextInput({ text: this.searchQuery, placeholder: '搜索收藏（工具名、ID、模块）' })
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

        if (this.filteredFavorites().length === 0) {
          Text('未找到命中的收藏')
            .fontSize(15)
            .fontColor(AppColors.textSecondary)
            .width('100%')
            .padding(AppSpacing.lg)
            .backgroundColor(AppColors.surface)
            .borderRadius(8)
        } else {
          ForEach(this.filteredFavorites(), (tool: ToolMeta) => {
            Row({ space: AppSpacing.md }) {
              Column({ space: AppSpacing.xs }) {
                Text(tool.name)
                  .fontSize(16)
                  .fontColor(AppColors.textPrimary)
                Text(tool.moduleName)
                  .fontSize(12)
                  .fontColor(AppColors.textSecondary)
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)

              ActionButton({
                label: '移除',
                tone: 'danger',
                buttonHeight: 32,
                onAction: () => appStateStore.removeFavorite(tool.id)
              })
              ActionButton({
                label: '打开',
                tone: 'primary',
                buttonHeight: 32,
                isEnabled: tool.status === 'implemented',
                onAction: () => this.openTool(tool.id)
              })
            }
            .width('100%')
            .padding(AppSpacing.lg)
            .backgroundColor(AppColors.surface)
            .borderRadius(8)
            .border({ width: 1, color: AppColors.border })
          }, (tool: ToolMeta) => tool.id)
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
