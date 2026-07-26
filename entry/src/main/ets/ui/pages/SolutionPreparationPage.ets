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
} from '../../domain/tools/solution_preparation/SolutionPreparation';
import {
  SolutionPreparationInput,
  SolutionPreparationMode,
  SolutionPreparationOutput
} from '../../domain/tools/solution_preparation/SolutionPreparationTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing } from '../theme/Tokens';

@Component
export struct SolutionPreparationPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State modeIndex: number = 0;
  @State sourceConcentrationText: string = `${defaultInput().sourceConcentration}`;
  @State sourceVolumeText: string = `${defaultInput().sourceVolume}`;
  @State targetConcentrationText: string = `${defaultInput().targetConcentration}`;
  @State targetVolumeText: string = '';
  @State solutionAConcentrationText: string = `${defaultInput().solutionAConcentration}`;
  @State solutionAVolumeText: string = `${defaultInput().solutionAVolume}`;
  @State solutionBConcentrationText: string = `${defaultInput().solutionBConcentration}`;
  @State solutionBVolumeText: string = `${defaultInput().solutionBVolume}`;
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
  @State favorited: boolean = appStateStore.isFavorite('solution-preparation');

  private currentMode(): SolutionPreparationMode {
    return this.modeIndex === 0 ? 'dilute' : 'mix';
  }

  private switchMode(index: number): void {
    this.modeIndex = index;
    this.errors = [];
    this.hasResult = false;
  }

  private clearResult(): void {
    this.errors = [];
    this.hasResult = false;
  }

  private inputFromState(): SolutionPreparationInput {
    if (this.currentMode() === 'dilute') {
      return {
        mode: 'dilute',
        sourceConcentration: Number(this.sourceConcentrationText),
        sourceVolume: Number(this.sourceVolumeText),
        targetConcentration: this.optionalNumber(this.targetConcentrationText),
        targetVolume: this.optionalNumber(this.targetVolumeText)
      };
    }
    return {
      mode: 'mix',
      solutionAConcentration: Number(this.solutionAConcentrationText),
      solutionAVolume: Number(this.solutionAVolumeText),
      solutionBConcentration: Number(this.solutionBConcentrationText),
      solutionBVolume: Number(this.solutionBVolumeText)
    };
  }

  private optionalNumber(text: string): number | undefined {
    const normalized = text.trim();
    return normalized.length > 0 ? Number(normalized) : undefined;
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

  private toHistoryRecord(result: CalcResult<SolutionPreparationInput, SolutionPreparationOutput>, formattedValue: string): HistoryRecord {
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
              appStateStore.toggleFavorite('solution-preparation');
              this.favorited = appStateStore.isFavorite('solution-preparation');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('溶液配制计算')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text('按物料衡算处理原液稀释和两种溶液混合，浓度和体积单位需在同一次计算中保持一致。')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        Row({ space: AppSpacing.sm }) {
          Button('稀释')
            .layoutWeight(1)
            .height(38)
            .backgroundColor(this.modeIndex === 0 ? AppColors.brand : AppColors.surface)
            .fontColor(this.modeIndex === 0 ? '#FFFFFF' : AppColors.textPrimary)
            .onClick(() => this.switchMode(0))
          Button('混合')
            .layoutWeight(1)
            .height(38)
            .backgroundColor(this.modeIndex === 1 ? AppColors.brand : AppColors.surface)
            .fontColor(this.modeIndex === 1 ? '#FFFFFF' : AppColors.textPrimary)
            .onClick(() => this.switchMode(1))
        }
        .width('100%')

        if (this.currentMode() === 'dilute') {
          Column({ space: AppSpacing.md }) {
            Text('稀释参数')
              .fontSize(15)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppColors.textPrimary)

            this.numberInput('原液浓度', this.sourceConcentrationText, 'C1', 'sourceConcentration', (value: string) => {
              this.sourceConcentrationText = value;
              this.clearResult();
            })
            this.numberInput('原液体积', this.sourceVolumeText, 'V1', 'sourceVolume', (value: string) => {
              this.sourceVolumeText = value;
              this.clearResult();
            })
            this.numberInput('目标浓度', this.targetConcentrationText, 'Ct 可空', 'targetConcentration', (value: string) => {
              this.targetConcentrationText = value;
              this.clearResult();
            })
            this.numberInput('目标体积', this.targetVolumeText, 'Vt 可空', 'targetVolume', (value: string) => {
              this.targetVolumeText = value;
              this.clearResult();
            })
            if (this.firstErrorFor('target').length > 0) {
              Text(this.firstErrorFor('target'))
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
        } else {
          Column({ space: AppSpacing.md }) {
            Text('混合参数')
              .fontSize(15)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppColors.textPrimary)

            this.numberInput('A 浓度', this.solutionAConcentrationText, 'CA', 'solutionAConcentration', (value: string) => {
              this.solutionAConcentrationText = value;
              this.clearResult();
            })
            this.numberInput('A 体积', this.solutionAVolumeText, 'VA', 'solutionAVolume', (value: string) => {
              this.solutionAVolumeText = value;
              this.clearResult();
            })
            this.numberInput('B 浓度', this.solutionBConcentrationText, 'CB', 'solutionBConcentration', (value: string) => {
              this.solutionBConcentrationText = value;
              this.clearResult();
            })
            this.numberInput('B 体积', this.solutionBVolumeText, 'VB', 'solutionBVolume', (value: string) => {
              this.solutionBVolumeText = value;
              this.clearResult();
            })
          }
          .width('100%')
          .padding(AppSpacing.lg)
          .backgroundColor(AppColors.surface)
          .borderRadius(8)
          .border({ width: 1, color: AppColors.border })
        }

        Button('计算溶液配制')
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
        .width(76)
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
        .width(76)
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
