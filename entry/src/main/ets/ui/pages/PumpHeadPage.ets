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
} from '../../domain/tools/pump_head/PumpHead';
import { PumpHeadInput, PumpHeadOutput } from '../../domain/tools/pump_head/PumpHeadTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing } from '../theme/Tokens';

@Component
export struct PumpHeadPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State elevationText: string = `${defaultInput().elevationDiff}`;
  @State pressureText: string = `${defaultInput().pressureDiff}`;
  @State densityText: string = `${defaultInput().density}`;
  @State frictionLossText: string = `${defaultInput().frictionLoss}`;
  @State localLossText: string = `${defaultInput().localLoss}`;
  @State inletVelocityText: string = `${defaultInput().inletVelocity}`;
  @State outletVelocityText: string = `${defaultInput().outletVelocity}`;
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
  @State favorited: boolean = appStateStore.isFavorite('pump-head');

  private inputFromState(): PumpHeadInput {
    return {
      elevationDiff: Number(this.elevationText),
      pressureDiff: Number(this.pressureText),
      density: Number(this.densityText),
      frictionLoss: Number(this.frictionLossText),
      localLoss: Number(this.localLossText),
      inletVelocity: Number(this.inletVelocityText),
      outletVelocity: Number(this.outletVelocityText)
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

  private toHistoryRecord(result: CalcResult<PumpHeadInput, PumpHeadOutput>, formattedValue: string): HistoryRecord {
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
              appStateStore.toggleFavorite('pump-head');
              this.favorited = appStateStore.isFavorite('pump-head');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('泵扬程计算')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text('按完整 Bernoulli 能量差汇总静扬程、压差水头、损失水头和入口/出口速度水头差。')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        Column({ space: AppSpacing.md }) {
          Text('静扬程与压差')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          this.numberInput('位差 z2-z1', this.elevationText, 'm', 'elevationDiff', (value: string) => { this.elevationText = value; this.clearResult(); })
          this.numberInput('压差 P2-P1', this.pressureText, 'kPa', 'pressureDiff', (value: string) => { this.pressureText = value; this.clearResult(); })
          this.numberInput('密度 ρ', this.densityText, 'kg/m³', 'density', (value: string) => { this.densityText = value; this.clearResult(); })
          Text('入口与出口压力必须使用同一表压或绝压基准。')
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
          Text('损失与速度水头')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          this.numberInput('沿程损失 hf', this.frictionLossText, 'm', 'frictionLoss', (value: string) => { this.frictionLossText = value; this.clearResult(); })
          this.numberInput('局部损失 hm', this.localLossText, 'm', 'localLoss', (value: string) => { this.localLossText = value; this.clearResult(); })
          this.numberInput('入口流速 v1', this.inletVelocityText, 'm/s', 'inletVelocity', (value: string) => { this.inletVelocityText = value; this.clearResult(); })
          this.numberInput('出口流速 v2', this.outletVelocityText, 'm/s', 'outletVelocity', (value: string) => { this.outletVelocityText = value; this.clearResult(); })
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Button('计算扬程')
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
