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
  mediaOptions,
  propertyOptions,
  validate
} from '../../domain/tools/media_property_query/MediaPropertyQuery';
import {
  MediaId,
  MediaOption,
  MediaPropertyDefinition,
  MediaPropertyInput,
  MediaPropertyOutput
} from '../../domain/tools/media_property_query/MediaPropertyTypes';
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
export struct MediaPropertyPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State mediaIndex: number = 0;
  @State propertyIndex: number = 0;
  @State temperatureText: string = `${defaultInput().temperature}`;
  @State concentrationText: string = '';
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
  @State favorited: boolean = appStateStore.isFavorite('media-property-query');

  private mediaList(): MediaOption[] {
    return mediaOptions();
  }

  private currentMedia(): MediaOption {
    const media = this.mediaList()[this.mediaIndex];
    return media ? media : this.mediaList()[0];
  }

  private propertyList(): MediaPropertyDefinition[] {
    return propertyOptions(this.currentMedia().id);
  }

  private currentProperty(): MediaPropertyDefinition {
    const item = this.propertyList()[this.propertyIndex];
    return item ? item : this.propertyList()[0];
  }

  private mediaSelectOptions(): SelectOption[] {
    const options: SelectOption[] = [];
    this.mediaList().forEach((item: MediaOption) => {
      const option: SelectOption = {
        value: `${item.name} (${item.formula})`,
        icon: ''
      };
      options.push(option);
    });
    return options;
  }

  private propertySelectOptions(): SelectOption[] {
    const options: SelectOption[] = [];
    this.propertyList().forEach((item: MediaPropertyDefinition) => {
      const option: SelectOption = {
        value: `${item.name} (${item.unit})`,
        icon: ''
      };
      options.push(option);
    });
    return options;
  }

  private inputFromState(): MediaPropertyInput {
    const media = this.currentMedia();
    const property = this.currentProperty();
    const input: MediaPropertyInput = {
      mediaId: media.id,
      temperature: Number(this.temperatureText),
      property: property.key
    };
    if (media.needsConcentration) {
      input.concentration = Number(this.concentrationText);
    }
    return input;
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

    let nextResult: CalcResult<MediaPropertyInput, MediaPropertyOutput>;
    try {
      nextResult = calculate(input);
    } catch (error) {
      this.errors = [{
        field: 'calculation',
        code: 'CALCULATION_FAILED',
        message: error instanceof Error ? error.message : '物性计算失败，请检查输入和数据范围'
      }];
      this.hasResult = false;
      return;
    }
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

  private toHistoryRecord(result: CalcResult<MediaPropertyInput, MediaPropertyOutput>, formattedValue: string): HistoryRecord {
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
              appStateStore.toggleFavorite('media-property-query');
              this.favorited = appStateStore.isFavorite('media-property-query');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('介质物性查询')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text('按温度或温度-浓度插值查询密度、黏度、比热、导热率及饱和蒸汽关键参数。')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        Column({ space: AppSpacing.md }) {
          Text('介质')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          Select(this.mediaSelectOptions())
            .selected(this.mediaIndex)
            .value(`${this.currentMedia().name} (${this.currentMedia().formula})`)
            .fontColor(AppColors.textPrimary)
            .selectedOptionFontColor(AppColors.textPrimary)
            .optionFontColor(AppColors.textPrimary)
            .selectedOptionBgColor(AppColors.accentSurface)
            .optionBgColor(AppColors.surface)
            .menuBackgroundColor(AppColors.surface)
            .arrowModifier(getSelectArrowModifier())
            .onSelect((index: number) => {
              this.mediaIndex = index;
              this.propertyIndex = 0;
              this.concentrationText = '';
              this.clearResult();
            })

          Text(this.currentMedia().needsConcentration ? `需要浓度，单位 ${this.currentMedia().concentrationUnit}` : '该介质不需要浓度输入')
            .fontSize(12)
            .fontColor(AppColors.textSecondary)
            .width('100%')
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Column({ space: AppSpacing.md }) {
          Text('查询条件')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          this.numberInput('温度', this.temperatureText, 'degC', 'temperature', (value: string) => {
            this.temperatureText = value;
            this.clearResult();
          })

          if (this.currentMedia().needsConcentration) {
            this.numberInput('浓度', this.concentrationText, this.currentMedia().concentrationUnit, 'concentration', (value: string) => {
              this.concentrationText = value;
              this.clearResult();
            })
          }

          Text('物性字段')
            .fontSize(14)
            .fontColor(AppColors.textPrimary)
            .width('100%')
          Select(this.propertySelectOptions())
            .selected(this.propertyIndex)
            .value(`${this.currentProperty().name} (${this.currentProperty().unit})`)
            .fontColor(AppColors.textPrimary)
            .selectedOptionFontColor(AppColors.textPrimary)
            .optionFontColor(AppColors.textPrimary)
            .selectedOptionBgColor(AppColors.accentSurface)
            .optionBgColor(AppColors.surface)
            .menuBackgroundColor(AppColors.surface)
            .arrowModifier(getSelectArrowModifier())
            .onSelect((index: number) => {
              this.propertyIndex = index;
              this.clearResult();
            })
          if (this.firstErrorFor('property').length > 0) {
            Text(this.firstErrorFor('property'))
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

        Button('查询物性')
          .width('100%')
          .height(44)
          .backgroundColor(AppColors.brand)
          .fontColor('#FFFFFF')
          .border({ width: 1, color: AppColors.brand })
          .borderRadius(6)
          
          .onClick(() => this.recalculate())

        if (this.firstErrorFor('calculation').length > 0) {
          Text(this.firstErrorFor('calculation'))
            .fontSize(12)
            .fontColor(AppColors.danger)
            .width('100%')
        }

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
        .width(72)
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
        .width(70)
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
