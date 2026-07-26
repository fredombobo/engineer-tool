import {
  CalcResult, CalcWarning, FormattedSecondaryResult, HistoryRecord, ValidationIssue
} from '../../domain/core/Models';
import {
  calculate, defaultInput, format, formatInputSummary, getModes, validate
} from '../../domain/tools/three_phase_power/ThreePhasePower';
import { ThreePhaseModeOption } from '../../domain/tools/three_phase_power/ThreePhasePowerData';
import {
  ThreePhasePowerInput, ThreePhasePowerMode, ThreePhasePowerOutput
} from '../../domain/tools/three_phase_power/ThreePhasePowerTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { selectOption } from '../components/SelectOptions';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing, getSelectArrowModifier } from '../theme/Tokens';

@Component
export struct ThreePhasePowerPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State modeIndex: number = 0;
  @State lineVoltageText: string = `${defaultInput().lineVoltage}`;
  @State currentText: string = `${defaultInput().current}`;
  @State outputPowerText: string = `${defaultInput().outputPower}`;
  @State powerFactorText: string = `${defaultInput().powerFactor}`;
  @State efficiencyText: string = `${defaultInput().efficiency}`;
  @State lineLengthText: string = `${defaultInput().lineLength}`;
  @State resistanceText: string = `${defaultInput().resistance}`;
  @State reactanceText: string = `${defaultInput().reactance}`;
  @State maxVoltageDropText: string = `${defaultInput().maxVoltageDrop}`;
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
  @State favorited: boolean = appStateStore.isFavorite('three-phase-power');

  private modes(): ThreePhaseModeOption[] {
    return getModes();
  }

  private currentMode(): ThreePhasePowerMode {
    return this.modeIndex === 1 ? 'output_power_to_current' : 'current_to_power';
  }

  private parseRequired(value: string): number {
    return value.trim().length > 0 ? Number(value) : Number.NaN;
  }

  private inputFromState(): ThreePhasePowerInput {
    return {
      mode: this.currentMode(),
      lineVoltage: this.parseRequired(this.lineVoltageText),
      current: this.parseRequired(this.currentText),
      outputPower: this.parseRequired(this.outputPowerText),
      powerFactor: this.parseRequired(this.powerFactorText),
      efficiency: this.parseRequired(this.efficiencyText),
      lineLength: this.parseRequired(this.lineLengthText),
      resistance: this.parseRequired(this.resistanceText),
      reactance: this.parseRequired(this.reactanceText),
      maxVoltageDrop: this.parseRequired(this.maxVoltageDropText)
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

  private toHistoryRecord(result: CalcResult<ThreePhasePowerInput, ThreePhasePowerOutput>, value: string): HistoryRecord {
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
              appStateStore.toggleFavorite('three-phase-power');
              this.favorited = appStateStore.isFavorite('three-phase-power');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('三相电功率').fontSize(24).fontWeight(FontWeight.Bold).fontColor(AppColors.textPrimary)
          Text('平衡三相功率/电流换算与用户给定线路阻抗的电压降筛查。')
            .fontSize(14).fontColor(AppColors.textSecondary)
        }
        .width('100%').alignItems(HorizontalAlign.Start)

        WarningBanner({ warnings: [{
          level: 'warning', code: 'ELECTRICAL_SCOPE',
          message: '不替代电缆载流量、短路、保护整定、谐波、不平衡、接地及适用电气规范设计。'
        }] })

        Column({ space: AppSpacing.md }) {
          Text('计算方向').fontSize(15).fontWeight(FontWeight.Medium).fontColor(AppColors.textPrimary)
          Select(this.modes().map((item: ThreePhaseModeOption) => selectOption(item.name)))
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
          Text('负载与线路').fontSize(15).fontWeight(FontWeight.Medium).fontColor(AppColors.textPrimary)
          this.numberInput('线电压 U', this.lineVoltageText, 'V', 'lineVoltage', (value: string) => {
            this.lineVoltageText = value;
          })
          if (this.currentMode() === 'current_to_power') {
            this.numberInput('线电流 I', this.currentText, 'A', 'current', (value: string) => {
              this.currentText = value;
            })
          } else {
            this.numberInput('目标输出功率', this.outputPowerText, 'kW', 'outputPower', (value: string) => {
              this.outputPowerText = value;
            })
          }
          this.numberInput('功率因数 PF', this.powerFactorText, '0..1', 'powerFactor', (value: string) => {
            this.powerFactorText = value;
          })
          this.numberInput('设备效率 eta', this.efficiencyText, '%', 'efficiency', (value: string) => {
            this.efficiencyText = value;
          })
          this.numberInput('线路单程长度', this.lineLengthText, 'm', 'lineLength', (value: string) => {
            this.lineLengthText = value;
          })
          this.numberInput('每相电阻 R', this.resistanceText, 'ohm/km', 'resistance', (value: string) => {
            this.resistanceText = value;
          })
          this.numberInput('每相电抗 X', this.reactanceText, 'ohm/km', 'reactance', (value: string) => {
            this.reactanceText = value;
          })
          this.numberInput('允许电压降', this.maxVoltageDropText, '%', 'maxVoltageDrop', (value: string) => {
            this.maxVoltageDropText = value;
          })
        }
        .width('100%').padding(AppSpacing.lg).backgroundColor(AppColors.surface)
        .borderRadius(8).border({ width: 1, color: AppColors.border })

        Button('计算三相功率')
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
      Text(label).fontSize(14).fontColor(AppColors.textPrimary).width(120)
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
