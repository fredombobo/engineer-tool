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
  validate
} from '../../domain/tools/pipe_series_parallel/PipeSeriesParallel';
import {
  PipeNetworkMode,
  PipeSegmentInput,
  PipeSeriesParallelInput,
  PipeSeriesParallelOutput
} from '../../domain/tools/pipe_series_parallel/PipeSeriesParallelTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing } from '../theme/Tokens';

@Component
export struct PipeSeriesParallelPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State mode: PipeNetworkMode = defaultInput().mode;
  @State densityText: string = `${defaultInput().density}`;
  @State viscosityText: string = `${defaultInput().viscosity}`;
  @State flowText: string = `${defaultInput().totalFlow}`;
  @State diameter1Text: string = `${defaultInput().segments[0].diameter}`;
  @State length1Text: string = `${defaultInput().segments[0].length}`;
  @State roughness1Text: string = `${defaultInput().segments[0].roughness}`;
  @State localK1Text: string = `${defaultInput().segments[0].localK}`;
  @State diameter2Text: string = `${defaultInput().segments[1].diameter}`;
  @State length2Text: string = `${defaultInput().segments[1].length}`;
  @State roughness2Text: string = `${defaultInput().segments[1].roughness}`;
  @State localK2Text: string = `${defaultInput().segments[1].localK}`;
  @State enabled3: boolean = false;
  @State diameter3Text: string = '0.1';
  @State length3Text: string = '60';
  @State roughness3Text: string = '0.05';
  @State localK3Text: string = '0';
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
  @State favorited: boolean = appStateStore.isFavorite('pipe-series-parallel');

  private inputFromState(): PipeSeriesParallelInput {
    const segments: PipeSegmentInput[] = [
      {
        diameter: Number(this.diameter1Text),
        length: Number(this.length1Text),
        roughness: Number(this.roughness1Text),
        localK: Number(this.localK1Text)
      },
      {
        diameter: Number(this.diameter2Text),
        length: Number(this.length2Text),
        roughness: Number(this.roughness2Text),
        localK: Number(this.localK2Text)
      }
    ];
    if (this.enabled3) {
      segments.push({
        diameter: Number(this.diameter3Text),
        length: Number(this.length3Text),
        roughness: Number(this.roughness3Text),
        localK: Number(this.localK3Text)
      });
    }

    return {
      mode: this.mode,
      density: Number(this.densityText),
      viscosity: Number(this.viscosityText),
      totalFlow: Number(this.flowText),
      segments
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

  private toHistoryRecord(result: CalcResult<PipeSeriesParallelInput, PipeSeriesParallelOutput>, formattedValue: string): HistoryRecord {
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
              appStateStore.toggleFavorite('pipe-series-parallel');
              this.favorited = appStateStore.isFavorite('pipe-series-parallel');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('串并联管道')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text('按 Darcy-Weisbach 与 Colebrook 公式计算串联总损失或并联流量分配。')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        Column({ space: AppSpacing.md }) {
          Text('连接方式')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          Row({ space: AppSpacing.sm }) {
            this.toggleButton('串联', this.mode === 'series', () => { this.mode = 'series'; this.clearResult(); })
            this.toggleButton('并联', this.mode === 'parallel', () => { this.mode = 'parallel'; this.clearResult(); })
          }
          .width('100%')

          Text(this.mode === 'series' ? '各段流量相同，总水头损失为各段之和。' : '各支路两端压降相同，总流量按阻力迭代分配。')
            .fontSize(12)
            .fontColor(AppColors.textSecondary)
            .width('100%')
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Column({ space: AppSpacing.md }) {
          Text('流体参数')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          this.numberInput('密度 rho', this.densityText, 'kg/m3', 'density', (value: string) => { this.densityText = value; this.clearResult(); })
          this.numberInput('动力粘度', this.viscosityText, 'mPa*s', 'viscosity', (value: string) => { this.viscosityText = value; this.clearResult(); })
          this.numberInput('总流量 Q', this.flowText, 'm3/s', 'totalFlow', (value: string) => { this.flowText = value; this.clearResult(); })
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        this.segmentEditor('管段 1', this.diameter1Text, this.length1Text, this.roughness1Text, this.localK1Text, '1',
          (value: string) => { this.diameter1Text = value; this.clearResult(); },
          (value: string) => { this.length1Text = value; this.clearResult(); },
          (value: string) => { this.roughness1Text = value; this.clearResult(); },
          (value: string) => { this.localK1Text = value; this.clearResult(); })
        this.segmentEditor('管段 2', this.diameter2Text, this.length2Text, this.roughness2Text, this.localK2Text, '2',
          (value: string) => { this.diameter2Text = value; this.clearResult(); },
          (value: string) => { this.length2Text = value; this.clearResult(); },
          (value: string) => { this.roughness2Text = value; this.clearResult(); },
          (value: string) => { this.localK2Text = value; this.clearResult(); })

        Column({ space: AppSpacing.md }) {
          Row() {
            Text('管段 3')
              .fontSize(15)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppColors.textPrimary)
            Blank()
            Toggle({ type: ToggleType.Switch, isOn: this.enabled3 })
              .onChange((isOn: boolean) => {
                this.enabled3 = isOn;
                this.clearResult();
              })
          }
          .width('100%')

          if (this.enabled3) {
            this.numberInput('内径 D', this.diameter3Text, 'm', 'diameter3', (value: string) => { this.diameter3Text = value; this.clearResult(); })
            this.numberInput('长度 L', this.length3Text, 'm', 'length3', (value: string) => { this.length3Text = value; this.clearResult(); })
            this.numberInput('粗糙度', this.roughness3Text, 'mm', 'roughness3', (value: string) => { this.roughness3Text = value; this.clearResult(); })
            this.numberInput('局部阻力 K', this.localK3Text, '', 'localK3', (value: string) => { this.localK3Text = value; this.clearResult(); })
          }
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Button('计算管网')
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
  private segmentEditor(title: string, diameterText: string, lengthText: string, roughnessText: string, localKText: string, suffix: string, onDiameterChange: (value: string) => void, onLengthChange: (value: string) => void, onRoughnessChange: (value: string) => void, onLocalKChange: (value: string) => void) {
    Column({ space: AppSpacing.md }) {
      Text(title)
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor(AppColors.textPrimary)
      this.numberInput('内径 D', diameterText, 'm', `diameter${suffix}`, onDiameterChange)
      this.numberInput('长度 L', lengthText, 'm', `length${suffix}`, onLengthChange)
      this.numberInput('粗糙度', roughnessText, 'mm', `roughness${suffix}`, onRoughnessChange)
      this.numberInput('局部阻力 K', localKText, '', `localK${suffix}`, onLocalKChange)
    }
    .width('100%')
    .padding(AppSpacing.lg)
    .backgroundColor(AppColors.surface)
    .borderRadius(8)
    .border({ width: 1, color: AppColors.border })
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
        .width(82)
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
        .width(70)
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
