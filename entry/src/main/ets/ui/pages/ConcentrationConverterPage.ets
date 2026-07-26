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
  formatValue,
  formatInputSummary,
  getCommonConcentrations,
  getMediumOptions,
  getUnitOptions,
  swapInput,
  validate
} from '../../domain/tools/concentration_converter/ConcentrationConverter';
import {
  CommonConcentrationPreset,
  ConcentrationConverterInput,
  ConcentrationConverterOutput,
  ConcentrationMediumPreset,
  ConcentrationUnitDefinition
} from '../../domain/tools/concentration_converter/ConcentrationConverterTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing, getSelectArrowModifier } from '../theme/Tokens';

interface SelectOption {
  value: string;
  icon: string;
}

@Component
export struct ConcentrationConverterPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State valueText: string = `${defaultInput().value}`;
  @State fromUnitIndex: number = 2;
  @State toUnitIndex: number = 0;
  @State mediumIndex: number = 1;
  @State densityText: string = `${defaultInput().density}`;
  @State molarMassText: string = `${defaultInput().molarMass}`;
  @State commonIndex: number = 0;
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
  @State favorited: boolean = appStateStore.isFavorite('concentration-converter');

  private units(): ConcentrationUnitDefinition[] {
    return getUnitOptions();
  }

  private media(): ConcentrationMediumPreset[] {
    return getMediumOptions();
  }

  private commons(): CommonConcentrationPreset[] {
    return getCommonConcentrations();
  }

  private mediaSelectOptions(): SelectOption[] {
    const options: SelectOption[] = [];
    this.media().forEach((item: ConcentrationMediumPreset) => {
      const option: SelectOption = {
        value: item.name,
        icon: ''
      };
      options.push(option);
    });
    return options;
  }

  private unitSelectOptions(): SelectOption[] {
    const options: SelectOption[] = [];
    this.units().forEach((item: ConcentrationUnitDefinition) => {
      const option: SelectOption = {
        value: `${item.symbol} ${item.name}`,
        icon: ''
      };
      options.push(option);
    });
    return options;
  }

  private commonSelectOptions(): SelectOption[] {
    const options: SelectOption[] = [];
    this.commons().forEach((item: CommonConcentrationPreset) => {
      const option: SelectOption = {
        value: `${item.name} ${item.wtPct} wt%`,
        icon: ''
      };
      options.push(option);
    });
    return options;
  }

  private currentFromUnit(): ConcentrationUnitDefinition {
    return this.units()[this.fromUnitIndex] || this.units()[0];
  }

  private currentToUnit(): ConcentrationUnitDefinition {
    return this.units()[this.toUnitIndex] || this.units()[0];
  }

  private currentMedium(): ConcentrationMediumPreset {
    return this.media()[this.mediumIndex] || this.media()[0];
  }

  private applyMedium(index: number): void {
    const selected = this.media()[index] || this.media()[0];
    this.mediumIndex = index;
    this.densityText = `${selected.density}`;
    this.molarMassText = `${selected.molarMass}`;
    this.errors = [];
    this.hasResult = false;
  }

  private applyCommon(index: number): void {
    const item = this.commons()[index];
    if (!item) {
      return;
    }
    const mediumIndex = this.media().findIndex((preset: ConcentrationMediumPreset) => preset.id === item.mediumId);
    this.mediumIndex = mediumIndex >= 0 ? mediumIndex : this.mediumIndex;
    this.valueText = `${item.wtPct}`;
    this.fromUnitIndex = 0;
    this.densityText = `${item.density}`;
    this.molarMassText = `${item.molarMass}`;
    this.commonIndex = index;
    this.errors = [];
    this.hasResult = false;
  }

  private inputFromState(): ConcentrationConverterInput {
    return {
      value: Number(this.valueText),
      fromUnit: this.currentFromUnit().symbol,
      toUnit: this.currentToUnit().symbol,
      density: Number(this.densityText),
      molarMass: Number(this.molarMassText),
      mediumId: this.currentMedium().id
    };
  }

  private clearResult(): void {
    this.errors = [];
    this.hasResult = false;
  }

  private renderResult(nextResult: CalcResult<ConcentrationConverterInput, ConcentrationConverterOutput>, addHistory: boolean): void {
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
    if (addHistory) {
      appStateStore.addHistory(this.toHistoryRecord(nextResult, `${formatted.primary.value} ${formatted.primary.unit}`));
      this.onStateChange();
    }
  }

  private swapUnits(): void {
    const input = this.inputFromState();
    const validation = validate(input);
    if (!validation.valid) {
      const oldFrom = this.fromUnitIndex;
      this.fromUnitIndex = this.toUnitIndex;
      this.toUnitIndex = oldFrom;
      this.errors = validation.errors;
      this.hasResult = false;
      return;
    }
    const swapped = swapInput(input);
    this.fromUnitIndex = this.units().findIndex((item: ConcentrationUnitDefinition) => item.symbol === swapped.fromUnit);
    this.toUnitIndex = this.units().findIndex((item: ConcentrationUnitDefinition) => item.symbol === swapped.toUnit);
    this.valueText = formatValue(swapped.value, 6);
    this.errors = [];
    this.renderResult(calculate(swapped), false);
  }

  private recalculate(): void {
    const input = this.inputFromState();
    const validation = validate(input);
    this.errors = validation.errors;
    if (!validation.valid) {
      this.hasResult = false;
      return;
    }

    this.renderResult(calculate(input), true);
  }

  private toHistoryRecord(result: CalcResult<ConcentrationConverterInput, ConcentrationConverterOutput>, formattedValue: string): HistoryRecord {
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
              appStateStore.toggleFavorite('concentration-converter');
              this.favorited = appStateStore.isFavorite('concentration-converter');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('溶液浓度换算')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text('在质量分数、摩尔浓度、g/L、ppm、体积分数和波美度之间做工程换算。')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        Column({ space: AppSpacing.md }) {
          Text('介质参数')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          Select(this.mediaSelectOptions())
            .selected(this.mediumIndex)
            .value(this.currentMedium().name)
            .fontColor(AppColors.textPrimary)
            .selectedOptionFontColor(AppColors.textPrimary)
            .optionFontColor(AppColors.textPrimary)
            .selectedOptionBgColor(AppColors.accentSurface)
            .optionBgColor(AppColors.surface)
            .menuBackgroundColor(AppColors.surface)
            .arrowModifier(getSelectArrowModifier())
            .onSelect((index: number) => this.applyMedium(index))

          this.numberInput('密度', this.densityText, 'kg/m3', 'density', (value: string) => {
          this.densityText = value;
            this.clearResult();
          })
          this.numberInput('摩尔质量', this.molarMassText, 'g/mol', 'molarMass', (value: string) => {
          this.molarMassText = value;
            this.clearResult();
          })
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Column({ space: AppSpacing.md }) {
          Text('换算')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          this.numberInput('浓度值', this.valueText, this.currentFromUnit().symbol, 'value', (value: string) => {
            this.valueText = value;
            this.clearResult();
          })

          Row({ space: AppSpacing.sm }) {
            Select(this.unitSelectOptions())
              .selected(this.fromUnitIndex)
              .value(`${this.currentFromUnit().symbol} ${this.currentFromUnit().name}`)
              .layoutWeight(1)
              .fontColor(AppColors.textPrimary)
              .selectedOptionFontColor(AppColors.textPrimary)
              .optionFontColor(AppColors.textPrimary)
              .selectedOptionBgColor(AppColors.accentSurface)
              .optionBgColor(AppColors.surface)
              .menuBackgroundColor(AppColors.surface)
              .arrowModifier(getSelectArrowModifier())
              .onSelect((index: number) => {
                this.fromUnitIndex = index;
                this.clearResult();
              })
            Button('互换')
              .height(36)
              .width(72)
              .backgroundColor(AppColors.background)
              .fontColor(AppColors.textPrimary)
              .onClick(() => {
                this.swapUnits();
              })
            Select(this.unitSelectOptions())
              .selected(this.toUnitIndex)
              .value(`${this.currentToUnit().symbol} ${this.currentToUnit().name}`)
              .layoutWeight(1)
              .fontColor(AppColors.textPrimary)
              .selectedOptionFontColor(AppColors.textPrimary)
              .optionFontColor(AppColors.textPrimary)
              .selectedOptionBgColor(AppColors.accentSurface)
              .optionBgColor(AppColors.surface)
              .menuBackgroundColor(AppColors.surface)
              .arrowModifier(getSelectArrowModifier())
              .onSelect((index: number) => {
                this.toUnitIndex = index;
                this.clearResult();
              })
          }
          .width('100%')
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Column({ space: AppSpacing.md }) {
          Text('常用浓度')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)
          Select(this.commonSelectOptions())
            .selected(this.commonIndex)
            .value(`${this.commons()[this.commonIndex].name} ${this.commons()[this.commonIndex].wtPct} wt%`)
            .fontColor(AppColors.textPrimary)
            .selectedOptionFontColor(AppColors.textPrimary)
            .optionFontColor(AppColors.textPrimary)
            .selectedOptionBgColor(AppColors.accentSurface)
            .optionBgColor(AppColors.surface)
            .menuBackgroundColor(AppColors.surface)
            .arrowModifier(getSelectArrowModifier())
            .onSelect((index: number) => this.commonIndex = index)
          Button('填充常用浓度')
            .width('100%')
            .height(38)
            .backgroundColor(AppColors.background)
            .fontColor(AppColors.textPrimary)
            .onClick(() => this.applyCommon(this.commonIndex))
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Button('计算浓度换算')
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
        .width(74)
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
