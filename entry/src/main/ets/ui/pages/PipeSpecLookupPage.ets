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
  getAvailableDNs,
  getAvailableNPSs,
  getScheduleOptions,
  getStandardOptions,
  scheduleLabel,
  searchValueLabel,
  validate
} from '../../domain/tools/pipe_spec_lookup/PipeSpecLookup';
import {
  PipeSpecLookupInput,
  PipeSpecLookupOutput,
  PipeSpecSearchType
} from '../../domain/tools/pipe_spec_lookup/PipeSpecLookupTypes';
import { PipeStandardData, PipeStandardId } from '../../domain/tools/standard_dn/StandardPipeData';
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
export struct PipeSpecLookupPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State standard: PipeStandardId = defaultInput().standard;
  @State searchType: PipeSpecSearchType = defaultInput().searchType;
  @State valueIndex: number = 5;
  @State scheduleIndex: number = 0;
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
  @State favorited: boolean = appStateStore.isFavorite('pipe-spec-lookup');

  private standardOptions(): PipeStandardData[] {
    return getStandardOptions();
  }

  private standardIndex(): number {
    const index = this.standardOptions().findIndex((item: PipeStandardData) => item.id === this.standard);
    return index >= 0 ? index : 0;
  }

  private scheduleOptions(): string[] {
    return getScheduleOptions(this.standard);
  }

  private scheduleValue(): string {
    const options = this.scheduleOptions();
    return options[this.scheduleIndex] || 'ALL';
  }

  private standardSelectOptions(): SelectOption[] {
    const options: SelectOption[] = [];
    this.standardOptions().forEach((item: PipeStandardData) => {
      const option: SelectOption = {
        value: item.label,
        icon: ''
      };
      options.push(option);
    });
    return options;
  }

  private searchValueSelectOptions(): SelectOption[] {
    const options: SelectOption[] = [];
    this.searchValues().forEach((item: string) => {
      const option: SelectOption = {
        value: searchValueLabel(this.searchType, item),
        icon: ''
      };
      options.push(option);
    });
    return options;
  }

  private scheduleSelectOptions(): SelectOption[] {
    const options: SelectOption[] = [];
    this.scheduleOptions().forEach((item: string) => {
      const option: SelectOption = {
        value: scheduleLabel(item),
        icon: ''
      };
      options.push(option);
    });
    return options;
  }

  private searchValues(): string[] {
    if (this.searchType === 'dn') {
      return getAvailableDNs(this.standard);
    }
    return getAvailableNPSs(this.standard);
  }

  private currentSearchValue(): string {
    const values = this.searchValues();
    return values[this.valueIndex] || values[0] || defaultInput().searchValue;
  }

  private resetSelection(): void {
    this.valueIndex = 0;
    this.scheduleIndex = 0;
    this.errors = [];
    this.hasResult = false;
  }

  private inputFromState(): PipeSpecLookupInput {
    return {
      standard: this.standard,
      searchType: this.searchType,
      searchValue: this.currentSearchValue(),
      schedule: this.scheduleValue()
    };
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

  private toHistoryRecord(result: CalcResult<PipeSpecLookupInput, PipeSpecLookupOutput>, formattedValue: string): HistoryRecord {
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
              appStateStore.toggleFavorite('pipe-spec-lookup');
              this.favorited = appStateStore.isFavorite('pipe-spec-lookup');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('管道规格速查')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text('按 GB/HG/ASME 标准，用 DN 或 NPS 快速查询外径、壁厚和内径。')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        Column({ space: AppSpacing.md }) {
          Text('标准与查询方式')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          Select(this.standardSelectOptions())
            .selected(this.standardIndex())
            .value(this.standardOptions()[this.standardIndex()].label)
            .fontColor(AppColors.textPrimary)
            .selectedOptionFontColor(AppColors.textPrimary)
            .optionFontColor(AppColors.textPrimary)
            .selectedOptionBgColor(AppColors.accentSurface)
            .optionBgColor(AppColors.surface)
            .menuBackgroundColor(AppColors.surface)
            .arrowModifier(getSelectArrowModifier())
            .onSelect((index: number) => {
              const selected = this.standardOptions()[index];
              if (selected) {
                this.standard = selected.id;
                this.resetSelection();
              }
            })

          Row({ space: AppSpacing.sm }) {
            this.toggleButton('DN', this.searchType === 'dn', () => {
              this.searchType = 'dn';
              this.resetSelection();
            })
            this.toggleButton('NPS', this.searchType === 'nps', () => {
              this.searchType = 'nps';
              this.resetSelection();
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
          Text('查询条件')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          Select(this.searchValueSelectOptions())
            .selected(this.valueIndex)
            .value(searchValueLabel(this.searchType, this.currentSearchValue()))
            .fontColor(AppColors.textPrimary)
            .selectedOptionFontColor(AppColors.textPrimary)
            .optionFontColor(AppColors.textPrimary)
            .selectedOptionBgColor(AppColors.accentSurface)
            .optionBgColor(AppColors.surface)
            .menuBackgroundColor(AppColors.surface)
            .arrowModifier(getSelectArrowModifier())
            .onSelect((index: number) => {
              this.valueIndex = index;
              this.errors = [];
              this.hasResult = false;
            })
          if (this.firstErrorFor('searchValue').length > 0) {
            Text(this.firstErrorFor('searchValue'))
              .fontSize(12)
              .fontColor(AppColors.danger)
              .width('100%')
          }

          Select(this.scheduleSelectOptions())
            .selected(this.scheduleIndex)
            .value(scheduleLabel(this.scheduleValue()))
            .fontColor(AppColors.textPrimary)
            .selectedOptionFontColor(AppColors.textPrimary)
            .optionFontColor(AppColors.textPrimary)
            .selectedOptionBgColor(AppColors.accentSurface)
            .optionBgColor(AppColors.surface)
            .menuBackgroundColor(AppColors.surface)
            .arrowModifier(getSelectArrowModifier())
            .onSelect((index: number) => {
              this.scheduleIndex = index;
              this.errors = [];
              this.hasResult = false;
            })
          if (this.firstErrorFor('schedule').length > 0) {
            Text(this.firstErrorFor('schedule'))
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

        Button('查询管道规格')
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
  private toggleButton(label: string, active: boolean, onClick: () => void) {
    Button(label)
      .height(36)
      .layoutWeight(1)
      .backgroundColor(active ? AppColors.brand : AppColors.background)
      .fontColor(active ? '#FFFFFF' : AppColors.textPrimary)
      .onClick(onClick)
  }
}
