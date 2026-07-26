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
  validate
} from '../../domain/tools/head_pressure/HeadPressure';
import { HeadPressureInput, HeadPressureMode, HeadPressureOutput } from '../../domain/tools/head_pressure/HeadPressureTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { selectOption } from '../components/SelectOptions';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing, getSelectArrowModifier } from '../theme/Tokens';

@Component
export struct HeadPressurePage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State mode: HeadPressureMode = defaultInput().mode;
  @State valueText: string = `${defaultInput().value}`;
  @State densityText: string = `${defaultInput().density}`;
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
  @State favorited: boolean = appStateStore.isFavorite('head-pressure');

  private modeOptions(): string[] {
    return ['扬程 -> 压力', '压力 -> 扬程'];
  }

  private selectedModeIndex(): number {
    return this.mode === 'pressure_to_head' ? 1 : 0;
  }

  private modeFromIndex(index: number): HeadPressureMode {
    return index === 1 ? 'pressure_to_head' : 'head_to_pressure';
  }

  private valueLabel(): string {
    return this.mode === 'head_to_pressure' ? '扬程' : '压力';
  }

  private valueUnit(): string {
    return this.mode === 'head_to_pressure' ? 'm' : 'kPa';
  }

  private inputFromState(): HeadPressureInput {
    return {
      mode: this.mode,
      value: Number(this.valueText),
      density: Number(this.densityText)
    };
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

  private toHistoryRecord(result: CalcResult<HeadPressureInput, HeadPressureOutput>, formattedValue: string): HistoryRecord {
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
              appStateStore.toggleFavorite('head-pressure');
              this.favorited = appStateStore.isFavorite('head-pressure');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('扬程压力换算')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text('按 P = ρgH 进行扬程与压力双向换算。')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        Column({ space: AppSpacing.md }) {
          Text('换算模式')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)
          Select(this.modeOptions().map((label: string) => selectOption(label)))
            .selected(this.selectedModeIndex())
            .value(this.modeOptions()[this.selectedModeIndex()])
            .fontColor(AppColors.textPrimary)
            .selectedOptionFontColor(AppColors.textPrimary)
            .optionFontColor(AppColors.textPrimary)
            .selectedOptionBgColor(AppColors.accentSurface)
            .optionBgColor(AppColors.surface)
            .menuBackgroundColor(AppColors.surface)
            .arrowModifier(getSelectArrowModifier())
            .onSelect((index: number) => {
              this.mode = this.modeFromIndex(index);
              this.clearResult();
            })
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Column({ space: AppSpacing.md }) {
          Text('输入参数')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          Row({ space: AppSpacing.sm }) {
            Text(this.valueLabel())
              .fontSize(14)
              .fontColor(AppColors.textPrimary)
              .width(72)
            TextInput({ text: this.valueText, placeholder: this.valueUnit() })
              .type(InputType.NUMBER_DECIMAL)
              .height(40)
              .layoutWeight(1)
              .fontColor(AppColors.textPrimary)
              .placeholderColor(AppColors.textTertiary)
              .onChange((value: string) => {
                this.valueText = value;
                this.clearResult();
              })
            Text(this.valueUnit())
              .fontSize(13)
              .fontColor(AppColors.textSecondary)
              .width(58)
          }
          .width('100%')
          if (this.firstErrorFor('value').length > 0) {
            Text(this.firstErrorFor('value'))
              .fontSize(12)
              .fontColor(AppColors.danger)
              .width('100%')
          }

          Row({ space: AppSpacing.sm }) {
            Text('密度')
              .fontSize(14)
              .fontColor(AppColors.textPrimary)
              .width(72)
            TextInput({ text: this.densityText, placeholder: 'kg/m³' })
              .type(InputType.NUMBER_DECIMAL)
              .height(40)
              .layoutWeight(1)
              .fontColor(AppColors.textPrimary)
              .placeholderColor(AppColors.textTertiary)
              .onChange((value: string) => {
                this.densityText = value;
                this.clearResult();
              })
            Text('kg/m³')
              .fontSize(13)
              .fontColor(AppColors.textSecondary)
              .width(58)
          }
          .width('100%')
          if (this.firstErrorFor('density').length > 0) {
            Text(this.firstErrorFor('density'))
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

        Button('换算')
          .width('100%')
          .height(44)
          .backgroundColor(AppColors.brand)
          .fontColor('#FFFFFF')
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
