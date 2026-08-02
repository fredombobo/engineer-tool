import { AppColors } from '../theme/Tokens';

@Component
export struct StateToggleButton {
  @Prop isEnabled: boolean = false;
  @Prop enabledLabel: string = '已启用';
  @Prop disabledLabel: string = '已停用';
  onToggle: () => void = () => {};

  build() {
    Button(this.isEnabled ? this.enabledLabel : this.disabledLabel)
      .height(34)
      .width(78)
      .fontSize(13)
      .fontWeight(FontWeight.Medium)
      .backgroundColor(this.isEnabled ? AppColors.brand : AppColors.surfaceSubtle)
      .fontColor(this.isEnabled ? '#FFFFFF' : AppColors.textPrimary)
      .border({ width: this.isEnabled ? 2 : 1, color: this.isEnabled ? AppColors.brandDark : AppColors.border })
      .borderRadius(6)
      .onClick(() => this.onToggle())
  }
}
