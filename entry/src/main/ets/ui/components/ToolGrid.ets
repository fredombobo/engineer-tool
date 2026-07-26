import { ToolMeta, ToolModule } from '../../domain/core/Models';
import { AppColors, AppSpacing } from '../theme/Tokens';
import { appStateStore } from '../../storage/AppStateStore';
import { ActionButton } from './ActionButton';

@Component
export struct ToolGrid {
  modules: ToolModule[] = [];
  @Prop searchQuery: string = '';
  @Prop moduleId: string = 'all';
  @Link activeToolId: string;
  @State expandedModuleIds: string[] = [];

  private matchesQuery(tool: ToolMeta): boolean {
    const query = this.searchQuery.trim().toLowerCase();
    if (query.length === 0) {
      return true;
    }
    return tool.name.toLowerCase().includes(query) ||
      tool.id.toLowerCase().includes(query) ||
      tool.moduleName.toLowerCase().includes(query);
  }

  private visibleTools(module: ToolModule): ToolMeta[] {
    const result: ToolMeta[] = [];
    module.tools.forEach((tool: ToolMeta) => {
      if (this.matchesQuery(tool)) {
        result.push(tool);
      }
    });
    return result;
  }

  private visibleModules(): ToolModule[] {
    const result: ToolModule[] = [];
    this.modules.forEach((module: ToolModule) => {
      if (this.moduleId !== 'all' && module.id !== this.moduleId) {
        return;
      }
      const tools = this.visibleTools(module);
      if (tools.length > 0) {
        result.push({
          id: module.id,
          name: module.name,
          color: module.color,
          tools
        });
      }
    });
    return result;
  }

  private hasSearchOrModuleFilter(): boolean {
    return this.searchQuery.trim().length > 0 || this.moduleId !== 'all';
  }

  private isModuleExpanded(moduleId: string): boolean {
    if (this.hasSearchOrModuleFilter()) {
      return true;
    }
    return this.expandedModuleIds.includes(moduleId);
  }

  private toggleModuleExpanded(moduleId: string): void {
    if (this.hasSearchOrModuleFilter()) {
      return;
    }
    const next = [...this.expandedModuleIds];
    const index = next.indexOf(moduleId);
    if (index >= 0) {
      next.splice(index, 1);
    } else {
      next.push(moduleId);
    }
    this.expandedModuleIds = next;
  }

  private expandAllModules(): void {
    if (this.hasSearchOrModuleFilter()) {
      return;
    }
    this.expandedModuleIds = this.visibleModules().map((module: ToolModule) => module.id);
  }

  private collapseAllModules(): void {
    if (this.hasSearchOrModuleFilter()) {
      return;
    }
    this.expandedModuleIds = [];
  }

  private areAllModulesExpanded(): boolean {
    const visible = this.visibleModules();
    if (visible.length === 0) {
      return false;
    }
    return visible.every((module: ToolModule) => this.expandedModuleIds.includes(module.id));
  }

  private openTool(tool: ToolMeta): void {
    if (tool.status !== 'implemented') {
      return;
    }
    appStateStore.addRecentTool(tool.id);
    this.activeToolId = tool.id;
  }

  private visibleCount(): number {
    let count = 0;
    this.visibleModules().forEach((module: ToolModule) => {
      count += module.tools.length;
    });
    return count;
  }

  build() {
    Column({ space: AppSpacing.lg }) {
      Row() {
        Text('全部工具')
          .fontSize(17)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppColors.textPrimary)
        Blank()
        Text(`${this.visibleCount()} 个匹配`)
          .fontSize(13)
          .fontColor(AppColors.textSecondary)
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)

      if (!this.hasSearchOrModuleFilter() && this.visibleModules().length > 0) {
        Row({ space: AppSpacing.sm }) {
          ActionButton({
            label: this.areAllModulesExpanded() ? '全部收起' : '全部展开',
            buttonHeight: 30,
            onAction: () => {
              if (this.areAllModulesExpanded()) {
                this.collapseAllModules();
              } else {
                this.expandAllModules();
              }
            }
          })
        }
        .width('100%')
        .justifyContent(FlexAlign.End)
      }

      if (this.visibleCount() === 0) {
        Text('没有找到匹配的工具')
          .fontSize(15)
          .fontColor(AppColors.textSecondary)
          .width('100%')
          .padding(AppSpacing.lg)
          .backgroundColor(AppColors.surface)
          .borderRadius(8)
          .border({ width: 1, color: AppColors.border })
      } else {
        ForEach(this.visibleModules(), (module: ToolModule) => {
          Column({ space: AppSpacing.sm }) {
            Row() {
              Text(module.name)
                .fontSize(17)
                .fontWeight(FontWeight.Medium)
                .fontColor(AppColors.textPrimary)
              Blank()
              Text(`${module.tools.length} 个`)
                .fontSize(13)
                .fontColor(AppColors.textSecondary)
                .margin({ right: AppSpacing.sm })
              Button(this.isModuleExpanded(module.id) ? '收起' : '展开')
                .fontSize(12)
                .height(28)
                .fontColor(AppColors.brandDark)
                .backgroundColor(AppColors.surfaceSubtle)
                .border({ width: 1, color: AppColors.border })
                .borderRadius(6)
            }
            .width('100%')
            .onClick(() => {
              this.toggleModuleExpanded(module.id);
            })
            .padding({ bottom: AppSpacing.sm })
            .border({ width: { bottom: 1 }, color: AppColors.border })

            if (this.isModuleExpanded(module.id)) {
              ForEach(module.tools, (tool: ToolMeta) => {
                Row() {
                  Column() {
                    Text(tool.name)
                      .fontSize(15)
                      .fontColor(AppColors.textPrimary)
                    Text(tool.status === 'implemented' ? '可用' : '待复测')
                      .fontSize(12)
                      .fontColor(tool.status === 'implemented' ? AppColors.brand : AppColors.textSecondary)
                      .margin({ top: 2 })
                  }
                  .alignItems(HorizontalAlign.Start)
                  .layoutWeight(1)
                  ActionButton({
                    label: tool.status === 'implemented' ? '打开' : '暂不可用',
                    tone: tool.status === 'implemented' ? 'primary' : 'secondary',
                    buttonHeight: 32,
                    isEnabled: tool.status === 'implemented',
                    onAction: () => {
                      this.openTool(tool);
                    }
                  })
                }
                .width('100%')
                .padding(AppSpacing.md)
                .backgroundColor(AppColors.surface)
                .borderRadius(8)
                .border({ width: 1, color: AppColors.border })
                .onClick(() => {
                  this.openTool(tool);
                })
              }, (tool: ToolMeta) => tool.id)
            }
          }
          .width('100%')
          .padding({ bottom: AppSpacing.lg })
        }, (module: ToolModule) => `${module.id}-${this.moduleId}-${this.searchQuery}-${this.isModuleExpanded(module.id)}-${module.tools.length}`)
      }
    }
    .width('100%')
  }
}
