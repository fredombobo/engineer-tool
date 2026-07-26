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
  validate
} from '../../domain/tools/reynolds_number/ReynoldsNumber';
import { MediumPreset, ReynoldsNumberInput, ReynoldsNumberOutput } from '../../domain/tools/reynolds_number/ReynoldsNumberTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { selectOption } from '../components/SelectOptions';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing, getSelectArrowModifier } from '../theme/Tokens';

@Component
export struct ReynoldsNumberPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State presetIndex: number = 0;
  @State viscosityBasisIndex: number = 0;
  @State densityText: string = `${defaultInput().density}`;
  @State velocityText: string = `${defaultInput().velocity}`;
  @State diameterText: string = `${defaultInput().diameter * 1000}`;
  @State viscosityText: string = `${defaultInput().viscosity}`;
  @State kinematicViscosityText: string = `${defaultInput().kinematicViscosity}`;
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
  @State favorited: boolean = appStateStore.isFavorite('reynolds-number');

  private presets(): MediumPreset[] {
    return getPresets();
  }

  private inputFromState(): ReynoldsNumberInput {
    return {
      density: Number(this.densityText),
      velocity: Number(this.velocityText),
      diameter: Number(this.diameterText) / 1000,
      viscosity: Number(this.viscosityText),
      viscosityBasis: this.viscosityBasisIndex === 0 ? 'dynamic' : 'kinematic',
      kinematicViscosity: Number(this.kinematicViscosityText)
    };
  }

  private applyPreset(index: number): void {
    const preset = this.presets()[index];
    if (!preset) {
      return;
    }
    this.presetIndex = index;
    this.errors = [];
    this.hasResult = false;
    if (preset.key !== 'custom') {
      this.densityText = `${preset.density}`;
      this.viscosityText = `${preset.viscosity}`;
      this.kinematicViscosityText = `${preset.viscosity / preset.density}`;
    }
  }

  private clearResult(): void {
    this.errors = [];
    this.hasResult = false;
  }

  private switchViscosityBasis(index: number): void {
    this.viscosityBasisIndex = index;
    this.clearResult();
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

  private toHistoryRecord(result: CalcResult<ReynoldsNumberInput, ReynoldsNumberOutput>, formattedValue: string): HistoryRecord {
    return {
      id: `${result.toolId}-${result.createdAt}`,
      toolId: result.toolId,
      toolName: result.title,
      inputSummary: formatInputSummary(result.inputs),
      resultSummary: `${formattedValue} · ${result.outputs.flowRegimeCN}`,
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
              appStateStore.toggleFavorite('reynolds-number');
              this.favorited = appStateStore.isFavorite('reynolds-number');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('雷诺数计算')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text('按 Re = ρvD/μ 判断层流、过渡区和湍流。')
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
          Select(this.presets().map((preset: MediumPreset) => selectOption(preset.name)))
            .selected(this.presetIndex)
            .value(this.presets()[this.presetIndex].name)
            .fontColor(AppColors.textPrimary)
            .selectedOptionFontColor(AppColors.textPrimary)
            .optionFontColor(AppColors.textPrimary)
            .selectedOptionBgColor(AppColors.accentSurface)
            .optionBgColor(AppColors.surface)
            .menuBackgroundColor(AppColors.surface)
            .arrowModifier(getSelectArrowModifier())
            .onSelect((index: number) => this.applyPreset(index))
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Column({ space: AppSpacing.md }) {
          Text('输入参数')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          Row({ space: AppSpacing.sm }) {
            Button('动力黏度 μ')
              .layoutWeight(1)
              .height(36)
              .backgroundColor(this.viscosityBasisIndex === 0 ? AppColors.brand : AppColors.background)
              .fontColor(this.viscosityBasisIndex === 0 ? '#FFFFFF' : AppColors.textPrimary)
              .onClick(() => this.switchViscosityBasis(0))
            Button('运动黏度 ν')
              .layoutWeight(1)
              .height(36)
              .backgroundColor(this.viscosityBasisIndex === 1 ? AppColors.brand : AppColors.background)
              .fontColor(this.viscosityBasisIndex === 1 ? '#FFFFFF' : AppColors.textPrimary)
              .onClick(() => this.switchViscosityBasis(1))
          }
          .width('100%')

          if (this.viscosityBasisIndex === 0) {
            this.numberInput('密度', this.densityText, 'kg/m³', 'density', (value: string) => {
              this.densityText = value;
              this.clearResult();
            })
          }

          this.numberInput('流速', this.velocityText, 'm/s', 'velocity', (value: string) => {
            this.velocityText = value;
            this.clearResult();
          })

          this.numberInput('管径', this.diameterText, 'mm', 'diameter', (value: string) => {
            this.diameterText = value;
            this.clearResult();
          })

          if (this.viscosityBasisIndex === 0) {
            this.numberInput('动力黏度', this.viscosityText, 'Pa·s', 'viscosity', (value: string) => {
              this.viscosityText = value;
              this.clearResult();
            })
          } else {
            this.numberInput('运动黏度', this.kinematicViscosityText, 'm²/s', 'kinematicViscosity', (value: string) => {
              this.kinematicViscosityText = value;
              this.clearResult();
            })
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
        .width(62)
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
