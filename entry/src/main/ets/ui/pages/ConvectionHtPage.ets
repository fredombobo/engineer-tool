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
  getPresets,
  inputFromPreset,
  validate
} from '../../domain/tools/convection_ht/ConvectionHt';
import {
  ConvectionHtCoefficientSource,
  ConvectionHtInput,
  ConvectionHtOutput,
  ConvectionHtPreset
} from '../../domain/tools/convection_ht/ConvectionHtTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { selectOption } from '../components/SelectOptions';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing, getSelectArrowModifier } from '../theme/Tokens';

@Component
export struct ConvectionHtPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State presetIndex: number = 1;
  @State coefficientSource: ConvectionHtCoefficientSource = 'preset_typical';
  @State heatTransferCoefficientText: string = `${defaultInput().heatTransferCoefficient}`;
  @State areaText: string = `${defaultInput().area}`;
  @State temperatureDifferenceText: string = `${defaultInput().temperatureDifference}`;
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
  @State favorited: boolean = appStateStore.isFavorite('convection-ht');

  private presets(): ConvectionHtPreset[] {
    return getPresets();
  }

  private currentPreset(): ConvectionHtPreset {
    return this.presets()[this.presetIndex] || this.presets()[0];
  }

  private applyPreset(index: number): void {
    const selected = this.presets()[index] || this.presets()[0];
    const input = inputFromPreset(selected);
    this.presetIndex = index;
    this.coefficientSource = 'preset_typical';
    this.heatTransferCoefficientText = `${input.heatTransferCoefficient}`;
    this.clearResult();
  }

  private inputFromState(): ConvectionHtInput {
    return {
      heatTransferCoefficient: Number(this.heatTransferCoefficientText),
      area: Number(this.areaText),
      temperatureDifference: Number(this.temperatureDifferenceText),
      coefficientSource: this.coefficientSource,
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

  private toHistoryRecord(result: CalcResult<ConvectionHtInput, ConvectionHtOutput>, formattedValue: string): HistoryRecord {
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
    this.errors = [];
    this.hasResult = false;
    this.resultWarnings = [];
    this.resultTrace = [];
  }

  private updateCustomCoefficient(value: string): void {
    this.heatTransferCoefficientText = value;
    this.coefficientSource = 'manual';
    this.clearResult();
  }

  private reverseTemperatureDifference(): void {
    const current = Number(this.temperatureDifferenceText);
    if (Number.isFinite(current)) {
      this.temperatureDifferenceText = `${-current}`;
    }
    this.clearResult();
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
              appStateStore.toggleFavorite('convection-ht');
              this.favorited = appStateStore.isFavorite('convection-ht');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('对流换热计算')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text('按 Newton 冷却定律估算给定 h、面积和温差下的对流热流量。')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        WarningBanner({
          warnings: [
            {
              level: 'info',
              code: 'H_REQUIRED',
              message: '本页直接使用输入的 h 值；若需要从 Re/Pr/Nu 求 h，应使用后续换热系数查询或专用关联式工具复核。'
            }
          ]
        })

        Column({ space: AppSpacing.md }) {
          Text('工况预设')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)
          Select(this.presets().map((item: ConvectionHtPreset) => selectOption(item.name)))
            .selected(this.presetIndex)
            .value(this.coefficientSource === 'manual' ? `${this.currentPreset().name}（自定义 h）` : this.currentPreset().name)
            .fontColor(AppColors.textPrimary)
            .selectedOptionFontColor(AppColors.textPrimary)
            .optionFontColor(AppColors.textPrimary)
            .selectedOptionBgColor(AppColors.accentSurface)
            .optionBgColor(AppColors.surface)
            .menuBackgroundColor(AppColors.surface)
            .arrowModifier(getSelectArrowModifier())
            .onSelect((index: number) => this.applyPreset(index))
          Text(this.coefficientSource === 'manual' ? '当前 h 为人工输入，计算结果将标记 source_required。' : `当前 h 使用工况预设典型值 ${this.currentPreset().typical} W/(m2*K)。`)
            .fontSize(12)
            .fontColor(this.coefficientSource === 'manual' ? AppColors.warning : AppColors.textSecondary)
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
          this.numberInput('换热系数 h', this.heatTransferCoefficientText, 'W/(m2*K)', 'heatTransferCoefficient', (value: string) => {
            this.updateCustomCoefficient(value);
          })
          this.numberInput('传热面积 A', this.areaText, 'm2', 'area', (value: string) => {
            this.areaText = value;
          })
          this.numberInput('温差 dT', this.temperatureDifferenceText, 'K', 'temperatureDifference', (value: string) => {
            this.temperatureDifferenceText = value;
          })
          Text('符号约定：dT = 表面温度 - 主体流体温度。')
            .fontSize(12)
            .fontColor(AppColors.textSecondary)
          Button('反转温差方向')
            .height(36)
            .fontColor(AppColors.brandDark)
            .backgroundColor(AppColors.surfaceSubtle)
            .border({ width: 1, color: AppColors.border })
            .borderRadius(6)
            .onClick(() => this.reverseTemperatureDifference())
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Button('计算对流热流量')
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
        .onChange((nextValue: string) => {
          onChange(nextValue);
          this.clearResult();
        })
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
