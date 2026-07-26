import { findToolById, getImplementedTools, TOOL_MODULES } from '../../data/ToolRegistry';
import { ToolMeta, ToolModule } from '../../domain/core/Models';
import { selectOption } from '../components/SelectOptions';
import { AppColors, AppSpacing, getSelectArrowModifier } from '../theme/Tokens';
import { AppThemeId } from '../theme/Tokens';
import { getAppThemeColors } from '../theme/Tokens';
import { ToolGrid } from '../components/ToolGrid';
import { appStateStore } from '../../storage/AppStateStore';
import { confirmDestructiveAction } from '../components/DestructiveActionDialog';
import { ActionButton } from '../components/ActionButton';

@Component
export struct HomePage {
  @Prop theme: AppThemeId = 'teal';

  private backgroundForTheme(): string {
    return getAppThemeColors(this.theme).background;
  }
  @Prop recentToolIds: string[] = [];
  @Link activeToolId: string;

  @State searchQuery: string = '';
  @State selectedModuleIndex: number = 0;

  private totalToolCount(): number {
    let total = 0;
    TOOL_MODULES.forEach((module: ToolModule) => {
      total += module.tools.length;
    });
    return total;
  }

  private implementedToolCount(): number {
    return getImplementedTools().length;
  }

  private moduleOptions(): string[] {
    const options: string[] = ['全部模块'];
    TOOL_MODULES.forEach((module: ToolModule) => {
      options.push(module.name);
    });
    return options;
  }

  private currentModuleLabel(): string {
    const options = this.moduleOptions();
    return options[this.selectedModuleIndex] || options[0];
  }

  private selectedModuleId(): string {
    if (this.selectedModuleIndex <= 0) {
      return 'all';
    }
    const module = TOOL_MODULES[this.selectedModuleIndex - 1];
    return module ? module.id : 'all';
  }

  private recentTools(): ToolMeta[] {
    const result: ToolMeta[] = [];
    this.recentToolIds.forEach((id: string) => {
      const found = findToolById(id);
      if (found && found.status === 'implemented') {
        result.push(found);
      }
    });
    return result;
  }

  private shouldShowRecentTools(): boolean {
    return this.searchQuery.trim().length === 0 && this.selectedModuleIndex === 0 && this.recentTools().length > 0;
  }

  private openTool(toolId: string): void {
    const tool = findToolById(toolId);
    if (!tool || tool.status !== 'implemented') {
      return;
    }
    appStateStore.addRecentTool(toolId);
    this.activeToolId = toolId;
  }

  build() {
    Scroll() {
      Column({ space: AppSpacing.xl }) {
        Column({ space: AppSpacing.sm }) {
          Text('工程计算工具箱')
            .fontSize(26)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text(`目前提供 ${this.totalToolCount()} 款工程工具，已接入 ${this.implementedToolCount()} 款。`)
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        Column({ space: AppSpacing.md }) {
          Row() {
            Text('可用')
              .fontSize(13)
              .fontColor(AppColors.textSecondary)
            Blank()
            Text(`${this.implementedToolCount()} / ${this.totalToolCount()} 个工具`)
              .fontSize(13)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppColors.brand)
          }
          .width('100%')

          Row() {
            TextInput({ text: this.searchQuery, placeholder: '搜索工具名或 ID，例如：NPSH、蒸汽、管径' })
              .height(42)
              .backgroundColor(AppColors.surface)
              .border({ width: 1, color: AppColors.border })
              .borderRadius(8)
              .layoutWeight(1)
              .fontColor(AppColors.textPrimary)
              .placeholderColor(AppColors.textTertiary)
              .onChange((value: string) => {
                this.searchQuery = value;
              })
            if (this.searchQuery.trim().length > 0) {
              ActionButton({
                label: '清空',
                buttonHeight: 32,
                onAction: () => {
                  this.searchQuery = '';
                  this.selectedModuleIndex = 0;
                }
              })
            }
          }

          Select(this.moduleOptions().map((name: string) => selectOption(name)))
            .selected(this.selectedModuleIndex)
            .value(this.currentModuleLabel())
            .fontColor(AppColors.textPrimary)
            .selectedOptionFontColor(AppColors.textPrimary)
            .optionFontColor(AppColors.textPrimary)
            .selectedOptionBgColor(AppColors.accentSurface)
            .optionBgColor(AppColors.surface)
            .menuBackgroundColor(AppColors.surface)
            .arrowModifier(getSelectArrowModifier())
            .onSelect((index: number) => {
              this.selectedModuleIndex = index;
            })
        }
        .width('100%')

        if (this.shouldShowRecentTools()) {
          Column({ space: AppSpacing.sm }) {
            Row() {
              Text('最近使用')
                .fontSize(17)
                .fontWeight(FontWeight.Medium)
                .fontColor(AppColors.textPrimary)
                .layoutWeight(1)
              ActionButton({
                label: '清空最近使用',
                tone: 'danger',
                buttonHeight: 30,
                isEnabled: this.recentTools().length > 0,
                onAction: () => confirmDestructiveAction(
                  this.getUIContext(),
                  '清空最近使用',
                  '将删除本机保存的最近使用工具列表，此操作无法恢复。',
                  (): void => { appStateStore.clearRecentTools(); }
                )
              })
            }
            .width('100%')
            ForEach(this.recentTools(), (tool: ToolMeta) => {
              Row() {
                Text(tool.name)
                  .fontSize(15)
                  .fontColor(AppColors.textPrimary)
                  .layoutWeight(1)
                ActionButton({
                  label: '打开',
                  tone: 'primary',
                  buttonHeight: 32,
                  onAction: () => this.openTool(tool.id)
                })
              }
              .width('100%')
              .padding(AppSpacing.md)
              .backgroundColor(AppColors.surface)
              .borderRadius(8)
              .border({ width: 1, color: AppColors.border })
              .onClick(() => this.openTool(tool.id))
            }, (tool: ToolMeta) => tool.id)
          }
          .width('100%')
        }

        ToolGrid({
          modules: TOOL_MODULES,
          searchQuery: this.searchQuery,
          moduleId: this.selectedModuleId(),
          activeToolId: $activeToolId
        })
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
