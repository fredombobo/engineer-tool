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
} from '../../domain/tools/npsh_margin/NpshMargin';
import { NpshMarginInput, NpshMarginOutput } from '../../domain/tools/npsh_margin/NpshMarginTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing } from '../theme/Tokens';

@Component
export struct NpshMarginPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State npshaText: string = `${defaultInput().npsha}`;
  @State npshrText: string = `${defaultInput().npshr}`;
  @State speedText: string = `${defaultInput().speed}`;
  @State flowText: string = `${defaultInput().flow}`;
  @State doubleSuction: boolean = defaultInput().doubleSuction;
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
  @State favorited: boolean = appStateStore.isFavorite('npsh-margin');

  private clearResult(): void {
    this.errors = [];
    this.hasResult = false;
  }

  private inputFromState(): NpshMarginInput {
    return {
      npsha: Number(this.npshaText),
      npshr: Number(this.npshrText),
      speed: Number(this.speedText),
      flow: Number(this.flowText),
      doubleSuction: this.doubleSuction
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

  private toHistoryRecord(result: CalcResult<NpshMarginInput, NpshMarginOutput>, formattedValue: string): HistoryRecord {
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
              appStateStore.toggleFavorite('npsh-margin');
              this.favorited = appStateStore.isFavorite('npsh-margin');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('汽蚀余量校核')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text('按 NPSHa、NPSHr、转速和流量校核余量百分比与汽蚀比转速。')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        Column({ space: AppSpacing.md }) {
          Text('NPSH 参数')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          this.numberInput('NPSHa', this.npshaText, 'm', 'npsha', (value: string) => { this.npshaText = value; this.clearResult(); })
          this.numberInput('NPSHr', this.npshrText, 'm', 'npshr', (value: string) => { this.npshrText = value; this.clearResult(); })
          this.numberInput('转速 N', this.speedText, 'rpm', 'speed', (value: string) => { this.speedText = value; this.clearResult(); })
          this.numberInput('流量 Q', this.flowText, 'm³/s', 'flow', (value: string) => { this.flowText = value; this.clearResult(); })
          Text('NPSHa 与 NPSHr 必须对应同一流量、转速、叶轮和介质工况。')
            .fontSize(12)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Column({ space: AppSpacing.md }) {
          Text('吸入形式')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          Row({ space: AppSpacing.sm }) {
            Text('双吸泵')
              .fontSize(14)
              .fontColor(AppColors.textPrimary)
              .width(88)
            Button(this.doubleSuction ? '是' : '否')
              .height(38)
              .layoutWeight(1)
              .backgroundColor(this.doubleSuction ? AppColors.brand : AppColors.background)
              .fontColor(this.doubleSuction ? '#FFFFFF' : AppColors.textPrimary)
              .onClick(() => {
                this.doubleSuction = !this.doubleSuction;
                this.clearResult();
              })
            Text(this.doubleSuction ? 'Qeff=Q/2' : 'Qeff=Q')
              .fontSize(13)
              .fontColor(AppColors.textSecondary)
              .width(76)
          }
          .width('100%')
          Text('双吸仅将单侧流量 Q/2 用于吸入比转速筛查，不改变 NPSH 余量。')
            .fontSize(12)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Button('校核 NPSH 余量')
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
        .width(88)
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
