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
  getFlowPresets,
  validate
} from '../../domain/tools/lmtd_calc/LmtdCalc';
import {
  LmtdCalcInput,
  LmtdCalcOutput,
  LmtdFlowPreset,
  LmtdFlowType
} from '../../domain/tools/lmtd_calc/LmtdCalcTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing } from '../theme/Tokens';

@Component
export struct LmtdCalcPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State flowType: LmtdFlowType = defaultInput().flowType;
  @State hotInletText: string = `${defaultInput().hotInlet}`;
  @State hotOutletText: string = `${defaultInput().hotOutlet}`;
  @State coldInletText: string = `${defaultInput().coldInlet}`;
  @State coldOutletText: string = `${defaultInput().coldOutlet}`;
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
  @State favorited: boolean = appStateStore.isFavorite('lmtd-calc');

  private flowPresets(): LmtdFlowPreset[] {
    return getFlowPresets();
  }

  private switchFlow(nextFlow: LmtdFlowType): void {
    this.flowType = nextFlow;
    this.errors = [];
    this.hasResult = false;
  }

  private inputFromState(): LmtdCalcInput {
    return {
      hotInlet: Number(this.hotInletText),
      hotOutlet: Number(this.hotOutletText),
      coldInlet: Number(this.coldInletText),
      coldOutlet: Number(this.coldOutletText),
      flowType: this.flowType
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

  private toHistoryRecord(result: CalcResult<LmtdCalcInput, LmtdCalcOutput>, formattedValue: string): HistoryRecord {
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
    this.hasResult = false;
    this.errors = [];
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
              appStateStore.toggleFavorite('lmtd-calc');
              this.favorited = appStateStore.isFavorite('lmtd-calc');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('LMTD 对数平均温差')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text('按顺流或逆流端温计算换热器对数平均温差。')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        WarningBanner({
          warnings: [
            {
              level: 'info',
              code: 'FT_REQUIRED_FOR_COMPLEX_FLOW',
              message: '多壳程、多管程和交叉流应在 LMTD 基础上使用温差修正系数 Ft。'
            }
          ]
        })

        Column({ space: AppSpacing.md }) {
          Text('流型')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)
          Row({ space: AppSpacing.sm }) {
            this.flowButton(this.flowPresets()[0].name, 'counter')
            this.flowButton(this.flowPresets()[1].name, 'parallel')
          }
          .width('100%')
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Column({ space: AppSpacing.md }) {
          Text('温度参数')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)
          this.numberInput('热入口 Th,in', this.hotInletText, 'degC', 'hotInlet', (value: string) => {
            this.hotInletText = value;
            this.clearResult();
          })
          this.numberInput('热出口 Th,out', this.hotOutletText, 'degC', 'hotOutlet', (value: string) => {
            this.hotOutletText = value;
            this.clearResult();
          })
          this.numberInput('冷入口 Tc,in', this.coldInletText, 'degC', 'coldInlet', (value: string) => {
            this.coldInletText = value;
            this.clearResult();
          })
          this.numberInput('冷出口 Tc,out', this.coldOutletText, 'degC', 'coldOutlet', (value: string) => {
            this.coldOutletText = value;
            this.clearResult();
          })
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Button('计算 LMTD')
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
  private flowButton(label: string, value: LmtdFlowType) {
    Button(label)
      .height(40)
      .layoutWeight(1)
      .backgroundColor(this.flowType === value ? AppColors.blue : AppColors.background)
      .fontColor(this.flowType === value ? '#FFFFFF' : AppColors.textPrimary)
      .onClick(() => this.switchFlow(value))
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
