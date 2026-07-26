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
} from '../../domain/tools/humid_air_properties/HumidAirProperties';
import {
  HumidAirPropertiesInput,
  HumidAirPropertiesOutput
} from '../../domain/tools/humid_air_properties/HumidAirPropertiesTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing } from '../theme/Tokens';

@Component
export struct HumidAirPropertiesPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State dryBulbTemperatureText: string = `${defaultInput().dryBulbTemperature}`;
  @State relativeHumidityText: string = `${defaultInput().relativeHumidity}`;
  @State pressureText: string = `${defaultInput().pressure}`;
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
  @State favorited: boolean = appStateStore.isFavorite('humid-air-properties');

  private parseRequired(value: string): number {
    return value.trim().length > 0 ? Number(value) : Number.NaN;
  }

  private inputFromState(): HumidAirPropertiesInput {
    return {
      dryBulbTemperature: this.parseRequired(this.dryBulbTemperatureText),
      relativeHumidity: this.parseRequired(this.relativeHumidityText),
      pressure: this.parseRequired(this.pressureText)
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

  private toHistoryRecord(
    result: CalcResult<HumidAirPropertiesInput, HumidAirPropertiesOutput>,
    formattedValue: string
  ): HistoryRecord {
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
    this.errors = [];
    this.hasResult = false;
    this.resultWarnings = [];
    this.resultTrace = [];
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
              appStateStore.toggleFavorite('humid-air-properties');
              this.favorited = appStateStore.isFavorite('humid-air-properties');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('湿空气性质')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text('由干球温度、相对湿度和绝对压力计算一个湿空气状态点。')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        WarningBanner({
          warnings: [{
            level: 'info',
            code: 'STATE_POINT_ONLY',
            message: 'V1 只计算单一状态点，不包含湿球测量修正、混风、盘管、加湿除湿、舒适性或设备选型。'
          }]
        })

        Column({ space: AppSpacing.md }) {
          Text('状态参数')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)
          this.numberInput('干球温度 Tdb', this.dryBulbTemperatureText, 'degC', 'dryBulbTemperature', (value: string) => {
            this.dryBulbTemperatureText = value;
          })
          this.numberInput('相对湿度 RH', this.relativeHumidityText, '%', 'relativeHumidity', (value: string) => {
            this.relativeHumidityText = value;
          })
          this.numberInput('绝对压力 P', this.pressureText, 'kPa(a)', 'pressure', (value: string) => {
            this.pressureText = value;
          })
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Button('计算湿空气性质')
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
        .width(120)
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
