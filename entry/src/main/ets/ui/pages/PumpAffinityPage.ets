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
  targetModeLabel,
  targetModeUnit,
  validate
} from '../../domain/tools/pump_affinity/PumpAffinity';
import { PumpAffinityInput, PumpAffinityOutput, PumpAffinityTargetMode } from '../../domain/tools/pump_affinity/PumpAffinityTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { selectOption } from '../components/SelectOptions';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing, getSelectArrowModifier } from '../theme/Tokens';

@Component
export struct PumpAffinityPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State flowText: string = `${defaultInput().flow1}`;
  @State headText: string = `${defaultInput().head1}`;
  @State powerText: string = `${defaultInput().power1}`;
  @State speed1Text: string = `${defaultInput().speed1}`;
  @State targetModeIndex: number = 0;
  @State targetValueText: string = `${defaultInput().targetValue}`;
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
  @State favorited: boolean = appStateStore.isFavorite('pump-affinity');

  private targetModes(): PumpAffinityTargetMode[] {
    return ['speed', 'flow', 'head', 'power'];
  }

  private targetModeNames(): string[] {
    return ['目标转速', '目标流量', '目标扬程', '目标泵轴功率'];
  }

  private currentTargetMode(): PumpAffinityTargetMode {
    const mode = this.targetModes()[this.targetModeIndex];
    return mode ? mode : 'speed';
  }

  private defaultTargetValue(mode: PumpAffinityTargetMode): number {
    if (mode === 'speed') return 1480;
    if (mode === 'flow') return 50;
    if (mode === 'head') return 12.5;
    return 2.75;
  }

  private clearResult(): void {
    this.errors = [];
    this.hasResult = false;
  }

  private inputFromState(): PumpAffinityInput {
    return {
      flow1: Number(this.flowText),
      head1: Number(this.headText),
      power1: Number(this.powerText),
      speed1: Number(this.speed1Text),
      targetMode: this.currentTargetMode(),
      targetValue: Number(this.targetValueText)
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

  private toHistoryRecord(result: CalcResult<PumpAffinityInput, PumpAffinityOutput>, formattedValue: string): HistoryRecord {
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
              appStateStore.toggleFavorite('pump-affinity');
              this.favorited = appStateStore.isFavorite('pump-affinity');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('泵相似定律')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text('按 Q∝N、H∝N²、P∝N³ 快速估算变速后的泵工况。')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        Column({ space: AppSpacing.md }) {
          Text('原始工况')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          this.numberInput('流量 Q1', this.flowText, 'm³/h', 'flow1', (value: string) => { this.flowText = value; this.clearResult(); })
          this.numberInput('扬程 H1', this.headText, 'm', 'head1', (value: string) => { this.headText = value; this.clearResult(); })
          this.numberInput('泵轴功率 P1', this.powerText, 'kW', 'power1', (value: string) => { this.powerText = value; this.clearResult(); })
          this.numberInput('转速 N1', this.speed1Text, 'rpm', 'speed1', (value: string) => { this.speed1Text = value; this.clearResult(); })
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Column({ space: AppSpacing.md }) {
          Text('目标反算')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          Select(this.targetModeNames().map((name: string) => selectOption(name)))
            .selected(this.targetModeIndex)
            .value(this.targetModeNames()[this.targetModeIndex])
            .fontColor(AppColors.textPrimary)
            .selectedOptionFontColor(AppColors.textPrimary)
            .optionFontColor(AppColors.textPrimary)
            .selectedOptionBgColor(AppColors.accentSurface)
            .optionBgColor(AppColors.surface)
            .menuBackgroundColor(AppColors.surface)
            .arrowModifier(getSelectArrowModifier())
            .onSelect((index: number) => {
              const mode = this.targetModes()[index];
              if (mode) {
                this.targetModeIndex = index;
                this.targetValueText = `${this.defaultTargetValue(mode)}`;
                this.clearResult();
              }
            })

          this.numberInput(targetModeLabel(this.currentTargetMode()), this.targetValueText, targetModeUnit(this.currentTargetMode()), 'targetValue', (value: string) => { this.targetValueText = value; this.clearResult(); })
          Text('反算得到的是相似工况；实际运行点还需与系统曲线求交点。')
            .fontSize(12)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Button('计算相似工况')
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

  @Builder
  private numberInput(label: string, valueText: string, unit: string, field: string, onChange: (value: string) => void) {
    Row({ space: AppSpacing.sm }) {
      Text(label)
        .fontSize(14)
        .fontColor(AppColors.textPrimary)
        .width(82)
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
        .width(58)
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
