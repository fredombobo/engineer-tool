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
} from '../../domain/tools/vertical_tank/VerticalTank';
import { VerticalTankInput, VerticalTankOutput } from '../../domain/tools/vertical_tank/VerticalTankTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing } from '../theme/Tokens';

@Component
export struct VerticalTankPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State diameterText: string = `${defaultInput().diameter}`;
  @State totalHeightText: string = `${defaultInput().totalHeight}`;
  @State liquidHeightText: string = `${defaultInput().liquidHeight}`;
  @State densityText: string = `${defaultInput().density}`;
  @State concentrationText: string = '';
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
  @State favorited: boolean = appStateStore.isFavorite('vertical-tank');

  private clearResult(): void {
    this.errors = [];
    this.hasResult = false;
  }

  private inputFromState(): VerticalTankInput {
    return {
      diameter: Number(this.diameterText),
      totalHeight: Number(this.totalHeightText),
      liquidHeight: Number(this.liquidHeightText),
      density: Number(this.densityText),
      concentration: this.optionalNumber(this.concentrationText)
    };
  }

  private optionalNumber(text: string): number | undefined {
    const normalized = text.trim();
    return normalized.length > 0 ? Number(normalized) : undefined;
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

  private toHistoryRecord(result: CalcResult<VerticalTankInput, VerticalTankOutput>, formattedValue: string): HistoryRecord {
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
              appStateStore.toggleFavorite('vertical-tank');
              this.favorited = appStateStore.isFavorite('vertical-tank');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('立罐体积计算')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text('按竖直圆柱罐计算总容积、当前液位容积、库存质量和有效成分质量。')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        WarningBanner({
          warnings: [
            {
              level: 'info',
              code: 'VERTICAL_CYLINDER_SCOPE',
              message: 'V=pi*(D/2)^2*H；暂不计椭圆封头、锥底、内件或罐底死角体积。'
            }
          ]
        })

        Column({ space: AppSpacing.md }) {
          Text('罐体尺寸')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          this.numberInput('内径 D', this.diameterText, 'm', 'diameter', (value: string) => {
            this.diameterText = value;
            this.clearResult();
          })
          this.numberInput('直筒段内高 H', this.totalHeightText, 'm', 'totalHeight', (value: string) => {
            this.totalHeightText = value;
            this.clearResult();
          })
          this.numberInput('直筒段液位 h', this.liquidHeightText, 'm', 'liquidHeight', (value: string) => {
            this.liquidHeightText = value;
            this.clearResult();
          })
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Column({ space: AppSpacing.md }) {
          Text('介质信息')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          this.numberInput('密度 rho', this.densityText, 'kg/m3', 'density', (value: string) => {
            this.densityText = value;
            this.clearResult();
          })
          this.numberInput('质量分数', this.concentrationText, 'wt% 可空', 'concentration', (value: string) => {
            this.concentrationText = value;
            this.clearResult();
          })
          Text('留空时只计算库存总质量，不假定有效成分为 100 wt%。')
            .fontSize(12)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Button('计算立罐体积')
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
        .width(76)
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
