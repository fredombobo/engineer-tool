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
  getUPresets,
  inputFromPreset,
  validate
} from '../../domain/tools/exchanger_area/ExchangerArea';
import {
  ExchangerAreaInput,
  ExchangerAreaOutput,
  ExchangerUPreset,
  HeatDutyUnit
} from '../../domain/tools/exchanger_area/ExchangerAreaTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { selectOption } from '../components/SelectOptions';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing, getSelectArrowModifier } from '../theme/Tokens';

@Component
export struct ExchangerAreaPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State presetIndex: number = 1;
  @State heatDutyUnit: HeatDutyUnit = defaultInput().heatDutyUnit;
  @State heatDutyText: string = `${defaultInput().heatDuty}`;
  @State overallCoefficientText: string = `${defaultInput().overallCoefficient}`;
  @State lmtdText: string = `${defaultInput().lmtd}`;
  @State correctionFactorText: string = `${defaultInput().correctionFactor || 1}`;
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
  @State favorited: boolean = appStateStore.isFavorite('exchanger-area');

  private presets(): ExchangerUPreset[] {
    return getUPresets();
  }

  private currentPreset(): ExchangerUPreset {
    return this.presets()[this.presetIndex] || this.presets()[0];
  }

  private applyPreset(index: number): void {
    const selected = this.presets()[index] || this.presets()[0];
    const input = inputFromPreset(selected);
    this.presetIndex = index;
    this.overallCoefficientText = `${input.overallCoefficient}`;
    this.errors = [];
    this.hasResult = false;
  }

  private switchUnit(unit: HeatDutyUnit): void {
    this.heatDutyUnit = unit;
    this.errors = [];
    this.hasResult = false;
  }

  private inputFromState(): ExchangerAreaInput {
    return {
      heatDuty: Number(this.heatDutyText),
      heatDutyUnit: this.heatDutyUnit,
      overallCoefficient: Number(this.overallCoefficientText),
      lmtd: Number(this.lmtdText),
      correctionFactor: Number(this.correctionFactorText),
      presetId: this.currentPreset().id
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

  private toHistoryRecord(result: CalcResult<ExchangerAreaInput, ExchangerAreaOutput>, formattedValue: string): HistoryRecord {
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
              appStateStore.toggleFavorite('exchanger-area');
              this.favorited = appStateStore.isFavorite('exchanger-area');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('换热器面积计算')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text('按 Q/(U*LMTD*Ft) 估算换热器传热面积。')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        WarningBanner({
          warnings: [
            {
              level: 'info',
              code: 'AREA_ESTIMATE_SCOPE',
              message: '面积结果是初步估算；正式换热器设计还要复核 U、污垢热阻、压降、流程布置、裕量和制造限制。'
            }
          ]
        })

        Column({ space: AppSpacing.md }) {
          Text('U 值预设')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)
          Select(this.presets().map((item: ExchangerUPreset) => selectOption(item.name)))
            .selected(this.presetIndex)
            .value(this.currentPreset().name)
            .fontColor(AppColors.textPrimary)
            .selectedOptionFontColor(AppColors.textPrimary)
            .optionFontColor(AppColors.textPrimary)
            .selectedOptionBgColor(AppColors.accentSurface)
            .optionBgColor(AppColors.surface)
            .menuBackgroundColor(AppColors.surface)
            .arrowModifier(getSelectArrowModifier())
            .onSelect((index: number) => this.applyPreset(index))
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Column({ space: AppSpacing.md }) {
          Text('热负荷单位')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)
          Row({ space: AppSpacing.sm }) {
            this.unitButton('kW', 'kW')
            this.unitButton('W', 'W')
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
          this.numberInput('热负荷 Q', this.heatDutyText, this.heatDutyUnit, 'heatDuty', (value: string) => {
            this.heatDutyText = value;
            this.clearResult();
          })
          this.numberInput('总传热 U', this.overallCoefficientText, 'W/(m2*K)', 'overallCoefficient', (value: string) => {
            this.overallCoefficientText = value;
            this.clearResult();
          })
          this.numberInput('LMTD', this.lmtdText, 'K', 'lmtd', (value: string) => {
            this.lmtdText = value;
            this.clearResult();
          })
          this.numberInput('修正系数 Ft', this.correctionFactorText, '(0~1]', 'correctionFactor', (value: string) => {
            this.correctionFactorText = value;
            this.clearResult();
          })
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Button('计算换热面积')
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
  private unitButton(label: string, value: HeatDutyUnit) {
    Button(label)
      .height(40)
      .layoutWeight(1)
      .backgroundColor(this.heatDutyUnit === value ? AppColors.blue : AppColors.background)
      .fontColor(this.heatDutyUnit === value ? '#FFFFFF' : AppColors.textPrimary)
      .onClick(() => this.switchUnit(value))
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
