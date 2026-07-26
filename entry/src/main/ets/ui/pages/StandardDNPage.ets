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
  getMediaOptions,
  getScheduleOptions,
  getStandardOptions,
  validate
} from '../../domain/tools/standard_dn/StandardDN';
import { PipeStandardData, PipeStandardId } from '../../domain/tools/standard_dn/StandardPipeData';
import { StandardDNInput, StandardDNOutput } from '../../domain/tools/standard_dn/StandardDNTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { selectOption } from '../components/SelectOptions';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing, getSelectArrowModifier } from '../theme/Tokens';

@Component
export struct StandardDNPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State standard: PipeStandardId = defaultInput().standard;
  @State scheduleIndex: number = 0;
  @State mediaIndex: number = 0;
  @State calculatedIdText: string = `${defaultInput().calculatedId}`;
  @State flowText: string = `${defaultInput().flow}`;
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
  @State favorited: boolean = appStateStore.isFavorite('standard-dn-recommend');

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

  private scheduleLabel(schedule: string): string {
    return schedule === 'ALL' ? '全部壁厚系列' : schedule;
  }

  private scheduleValue(): string {
    const options = this.scheduleOptions();
    return options[this.scheduleIndex] || 'ALL';
  }

  private mediaOptions(): string[] {
    return getMediaOptions();
  }

  private inputFromState(): StandardDNInput {
    return {
      calculatedId: Number(this.calculatedIdText),
      flow: this.optionalNumber(this.flowText),
      mediaType: this.mediaOptions()[this.mediaIndex],
      standard: this.standard,
      schedule: this.scheduleValue()
    };
  }

  private optionalNumber(text: string): number | undefined {
    const normalized = text.trim();
    return normalized.length > 0 ? Number(normalized) : undefined;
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

  private toHistoryRecord(result: CalcResult<StandardDNInput, StandardDNOutput>, formattedValue: string): HistoryRecord {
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
              appStateStore.toggleFavorite('standard-dn-recommend');
              this.favorited = appStateStore.isFavorite('standard-dn-recommend');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('标准管径推荐')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text('按计算内径匹配 GB/HG/ASME 标准管径，并用设计流量校核实际流速。')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        Column({ space: AppSpacing.md }) {
          Text('标准与壁厚')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)
          Select(this.standardOptions().map((item: PipeStandardData) => selectOption(item.label)))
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
                this.scheduleIndex = 0;
                this.errors = [];
                this.hasResult = false;
              }
            })
          Select(this.scheduleOptions().map((item: string) => selectOption(this.scheduleLabel(item))))
            .selected(this.scheduleIndex)
            .value(this.scheduleLabel(this.scheduleValue()))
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
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Column({ space: AppSpacing.md }) {
          Text('计算参数')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          Row({ space: AppSpacing.sm }) {
            Text('计算内径')
              .fontSize(14)
              .fontColor(AppColors.textPrimary)
              .width(78)
            TextInput({ text: this.calculatedIdText, placeholder: 'mm' })
              .type(InputType.NUMBER_DECIMAL)
              .height(40)
              .layoutWeight(1)
              .fontColor(AppColors.textPrimary)
              .placeholderColor(AppColors.textTertiary)
              .onChange((value: string) => {
                this.calculatedIdText = value;
                this.clearResult();
              })
            Text('mm')
              .fontSize(13)
              .fontColor(AppColors.textSecondary)
              .width(48)
          }
          .width('100%')
          if (this.firstErrorFor('calculatedId').length > 0) {
            Text(this.firstErrorFor('calculatedId'))
              .fontSize(12)
              .fontColor(AppColors.danger)
              .width('100%')
          }

          Row({ space: AppSpacing.sm }) {
            Text('设计流量')
              .fontSize(14)
              .fontColor(AppColors.textPrimary)
              .width(78)
            TextInput({ text: this.flowText, placeholder: '可选' })
              .type(InputType.NUMBER_DECIMAL)
              .height(40)
              .layoutWeight(1)
              .fontColor(AppColors.textPrimary)
              .placeholderColor(AppColors.textTertiary)
              .onChange((value: string) => {
                this.flowText = value;
                this.clearResult();
              })
            Text('m³/h')
              .fontSize(13)
              .fontColor(AppColors.textSecondary)
              .width(48)
          }
          .width('100%')
          if (this.firstErrorFor('flow').length > 0) {
            Text(this.firstErrorFor('flow'))
              .fontSize(12)
              .fontColor(AppColors.danger)
              .width('100%')
          }

          Text('流速校核介质')
            .fontSize(14)
            .fontColor(AppColors.textPrimary)
            .width('100%')
          Select(this.mediaOptions().map((item: string) => selectOption(item)))
            .selected(this.mediaIndex)
            .value(this.mediaOptions()[this.mediaIndex])
            .fontColor(AppColors.textPrimary)
            .selectedOptionFontColor(AppColors.textPrimary)
            .optionFontColor(AppColors.textPrimary)
            .selectedOptionBgColor(AppColors.accentSurface)
            .optionBgColor(AppColors.surface)
            .menuBackgroundColor(AppColors.surface)
            .arrowModifier(getSelectArrowModifier())
            .onSelect((index: number) => {
              this.mediaIndex = index;
              this.clearResult();
            })
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Button('查找标准管径')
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
}
