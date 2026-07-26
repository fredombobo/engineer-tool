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
} from '../../domain/tools/pipe_diameter/PipeDiameter';
import { PipeDiameterInput, PipeDiameterMode, PipeDiameterOutput } from '../../domain/tools/pipe_diameter/PipeDiameterTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { selectOption } from '../components/SelectOptions';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing, getSelectArrowModifier } from '../theme/Tokens';

@Component
export struct PipeDiameterPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State mode: PipeDiameterMode = defaultInput().mode;
  @State flowText: string = '10';
  @State diameterText: string = '100';
  @State velocityText: string = '1.5';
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
  @State favorited: boolean = appStateStore.isFavorite('pipe-diameter-calculation');

  private modeOptions(): string[] {
    return ['流量+流速 -> 管径', '管径+流速 -> 流量', '流量+管径 -> 流速'];
  }

  private selectedModeIndex(): number {
    if (this.mode === 'flow') {
      return 1;
    }
    if (this.mode === 'velocity') {
      return 2;
    }
    return 0;
  }

  private modeFromIndex(index: number): PipeDiameterMode {
    if (index === 1) {
      return 'flow';
    }
    if (index === 2) {
      return 'velocity';
    }
    return 'diameter';
  }

  private inputFromState(): PipeDiameterInput {
    if (this.mode === 'diameter') {
      return {
        mode: this.mode,
        flow: Number(this.flowText) / 3600,
        velocity: Number(this.velocityText)
      };
    }
    if (this.mode === 'flow') {
      return {
        mode: this.mode,
        diameter: Number(this.diameterText) / 1000,
        velocity: Number(this.velocityText)
      };
    }
    return {
      mode: this.mode,
      flow: Number(this.flowText) / 3600,
      diameter: Number(this.diameterText) / 1000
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

  private toHistoryRecord(result: CalcResult<PipeDiameterInput, PipeDiameterOutput>, formattedValue: string): HistoryRecord {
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
              appStateStore.toggleFavorite('pipe-diameter-calculation');
              this.favorited = appStateStore.isFavorite('pipe-diameter-calculation');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('管径计算')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text('流量、流速、管径三向反算，公式 Q = vA = πD²v/4。')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        Column({ space: AppSpacing.md }) {
          Text('计算模式')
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
          Text('输入参数')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          if (this.mode !== 'flow') {
            Row({ space: AppSpacing.sm }) {
              Text('流量')
                .fontSize(14)
                .fontColor(AppColors.textPrimary)
                .width(66)
              TextInput({ text: this.flowText, placeholder: 'm³/h' })
                .type(InputType.NUMBER_DECIMAL)
                .height(40)
                .layoutWeight(1)
                .fontColor(AppColors.textPrimary)
                .placeholderColor(AppColors.textTertiary)
                .onChange((value: string) => {
                  this.flowText = value;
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
          }

          if (this.mode !== 'diameter') {
            Row({ space: AppSpacing.sm }) {
              Text('管径')
                .fontSize(14)
                .fontColor(AppColors.textPrimary)
                .width(66)
              TextInput({ text: this.diameterText, placeholder: 'mm' })
                .type(InputType.NUMBER_DECIMAL)
                .height(40)
                .layoutWeight(1)
                .fontColor(AppColors.textPrimary)
                .placeholderColor(AppColors.textTertiary)
                .onChange((value: string) => {
                  this.diameterText = value;
                })
              Text('mm')
                .fontSize(13)
                .fontColor(AppColors.textSecondary)
                .width(48)
            }
            .width('100%')
            if (this.firstErrorFor('diameter').length > 0) {
              Text(this.firstErrorFor('diameter'))
                .fontSize(12)
                .fontColor(AppColors.danger)
                .width('100%')
            }
          }

          if (this.mode !== 'velocity') {
            Row({ space: AppSpacing.sm }) {
              Text('流速')
                .fontSize(14)
                .fontColor(AppColors.textPrimary)
                .width(66)
              TextInput({ text: this.velocityText, placeholder: 'm/s' })
                .type(InputType.NUMBER_DECIMAL)
                .height(40)
                .layoutWeight(1)
                .fontColor(AppColors.textPrimary)
                .placeholderColor(AppColors.textTertiary)
                .onChange((value: string) => {
                  this.velocityText = value;
                })
              Text('m/s')
                .fontSize(13)
                .fontColor(AppColors.textSecondary)
                .width(48)
            }
            .width('100%')
            if (this.firstErrorFor('velocity').length > 0) {
              Text(this.firstErrorFor('velocity'))
                .fontSize(12)
                .fontColor(AppColors.danger)
                .width('100%')
            }
          }
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Button('计算')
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
