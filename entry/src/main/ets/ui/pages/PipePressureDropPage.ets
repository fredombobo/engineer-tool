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
  getRoughnessOptions,
  validate
} from '../../domain/tools/pipe_pressure_drop/PipePressureDrop';
import { PipePressureDropInput, PipePressureDropOutput, RoughnessPreset } from '../../domain/tools/pipe_pressure_drop/PipePressureDropTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { selectOption } from '../components/SelectOptions';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing, getSelectArrowModifier } from '../theme/Tokens';

@Component
export struct PipePressureDropPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State roughnessIndex: number = 2;
  @State flowText: string = `${defaultInput().flow}`;
  @State innerDiameterText: string = `${defaultInput().innerDiameter}`;
  @State lengthText: string = `${defaultInput().length}`;
  @State densityText: string = `${defaultInput().density}`;
  @State viscosityText: string = `${defaultInput().viscosity}`;
  @State roughnessText: string = `${defaultInput().roughness}`;
  @State kSumText: string = `${defaultInput().kSum}`;
  @State elevationText: string = `${defaultInput().elevationChange}`;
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
  @State favorited: boolean = appStateStore.isFavorite('pipe-pressure-drop');

  private roughnessOptions(): RoughnessPreset[] {
    return getRoughnessOptions();
  }

  private inputFromState(): PipePressureDropInput {
    return {
      flow: Number(this.flowText),
      innerDiameter: Number(this.innerDiameterText),
      length: Number(this.lengthText),
      density: Number(this.densityText),
      viscosity: Number(this.viscosityText),
      roughness: Number(this.roughnessText),
      kSum: Number(this.kSumText),
      elevationChange: Number(this.elevationText)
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

  private toHistoryRecord(result: CalcResult<PipePressureDropInput, PipePressureDropOutput>, formattedValue: string): HistoryRecord {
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
              appStateStore.toggleFavorite('pipe-pressure-drop');
              this.favorited = appStateStore.isFavorite('pipe-pressure-drop');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('管道压降计算')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text('Darcy-Weisbach 沿程阻力、Colebrook 摩擦系数、局部阻力和高程压降。')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        Column({ space: AppSpacing.md }) {
          Text('基础参数')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          this.numberInput('流量', this.flowText, 'm³/h', 'flow', (value: string) => { this.flowText = value; this.clearResult(); })
          this.numberInput('内径', this.innerDiameterText, 'mm', 'innerDiameter', (value: string) => { this.innerDiameterText = value; this.clearResult(); })
          this.numberInput('管长', this.lengthText, 'm', 'length', (value: string) => { this.lengthText = value; this.clearResult(); })
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Column({ space: AppSpacing.md }) {
          Text('物性参数')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          this.numberInput('密度', this.densityText, 'kg/m³', 'density', (value: string) => { this.densityText = value; this.clearResult(); })
          this.numberInput('黏度', this.viscosityText, 'Pa·s', 'viscosity', (value: string) => { this.viscosityText = value; this.clearResult(); })
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Column({ space: AppSpacing.md }) {
          Text('高级参数')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          Select(this.roughnessOptions().map((item: RoughnessPreset) => selectOption(`${item.material} · ${item.roughness}mm`)))
            .selected(this.roughnessIndex)
            .value(`${this.roughnessOptions()[this.roughnessIndex].material} · ${this.roughnessOptions()[this.roughnessIndex].roughness}mm`)
            .fontColor(AppColors.textPrimary)
            .selectedOptionFontColor(AppColors.textPrimary)
            .optionFontColor(AppColors.textPrimary)
            .selectedOptionBgColor(AppColors.accentSurface)
            .optionBgColor(AppColors.surface)
            .menuBackgroundColor(AppColors.surface)
            .arrowModifier(getSelectArrowModifier())
            .onSelect((index: number) => {
              const selected = this.roughnessOptions()[index];
              if (selected) {
                this.roughnessIndex = index;
                this.roughnessText = `${selected.roughness}`;
                this.clearResult();
              }
            })

          this.numberInput('粗糙度', this.roughnessText, 'mm', 'roughness', (value: string) => { this.roughnessText = value; this.clearResult(); })
          this.numberInput('局部ΣK', this.kSumText, '', 'kSum', (value: string) => { this.kSumText = value; this.clearResult(); })
          this.numberInput('高程差', this.elevationText, 'm', 'elevationChange', (value: string) => { this.elevationText = value; this.clearResult(); })
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Button('计算压降')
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
        .width(72)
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
        .width(58)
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
