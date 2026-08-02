import {
  CalcResult,
  CalcWarning,
  FormattedSecondaryResult,
  HistoryRecord,
  ValidationIssue
} from '../../domain/core/Models';
import {
  calculate,
  defaultInput,
  format,
  formatInputSummary,
  getFittingOptions,
  validate
} from '../../domain/tools/fitting_resistance/FittingResistance';
import {
  FittingItemInput,
  FittingOption,
  FittingResistanceInput,
  FittingResistanceOutput
} from '../../domain/tools/fitting_resistance/FittingResistanceTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { selectOption } from '../components/SelectOptions';
import { StateToggleButton } from '../components/StateToggleButton';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing, getSelectArrowModifier } from '../theme/Tokens';

@Component
struct FittingRowEditor {
  @Prop title: string = '';
  @Prop selectedIndex: number = 0;
  @Prop quantityText: string = '';
  @Prop isEnabled: boolean = false;
  onSelect: (index: number) => void = () => {};
  onQuantityChange: (value: string) => void = () => {};
  onToggle: () => void = () => {};

  private optionLabel(): string {
    const options = getFittingOptions();
    const selected = options[this.selectedIndex];
    const option = selected ? selected : options[0];
    return `${option.name}  K=${option.kValue}, Le/D=${option.leOverD}`;
  }

  build() {
    Column({ space: AppSpacing.sm }) {
      Row({ space: AppSpacing.sm }) {
        Text(this.title)
          .fontSize(14)
          .fontColor(AppColors.textPrimary)
          .width(58)
        StateToggleButton({
          isEnabled: this.isEnabled,
          onToggle: () => this.onToggle()
        })
        TextInput({ text: this.quantityText, placeholder: '数量' })
          .type(InputType.Number)
          .height(36)
          .width(72)
          .fontColor(AppColors.textPrimary)
          .placeholderColor(AppColors.textTertiary)
          .onChange((value: string) => this.onQuantityChange(value))
      }
      .width('100%')

      Select(getFittingOptions().map((item: FittingOption) => selectOption(`${item.name}  K=${item.kValue}, Le/D=${item.leOverD}`)))
        .selected(this.selectedIndex)
        .value(this.optionLabel())
        .fontColor(AppColors.textPrimary)
        .selectedOptionFontColor(AppColors.textPrimary)
        .optionFontColor(AppColors.textPrimary)
        .selectedOptionBgColor(AppColors.accentSurface)
        .optionBgColor(AppColors.surface)
        .menuBackgroundColor(AppColors.surface)
        .arrowModifier(getSelectArrowModifier())
        .onSelect((index: number) => this.onSelect(index))
        .width('100%')
    }
    .width('100%')
    .padding(AppSpacing.md)
    .backgroundColor(AppColors.background)
    .borderRadius(8)
  }
}

@Component
export struct FittingResistancePage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State typeIndex1: number = 1;
  @State typeIndex2: number = 5;
  @State typeIndex3: number = 6;
  @State quantity1Text: string = '2';
  @State quantity2Text: string = '1';
  @State quantity3Text: string = '1';
  @State enabled1: boolean = true;
  @State enabled2: boolean = true;
  @State enabled3: boolean = false;
  @State useHydraulic: boolean = true;
  @State diameterText: string = `${defaultInput().pipeInnerDiameter}`;
  @State densityText: string = `${defaultInput().density}`;
  @State velocityText: string = `${defaultInput().velocity}`;
  @State hasResult: boolean = false;
  @State primaryLabel: string = '';
  @State primaryValue: string = '';
  @State primaryUnit: string = '';
  @State primaryStatus: string = '';
  @State secondaryResults: FormattedSecondaryResult[] = [];
  @State resultSource: string = '';
  @State resultTrace: string[] = [];
  @State resultWarnings: CalcWarning[] = [];
  @State errors: ValidationIssue[] = [];
  @State favorited: boolean = appStateStore.isFavorite('fitting-resistance');

  private inputFromState(): FittingResistanceInput {
    const fittings: FittingItemInput[] = [];
    this.appendFitting(fittings, this.enabled1, this.typeIndex1, this.quantity1Text);
    this.appendFitting(fittings, this.enabled2, this.typeIndex2, this.quantity2Text);
    this.appendFitting(fittings, this.enabled3, this.typeIndex3, this.quantity3Text);

    const input: FittingResistanceInput = { fittings };
    if (this.useHydraulic) {
      input.pipeInnerDiameter = Number(this.diameterText);
      input.density = Number(this.densityText);
      input.velocity = Number(this.velocityText);
    }
    return input;
  }

  private appendFitting(target: FittingItemInput[], enabled: boolean, typeIndex: number, quantityText: string): void {
    if (!enabled) {
      return;
    }
    const option = this.optionAt(typeIndex);
    target.push({
      typeId: option.id,
      quantity: Number(quantityText)
    });
  }

  private optionAt(index: number): FittingOption {
    const options = getFittingOptions();
    const selected = options[index];
    return selected ? selected : options[0];
  }

  private clearResult(): void {
    this.errors = [];
    this.hasResult = false;
  }

  private recalculate(): void {
    const input = this.inputFromState();
    const validation = validate(input);
    this.errors = validation.errors;
    if (!validation.valid) {
      this.hasResult = false;
      return;
    }

    const nextResult = calculate(input);
    const formatted = format(nextResult);
    this.hasResult = true;
    this.primaryLabel = formatted.primary.label;
    this.primaryValue = formatted.primary.value;
    this.primaryUnit = formatted.primary.unit;
    this.primaryStatus = formatted.primary.statusText;
    this.secondaryResults = formatted.secondary;
    this.resultSource = formatted.source;
    this.resultTrace = formatted.trace;
    this.resultWarnings = nextResult.warnings;
    appStateStore.addHistory(this.toHistoryRecord(nextResult, `${formatted.primary.value} ${formatted.primary.unit}`));
    this.onStateChange();
  }

  private toHistoryRecord(result: CalcResult<FittingResistanceInput, FittingResistanceOutput>, formattedValue: string): HistoryRecord {
    return {
      id: `${result.toolId}-${result.createdAt}`,
      toolId: result.toolId,
      toolName: result.title,
      inputSummary: formatInputSummary(result.inputs),
      resultSummary: formattedValue,
      createdAt: result.createdAt
    };
  }

  private firstErrorFor(field: string): string {
    const issue = this.errors.find((item: ValidationIssue) => item.field === field);
    return issue ? issue.message : '';
  }

  build() {
    Scroll() {
      Column({ space: AppSpacing.lg }) {
        Row() {
          Button('\u8FD4\u56DE')
            .height(34)
            .fontColor(AppColors.brandDark)
            .backgroundColor(AppColors.surfaceSubtle)
            .border({ width: 1, color: AppColors.border })
            .borderRadius(6)
            .onClick(() => this.onBack())
          Blank()
          Button(this.favorited ? '\u5DF2\u6536\u85CF' : '\u6536\u85CF')
            .height(34)
            .fontColor(AppColors.brandDark)
            .backgroundColor(this.favorited ? AppColors.accentSurface : AppColors.surfaceSubtle)
            .border({ width: 1, color: AppColors.border })
            .borderRadius(6)
            .onClick(() => {
              appStateStore.toggleFavorite('fitting-resistance');
              this.favorited = appStateStore.isFavorite('fitting-resistance');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('管件局部阻力')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text('累计常用管件与阀门的 K 值、Le/D，并可估算局部压降。')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        Column({ space: AppSpacing.md }) {
          Text('管件列表')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          FittingRowEditor({
            title: '管件 1', selectedIndex: this.typeIndex1, quantityText: this.quantity1Text, isEnabled: this.enabled1,
            onSelect: (index: number) => { this.typeIndex1 = index; this.clearResult(); },
            onQuantityChange: (value: string) => { this.quantity1Text = value; this.clearResult(); },
            onToggle: () => { this.enabled1 = !this.enabled1; this.clearResult(); }
          })
          FittingRowEditor({
            title: '管件 2', selectedIndex: this.typeIndex2, quantityText: this.quantity2Text, isEnabled: this.enabled2,
            onSelect: (index: number) => { this.typeIndex2 = index; this.clearResult(); },
            onQuantityChange: (value: string) => { this.quantity2Text = value; this.clearResult(); },
            onToggle: () => { this.enabled2 = !this.enabled2; this.clearResult(); }
          })
          FittingRowEditor({
            title: '管件 3', selectedIndex: this.typeIndex3, quantityText: this.quantity3Text, isEnabled: this.enabled3,
            onSelect: (index: number) => { this.typeIndex3 = index; this.clearResult(); },
            onQuantityChange: (value: string) => { this.quantity3Text = value; this.clearResult(); },
            onToggle: () => { this.enabled3 = !this.enabled3; this.clearResult(); }
          })

          if (this.firstErrorFor('fittings').length > 0) {
            Text(this.firstErrorFor('fittings'))
              .fontSize(12)
              .fontColor(AppColors.danger)
              .width('100%')
          }
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Column({ space: AppSpacing.md }) {
          Row() {
            Text('压降参数')
              .fontSize(15)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppColors.textPrimary)
            Blank()
            StateToggleButton({
              isEnabled: this.useHydraulic,
              onToggle: () => {
                this.useHydraulic = !this.useHydraulic;
                this.clearResult();
              }
            })
          }
          .width('100%')

          if (this.useHydraulic) {
            this.numberInput('内径', this.diameterText, 'mm', 'pipeInnerDiameter', (value: string) => { this.diameterText = value; this.clearResult(); })
            this.numberInput('密度', this.densityText, 'kg/m3', 'density', (value: string) => { this.densityText = value; this.clearResult(); })
            this.numberInput('流速', this.velocityText, 'm/s', 'velocity', (value: string) => { this.velocityText = value; this.clearResult(); })
          }
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Button('计算局部阻力')
          .width('100%')
          .height(44)
          .backgroundColor(AppColors.brand)
          .fontColor('#FFFFFF')
          .border({ width: 1, color: AppColors.brand })
          .borderRadius(6)
          .onClick(() => this.recalculate())

        if (this.hasResult) {
          ResultCard({
            label: this.primaryLabel,
            value: this.primaryValue,
            unit: this.primaryUnit,
            statusText: this.primaryStatus,
            secondary: this.secondaryResults,
            source: this.resultSource
          })
        }

        if (this.hasResult) {
          WarningBanner({ warnings: this.resultWarnings })
          FormulaTrace({ trace: this.resultTrace })
        }
      }
      .width('100%')
      .padding(AppSpacing.lg)
    }
    .width('100%')
    .height('100%')
    .align(Alignment.TopStart)
    .backgroundColor(AppColors.background)
  }

  @Builder
  private numberInput(label: string, valueText: string, unit: string, field: string, onChange: (value: string) => void) {
    Row({ space: AppSpacing.sm }) {
      Text(label)
        .fontSize(14)
        .fontColor(AppColors.textPrimary)
        .width(70)
      TextInput({ text: valueText, placeholder: unit })
        .type(InputType.NUMBER_DECIMAL)
        .height(40)
        .layoutWeight(1)
        .fontColor(AppColors.textPrimary)
        .placeholderColor(AppColors.textTertiary)
        .onChange(onChange)
      Text(unit)
        .fontSize(13)
        .fontColor(AppColors.textSecondary)
        .width(64)
    }
    .width('100%')
    if (this.firstErrorFor(field).length > 0) {
      Text(this.firstErrorFor(field))
        .fontSize(12)
        .fontColor(AppColors.danger)
        .width('100%')
    }
  }
}
