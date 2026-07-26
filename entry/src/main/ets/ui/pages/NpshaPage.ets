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
  getNpshaPresets,
  validate
} from '../../domain/tools/npsha/Npsha';
import { NpshaInput, NpshaOutput, NpshaPreset } from '../../domain/tools/npsha/NpshaTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { selectOption } from '../components/SelectOptions';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing, getSelectArrowModifier } from '../theme/Tokens';

@Component
export struct NpshaPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State presetIndex: number = 0;
  @State fluidTemperatureText: string = `${defaultInput().fluidTemperature}`;
  @State suctionPressureText: string = `${defaultInput().suctionPressure}`;
  @State densityText: string = `${defaultInput().density}`;
  @State vaporPressureText: string = `${defaultInput().vaporPressure}`;
  @State staticHeadText: string = `${defaultInput().staticHead}`;
  @State frictionLossText: string = `${defaultInput().frictionLoss}`;
  @State npshrText: string = `${defaultInput().npshr}`;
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
  @State favorited: boolean = appStateStore.isFavorite('npsha');

  private presets(): NpshaPreset[] {
    return getNpshaPresets();
  }

  private presetAt(index: number): NpshaPreset {
    const selected = this.presets()[index];
    return selected ? selected : this.presets()[0];
  }

  private markCustom(): void {
    this.presetIndex = this.presets().length - 1;
  }

  private clearResult(): void {
    this.errors = [];
    this.hasResult = false;
  }

  private inputFromState(): NpshaInput {
    return {
      presetKey: this.presetAt(this.presetIndex).key,
      fluidTemperature: Number(this.fluidTemperatureText),
      suctionPressure: Number(this.suctionPressureText),
      density: Number(this.densityText),
      vaporPressure: Number(this.vaporPressureText),
      staticHead: Number(this.staticHeadText),
      frictionLoss: Number(this.frictionLossText),
      npshr: this.parseOptional(this.npshrText)
    };
  }

  private parseOptional(text: string): number | undefined {
    if (text.trim().length === 0) {
      return undefined;
    }
    return Number(text);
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

  private toHistoryRecord(result: CalcResult<NpshaInput, NpshaOutput>, formattedValue: string): HistoryRecord {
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
              appStateStore.toggleFavorite('npsha');
              this.favorited = appStateStore.isFavorite('npsha');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('NPSHa 汽蚀余量')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text('按 NPSHa=(P1-Pv)/(ρg)+z-hf 校核泵吸入条件，压力输入均为绝压。')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        Column({ space: AppSpacing.md }) {
          Text('介质预设')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          Select(this.presets().map((item: NpshaPreset) => selectOption(item.name)))
            .selected(this.presetIndex)
            .value(this.presets()[this.presetIndex].name)
            .fontColor(AppColors.textPrimary)
            .selectedOptionFontColor(AppColors.textPrimary)
            .optionFontColor(AppColors.textPrimary)
            .selectedOptionBgColor(AppColors.accentSurface)
            .optionBgColor(AppColors.surface)
            .menuBackgroundColor(AppColors.surface)
            .arrowModifier(getSelectArrowModifier())
            .onSelect((index: number) => {
              const selected = this.presets()[index];
              if (selected) {
                this.presetIndex = index;
                this.fluidTemperatureText = `${selected.referenceTemperature}`;
                this.densityText = `${selected.density}`;
                this.vaporPressureText = `${selected.vaporPressure}`;
                this.clearResult();
              }
            })
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Column({ space: AppSpacing.md }) {
          Text('吸入条件')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          this.numberInput('介质温度', this.fluidTemperatureText, '°C', 'fluidTemperature', (value: string) => { this.fluidTemperatureText = value; this.clearResult(); })
          this.numberInput('上游液面绝压 P1', this.suctionPressureText, 'kPa(abs)', 'suctionPressure', (value: string) => { this.suctionPressureText = value; this.clearResult(); })
          this.numberInput('饱和蒸汽压 Pv', this.vaporPressureText, 'kPa(abs)', 'vaporPressure', (value: string) => { this.vaporPressureText = value; this.markCustom(); this.clearResult(); })
          this.numberInput('密度 ρ', this.densityText, 'kg/m³', 'density', (value: string) => { this.densityText = value; this.markCustom(); this.clearResult(); })
          this.numberInput('静压头 z', this.staticHeadText, 'm', 'staticHead', (value: string) => { this.staticHeadText = value; this.clearResult(); })
          this.numberInput('摩擦损失 hf', this.frictionLossText, 'm', 'frictionLoss', (value: string) => { this.frictionLossText = value; this.clearResult(); })
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Column({ space: AppSpacing.md }) {
          Text('泵样本校核')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          this.numberInput('NPSHr', this.npshrText, 'm 可空', 'npshr', (value: string) => { this.npshrText = value; this.clearResult(); })
          Text('保守初校条件：绝对余量不小于 1.0 m，且 NPSHa/NPSHr 不小于 1.3。')
            .fontSize(12)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Button('计算 NPSHa')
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
        .onChange(onChange)
      Text(unit)
        .fontSize(13)
        .fontColor(AppColors.textSecondary)
        .width(72)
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
