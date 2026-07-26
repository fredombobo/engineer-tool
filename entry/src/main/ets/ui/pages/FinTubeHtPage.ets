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
} from '../../domain/tools/fin_tube_ht/FinTubeHt';
import {
  FinTubeHtInput,
  FinTubeHtOutput
} from '../../domain/tools/fin_tube_ht/FinTubeHtTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing } from '../theme/Tokens';

@Component
export struct FinTubeHtPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State outerConvectionCoefficientText: string = `${defaultInput().outerConvectionCoefficient}`;
  @State innerConvectionCoefficientText: string = `${defaultInput().innerConvectionCoefficient}`;
  @State finEfficiencyText: string = `${defaultInput().finEfficiency}`;
  @State areaRatioText: string = `${defaultInput().areaRatio}`;
  @State wallResistanceText: string = `${defaultInput().wallResistance}`;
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
  @State favorited: boolean = appStateStore.isFavorite('fin-tube-ht');

  private inputFromState(): FinTubeHtInput {
    return {
      outerConvectionCoefficient: Number(this.outerConvectionCoefficientText),
      innerConvectionCoefficient: Number(this.innerConvectionCoefficientText),
      finEfficiency: Number(this.finEfficiencyText),
      areaRatio: Number(this.areaRatioText),
      wallResistance: Number(this.wallResistanceText)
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

  private toHistoryRecord(result: CalcResult<FinTubeHtInput, FinTubeHtOutput>, formattedValue: string): HistoryRecord {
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

  private clearResult(): void {
    this.hasResult = false;
    this.errors = [];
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
              appStateStore.toggleFavorite('fin-tube-ht');
              this.favorited = appStateStore.isFavorite('fin-tube-ht');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('翅片管换热')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text('按管内面积基准串联热阻估算翅片管总传热系数。')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        WarningBanner({
          warnings: [
            {
              level: 'info',
              code: 'FIN_TUBE_SCOPE',
              message: '本页用于翅片管 U 值初算；管排几何、翅片效率曲线、风侧压降、结霜积灰和污垢热阻需在正式设计中复核。'
            }
          ]
        })

        Column({ space: AppSpacing.md }) {
          Text('对流与面积参数')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)
          this.numberInput('管外 h_o', this.outerConvectionCoefficientText, 'W/(m2*K)', 'outerConvectionCoefficient', (value: string) => {
            this.outerConvectionCoefficientText = value;
            this.clearResult();
          })
          this.numberInput('管内 h_i', this.innerConvectionCoefficientText, 'W/(m2*K)', 'innerConvectionCoefficient', (value: string) => {
            this.innerConvectionCoefficientText = value;
            this.clearResult();
          })
          this.numberInput('翅片效率 eta', this.finEfficiencyText, '(0~1]', 'finEfficiency', (value: string) => {
            this.finEfficiencyText = value;
            this.clearResult();
          })
          this.numberInput('面积比 Ao/Ai', this.areaRatioText, 'ratio', 'areaRatio', (value: string) => {
            this.areaRatioText = value;
            this.clearResult();
          })
          this.numberInput('管壁热阻', this.wallResistanceText, 'm2*K/W', 'wallResistance', (value: string) => {
            this.wallResistanceText = value;
            this.clearResult();
          })
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Button('计算翅片管 U 值')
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
        .width(96)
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
        .width(84)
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
