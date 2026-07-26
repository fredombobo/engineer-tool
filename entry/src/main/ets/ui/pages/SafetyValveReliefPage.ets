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
  getModePresets,
  validate
} from '../../domain/tools/safety_valve_relief/SafetyValveRelief';
import {
  ReliefMode,
  ReliefModePreset,
  SafetyValveReliefInput,
  SafetyValveReliefOutput
} from '../../domain/tools/safety_valve_relief/SafetyValveReliefTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing } from '../theme/Tokens';

@Component
export struct SafetyValveReliefPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State mode: ReliefMode = defaultInput().mode;
  @State massFlowText: string = `${defaultInput().massFlow || 500}`;
  @State molecularWeightText: string = `${defaultInput().molecularWeight || 29}`;
  @State temperatureText: string = `${defaultInput().temperature || 323}`;
  @State compressibilityText: string = `${defaultInput().compressibility || 1}`;
  @State heatCapacityRatioText: string = `${defaultInput().heatCapacityRatio || 1.4}`;
  @State upstreamPressureText: string = `${defaultInput().upstreamPressure || 1000}`;
  @State liquidFlowRateText: string = `${defaultInput().liquidFlowRate || 10}`;
  @State liquidDensityText: string = `${defaultInput().liquidDensity || 1000}`;
  @State downstreamPressureText: string = `${defaultInput().downstreamPressure || 200}`;
  @State wettedAreaText: string = `${defaultInput().wettedArea || 50}`;
  @State environmentalFactorText: string = `${defaultInput().environmentalFactor || 1}`;
  @State latentHeatText: string = `${defaultInput().latentHeat || 2257}`;
  @State dischargeCoefficientText: string = '0.975';
  @State backPressureFactorText: string = `${defaultInput().backPressureFactor || 1}`;
  @State combinationFactorText: string = `${defaultInput().combinationFactor || 1}`;
  @State viscosityFactorText: string = `${defaultInput().viscosityFactor || 1}`;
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
  @State favorited: boolean = appStateStore.isFavorite('safety-valve-relief');

  private modePresets(): ReliefModePreset[] {
    return getModePresets();
  }

  private switchMode(nextMode: ReliefMode): void {
    this.mode = nextMode;
    this.dischargeCoefficientText = nextMode === 'liquid' ? '0.62' : '0.975';
    this.clearResult();
  }

  private clearResult(): void {
    this.errors = [];
    this.hasResult = false;
    this.resultWarnings = [];
    this.resultTrace = [];
  }

  private inputFromState(): SafetyValveReliefInput {
    const input: SafetyValveReliefInput = {
      mode: this.mode,
      upstreamPressure: Number(this.upstreamPressureText),
      dischargeCoefficient: Number(this.dischargeCoefficientText),
      backPressureFactor: Number(this.backPressureFactorText),
      combinationFactor: Number(this.combinationFactorText),
      downstreamPressure: Number(this.downstreamPressureText)
    };
    if (this.mode === 'gas') {
      input.massFlow = Number(this.massFlowText);
      input.molecularWeight = Number(this.molecularWeightText);
      input.temperature = Number(this.temperatureText);
      input.compressibility = Number(this.compressibilityText);
      input.heatCapacityRatio = Number(this.heatCapacityRatioText);
    } else if (this.mode === 'liquid') {
      input.liquidFlowRate = Number(this.liquidFlowRateText);
      input.liquidDensity = Number(this.liquidDensityText);
      input.viscosityFactor = Number(this.viscosityFactorText);
    } else {
      input.wettedArea = Number(this.wettedAreaText);
      input.environmentalFactor = Number(this.environmentalFactorText);
      input.latentHeat = Number(this.latentHeatText);
      input.molecularWeight = Number(this.molecularWeightText);
      input.temperature = Number(this.temperatureText);
      input.compressibility = Number(this.compressibilityText);
      input.heatCapacityRatio = Number(this.heatCapacityRatioText);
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

  private toHistoryRecord(result: CalcResult<SafetyValveReliefInput, SafetyValveReliefOutput>, formattedValue: string): HistoryRecord {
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
              appStateStore.toggleFavorite('safety-valve-relief');
              this.favorited = appStateStore.isFavorite('safety-valve-relief');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('安全阀泄放面积')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text('按 API 520 Part I 第10版 / API 521 第7版做临界流初步估算。')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        WarningBanner({
          warnings: [
            {
              level: 'danger',
              code: 'PSV_REVIEW_REQUIRED',
              message: '安全阀定径属于压力系统安全设计，页面结果不得替代API 520/API 521完整计算、法规审查和厂家选型。'
            }
          ]
        })

        Column({ space: AppSpacing.md }) {
          Text('泄放工况')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)
          Row({ space: AppSpacing.sm }) {
            this.modeButton(this.modePresets()[0].name, 'gas')
            this.modeButton(this.modePresets()[1].name, 'liquid')
            this.modeButton(this.modePresets()[2].name, 'fire')
          }
          .width('100%')
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        if (this.mode === 'gas') {
          this.gasInputs()
        }

        if (this.mode === 'liquid') {
          this.liquidInputs()
        }

        if (this.mode === 'fire') {
          this.fireInputs()
        }

        Column({ space: AppSpacing.md }) {
          Text('通用修正')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)
          this.numberInput('排放系数 Kd', this.dischargeCoefficientText, '', 'dischargeCoefficient', (value: string) => {
            this.dischargeCoefficientText = value;
          })
          this.numberInput('组合修正 Kc', this.combinationFactorText, '', 'combinationFactor', (value: string) => {
            this.combinationFactorText = value;
          })
          if (this.mode !== 'liquid') {
            this.numberInput('背压修正 Kb', this.backPressureFactorText, '', 'backPressureFactor', (value: string) => {
              this.backPressureFactorText = value;
            })
          }
          if (this.mode === 'liquid') {
            this.numberInput('黏度修正 Kw', this.viscosityFactorText, '', 'viscosityFactor', (value: string) => {
              this.viscosityFactorText = value;
            })
          }
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Button('计算泄放面积')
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
  private gasInputs() {
    Column({ space: AppSpacing.md }) {
      Text('气体/蒸汽参数')
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor(AppColors.textPrimary)
      this.numberInput('质量流量 W', this.massFlowText, 'kg/h', 'massFlow', (value: string) => {
        this.massFlowText = value;
      })
      this.gasSharedInputs()
    }
    .width('100%')
    .padding(AppSpacing.lg)
    .backgroundColor(AppColors.surface)
    .borderRadius(8)
    .border({ width: 1, color: AppColors.border })
  }

  @Builder
  private liquidInputs() {
    Column({ space: AppSpacing.md }) {
      Text('液体参数')
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor(AppColors.textPrimary)
      this.numberInput('体积流量 Q', this.liquidFlowRateText, 'm3/h', 'liquidFlowRate', (value: string) => {
        this.liquidFlowRateText = value;
      })
      this.numberInput('密度 rho', this.liquidDensityText, 'kg/m3', 'liquidDensity', (value: string) => {
        this.liquidDensityText = value;
      })
      this.numberInput('上游绝压 P1', this.upstreamPressureText, 'kPa(abs)', 'upstreamPressure', (value: string) => {
        this.upstreamPressureText = value;
      })
      this.numberInput('下游背压 P2', this.downstreamPressureText, 'kPa(abs)', 'downstreamPressure', (value: string) => {
        this.downstreamPressureText = value;
      })
    }
    .width('100%')
    .padding(AppSpacing.lg)
    .backgroundColor(AppColors.surface)
    .borderRadius(8)
    .border({ width: 1, color: AppColors.border })
  }

  @Builder
  private fireInputs() {
    Column({ space: AppSpacing.md }) {
      Text('火灾工况参数')
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor(AppColors.textPrimary)
      this.numberInput('湿润面积 Aw', this.wettedAreaText, 'm2', 'wettedArea', (value: string) => {
        this.wettedAreaText = value;
      })
      this.numberInput('环境系数 F', this.environmentalFactorText, '(0~1)', 'environmentalFactor', (value: string) => {
        this.environmentalFactorText = value;
      })
      this.numberInput('汽化潜热 L', this.latentHeatText, 'kJ/kg', 'latentHeat', (value: string) => {
        this.latentHeatText = value;
      })
      this.gasSharedInputs()
    }
    .width('100%')
    .padding(AppSpacing.lg)
    .backgroundColor(AppColors.surface)
    .borderRadius(8)
    .border({ width: 1, color: AppColors.border })
  }

  @Builder
  private gasSharedInputs() {
    this.numberInput('分子量 M', this.molecularWeightText, 'g/mol', 'molecularWeight', (value: string) => {
      this.molecularWeightText = value;
    })
    this.numberInput('泄放温度 T', this.temperatureText, 'K', 'temperature', (value: string) => {
      this.temperatureText = value;
    })
    this.numberInput('压缩因子 Z', this.compressibilityText, '', 'compressibility', (value: string) => {
      this.compressibilityText = value;
    })
    this.numberInput('比热比 k', this.heatCapacityRatioText, '', 'heatCapacityRatio', (value: string) => {
      this.heatCapacityRatioText = value;
    })
    this.numberInput('上游绝压 P1', this.upstreamPressureText, 'kPa(abs)', 'upstreamPressure', (value: string) => {
      this.upstreamPressureText = value;
    })
    this.numberInput('下游绝压 P2', this.downstreamPressureText, 'kPa(abs)', 'downstreamPressure', (value: string) => {
      this.downstreamPressureText = value;
    })
  }

  @Builder
  private modeButton(label: string, value: ReliefMode) {
    Button(label)
      .height(40)
      .layoutWeight(1)
      .backgroundColor(this.mode === value ? AppColors.brand : AppColors.background)
      .fontColor(this.mode === value ? '#FFFFFF' : AppColors.textPrimary)
      .onClick(() => this.switchMode(value))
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
