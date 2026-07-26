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
  getPipeWallStandardOptions,
  validate
} from '../../domain/tools/pipe_wall_thickness/PipeWallThickness';
import {
  PipeWallStandardOption,
  PipeWallThicknessInput,
  PipeWallThicknessOutput
} from '../../domain/tools/pipe_wall_thickness/PipeWallThicknessTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { selectOption } from '../components/SelectOptions';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing, getSelectArrowModifier } from '../theme/Tokens';

@Component
export struct PipeWallThicknessPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State standardIndex: number = 0;
  @State pressureText: string = `${defaultInput().designPressure}`;
  @State diameterText: string = `${defaultInput().outerDiameter}`;
  @State stressText: string = `${defaultInput().allowableStress}`;
  @State efficiencyText: string = `${defaultInput().weldJointEfficiency}`;
  @State weldReductionText: string = `${defaultInput().weldStrengthReduction}`;
  @State coefficientYText: string = `${defaultInput().coefficientY}`;
  @State corrosionText: string = `${defaultInput().corrosionAllowance}`;
  @State additionalText: string = `${defaultInput().additionalAllowance}`;
  @State millText: string = `${defaultInput().millTolerance}`;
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
  @State favorited: boolean = appStateStore.isFavorite('pipe-wall-thickness');

  private standards(): PipeWallStandardOption[] {
    return getPipeWallStandardOptions();
  }

  private standardAt(index: number): PipeWallStandardOption {
    const selected = this.standards()[index];
    return selected ? selected : this.standards()[0];
  }

  private standardLabel(index: number): string {
    return this.standardAt(index).label;
  }

  private inputFromState(): PipeWallThicknessInput {
    return {
      standard: this.standardAt(this.standardIndex).id,
      designPressure: Number(this.pressureText),
      outerDiameter: Number(this.diameterText),
      allowableStress: Number(this.stressText),
      weldJointEfficiency: Number(this.efficiencyText),
      weldStrengthReduction: Number(this.weldReductionText),
      coefficientY: Number(this.coefficientYText),
      corrosionAllowance: Number(this.corrosionText),
      additionalAllowance: Number(this.additionalText),
      millTolerance: Number(this.millText)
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

  private toHistoryRecord(result: CalcResult<PipeWallThicknessInput, PipeWallThicknessOutput>, formattedValue: string): HistoryRecord {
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
              appStateStore.toggleFavorite('pipe-wall-thickness');
              this.favorited = appStateStore.isFavorite('pipe-wall-thickness');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('管道壁厚计算')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text('按直管内压设计公式估算计算厚度、腐蚀裕量和制造负偏差后的公称壁厚。')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        Column({ space: AppSpacing.md }) {
          Text('设计规范')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          Select(this.standards().map((item: PipeWallStandardOption) => selectOption(item.label)))
            .selected(this.standardIndex)
            .value(this.standardLabel(this.standardIndex))
            .fontColor(AppColors.textPrimary)
            .selectedOptionFontColor(AppColors.textPrimary)
            .optionFontColor(AppColors.textPrimary)
            .selectedOptionBgColor(AppColors.accentSurface)
            .optionBgColor(AppColors.surface)
            .menuBackgroundColor(AppColors.surface)
            .arrowModifier(getSelectArrowModifier())
            .onSelect((index: number) => {
              this.standardIndex = index;
              this.clearResult();
            })

          Text(this.standardAt(this.standardIndex).reference)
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
          Text('设计参数')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          this.numberInput('设计压力 P', this.pressureText, 'MPa', 'designPressure', (value: string) => { this.pressureText = value; this.clearResult(); })
          this.numberInput('管道外径 D', this.diameterText, 'mm', 'outerDiameter', (value: string) => { this.diameterText = value; this.clearResult(); })
          this.numberInput('许用应力 S', this.stressText, 'MPa', 'allowableStress', (value: string) => { this.stressText = value; this.clearResult(); })
          this.numberInput('质量系数 E/Φ', this.efficiencyText, '', 'weldJointEfficiency', (value: string) => { this.efficiencyText = value; this.clearResult(); })
          this.numberInput('高温降低 W', this.weldReductionText, '', 'weldStrengthReduction', (value: string) => { this.weldReductionText = value; this.clearResult(); })
          this.numberInput('温度系数 Y', this.coefficientYText, '', 'coefficientY', (value: string) => { this.coefficientYText = value; this.clearResult(); })
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Column({ space: AppSpacing.md }) {
          Text('附加裕量')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          this.numberInput('腐蚀裕量 C', this.corrosionText, 'mm', 'corrosionAllowance', (value: string) => { this.corrosionText = value; this.clearResult(); })
          this.numberInput('其他附加量 A', this.additionalText, 'mm', 'additionalAllowance', (value: string) => { this.additionalText = value; this.clearResult(); })
          this.numberInput('制造负偏差', this.millText, '', 'millTolerance', (value: string) => { this.millText = value; this.clearResult(); })
          Text('制造负偏差按小数输入，例如 0.125 表示 12.5%。')
            .fontSize(12)
            .fontColor(AppColors.textSecondary)
            .width('100%')
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Button('计算壁厚')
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
        .width(90)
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
