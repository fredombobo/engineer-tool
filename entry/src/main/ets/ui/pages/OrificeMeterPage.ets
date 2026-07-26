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
  getTapPresets,
  validate
} from '../../domain/tools/orifice_meter/OrificeMeter';
import {
  OrificeFluidPhase,
  OrificeMeterInput,
  OrificeMeterMode,
  OrificeMeterOutput,
  OrificeTapPreset
} from '../../domain/tools/orifice_meter/OrificeMeterTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { selectOption } from '../components/SelectOptions';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing, getSelectArrowModifier } from '../theme/Tokens';

@Component
export struct OrificeMeterPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State mode: OrificeMeterMode = defaultInput().mode;
  @State phase: OrificeFluidPhase = defaultInput().phase;
  @State tapIndex: number = 0;
  @State pipeDiameterText: string = `${defaultInput().pipeDiameter}`;
  @State orificeDiameterText: string = `${defaultInput().orificeDiameter || 50}`;
  @State flowRateText: string = `${defaultInput().flowRate || 40}`;
  @State deltaPText: string = `${defaultInput().deltaP}`;
  @State upstreamPressureText: string = `${defaultInput().upstreamPressure}`;
  @State densityText: string = `${defaultInput().density}`;
  @State viscosityText: string = `${defaultInput().viscosity}`;
  @State isentropicExpText: string = `${defaultInput().isentropicExp}`;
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
  @State favorited: boolean = appStateStore.isFavorite('orifice-meter');

  private tapPresets(): OrificeTapPreset[] {
    return getTapPresets();
  }

  private currentTap(): OrificeTapPreset {
    return this.tapPresets()[this.tapIndex] || this.tapPresets()[0];
  }

  private switchMode(nextMode: OrificeMeterMode): void {
    this.mode = nextMode;
    this.clearResult();
  }

  private switchPhase(nextPhase: OrificeFluidPhase): void {
    this.phase = nextPhase;
    if (nextPhase === 'gas') {
      this.upstreamPressureText = '500';
      this.densityText = '5.8';
      this.viscosityText = '0.000018';
      this.isentropicExpText = '1.4';
    } else {
      this.upstreamPressureText = '300';
      this.densityText = '1000';
      this.viscosityText = '0.001';
      this.isentropicExpText = '1.4';
    }
    this.clearResult();
  }

  private applyTap(index: number): void {
    this.tapIndex = index;
    this.clearResult();
  }

  private clearResult(): void {
    this.errors = [];
    this.hasResult = false;
    this.resultWarnings = [];
    this.resultTrace = [];
  }

  private inputFromState(): OrificeMeterInput {
    const input: OrificeMeterInput = {
      mode: this.mode,
      phase: this.phase,
      pipeDiameter: Number(this.pipeDiameterText),
      deltaP: Number(this.deltaPText),
      upstreamPressure: Number(this.upstreamPressureText),
      density: Number(this.densityText),
      viscosity: Number(this.viscosityText),
      isentropicExp: Number(this.isentropicExpText),
      tapType: this.currentTap().id
    };
    if (this.mode === 'diameter_to_flow') {
      input.orificeDiameter = Number(this.orificeDiameterText);
    } else {
      input.flowRate = Number(this.flowRateText);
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

  private toHistoryRecord(result: CalcResult<OrificeMeterInput, OrificeMeterOutput>, formattedValue: string): HistoryRecord {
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
              appStateStore.toggleFavorite('orifice-meter');
              this.favorited = appStateStore.isFavorite('orifice-meter');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('孔板流量计计算')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text('按 ISO 5167-1:2022 / 5167-2:2022 进行孔径与流量双向估算。')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        WarningBanner({
          warnings: [
            {
              level: 'warning',
              code: 'ORIFICE_SCOPE',
              message: '孔板结果用于初步工程估算；正式计量和选型需复核ISO 5167适用范围、直管段、取压口、孔板加工质量和安装条件。'
            }
          ]
        })

        Column({ space: AppSpacing.md }) {
          Text('计算模式')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)
          Row({ space: AppSpacing.sm }) {
            this.modeButton('孔径求流量', 'diameter_to_flow')
            this.modeButton('流量求孔径', 'flow_to_diameter')
          }
          .width('100%')
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Column({ space: AppSpacing.md }) {
          Text('工况与取压')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)
          Row({ space: AppSpacing.sm }) {
            this.phaseButton('液体', 'liquid')
            this.phaseButton('气体', 'gas')
          }
          .width('100%')
          Select(this.tapPresets().map((item: OrificeTapPreset) => selectOption(item.name)))
            .selected(this.tapIndex)
            .value(this.currentTap().name)
            .fontColor(AppColors.textPrimary)
            .selectedOptionFontColor(AppColors.textPrimary)
            .optionFontColor(AppColors.textPrimary)
            .selectedOptionBgColor(AppColors.accentSurface)
            .optionBgColor(AppColors.surface)
            .menuBackgroundColor(AppColors.surface)
            .arrowModifier(getSelectArrowModifier())
            .onSelect((index: number) => this.applyTap(index))
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Column({ space: AppSpacing.md }) {
          Text(this.mode === 'diameter_to_flow' ? '结构参数' : '结构与流量')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          this.numberInput('管道内径 D', this.pipeDiameterText, 'mm', 'pipeDiameter', (value: string) => {
            this.pipeDiameterText = value;
            this.clearResult();
          })
          if (this.mode === 'diameter_to_flow') {
            this.numberInput('孔板孔径 d', this.orificeDiameterText, 'mm', 'orificeDiameter', (value: string) => {
              this.orificeDiameterText = value;
              this.clearResult();
            })
          } else {
            this.numberInput('体积流量 Q', this.flowRateText, 'm3/h', 'flowRate', (value: string) => {
              this.flowRateText = value;
              this.clearResult();
            })
          }
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Column({ space: AppSpacing.md }) {
          Text('介质与测量参数')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          this.numberInput('孔板压差 dP', this.deltaPText, 'kPa', 'deltaP', (value: string) => {
            this.deltaPText = value;
            this.clearResult();
          })
          this.numberInput('上游绝压 P1', this.upstreamPressureText, 'kPa(abs)', 'upstreamPressure', (value: string) => {
            this.upstreamPressureText = value;
            this.clearResult();
          })
          this.numberInput('密度 rho', this.densityText, 'kg/m3', 'density', (value: string) => {
            this.densityText = value;
            this.clearResult();
          })
          this.numberInput('动力黏度 mu', this.viscosityText, 'Pa*s', 'viscosity', (value: string) => {
            this.viscosityText = value;
            this.clearResult();
          })
          if (this.phase === 'gas') {
            this.numberInput('等熵指数 k', this.isentropicExpText, '', 'isentropicExp', (value: string) => {
              this.isentropicExpText = value;
              this.clearResult();
            })
          }
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Button(this.mode === 'diameter_to_flow' ? '计算流量' : '计算孔径')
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
  private modeButton(label: string, value: OrificeMeterMode) {
    Button(label)
      .height(40)
      .layoutWeight(1)
      .backgroundColor(this.mode === value ? AppColors.brand : AppColors.background)
      .fontColor(this.mode === value ? '#FFFFFF' : AppColors.textPrimary)
      .onClick(() => this.switchMode(value))
  }

  @Builder
  private phaseButton(label: string, value: OrificeFluidPhase) {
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
