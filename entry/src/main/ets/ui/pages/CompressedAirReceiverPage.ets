import {
  CalcResult, CalcWarning, FormattedSecondaryResult, HistoryRecord, ValidationIssue
} from '../../domain/core/Models';
import {
  calculate, defaultInput, format, formatInputSummary, getModes, validate
} from '../../domain/tools/compressed_air_receiver/CompressedAirReceiver';
import { CompressedAirModeOption } from '../../domain/tools/compressed_air_receiver/CompressedAirReceiverData';
import {
  CompressedAirMode, CompressedAirReceiverInput, CompressedAirReceiverOutput
} from '../../domain/tools/compressed_air_receiver/CompressedAirReceiverTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { selectOption } from '../components/SelectOptions';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing, getSelectArrowModifier } from '../theme/Tokens';

@Component
export struct CompressedAirReceiverPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State modeIndex: number = 0;
  @State receiverVolumeText: string = `${defaultInput().receiverVolume}`;
  @State highPressureText: string = `${defaultInput().highPressure}`;
  @State lowPressureText: string = `${defaultInput().lowPressure}`;
  @State durationText: string = `${defaultInput().duration}`;
  @State standardFlowText: string = `${defaultInput().standardFlow}`;
  @State gasTemperatureText: string = `${defaultInput().gasTemperature}`;
  @State standardTemperatureText: string = `${defaultInput().standardTemperature}`;
  @State standardPressureText: string = `${defaultInput().standardPressure}`;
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
  @State favorited: boolean = appStateStore.isFavorite('compressed-air-receiver');

  private modes(): CompressedAirModeOption[] {
    return getModes();
  }

  private currentMode(): CompressedAirMode {
    if (this.modeIndex === 1) {
      return 'receiver_size';
    }
    if (this.modeIndex === 2) {
      return 'pressure_decay_leak';
    }
    return 'available_storage';
  }

  private parseRequired(value: string): number {
    return value.trim().length > 0 ? Number(value) : Number.NaN;
  }

  private inputFromState(): CompressedAirReceiverInput {
    return {
      mode: this.currentMode(),
      receiverVolume: this.parseRequired(this.receiverVolumeText),
      highPressure: this.parseRequired(this.highPressureText),
      lowPressure: this.parseRequired(this.lowPressureText),
      duration: this.parseRequired(this.durationText),
      standardFlow: this.parseRequired(this.standardFlowText),
      gasTemperature: this.parseRequired(this.gasTemperatureText),
      standardTemperature: this.parseRequired(this.standardTemperatureText),
      standardPressure: this.parseRequired(this.standardPressureText)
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
    const result = calculate(input);
    const formatted = format(result);
    this.hasResult = true;
    this.primaryLabel = formatted.primary.label;
    this.primaryValue = formatted.primary.value;
    this.primaryUnit = formatted.primary.unit;
    this.primaryStatus = formatted.primary.statusText;
    this.secondaryResults = formatted.secondary;
    this.resultSource = formatted.source;
    this.resultTrace = formatted.trace;
    this.resultWarnings = result.warnings;
    appStateStore.addHistory(this.toHistoryRecord(result, `${formatted.primary.value} ${formatted.primary.unit}`));
    this.onStateChange();
  }

  private toHistoryRecord(
    result: CalcResult<CompressedAirReceiverInput, CompressedAirReceiverOutput>, value: string
  ): HistoryRecord {
    return {
      id: `${result.toolId}-${result.createdAt}`,
      toolId: result.toolId,
      toolName: result.title,
      inputSummary: formatInputSummary(result.inputs),
      resultSummary: value,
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
            .height(34).fontColor(AppColors.brandDark).backgroundColor(AppColors.surfaceSubtle)
            .border({ width: 1, color: AppColors.border }).borderRadius(6)
            .onClick(() => this.onBack())
          Blank()
          Button(this.favorited ? '\u5DF2\u6536\u85CF' : '\u6536\u85CF')
            .height(34).fontColor(AppColors.brandDark)
            .backgroundColor(this.favorited ? AppColors.accentSurface : AppColors.surfaceSubtle)
            .border({ width: 1, color: AppColors.border }).borderRadius(6)
            .onClick(() => {
              appStateStore.toggleFavorite('compressed-air-receiver');
              this.favorited = appStateStore.isFavorite('compressed-air-receiver');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('压缩空气储气与泄漏').fontSize(24).fontWeight(FontWeight.Bold).fontColor(AppColors.textPrimary)
          Text('按自定义标准状态计算可用储气量、反算储气罐容积或估算隔离压降泄漏。')
            .fontSize(14).fontColor(AppColors.textSecondary)
        }
        .width('100%').alignItems(HorizontalAlign.Start)

        WarningBanner({ warnings: [{
          level: 'warning', code: 'ABSOLUTE_PRESSURE_SCOPE',
          message: '高低压力必须输入绝对压力 kPa(a)。本页仅作等温理想气体筛查，不替代压力容器、空压机、安全阀或管网设计。'
        }] })

        Column({ space: AppSpacing.md }) {
          Text('计算模式').fontSize(15).fontWeight(FontWeight.Medium).fontColor(AppColors.textPrimary)
          Select(this.modes().map((item: CompressedAirModeOption) => selectOption(item.name)))
            .selected(this.modeIndex).value(this.modes()[this.modeIndex].name)
            .fontColor(AppColors.textPrimary)
            .selectedOptionFontColor(AppColors.textPrimary).optionFontColor(AppColors.textPrimary)
            .selectedOptionBgColor(AppColors.accentSurface).optionBgColor(AppColors.surface)
            .menuBackgroundColor(AppColors.surface).arrowModifier(getSelectArrowModifier())
            .onSelect((index: number) => {
              this.modeIndex = index;
              this.clearResult();
            })
        }
        .width('100%').padding(AppSpacing.lg).backgroundColor(AppColors.surface)
        .borderRadius(8).border({ width: 1, color: AppColors.border })

        Column({ space: AppSpacing.md }) {
          Text('储气过程').fontSize(15).fontWeight(FontWeight.Medium).fontColor(AppColors.textPrimary)
          if (this.currentMode() !== 'receiver_size') {
            this.numberInput('系统有效容积', this.receiverVolumeText, 'm3', 'receiverVolume', (value: string) => {
              this.receiverVolumeText = value;
            })
          }
          if (this.currentMode() === 'receiver_size') {
            this.numberInput('标准状态需求流量', this.standardFlowText, 'Sm3/min', 'standardFlow', (value: string) => {
              this.standardFlowText = value;
            })
          }
          this.numberInput('高压 P_high', this.highPressureText, 'kPa(a)', 'highPressure', (value: string) => {
            this.highPressureText = value;
          })
          this.numberInput('低压 P_low', this.lowPressureText, 'kPa(a)', 'lowPressure', (value: string) => {
            this.lowPressureText = value;
          })
          if (this.currentMode() !== 'available_storage') {
            this.numberInput('持续/压降时间', this.durationText, 's', 'duration', (value: string) => {
              this.durationText = value;
            })
          }
          this.numberInput('罐内平均气温', this.gasTemperatureText, 'degC', 'gasTemperature', (value: string) => {
            this.gasTemperatureText = value;
          })
        }
        .width('100%').padding(AppSpacing.lg).backgroundColor(AppColors.surface)
        .borderRadius(8).border({ width: 1, color: AppColors.border })

        Column({ space: AppSpacing.md }) {
          Text('标准状态定义').fontSize(15).fontWeight(FontWeight.Medium).fontColor(AppColors.textPrimary)
          this.numberInput('标准温度', this.standardTemperatureText, 'degC', 'standardTemperature', (value: string) => {
            this.standardTemperatureText = value;
          })
          this.numberInput('标准绝对压力', this.standardPressureText, 'kPa(a)', 'standardPressure', (value: string) => {
            this.standardPressureText = value;
          })
        }
        .width('100%').padding(AppSpacing.lg).backgroundColor(AppColors.surface)
        .borderRadius(8).border({ width: 1, color: AppColors.border })

        Button('计算压缩空气储气')
          .width('100%').height(44).backgroundColor(AppColors.brand).fontColor('#FFFFFF')
          .onClick(() => this.recalculate())

        if (this.hasResult) {
          ResultCard({
            label: this.primaryLabel, value: this.primaryValue, unit: this.primaryUnit,
            statusText: this.primaryStatus, secondary: this.secondaryResults, source: this.resultSource
          })
          WarningBanner({ warnings: this.resultWarnings })
          FormulaTrace({ trace: this.resultTrace })
        }
      }
      .width('100%').padding(AppSpacing.lg)
    }
    .width('100%').height('100%').align(Alignment.TopStart).backgroundColor(AppColors.background)
  }

  @Builder
  private numberInput(label: string, valueText: string, unit: string, field: string, onChange: (value: string) => void) {
    Row({ space: AppSpacing.sm }) {
      Text(label).fontSize(14).fontColor(AppColors.textPrimary).width(128)
      TextInput({ text: valueText, placeholder: unit })
        .type(InputType.NUMBER_DECIMAL).height(40).layoutWeight(1)
        .fontColor(AppColors.textPrimary).placeholderColor(AppColors.textTertiary)
        .onChange((value: string) => {
          onChange(value);
          this.clearResult();
        })
      Text(unit).fontSize(13).fontColor(AppColors.textSecondary).width(72)
    }
    .width('100%')
    if (this.firstErrorFor(field).length > 0) {
      Text(this.firstErrorFor(field)).fontSize(12).fontColor(AppColors.danger).width('100%')
    }
  }
}
