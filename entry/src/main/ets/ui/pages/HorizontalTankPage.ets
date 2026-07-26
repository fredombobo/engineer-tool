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
} from '../../domain/tools/horizontal_tank/HorizontalTank';
import { headTypeName } from '../../domain/tools/horizontal_tank/HorizontalTankData';
import {
  HorizontalTankHeadType,
  HorizontalTankInput,
  HorizontalTankOutput
} from '../../domain/tools/horizontal_tank/HorizontalTankTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing } from '../theme/Tokens';

@Component
export struct HorizontalTankPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State diameterText: string = `${defaultInput().diameter}`;
  @State cylinderLengthText: string = `${defaultInput().cylinderLength}`;
  @State liquidHeightText: string = `${defaultInput().liquidHeight}`;
  @State densityText: string = `${defaultInput().density}`;
  @State headType: HorizontalTankHeadType = defaultInput().headType;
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
  @State favorited: boolean = appStateStore.isFavorite('horizontal-tank');

  private clearResult(): void {
    this.hasResult = false;
    this.errors = [];
  }

  private inputFromState(): HorizontalTankInput {
    return {
      diameter: Number(this.diameterText),
      cylinderLength: Number(this.cylinderLengthText),
      liquidHeight: Number(this.liquidHeightText),
      headType: this.headType,
      density: Number(this.densityText)
    };
  }

  private setHeadType(nextType: HorizontalTankHeadType): void {
    this.headType = nextType;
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

  private toHistoryRecord(result: CalcResult<HorizontalTankInput, HorizontalTankOutput>, formattedValue: string): HistoryRecord {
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
              appStateStore.toggleFavorite('horizontal-tank');
              this.favorited = appStateStore.isFavorite('horizontal-tank');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('卧罐液位-体积')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text('按水平圆柱筒体和封头类型计算当前液位容积、总容积、充装率和库存质量。')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        WarningBanner({
          warnings: [
            {
              level: 'info',
              code: 'HORIZONTAL_TANK_SCOPE',
              message: '尺寸输入单位为 mm；液位从卧罐最低内壁量取，不计内件、接管、支座和安装倾斜。'
            }
          ]
        })

        Column({ space: AppSpacing.md }) {
          Text('罐体尺寸')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          this.numberInput('内径 D', this.diameterText, 'mm', 'diameter', (value: string) => {
            this.diameterText = value;
            this.clearResult();
          })
          this.numberInput('筒体长度 L', this.cylinderLengthText, 'mm', 'cylinderLength', (value: string) => {
            this.cylinderLengthText = value;
            this.clearResult();
          })
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Column({ space: AppSpacing.md }) {
          Text('封头类型')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          Row({ space: AppSpacing.sm }) {
            this.headButton('标准椭圆', 'ellipsoidal')
            this.headButton('碟形', 'dished')
            this.headButton('无封头', 'none')
          }
          .width('100%')

          Text(`当前: ${headTypeName(this.headType)}`)
            .fontSize(12)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Column({ space: AppSpacing.md }) {
          Text('液位与介质')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          this.numberInput('液位 h', this.liquidHeightText, 'mm', 'liquidHeight', (value: string) => {
            this.liquidHeightText = value;
            this.clearResult();
          })
          this.numberInput('密度 rho', this.densityText, 'kg/m3', 'density', (value: string) => {
            this.densityText = value;
            this.clearResult();
          })
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Button('计算卧罐容积')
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
  private headButton(label: string, value: HorizontalTankHeadType) {
    Button(label)
      .height(36)
      .layoutWeight(1)
      .backgroundColor(this.headType === value ? AppColors.brand : AppColors.background)
      .fontColor(this.headType === value ? '#FFFFFF' : AppColors.textPrimary)
      .border({ width: 1, color: this.headType === value ? AppColors.brand : AppColors.border })
      .onClick(() => this.setHeadType(value))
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
