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
  queryModeOptions,
  validate
} from '../../domain/tools/saturated_steam/SaturatedSteam';
import {
  SaturatedSteamInput,
  SaturatedSteamOutput,
  SteamQueryModeOption
} from '../../domain/tools/saturated_steam/SaturatedSteamTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { selectOption } from '../components/SelectOptions';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing, getSelectArrowModifier } from '../theme/Tokens';

@Component
export struct SaturatedSteamPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State modeIndex: number = 0;
  @State valueText: string = `${defaultInput().value}`;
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
  @State favorited: boolean = appStateStore.isFavorite('saturated-steam');

  private modes(): SteamQueryModeOption[] {
    return queryModeOptions();
  }

  private currentMode(): SteamQueryModeOption {
    return this.modes()[this.modeIndex] || this.modes()[0];
  }

  private applyMode(index: number): void {
    this.modeIndex = index;
    this.valueText = `${this.currentMode().defaultValue}`;
    this.errors = [];
    this.hasResult = false;
  }

  private inputFromState(): SaturatedSteamInput {
    return {
      mode: this.currentMode().mode,
      value: Number(this.valueText)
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

  private toHistoryRecord(result: CalcResult<SaturatedSteamInput, SaturatedSteamOutput>, formattedValue: string): HistoryRecord {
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
              appStateStore.toggleFavorite('saturated-steam');
              this.favorited = appStateStore.isFavorite('saturated-steam');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('饱和蒸汽性质')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text('按饱和压力或饱和温度查询温度、压力、焓、汽化潜热、密度和比容。')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        WarningBanner({
          warnings: [
            {
              level: 'info',
              code: 'STEAM_SCOPE',
              message: 'V1 使用离散饱和蒸汽表线性插值，压力按绝对压力处理；接近临界点或用于设备定型时应复核高精度蒸汽表。'
            }
          ]
        })

        Column({ space: AppSpacing.md }) {
          Text('查询模式')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)
          Select(this.modes().map((item: SteamQueryModeOption) => selectOption(item.name)))
            .selected(this.modeIndex)
            .value(this.currentMode().name)
            .fontColor(AppColors.textPrimary)
            .selectedOptionFontColor(AppColors.textPrimary)
            .optionFontColor(AppColors.textPrimary)
            .selectedOptionBgColor(AppColors.accentSurface)
            .optionBgColor(AppColors.surface)
            .menuBackgroundColor(AppColors.surface)
            .arrowModifier(getSelectArrowModifier())
            .onSelect((index: number) => this.applyMode(index))
          Text(this.currentMode().note)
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
          Text('查询条件')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)
          this.numberInput(this.currentMode().valueLabel, this.valueText, this.currentMode().unit, 'value', (value: string) => {
            this.valueText = value;
            this.clearResult();
          })
          Text('数据范围: 0.001~22.064 MPa / 6.97~373.95 degC')
            .fontSize(12)
            .fontColor(AppColors.textSecondary)
            .width('100%')
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Button('查询饱和蒸汽性质')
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
