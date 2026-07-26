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
  getModeOptions,
  validate
} from '../../domain/tools/ph_calculator/PhCalculator';
import {
  PhCalculationMode,
  PhCalculatorInput,
  PhCalculatorOutput,
  PhModeOption
} from '../../domain/tools/ph_calculator/PhCalculatorTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing, getSelectArrowModifier } from '../theme/Tokens';

interface SelectOption {
  value: string;
  icon: string;
}

@Component
export struct PhCalculatorPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State modeIndex: number = 0;
  @State concentrationText: string = `${defaultInput().concentration}`;
  @State kaText: string = `${defaultInput().ka}`;
  @State pKaText: string = '';
  @State kbText: string = `${defaultInput().kb}`;
  @State pKbText: string = '';
  @State acidConcentrationText: string = `${defaultInput().acidConcentration}`;
  @State baseConcentrationText: string = `${defaultInput().baseConcentration}`;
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
  @State favorited: boolean = appStateStore.isFavorite('ph-calculator');

  private modes(): PhModeOption[] {
    return getModeOptions();
  }

  private modeSelectOptions(): SelectOption[] {
    const options: SelectOption[] = [];
    this.modes().forEach((item: PhModeOption) => {
      const option: SelectOption = {
        value: `${item.name} ${item.description}`,
        icon: ''
      };
      options.push(option);
    });
    return options;
  }

  private currentMode(): PhCalculationMode {
    return this.modes()[this.modeIndex].id;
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

  private updateKa(value: string): void {
    this.kaText = value;
    if (value.trim().length > 0) {
      this.pKaText = '';
    }
    this.clearResult();
  }

  private updatePka(value: string): void {
    this.pKaText = value;
    if (value.trim().length > 0) {
      this.kaText = '';
    }
    this.clearResult();
  }

  private updateKb(value: string): void {
    this.kbText = value;
    if (value.trim().length > 0) {
      this.pKbText = '';
    }
    this.clearResult();
  }

  private updatePkb(value: string): void {
    this.pKbText = value;
    if (value.trim().length > 0) {
      this.kbText = '';
    }
    this.clearResult();
  }

  private inputFromState(): PhCalculatorInput {
    const mode = this.currentMode();
    const input: PhCalculatorInput = {
      mode,
      concentration: Number(this.concentrationText)
    };
    if (mode === 'weak-acid') {
      input.ka = this.optionalNumber(this.kaText);
      input.pKa = this.optionalNumber(this.pKaText);
    }
    if (mode === 'weak-base') {
      input.kb = this.optionalNumber(this.kbText);
      input.pKb = this.optionalNumber(this.pKbText);
    }
    if (mode === 'buffer') {
      input.ka = this.optionalNumber(this.kaText);
      input.pKa = this.optionalNumber(this.pKaText);
      input.acidConcentration = Number(this.acidConcentrationText);
      input.baseConcentration = Number(this.baseConcentrationText);
    }
    return input;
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
    appStateStore.addHistory(this.toHistoryRecord(nextResult, `${formatted.primary.value}`));
    this.onStateChange();
  }

  private toHistoryRecord(result: CalcResult<PhCalculatorInput, PhCalculatorOutput>, formattedValue: string): HistoryRecord {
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
              appStateStore.toggleFavorite('ph-calculator');
              this.favorited = appStateStore.isFavorite('ph-calculator');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('pH 值计算')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text('按 25 degC 水溶液估算强酸、强碱、弱酸、弱碱和缓冲液 pH。')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        WarningBanner({
          warnings: [
            {
              level: 'info',
              code: 'PH_SCOPE',
              message: '结果基于 25 degC、Kw=1e-14；未考虑活度系数、离子强度、温度变化和多元酸碱逐级电离。'
            }
          ]
        })

        Column({ space: AppSpacing.md }) {
          Text('计算模式')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)
          Select(this.modeSelectOptions())
            .selected(this.modeIndex)
            .value(`${this.modes()[this.modeIndex].name} ${this.modes()[this.modeIndex].description}`)
            .fontColor(AppColors.textPrimary)
            .selectedOptionFontColor(AppColors.textPrimary)
            .optionFontColor(AppColors.textPrimary)
            .selectedOptionBgColor(AppColors.accentSurface)
            .optionBgColor(AppColors.surface)
            .menuBackgroundColor(AppColors.surface)
            .arrowModifier(getSelectArrowModifier())
            .onSelect((index: number) => this.switchMode(index))
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Column({ space: AppSpacing.md }) {
          Text('参数输入')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          if (this.currentMode() !== 'buffer') {
            this.numberInput('浓度 C', this.concentrationText, 'mol/L', 'concentration', (value: string) => {
              this.concentrationText = value;
              this.clearResult();
            })
          }

          if (this.currentMode() === 'weak-acid') {
            this.numberInput('Ka', this.kaText, '可空', 'ka', (value: string) => {
              this.updateKa(value);
            })
            this.numberInput('pKa', this.pKaText, '可空', 'pKa', (value: string) => {
              this.updatePka(value);
            })
          }

          if (this.currentMode() === 'weak-base') {
            this.numberInput('Kb', this.kbText, '可空', 'kb', (value: string) => {
              this.updateKb(value);
            })
            this.numberInput('pKb', this.pKbText, '可空', 'pKb', (value: string) => {
              this.updatePkb(value);
            })
          }

          if (this.currentMode() === 'buffer') {
            this.numberInput('[HA]', this.acidConcentrationText, 'mol/L', 'acidConcentration', (value: string) => {
              this.acidConcentrationText = value;
              this.clearResult();
            })
            this.numberInput('[A-]', this.baseConcentrationText, 'mol/L', 'baseConcentration', (value: string) => {
              this.baseConcentrationText = value;
              this.clearResult();
            })
            this.numberInput('Ka', this.kaText, '可空', 'ka', (value: string) => {
              this.updateKa(value);
            })
            this.numberInput('pKa', this.pKaText, '可空', 'pKa', (value: string) => {
              this.updatePka(value);
            })
          }
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Button('计算 pH')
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
