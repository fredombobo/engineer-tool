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
} from '../../domain/tools/tank_wall_thickness/TankWallThickness';
import {
  TankWallThicknessInput,
  TankWallThicknessOutput
} from '../../domain/tools/tank_wall_thickness/TankWallThicknessTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing } from '../theme/Tokens';

@Component
export struct TankWallThicknessPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State pressureText: string = `${defaultInput().pressure}`;
  @State diameterText: string = `${defaultInput().diameter}`;
  @State designTemperatureText: string = `${defaultInput().designTemperature}`;
  @State allowableStressText: string = `${defaultInput().allowableStress}`;
  @State weldEfficiencyText: string = `${defaultInput().weldEfficiency}`;
  @State corrosionAllowanceText: string = `${defaultInput().corrosionAllowance}`;
  @State negativeToleranceText: string = `${defaultInput().negativeToleranceAllowance}`;
  @State materialText: string = defaultInput().material;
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
  @State favorited: boolean = appStateStore.isFavorite('tank-wall-thickness');

  private clearResult(): void {
    this.errors = [];
    this.hasResult = false;
  }

  private inputFromState(): TankWallThicknessInput {
    return {
      pressure: Number(this.pressureText),
      diameter: Number(this.diameterText),
      designTemperature: Number(this.designTemperatureText),
      allowableStress: Number(this.allowableStressText),
      weldEfficiency: Number(this.weldEfficiencyText),
      corrosionAllowance: Number(this.corrosionAllowanceText),
      negativeToleranceAllowance: Number(this.negativeToleranceText),
      material: this.materialText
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

  private toHistoryRecord(result: CalcResult<TankWallThicknessInput, TankWallThicknessOutput>, formattedValue: string): HistoryRecord {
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
              appStateStore.toggleFavorite('tank-wall-thickness');
              this.favorited = appStateStore.isFavorite('tank-wall-thickness');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('储罐壁厚')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text('按 GB 150 内压圆筒公式估算计算厚度、设计厚度和推荐标准板厚。')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        WarningBanner({
          warnings: [
            {
              level: 'warning',
              code: 'TANK_WALL_THICKNESS_SCOPE',
              message: '承压储罐或压力容器壁厚必须由持证设计单位复核；本页仅用于方案阶段内压圆筒初算。'
            }
          ]
        })

        Column({ space: AppSpacing.md }) {
          Text('设计条件')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          this.numberInput('设计压力 P', this.pressureText, 'MPa', 'pressure', (value: string) => {
            this.pressureText = value;
            this.clearResult();
          })
          this.numberInput('内径 D', this.diameterText, 'mm', 'diameter', (value: string) => {
            this.diameterText = value;
            this.clearResult();
          })
          this.numberInput('设计温度', this.designTemperatureText, '°C', 'designTemperature', (value: string) => {
            this.designTemperatureText = value;
            this.clearResult();
          })
          this.numberInput('许用应力', this.allowableStressText, 'MPa', 'allowableStress', (value: string) => {
            this.allowableStressText = value;
            this.clearResult();
          })
          this.numberInput('焊接系数', this.weldEfficiencyText, '', 'weldEfficiency', (value: string) => {
            this.weldEfficiencyText = value;
            this.clearResult();
          })
          this.numberInput('腐蚀裕量 C', this.corrosionAllowanceText, 'mm', 'corrosionAllowance', (value: string) => {
            this.corrosionAllowanceText = value;
            this.clearResult();
          })
          this.numberInput('厚度负偏差 C1', this.negativeToleranceText, 'mm', 'negativeToleranceAllowance', (value: string) => {
            this.negativeToleranceText = value;
            this.clearResult();
          })
          this.textInput('材料', this.materialText, 'material', (value: string) => {
            this.materialText = value;
            this.clearResult();
          })
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Button('计算储罐壁厚')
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

  @Builder
  private textInput(label: string, valueText: string, field: string, onChange: (value: string) => void) {
    Row({ space: AppSpacing.sm }) {
      Text(label)
        .fontSize(14)
        .fontColor(AppColors.textPrimary)
        .width(90)
      TextInput({ text: valueText, placeholder: 'Q345R' })
        .height(40)
        .layoutWeight(1)
        .fontColor(AppColors.textPrimary)
        .placeholderColor(AppColors.textTertiary)
        .onChange(onChange)
      Text('')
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
