import { AppColors } from '../theme/Tokens';

@Component
export struct SelectionButton {
  @Prop label: string = '';
  @Prop selected: boolean = false;
  onSelect: () => void = () => {};

  build() {
    Button(this.selected ? `✓ ${this.label}` : this.label)
      .height(38)
      .layoutWeight(1)
      .fontSize(14)
      .fontWeight(FontWeight.Medium)
      .backgroundColor(this.selected ? AppColors.brand : AppColors.surfaceSubtle)
      .fontColor(this.selected ? '#FFFFFF' : AppColors.textPrimary)
      .border({ width: this.selected ? 2 : 1, color: this.selected ? AppColors.brandDark : AppColors.border })
      .borderRadius(6)
      .onClick(() => this.onSelect())
  }
}
