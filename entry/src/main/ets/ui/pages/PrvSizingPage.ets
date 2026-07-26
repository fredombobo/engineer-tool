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
  getPhasePresets,
  validate
} from '../../domain/tools/prv_sizing/PrvSizing';
import {
  PrvPhase,
  PrvPhasePreset,
  PrvSizingInput,
  PrvSizingOutput
} from '../../domain/tools/prv_sizing/PrvSizingTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing } from '../theme/Tokens';

@Component
export struct PrvSizingPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State phase: PrvPhase = defaultInput().phase;
  @State massFlowText: string = `${defaultInput().massFlow}`;
  @State p1Text: string = `${defaultInput().p1}`;
  @State p2Text: string = `${defaultInput().p2}`;
  @State temperatureText: string = `${defaultInput().temperature}`;
  @State sgText: string = '1';
  @State vaporPressureText: string = '0';
  @State criticalPressureText: string = '22100';
  @State flText: string = '0.9';
  @State molecularWeightText: string = `${defaultInput().molecularWeight || 29}`;
  @State heatCapacityRatioText: string = `${defaultInput().heatCapacityRatio || 1.4}`;
  @State compressibilityText: string = `${defaultInput().compressibility || 1}`;
  @State xTText: string = `${defaultInput().xT || 0.72}`;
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
  @State favorited: boolean = appStateStore.isFavorite('prv-sizing');

  private phasePresets(): PrvPhasePreset[] {
    return getPhasePresets();
  }

  private switchPhase(nextPhase: PrvPhase): void {
    this.phase = nextPhase;
    if (nextPhase === 'liquid') {
      this.sgText = '1';
      this.vaporPressureText = '0';
      this.criticalPressureText = '22100';
      this.flText = '0.9';
      this.temperatureText = '293.15';
    } else if (nextPhase === 'steam') {
      this.molecularWeightText = '18.015';
      this.heatCapacityRatioText = '1.33';
      this.compressibilityText = '1';
      this.xTText = '0.7';
      this.temperatureText = '453';
    } else {
      this.molecularWeightText = '29';
      this.heatCapacityRatioText = '1.4';
      this.compressibilityText = '1';
      this.xTText = '0.72';
      this.temperatureText = '323';
    }
    this.clearResult();
  }

  private inputFromState(): PrvSizingInput {
    const input: PrvSizingInput = {
      phase: this.phase,
      massFlow: Number(this.massFlowText),
      p1: Number(this.p1Text),
      p2: Number(this.p2Text),
      temperature: Number(this.temperatureText)
    };
    if (this.phase === 'liquid') {
      input.sg = Number(this.sgText);
      input.vaporPressure = this.optionalNumber(this.vaporPressureText);
      input.criticalPressure = this.optionalNumber(this.criticalPressureText);
      input.fl = this.optionalNumber(this.flText);
    } else {
      input.molecularWeight = Number(this.molecularWeightText);
      input.heatCapacityRatio = Number(this.heatCapacityRatioText);
      input.compressibility = Number(this.compressibilityText);
      input.xT = Number(this.xTText);
    }
    return input;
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

  private toHistoryRecord(result: CalcResult<PrvSizingInput, PrvSizingOutput>, formattedValue: string): HistoryRecord {
    return {
      id: `${result.toolId}-${result.createdAt}`,
      toolId: result.toolId,
      toolName: result.title,
      inputSummary: formatInputSummary(result.inputs),
      resultSummary: formattedValue,
      createdAt: result.createdAt
    };
  }

  private optionalNumber(text: string): number | undefined {
    if (text.length === 0) {
      return undefined;
    }
    return Number(text);
  }

  private clearResult(): void {
    this.errors = [];
    this.hasResult = false;
    this.resultWarnings = [];
    this.resultTrace = [];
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
              appStateStore.toggleFavorite('prv-sizing');
              this.favorited = appStateStore.isFavorite('prv-sizing');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('减压调节阀 Cv 初算')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text('按液体、气体、蒸汽三类工况估算阀门 Cv，结果仅用于工程初选。')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        WarningBanner({
          warnings: [
            {
              level: 'warning',
              code: 'PRV_SELECTION_SCOPE',
              message: '本页不是安全阀定径；减压调节阀仍须结合阀型、开度、噪声、气蚀、材料和厂家曲线复核。'
            }
          ]
        })

        Column({ space: AppSpacing.md }) {
          Text('工况类型')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)
          Row({ space: AppSpacing.sm }) {
            this.phaseButton(this.phasePresets()[0].name, 'gas')
            this.phaseButton(this.phasePresets()[1].name, 'liquid')
            this.phaseButton(this.phasePresets()[2].name, 'steam')
          }
          .width('100%')
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Column({ space: AppSpacing.md }) {
          Text('通用参数')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)
          this.numberInput('质量流量 W', this.massFlowText, 'kg/h', 'massFlow', (value: string) => {
            this.massFlowText = value;
          })
          this.numberInput('上游绝压 P1', this.p1Text, 'kPa(abs)', 'p1', (value: string) => {
            this.p1Text = value;
          })
          this.numberInput('下游绝压 P2', this.p2Text, 'kPa(abs)', 'p2', (value: string) => {
            this.p2Text = value;
          })
          this.numberInput('上游温度 T', this.temperatureText, 'K', 'temperature', (value: string) => {
            this.temperatureText = value;
          })
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        if (this.phase === 'liquid') {
          this.liquidInputs()
        }

        if (this.phase === 'gas' || this.phase === 'steam') {
          this.compressibleInputs()
        }

        Button('计算 Cv')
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
  private liquidInputs() {
    Column({ space: AppSpacing.md }) {
      Text('液体参数')
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor(AppColors.textPrimary)
      this.numberInput('相对密度 SG', this.sgText, '', 'sg', (value: string) => {
        this.sgText = value;
      })
      this.numberInput('蒸汽压 Pv', this.vaporPressureText, 'kPa(abs)', 'vaporPressure', (value: string) => {
        this.vaporPressureText = value;
      })
      this.numberInput('临界压力 Pc', this.criticalPressureText, 'kPa(abs)', 'criticalPressure', (value: string) => {
        this.criticalPressureText = value;
      })
      this.numberInput('压力恢复 FL', this.flText, '', 'fl', (value: string) => {
        this.flText = value;
      })
    }
    .width('100%')
    .padding(AppSpacing.lg)
    .backgroundColor(AppColors.surface)
    .borderRadius(8)
    .border({ width: 1, color: AppColors.border })
  }

  @Builder
  private compressibleInputs() {
    Column({ space: AppSpacing.md }) {
      Text(this.phase === 'steam' ? '蒸汽参数' : '气体参数')
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor(AppColors.textPrimary)
      this.numberInput('分子量 M', this.molecularWeightText, 'g/mol', 'molecularWeight', (value: string) => {
        this.molecularWeightText = value;
      })
      this.numberInput('比热比 k', this.heatCapacityRatioText, '', 'heatCapacityRatio', (value: string) => {
        this.heatCapacityRatioText = value;
      })
      this.numberInput('压缩因子 Z', this.compressibilityText, '', 'compressibility', (value: string) => {
        this.compressibilityText = value;
      })
      this.numberInput('压降比系数 xT', this.xTText, '', 'xT', (value: string) => {
        this.xTText = value;
      })
    }
    .width('100%')
    .padding(AppSpacing.lg)
    .backgroundColor(AppColors.surface)
    .borderRadius(8)
    .border({ width: 1, color: AppColors.border })
  }

  @Builder
  private phaseButton(label: string, value: PrvPhase) {
    Button(label)
      .height(40)
      .layoutWeight(1)
      .backgroundColor(this.phase === value ? AppColors.brand : AppColors.background)
      .fontColor(this.phase === value ? '#FFFFFF' : AppColors.textPrimary)
      .onClick(() => this.switchPhase(value))
  }

  @Builder
  private numberInput(label: string, valueText: string, unit: string, field: string, onChange: (value: string) => void) {
    Row({ space: AppSpacing.sm }) {
      Text(label)
        .fontSize(14)
        .fontColor(AppColors.textPrimary)
        .width(112)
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
