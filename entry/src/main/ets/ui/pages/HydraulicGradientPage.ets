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
  getChannelPresets,
  validate
} from '../../domain/tools/hydraulic_gradient/HydraulicGradient';
import {
  ChannelPreset,
  ChannelShape,
  HydraulicGradientInput,
  HydraulicGradientOutput,
  HydraulicGradientTarget
} from '../../domain/tools/hydraulic_gradient/HydraulicGradientTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { selectOption } from '../components/SelectOptions';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing, getSelectArrowModifier } from '../theme/Tokens';

@Component
export struct HydraulicGradientPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State presetIndex: number = 0;
  @State shape: ChannelShape = defaultInput().shape;
  @State target: HydraulicGradientTarget = defaultInput().target;
  @State roughnessText: string = `${defaultInput().roughnessN}`;
  @State bottomWidthText: string = `${defaultInput().bottomWidth}`;
  @State waterDepthText: string = `${defaultInput().waterDepth}`;
  @State sideSlopeText: string = `${defaultInput().sideSlope}`;
  @State diameterText: string = `${defaultInput().diameter}`;
  @State slopeText: string = `${defaultInput().slope}`;
  @State flowText: string = `${defaultInput().flow}`;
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
  @State favorited: boolean = appStateStore.isFavorite('hydraulic-gradient');

  private presets(): ChannelPreset[] {
    return getChannelPresets();
  }

  private presetLabel(): string {
    if (this.presetIndex < 0) {
      return '自定义';
    }
    const selected = this.presets()[this.presetIndex];
    return selected ? selected.name : '自定义';
  }

  private inputFromState(): HydraulicGradientInput {
    const input: HydraulicGradientInput = {
      shape: this.shape,
      roughnessN: Number(this.roughnessText),
      waterDepth: Number(this.waterDepthText),
      target: this.target
    };
    if (this.shape === 'rectangular' || this.shape === 'trapezoidal') {
      input.bottomWidth = Number(this.bottomWidthText);
    }
    if (this.shape === 'trapezoidal') {
      input.sideSlope = Number(this.sideSlopeText);
    }
    if (this.shape === 'circular') {
      input.diameter = Number(this.diameterText);
    }
    if (this.target === 'flow') {
      input.slope = Number(this.slopeText);
    } else {
      input.flow = Number(this.flowText);
    }
    return input;
  }

  private applyPreset(index: number): void {
    const selected = this.presets()[index];
    if (selected) {
      this.presetIndex = index;
      this.shape = selected.shape;
      this.roughnessText = `${selected.roughnessN}`;
      this.clearResult();
    }
  }

  private selectShape(shape: ChannelShape): void {
    this.shape = shape;
    this.presetIndex = -1;
    this.clearResult();
  }

  private selectTarget(target: HydraulicGradientTarget): void {
    this.target = target;
    this.clearResult();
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

  private toHistoryRecord(result: CalcResult<HydraulicGradientInput, HydraulicGradientOutput>, formattedValue: string): HistoryRecord {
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
              appStateStore.toggleFavorite('hydraulic-gradient');
              this.favorited = appStateStore.isFavorite('hydraulic-gradient');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('水力坡度计算')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text('按 Manning 公式计算明渠或非满管断面的流量、流速和水力坡度。')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        Column({ space: AppSpacing.md }) {
          Text('断面与目标')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          Select(this.presets().map((item: ChannelPreset) => selectOption(item.name)))
            .selected(this.presetIndex)
            .value(this.presetLabel())
            .fontColor(AppColors.textPrimary)
            .selectedOptionFontColor(AppColors.textPrimary)
            .optionFontColor(AppColors.textPrimary)
            .selectedOptionBgColor(AppColors.accentSurface)
            .optionBgColor(AppColors.surface)
            .menuBackgroundColor(AppColors.surface)
            .arrowModifier(getSelectArrowModifier())
            .onSelect((index: number) => this.applyPreset(index))

          Row({ space: AppSpacing.sm }) {
            this.toggleButton('矩形', this.shape === 'rectangular', () => this.selectShape('rectangular'))
            this.toggleButton('梯形', this.shape === 'trapezoidal', () => this.selectShape('trapezoidal'))
            this.toggleButton('圆形', this.shape === 'circular', () => this.selectShape('circular'))
          }
          .width('100%')

          Row({ space: AppSpacing.sm }) {
            this.toggleButton('求流量', this.target === 'flow', () => this.selectTarget('flow'))
            this.toggleButton('求坡度', this.target === 'slope', () => this.selectTarget('slope'))
          }
          .width('100%')
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Column({ space: AppSpacing.md }) {
          Text('水力参数')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          this.numberInput('粗糙系数 n', this.roughnessText, '', 'roughnessN', (value: string) => {
            this.roughnessText = value;
            this.presetIndex = -1;
            this.clearResult();
          })
          if (this.shape !== 'circular') {
            this.numberInput('底宽 b', this.bottomWidthText, 'm', 'bottomWidth', (value: string) => { this.bottomWidthText = value; this.clearResult(); })
          }
          this.numberInput('水深 h', this.waterDepthText, 'm', 'waterDepth', (value: string) => { this.waterDepthText = value; this.clearResult(); })
          if (this.shape === 'trapezoidal') {
            this.numberInput('边坡 m', this.sideSlopeText, '', 'sideSlope', (value: string) => { this.sideSlopeText = value; this.clearResult(); })
          }
          if (this.shape === 'circular') {
            this.numberInput('管径 d', this.diameterText, 'm', 'diameter', (value: string) => { this.diameterText = value; this.clearResult(); })
          }
          if (this.target === 'flow') {
            this.numberInput('坡度 i', this.slopeText, '', 'slope', (value: string) => { this.slopeText = value; this.clearResult(); })
          } else {
            this.numberInput('流量 Q', this.flowText, 'm3/s', 'flow', (value: string) => { this.flowText = value; this.clearResult(); })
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

  @Builder
  private toggleButton(label: string, active: boolean, onClick: () => void) {
    Button(label)
      .height(36)
      .layoutWeight(1)
      .backgroundColor(active ? AppColors.blue : AppColors.background)
      .fontColor(active ? '#FFFFFF' : AppColors.textPrimary)
      .onClick(onClick)
  }

  @Builder
  private numberInput(label: string, valueText: string, unit: string, field: string, onChange: (value: string) => void) {
    Row({ space: AppSpacing.sm }) {
      Text(label)
        .fontSize(14)
        .fontColor(AppColors.textPrimary)
        .width(86)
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
