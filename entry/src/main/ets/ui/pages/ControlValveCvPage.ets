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
  getMediaPresets,
  inputFromPreset,
  validate
} from '../../domain/tools/control_valve_cv/ControlValveCv';
import {
  ControlValveCvInput,
  ControlValveCvOutput,
  ControlValveMediaPreset,
  FluidPhase
} from '../../domain/tools/control_valve_cv/ControlValveCvTypes';
import { DryGasId, GasHumidityMode } from '../../domain/shared/gas_condition/GasConditionTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { selectOption } from '../components/SelectOptions';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing, getSelectArrowModifier } from '../theme/Tokens';

@Component
export struct ControlValveCvPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State presetIndex: number = 0;
  @State presetModified: boolean = false;
  @State phase: FluidPhase = defaultInput().phase;
  @State flowText: string = `${defaultInput().flow}`;
  @State p1Text: string = `${defaultInput().p1}`;
  @State p2Text: string = `${defaultInput().p2}`;
  @State t1Text: string = `${defaultInput().t1}`;
  @State sgText: string = `${defaultInput().sg}`;
  @State pvText: string = `${defaultInput().pv}`;
  @State pcText: string = `${defaultInput().pc}`;
  @State flText: string = `${defaultInput().fl}`;
  @State xTText: string = `${defaultInput().xT || 0.72}`;
  @State mwText: string = `${defaultInput().mw || 29}`;
  @State kText: string = `${defaultInput().k || 1.4}`;
  @State superheatText: string = `${defaultInput().superheat || 0}`;
  @State gasIndex: number = 0;
  @State humidityIndex: number = 0;
  @State temperatureCText: string = '20';
  @State relativeHumidityText: string = '50';
  @State extraSteamText: string = '0.2';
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
  @State favorited: boolean = appStateStore.isFavorite('control-valve-cv');

  private presets(): ControlValveMediaPreset[] {
    return getMediaPresets();
  }

  private currentPreset(): ControlValveMediaPreset {
    return this.presets()[this.presetIndex] || this.presets()[0];
  }

  private gasLabels(): string[] {
    return ['空气', '氮气 N₂', '氧气 O₂', '氢气 H₂', '氯气 Cl₂'];
  }

  private gasId(): DryGasId {
    if (this.gasIndex === 1) return 'nitrogen';
    if (this.gasIndex === 2) return 'oxygen';
    if (this.gasIndex === 3) return 'hydrogen';
    if (this.gasIndex === 4) return 'chlorine';
    return 'air';
  }

  private gasIndexFor(gasId: DryGasId | undefined): number {
    if (gasId === 'nitrogen') return 1;
    if (gasId === 'oxygen') return 2;
    if (gasId === 'hydrogen') return 3;
    if (gasId === 'chlorine') return 4;
    return 0;
  }

  private humidityMode(): GasHumidityMode {
    if (this.humidityIndex === 1) return 'saturated-rh';
    if (this.humidityIndex === 2) return 'extra-steam';
    if (this.humidityIndex === 3) return 'both';
    return 'dry';
  }

  private humidityLabels(): string[] {
    return ['干气', '相对湿度', '额外饱和蒸汽', '相对湿度 + 额外饱和蒸汽'];
  }

  private applyPreset(index: number): void {
    const selected = this.presets()[index] || this.presets()[0];
    const input = inputFromPreset(selected);
    this.presetIndex = index;
    this.presetModified = false;
    this.phase = input.phase;
    this.flowText = `${input.flow}`;
    this.p1Text = `${input.p1}`;
    this.p2Text = `${input.p2}`;
    this.t1Text = `${input.t1}`;
    this.sgText = this.optionalText(input.sg, '1');
    this.pvText = this.optionalText(input.pv, '0');
    this.pcText = this.optionalText(input.pc, '0');
    this.flText = this.optionalText(input.fl, '0.9');
    this.xTText = this.optionalText(input.xT, input.phase === 'steam' ? '0.70' : '0.72');
    this.mwText = this.optionalText(input.mw, input.phase === 'steam' ? '18.015' : '29');
    this.kText = this.optionalText(input.k, input.phase === 'steam' ? '1.33' : '1.4');
    this.superheatText = this.optionalText(input.superheat, '0');
    if (input.phase === 'gas') {
      this.gasIndex = this.gasIndexFor(input.gasId);
      this.temperatureCText = this.optionalText(input.temperatureC, '20');
    }
    this.clearResult();
  }

  private switchPhase(nextPhase: FluidPhase): void {
    if (nextPhase === this.phase) {
      return;
    }
    this.phase = nextPhase;
    this.presetModified = true;
    if (nextPhase === 'liquid') {
      this.sgText = this.sgText.length > 0 ? this.sgText : '1';
      this.pvText = this.pvText.length > 0 ? this.pvText : '2.34';
      this.pcText = this.pcText.length > 0 ? this.pcText : '22064';
      this.flText = '0.9';
    } else if (nextPhase === 'gas') {
      this.gasIndex = 0;
      this.temperatureCText = '20';
      this.humidityIndex = 0;
      this.xTText = '0.72';
    } else {
      this.mwText = '18.015';
      this.kText = this.kText.length > 0 ? this.kText : '1.33';
      this.superheatText = this.superheatText.length > 0 ? this.superheatText : '0';
      this.xTText = '0.70';
    }
    this.clearResult();
  }

  private inputFromState(): ControlValveCvInput {
    const temperatureC = this.requiredNumber(this.temperatureCText);
    const input: ControlValveCvInput = {
      phase: this.phase,
      flow: Number(this.flowText),
      p1: Number(this.p1Text),
      p2: Number(this.p2Text),
      t1: this.phase === 'gas' ? temperatureC + 273.15 : Number(this.t1Text),
      mediumId: this.presetModified ? undefined : this.currentPreset().id
    };
    if (this.phase === 'liquid') {
      input.sg = Number(this.sgText);
      input.pv = this.optionalNumber(this.pvText);
      input.pc = this.optionalNumber(this.pcText);
      input.fl = this.optionalNumber(this.flText);
    } else if (this.phase === 'gas') {
      const humidityMode = this.humidityMode();
      input.gasId = this.gasId();
      input.temperatureC = temperatureC;
      input.humidityMode = humidityMode;
      input.xT = this.optionalNumber(this.xTText);
      if (humidityMode === 'saturated-rh' || humidityMode === 'both') {
        input.relativeHumidityPercent = this.requiredNumber(this.relativeHumidityText);
      }
      if (humidityMode === 'extra-steam' || humidityMode === 'both') {
        input.extraSteamKgH = this.requiredNumber(this.extraSteamText);
      }
    } else {
      input.mw = Number(this.mwText);
      input.k = this.optionalNumber(this.kText);
      input.xT = this.optionalNumber(this.xTText);
      input.superheat = this.optionalNumber(this.superheatText);
    }
    return input;
  }

  private recalculate(): void {
    const input = this.inputFromState();
    const validation = validate(input);
    this.errors = validation.errors;
    if (!validation.valid) {
      this.clearCalculatedValues();
      return;
    }

    try {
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
    } catch (error) {
      this.clearCalculatedValues();
      this.errors = [{ field: 'calculation', code: 'CALCULATION_REJECTED', message: `${error}` }];
    }
  }

  private toHistoryRecord(result: CalcResult<ControlValveCvInput, ControlValveCvOutput>, formattedValue: string): HistoryRecord {
    return {
      id: `${result.toolId}-${result.createdAt}`,
      toolId: result.toolId,
      toolName: result.title,
      inputSummary: formatInputSummary(result.inputs),
      resultSummary: formattedValue,
      createdAt: result.createdAt
    };
  }

  private optionalNumber(text: string): number | undefined {
    if (text.length === 0) {
      return undefined;
    }
    return Number(text);
  }

  private requiredNumber(text: string): number {
    return text.trim().length > 0 ? Number(text) : Number.NaN;
  }

  private clearResult(): void {
    this.errors = [];
    this.clearCalculatedValues();
  }

  private clearCalculatedValues(): void {
    this.hasResult = false;
    this.secondaryResults = [];
    this.resultSource = '';
    this.resultWarnings = [];
    this.resultTrace = [];
  }

  private markPresetModified(): void {
    this.presetModified = true;
    this.clearResult();
  }

  private optionalText(value: number | undefined, fallback: string): string {
    return value !== undefined && Number.isFinite(value) ? `${value}` : fallback;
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
              appStateStore.toggleFavorite('control-valve-cv');
              this.favorited = appStateStore.isFavorite('control-valve-cv');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('调节阀 Cv 计算')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text('按 ISA 75.01.01 液体、气体、蒸汽三工况估算调节阀 Cv 值。')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        WarningBanner({
          warnings: [
            {
              level: 'warning',
              code: 'VALVE_SELECTION_SCOPE',
              message: 'Cv 只是一项选型输入，最终阀门口径、开度、噪声、空化、闪蒸、材质和泄漏等级必须结合厂家数据复核。'
            }
          ]
        })

        Column({ space: AppSpacing.md }) {
          Text('介质预设')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          Select(this.presets().map((item: ControlValveMediaPreset) => selectOption(item.name)))
            .selected(this.presetIndex)
            .value(this.presetModified ? '自定义' : this.currentPreset().name)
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
          Text('工况类型')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)
          Row({ space: AppSpacing.sm }) {
            this.phaseButton('液体', 'liquid')
            this.phaseButton('气体', 'gas')
            this.phaseButton('蒸汽', 'steam')
          }
          .width('100%')
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Column({ space: AppSpacing.md }) {
          Text('工艺参数')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          this.numberInput(this.phase === 'gas' ? '干气质量流量' : '质量流量 W', this.flowText, 'kg/h', 'flow', (value: string) => {
            this.flowText = value;
            this.markPresetModified();
          })
          this.numberInput('上游压力 P1', this.p1Text, 'kPa(abs)', 'p1', (value: string) => {
            this.p1Text = value;
            this.markPresetModified();
          })
          this.numberInput('下游压力 P2', this.p2Text, 'kPa(abs)', 'p2', (value: string) => {
            this.p2Text = value;
            this.markPresetModified();
          })
          if (this.phase === 'gas') {
            this.numberInput('气体温度', this.temperatureCText, '°C', 'temperatureC', (value: string) => {
              this.temperatureCText = value;
              this.markPresetModified();
            })
          } else {
            this.numberInput('上游温度 T1', this.t1Text, 'K', 't1', (value: string) => {
              this.t1Text = value;
              this.markPresetModified();
            })
          }
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        if (this.phase === 'liquid') {
          Column({ space: AppSpacing.md }) {
            Text('液体参数')
              .fontSize(15)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppColors.textPrimary)
            this.numberInput('相对密度 SG', this.sgText, '', 'sg', (value: string) => {
              this.sgText = value;
              this.markPresetModified();
            })
            this.numberInput('蒸汽压 Pv', this.pvText, 'kPa(abs)', 'pv', (value: string) => {
              this.pvText = value;
              this.markPresetModified();
            })
            this.numberInput('临界压力 Pc', this.pcText, 'kPa(abs)', 'pc', (value: string) => {
              this.pcText = value;
              this.markPresetModified();
            })
            this.numberInput('压力恢复系数 FL', this.flText, '', 'fl', (value: string) => {
              this.flText = value;
              this.markPresetModified();
            })
          }
          .width('100%')
          .padding(AppSpacing.lg)
          .backgroundColor(AppColors.surface)
          .borderRadius(8)
          .border({ width: 1, color: AppColors.border })
        }

        if (this.phase === 'gas') {
          Column({ space: AppSpacing.md }) {
            Text('气体参数')
              .fontSize(15)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppColors.textPrimary)
            this.selector('气体', this.gasLabels(), this.gasIndex, (index: number) => {
              this.gasIndex = index;
              this.markPresetModified();
            })
            this.selector('含湿模式', this.humidityLabels(), this.humidityIndex, (index: number) => {
              this.humidityIndex = index;
              this.markPresetModified();
            })
            if (this.humidityIndex === 1 || this.humidityIndex === 3) {
              this.numberInput('相对湿度', this.relativeHumidityText, '%', 'relativeHumidityPercent', (value: string) => {
                this.relativeHumidityText = value;
                this.markPresetModified();
              })
            }
            if (this.humidityIndex === 2 || this.humidityIndex === 3) {
              this.numberInput('额外饱和蒸汽', this.extraSteamText, 'kg/h', 'extraSteamKgH', (value: string) => {
                this.extraSteamText = value;
                this.markPresetModified();
              })
            }
            this.numberInput('压差比系数 xT', this.xTText, '', 'xT', (value: string) => {
              this.xTText = value;
              this.markPresetModified();
            })
          }
          .width('100%')
          .padding(AppSpacing.lg)
          .backgroundColor(AppColors.surface)
          .borderRadius(8)
          .border({ width: 1, color: AppColors.border })
        }

        if (this.phase === 'steam') {
          Column({ space: AppSpacing.md }) {
            Text('蒸汽参数')
              .fontSize(15)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppColors.textPrimary)
            this.numberInput('分子量 MW', this.mwText, 'g/mol', 'mw', (value: string) => {
              this.mwText = value;
              this.markPresetModified();
            })
            this.numberInput('比热比 k', this.kText, '', 'k', (value: string) => {
              this.kText = value;
              this.markPresetModified();
            })
            this.numberInput('压差比系数 xT', this.xTText, '', 'xT', (value: string) => {
              this.xTText = value;
              this.markPresetModified();
            })
            this.numberInput('过热度', this.superheatText, 'K', 'superheat', (value: string) => {
              this.superheatText = value;
              this.markPresetModified();
            })
          }
          .width('100%')
          .padding(AppSpacing.lg)
          .backgroundColor(AppColors.surface)
          .borderRadius(8)
          .border({ width: 1, color: AppColors.border })
        }

        Button('计算 Cv')
          .width('100%')
          .height(44)
          .backgroundColor(AppColors.brand)
          .fontColor('#FFFFFF')
          .onClick(() => this.recalculate())

        if (this.firstErrorFor('calculation').length > 0) {
          Text(this.firstErrorFor('calculation'))
            .fontSize(12)
            .fontColor(AppColors.danger)
            .width('100%')
        }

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
  private phaseButton(label: string, value: FluidPhase) {
    Button(label)
      .height(40)
      .layoutWeight(1)
      .backgroundColor(this.phase === value ? AppColors.brand : AppColors.background)
      .fontColor(this.phase === value ? '#FFFFFF' : AppColors.textPrimary)
      .onClick(() => this.switchPhase(value))
  }

  @Builder
  private selector(label: string, labels: string[], selectedIndex: number, onSelect: (index: number) => void) {
    Row({ space: AppSpacing.sm }) {
      Text(label)
        .fontSize(14)
        .fontColor(AppColors.textPrimary)
        .width(124)
      Select(labels.map((item: string) => selectOption(item)))
        .selected(selectedIndex)
        .value(labels[selectedIndex])
        .layoutWeight(1)
        .fontColor(AppColors.textPrimary)
        .selectedOptionFontColor(AppColors.textPrimary)
        .optionFontColor(AppColors.textPrimary)
        .selectedOptionBgColor(AppColors.accentSurface)
        .optionBgColor(AppColors.surface)
        .menuBackgroundColor(AppColors.surface)
        .arrowModifier(getSelectArrowModifier())
        .onSelect((index: number) => {
          onSelect(index);
          this.clearResult();
        })
    }
    .width('100%')
  }

  @Builder
  private numberInput(label: string, valueText: string, unit: string, field: string, onChange: (value: string) => void) {
    Row({ space: AppSpacing.sm }) {
      Text(label)
        .fontSize(14)
        .fontColor(AppColors.textPrimary)
        .width(124)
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
