import { UnitDefinition } from '../../domain/core/Models';
import { AppColors, AppSpacing, getSelectArrowModifier } from '../theme/Tokens';

interface UnitSelectOption {
  value: string;
  icon: string;
}

@Component
export struct UnitInput {
  @Prop label: string = '';
  @Prop valueText: string = '';
  @Prop selectedUnit: string = '';
  @Prop units: UnitDefinition[] = [];
  @Prop error: string = '';
  @Prop showValueInput: boolean = true;
  onValueChange: (value: string) => void = () => {};
  onUnitChange: (unit: string) => void = () => {};

  private selectedIndex(): number {
    const safeIndex = this.units.findIndex((unit: UnitDefinition) => unit.symbol === this.safeSelectedUnit());
    return Math.max(0, safeIndex);
  }

  private safeSelectedUnit(): string {
    const unit = this.units.find((item: UnitDefinition) => item.symbol === this.selectedUnit);
    if (unit) {
      return this.selectedUnit;
    }
    return this.units.length > 0 ? this.units[0].symbol : '';
  }

  private unitOptions(): UnitSelectOption[] {
    const options: UnitSelectOption[] = [];
    this.units.forEach((unit: UnitDefinition) => {
      const option: UnitSelectOption = {
        value: unit.symbol,
        icon: ''
      };
      options.push(option);
    });
    return options;
  }

  build() {
    Column({ space: AppSpacing.sm }) {
      Text(this.label)
        .fontSize(14)
        .fontColor(AppColors.textSecondary)
      Row({ space: AppSpacing.sm }) {
        if (this.showValueInput) {
          TextInput({ text: this.valueText, placeholder: '请输入数值' })
            .type(InputType.NUMBER_DECIMAL)
            .fontSize(18)
            .layoutWeight(1)
            .height(44)
            .fontColor(AppColors.textPrimary)
            .placeholderColor(AppColors.textTertiary)
            .onChange((value: string) => {
              this.onValueChange(value);
            })
        }
        Select(this.unitOptions())
          .selected(this.selectedIndex())
          .value(this.safeSelectedUnit())
          .layoutWeight(this.showValueInput ? 0 : 1)
          .height(44)
          .fontColor(AppColors.textPrimary)
          .selectedOptionFontColor(AppColors.textPrimary)
          .optionFontColor(AppColors.textPrimary)
          .selectedOptionBgColor(AppColors.accentSurface)
          .optionBgColor(AppColors.surface)
          .menuBackgroundColor(AppColors.surface)
          .arrowModifier(getSelectArrowModifier())
          .onSelect((index: number) => {
            if (index >= 0 && index < this.units.length) {
              this.onUnitChange(this.units[index].symbol);
            }
          })
      }
      .width('100%')

      if (this.error.length > 0) {
        Text(this.error)
          .fontSize(12)
          .fontColor(AppColors.danger)
      }
    }
    .width('100%')
  }
}
