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
  getExchangerPresets,
  validate
} from '../../domain/tools/ntu_effectiveness/NtuEffectiveness';
import {
  NtuEffectivenessInput,
  NtuEffectivenessOutput,
  NtuExchangerPreset,
  NtuExchangerType
} from '../../domain/tools/ntu_effectiveness/NtuEffectivenessTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing } from '../theme/Tokens';

@Component
export struct NtuEffectivenessPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State exchangerType: NtuExchangerType = defaultInput().exchangerType;
  @State hotCapacityRateText: string = `${defaultInput().hotCapacityRate}`;
  @State coldCapacityRateText: string = `${defaultInput().coldCapacityRate}`;
  @State overallCoefficientText: string = `${defaultInput().overallCoefficient}`;
  @State areaText: string = `${defaultInput().area}`;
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
  @State favorited: boolean = appStateStore.isFavorite('ntu-effectiveness');

  private exchangerPresets(): NtuExchangerPreset[] {
    return getExchangerPresets();
  }

  private switchExchangerType(nextType: NtuExchangerType): void {
    this.exchangerType = nextType;
    this.errors = [];
    this.hasResult = false;
  }

  private inputFromState(): NtuEffectivenessInput {
    return {
      hotCapacityRate: Number(this.hotCapacityRateText),
      coldCapacityRate: Number(this.coldCapacityRateText),
      overallCoefficient: Number(this.overallCoefficientText),
      area: Number(this.areaText),
      exchangerType: this.exchangerType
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

  private toHistoryRecord(result: CalcResult<NtuEffectivenessInput, NtuEffectivenessOutput>, formattedValue: string): HistoryRecord {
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
              appStateStore.toggleFavorite('ntu-effectiveness');
              this.favorited = appStateStore.isFavorite('ntu-effectiveness');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('NTU-有效度')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text('按热容流率、U 值和面积估算换热器有效度。')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        WarningBanner({
          warnings: [
            {
              level: 'info',
              code: 'DUTY_REQUIRES_TEMPERATURE_DIFFERENCE',
              message: '本页输出有效度和热负荷系数；实际热负荷还需要乘以冷热端最大入口温差。'
            }
          ]
        })

        Column({ space: AppSpacing.md }) {
          Text('换热器类型')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)
          Row({ space: AppSpacing.sm }) {
            this.typeButton(this.exchangerPresets()[0].name, 'counter')
            this.typeButton(this.exchangerPresets()[1].name, 'parallel')
          }
          .width('100%')
          Row({ space: AppSpacing.sm }) {
            this.typeButton(this.exchangerPresets()[2].name, 'shellTube1')
            this.typeButton(this.exchangerPresets()[3].name, 'crossFlowBothUnmixed')
          }
          .width('100%')
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Column({ space: AppSpacing.md }) {
          Text('换热参数')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)
          this.numberInput('热容流率 Ch', this.hotCapacityRateText, 'W/K', 'hotCapacityRate', (value: string) => {
            this.hotCapacityRateText = value;
            this.clearResult();
          })
          this.numberInput('热容流率 Cc', this.coldCapacityRateText, 'W/K', 'coldCapacityRate', (value: string) => {
            this.coldCapacityRateText = value;
            this.clearResult();
          })
          this.numberInput('总传热 U', this.overallCoefficientText, 'W/(m2*K)', 'overallCoefficient', (value: string) => {
            this.overallCoefficientText = value;
            this.clearResult();
          })
          this.numberInput('换热面积 A', this.areaText, 'm2', 'area', (value: string) => {
            this.areaText = value;
            this.clearResult();
          })
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Button('计算 NTU-有效度')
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
  private typeButton(label: string, value: NtuExchangerType) {
    Button(label)
      .height(40)
      .layoutWeight(1)
      .backgroundColor(this.exchangerType === value ? AppColors.blue : AppColors.background)
      .fontColor(this.exchangerType === value ? '#FFFFFF' : AppColors.textPrimary)
      .onClick(() => this.switchExchangerType(value))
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
