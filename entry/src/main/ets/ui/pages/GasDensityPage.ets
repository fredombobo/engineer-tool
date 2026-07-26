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
  getPresetOptions,
  validate
} from '../../domain/tools/gas_density/GasDensity';
import { GasDensityInput, GasDensityOutput, GasPreset } from '../../domain/tools/gas_density/GasDensityTypes';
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
export struct GasDensityPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State presetIndex: number = 0;
  @State molarMassText: string = `${defaultInput().molarMass}`;
  @State temperatureText: string = `${defaultInput().temperatureK}`;
  @State pressureText: string = `${defaultInput().pressureKPa}`;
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
  @State favorited: boolean = appStateStore.isFavorite('gas-density');

  private presets(): GasPreset[] {
    return getPresetOptions();
  }

  private currentPreset(): GasPreset {
    return this.presets()[this.presetIndex] || this.presets()[0];
  }

  private presetSelectOptions(): SelectOption[] {
    const options: SelectOption[] = [];
    this.presets().forEach((item: GasPreset) => {
      const option: SelectOption = {
        value: `${item.name} ${item.formula}`,
        icon: ''
      };
      options.push(option);
    });
    return options;
  }

  private applyPreset(index: number): void {
    const selected = this.presets()[index] || this.presets()[0];
    this.presetIndex = index;
    this.molarMassText = `${selected.molarMass}`;
    this.errors = [];
    this.hasResult = false;
  }

  private clearResult(): void {
    this.errors = [];
    this.hasResult = false;
  }

  private inputFromState(): GasDensityInput {
    return {
      presetId: this.currentPreset().id,
      molarMass: Number(this.molarMassText),
      temperatureK: Number(this.temperatureText),
      pressureKPa: Number(this.pressureText)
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

  private toHistoryRecord(result: CalcResult<GasDensityInput, GasDensityOutput>, formattedValue: string): HistoryRecord {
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
              appStateStore.toggleFavorite('gas-density');
              this.favorited = appStateStore.isFavorite('gas-density');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('气体密度计算')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text('按理想气体状态方程，由分子量、绝对温度和绝对压力估算气体密度。')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        WarningBanner({
          warnings: [
            {
              level: 'info',
              code: 'IDEAL_GAS_SCOPE',
              message: '适用于低中压工程估算；高压、低温或接近相变工况应使用真实气体状态方程复核。'
            }
          ]
        })

        Column({ space: AppSpacing.md }) {
          Text('气体选择')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          Select(this.presetSelectOptions())
            .selected(this.presetIndex)
            .value(`${this.currentPreset().name} ${this.currentPreset().formula}`)
            .fontColor(AppColors.textPrimary)
            .selectedOptionFontColor(AppColors.textPrimary)
            .optionFontColor(AppColors.textPrimary)
            .selectedOptionBgColor(AppColors.accentSurface)
            .optionBgColor(AppColors.surface)
            .menuBackgroundColor(AppColors.surface)
            .arrowModifier(getSelectArrowModifier())
            .onSelect((index: number) => this.applyPreset(index))

          if (this.currentPreset().id === 'custom') {
            this.numberInput('分子量', this.molarMassText, 'g/mol', 'molarMass', (value: string) => {
              this.molarMassText = value;
              this.clearResult();
            })
          } else {
            Text(`分子量: ${this.currentPreset().molarMass} g/mol`)
              .fontSize(14)
              .fontColor(AppColors.textSecondary)
              .width('100%')
          }
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Column({ space: AppSpacing.md }) {
          Text('工况参数')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          this.numberInput('绝对温度', this.temperatureText, 'K', 'temperatureK', (value: string) => {
            this.temperatureText = value;
            this.clearResult();
          })
          this.numberInput('绝对压力', this.pressureText, 'kPa(abs)', 'pressureKPa', (value: string) => {
            this.pressureText = value;
            this.clearResult();
          })
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Button('计算气体密度')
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
        .width(74)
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
