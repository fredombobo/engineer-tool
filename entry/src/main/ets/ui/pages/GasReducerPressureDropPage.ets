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
} from '../../domain/tools/gas_reducer_pressure_drop/GasReducerPressureDrop';
import {
  GasReducerFlowBasis,
  GasReducerGasId,
  GasReducerHumidityMode,
  GasReducerInput,
  GasReducerMode,
  GasReducerOutput,
  GasReducerPressureBand,
  GasReducerStageInput
} from '../../domain/tools/gas_reducer_pressure_drop/GasReducerPressureDropTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { selectOption } from '../components/SelectOptions';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing, getSelectArrowModifier } from '../theme/Tokens';

@Component
export struct GasReducerPressureDropPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State gasIndex: number = 1;
  @State pressureBandIndex: number = 0;
  @State flowBasisIndex: number = 1;
  @State humidityIndex: number = 0;
  @State modeIndex: number = 0;
  @State directionIndex: number = 0;
  @State stageCountIndex: number = 0;
  @State inletDnIndex: number = 7;
  @State middleDnIndex: number = 6;
  @State outletDnIndex: number = 5;
  @State inletPressureText: string = `${defaultInput().inletPressure}`;
  @State temperatureText: string = `${defaultInput().temperatureC}`;
  @State atmosphereText: string = `${defaultInput().localAtmosphericPressureKPa}`;
  @State flowText: string = `${defaultInput().flow}`;
  @State standardTemperatureText: string = '0';
  @State relativeHumidityText: string = '0.5';
  @State extraSteamText: string = '0.5';
  @State inletDiameterText: string = '80';
  @State middleDiameterText: string = '65';
  @State outletDiameterText: string = '50';
  @State lengthText: string = '50';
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
  @State favorited: boolean = appStateStore.isFavorite('gas-reducer-pressure-drop');

  private gasLabels(): string[] {
    return ['氯气 Cl₂', '氢气 H₂', '氧气 O₂'];
  }

  private bandLabels(): string[] {
    return ['低压 0~50 kPag', '高压 1~16 barg'];
  }

  private flowBasisLabels(): string[] {
    return ['质量流量 kg/h', '干气标准流量 Nm³/h', '入口实际流量 m³/h'];
  }

  private humidityLabels(): string[] {
    return ['干气', '相对湿度', '额外蒸汽', '相对湿度 + 额外蒸汽'];
  }

  private modeLabels(): string[] {
    return ['GB 默认大小头', '实际锥形', '突变缩放'];
  }

  private directionLabels(): string[] {
    return ['缩径', '扩径'];
  }

  private stageLabels(): string[] {
    return ['单级', '两级'];
  }

  private dnValues(): number[] {
    return [15, 20, 25, 32, 40, 50, 65, 80, 100, 125, 150, 200, 250, 300, 350, 400, 450, 500, 600];
  }

  private gasId(): GasReducerGasId {
    if (this.gasIndex === 0) return 'chlorine';
    if (this.gasIndex === 2) return 'oxygen';
    return 'hydrogen';
  }

  private pressureBand(): GasReducerPressureBand {
    return this.pressureBandIndex === 1 ? 'high' : 'low';
  }

  private flowBasis(): GasReducerFlowBasis {
    if (this.flowBasisIndex === 0) return 'mass-kg-h';
    if (this.flowBasisIndex === 2) return 'actual-m3h';
    return 'Nm3h-dry';
  }

  private humidityMode(): GasReducerHumidityMode {
    if (this.humidityIndex === 1) return 'saturated-rh';
    if (this.humidityIndex === 2) return 'extra-steam';
    if (this.humidityIndex === 3) return 'both';
    return 'dry';
  }

  private reducerMode(): GasReducerMode {
    if (this.modeIndex === 1) return 'cone';
    if (this.modeIndex === 2) return 'sudden';
    return 'gb';
  }

  private parseRequired(value: string): number {
    return value.trim().length > 0 ? Number(value) : Number.NaN;
  }

  private stagesFromState(): GasReducerStageInput[] {
    const stages: GasReducerStageInput[] = [];
    const mode = this.reducerMode();
    if (mode === 'gb') {
      const inletDn = this.dnValues()[this.inletDnIndex];
      const middleDn = this.dnValues()[this.middleDnIndex];
      const outletDn = this.dnValues()[this.outletDnIndex];
      if (this.stageCountIndex === 1) {
        stages.push({ mode, inletDn, outletDn: middleDn });
        stages.push({ mode, inletDn: middleDn, outletDn });
      } else {
        stages.push({ mode, inletDn, outletDn });
      }
      return stages;
    }
    const inlet = this.parseRequired(this.inletDiameterText);
    const middle = this.parseRequired(this.middleDiameterText);
    const outlet = this.parseRequired(this.outletDiameterText);
    const length = mode === 'cone' ? this.parseRequired(this.lengthText) : undefined;
    if (this.stageCountIndex === 1) {
      stages.push({ mode, inletDiameterMm: inlet, outletDiameterMm: middle, lengthMm: length });
      stages.push({ mode, inletDiameterMm: middle, outletDiameterMm: outlet, lengthMm: length });
    } else {
      stages.push({ mode, inletDiameterMm: inlet, outletDiameterMm: outlet, lengthMm: length });
    }
    return stages;
  }

  private inputFromState(): GasReducerInput {
    const humidityMode = this.humidityMode();
    return {
      gas: this.gasId(),
      pressureBand: this.pressureBand(),
      pressureUnit: this.pressureBandIndex === 1 ? 'barg' : 'kPag',
      inletPressure: this.parseRequired(this.inletPressureText),
      temperatureC: this.parseRequired(this.temperatureText),
      localAtmosphericPressureKPa: this.parseRequired(this.atmosphereText),
      flow: this.parseRequired(this.flowText),
      flowBasis: this.flowBasis(),
      standardTemperatureC: this.parseRequired(this.standardTemperatureText),
      humidityMode,
      relativeHumidity: humidityMode === 'saturated-rh' || humidityMode === 'both' ?
        this.parseRequired(this.relativeHumidityText) : undefined,
      extraSteamKgH: humidityMode === 'extra-steam' || humidityMode === 'both' ?
        this.parseRequired(this.extraSteamText) : undefined,
      direction: this.directionIndex === 1 ? 'expansion' : 'reduction',
      stages: this.stagesFromState()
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
    try {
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
    } catch (error) {
      this.hasResult = false;
      this.errors = [{ field: 'calculation', code: 'CALCULATION_REJECTED', message: `${error}` }];
    }
  }

  private toHistoryRecord(result: CalcResult<GasReducerInput, GasReducerOutput>, value: string): HistoryRecord {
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
              appStateStore.toggleFavorite('gas-reducer-pressure-drop');
              this.favorited = appStateStore.isFavorite('gas-reducer-pressure-drop');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('气体大小头压降').fontSize(24).fontWeight(FontWeight.Bold).fontColor(AppColors.textPrimary)
          Text('危险气体单级/两级缩扩径压降，双模型交叉校核。')
            .fontSize(14).fontColor(AppColors.textSecondary)
        }
        .width('100%').alignItems(HorizontalAlign.Start)

        WarningBanner({ warnings: [{
          level: 'danger', code: 'HAZARDOUS_GAS_SCOPE',
          message: '仅供工程估算。氯气、氢气、氧气及含湿工况必须由工艺、材料和安全专业复核；出现冷凝时不得使用单相结果。'
        }] })

        Column({ space: AppSpacing.md }) {
          Text('介质与压力').fontSize(15).fontWeight(FontWeight.Medium).fontColor(AppColors.textPrimary)
          this.selector('气体', this.gasLabels(), this.gasIndex, (index: number) => {
            this.gasIndex = index;
          })
          this.selector('压力区间', this.bandLabels(), this.pressureBandIndex, (index: number) => {
            this.pressureBandIndex = index;
            this.inletPressureText = index === 1 ? '8' : '20';
          })
          this.numberInput('入口表压', this.inletPressureText, this.pressureBandIndex === 1 ? 'barg' : 'kPag',
            'inletPressure', (value: string) => { this.inletPressureText = value; })
          this.numberInput('气体温度', this.temperatureText, '°C', 'temperatureC',
            (value: string) => { this.temperatureText = value; })
          this.numberInput('当地大气压', this.atmosphereText, 'kPa(a)', 'localAtmosphericPressureKPa',
            (value: string) => { this.atmosphereText = value; })
        }
        .width('100%').padding(AppSpacing.lg).backgroundColor(AppColors.surface)
        .borderRadius(8).border({ width: 1, color: AppColors.border })

        Column({ space: AppSpacing.md }) {
          Text('流量与含湿').fontSize(15).fontWeight(FontWeight.Medium).fontColor(AppColors.textPrimary)
          this.selector('流量基准', this.flowBasisLabels(), this.flowBasisIndex, (index: number) => {
            this.flowBasisIndex = index;
          })
          this.numberInput('流量', this.flowText, this.flowBasisIndex === 0 ? 'kg/h' : 'm³/h', 'flow',
            (value: string) => { this.flowText = value; })
          if (this.flowBasisIndex === 1) {
            this.numberInput('标准温度', this.standardTemperatureText, '°C', 'standardTemperatureC',
              (value: string) => { this.standardTemperatureText = value; })
          }
          this.selector('含湿模式', this.humidityLabels(), this.humidityIndex, (index: number) => {
            this.humidityIndex = index;
          })
          if (this.humidityIndex === 1 || this.humidityIndex === 3) {
            this.numberInput('相对湿度', this.relativeHumidityText, '0~1', 'relativeHumidity',
              (value: string) => { this.relativeHumidityText = value; })
          }
          if (this.humidityIndex === 2 || this.humidityIndex === 3) {
            this.numberInput('额外蒸汽', this.extraSteamText, 'kg/h', 'extraSteamKgH',
              (value: string) => { this.extraSteamText = value; })
          }
        }
        .width('100%').padding(AppSpacing.lg).backgroundColor(AppColors.surface)
        .borderRadius(8).border({ width: 1, color: AppColors.border })

        Column({ space: AppSpacing.md }) {
          Text('大小头几何').fontSize(15).fontWeight(FontWeight.Medium).fontColor(AppColors.textPrimary)
          this.selector('方向', this.directionLabels(), this.directionIndex, (index: number) => {
            this.directionIndex = index;
          })
          this.selector('几何模式', this.modeLabels(), this.modeIndex, (index: number) => {
            this.modeIndex = index;
          })
          this.selector('级数', this.stageLabels(), this.stageCountIndex, (index: number) => {
            this.stageCountIndex = index;
          })
          if (this.modeIndex === 0) {
            this.dnSelector('入口 DN', this.inletDnIndex, (index: number) => { this.inletDnIndex = index; })
            if (this.stageCountIndex === 1) {
              this.dnSelector('中间 DN', this.middleDnIndex, (index: number) => { this.middleDnIndex = index; })
            }
            this.dnSelector('出口 DN', this.outletDnIndex, (index: number) => { this.outletDnIndex = index; })
          } else {
            this.numberInput('入口直径', this.inletDiameterText, 'mm', 'stages[0]',
              (value: string) => { this.inletDiameterText = value; })
            if (this.stageCountIndex === 1) {
              this.numberInput('中间直径', this.middleDiameterText, 'mm', 'stages[0]',
                (value: string) => { this.middleDiameterText = value; })
            }
            this.numberInput('出口直径', this.outletDiameterText, 'mm', 'stages[0]',
              (value: string) => { this.outletDiameterText = value; })
            if (this.modeIndex === 1) {
              this.numberInput('锥段长度', this.lengthText, 'mm', 'stages[0]',
                (value: string) => { this.lengthText = value; })
            }
          }
          if (this.firstErrorFor('stages[0]').length > 0) {
            Text(this.firstErrorFor('stages[0]')).fontSize(12).fontColor(AppColors.danger).width('100%')
          }
        }
        .width('100%').padding(AppSpacing.lg).backgroundColor(AppColors.surface)
        .borderRadius(8).border({ width: 1, color: AppColors.border })

        Button('计算大小头压降')
          .width('100%').height(44).backgroundColor(AppColors.brand).fontColor('#FFFFFF')
          .onClick(() => this.recalculate())

        if (this.firstErrorFor('calculation').length > 0) {
          Text(this.firstErrorFor('calculation'))
            .fontSize(13).fontColor(AppColors.danger).width('100%')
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
          WarningBanner({ warnings: this.resultWarnings })
          FormulaTrace({ trace: this.resultTrace })
        }
      }
      .width('100%').padding(AppSpacing.lg)
    }
    .width('100%').height('100%').align(Alignment.TopStart).backgroundColor(AppColors.background)
  }

  @Builder
  private selector(label: string, labels: string[], selectedIndex: number, onSelect: (index: number) => void) {
    Row({ space: AppSpacing.sm }) {
      Text(label).fontSize(14).fontColor(AppColors.textPrimary).width(100)
      Select(labels.map((item: string) => selectOption(item)))
        .selected(selectedIndex).value(labels[selectedIndex]).layoutWeight(1)
        .fontColor(AppColors.textPrimary)
        .selectedOptionFontColor(AppColors.textPrimary).optionFontColor(AppColors.textPrimary)
        .selectedOptionBgColor(AppColors.accentSurface).optionBgColor(AppColors.surface)
        .menuBackgroundColor(AppColors.surface).arrowModifier(getSelectArrowModifier())
        .onSelect((index: number) => {
          onSelect(index);
          this.clearResult();
        })
    }
    .width('100%')
  }

  @Builder
  private dnSelector(label: string, selectedIndex: number, onSelect: (index: number) => void) {
    Row({ space: AppSpacing.sm }) {
      Text(label).fontSize(14).fontColor(AppColors.textPrimary).width(100)
      Select(this.dnValues().map((item: number) => selectOption(`DN${item}`)))
        .selected(selectedIndex).value(`DN${this.dnValues()[selectedIndex]}`).layoutWeight(1)
        .fontColor(AppColors.textPrimary)
        .selectedOptionFontColor(AppColors.textPrimary).optionFontColor(AppColors.textPrimary)
        .selectedOptionBgColor(AppColors.accentSurface).optionBgColor(AppColors.surface)
        .menuBackgroundColor(AppColors.surface).arrowModifier(getSelectArrowModifier())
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
      Text(label).fontSize(14).fontColor(AppColors.textPrimary).width(100)
      TextInput({ text: valueText, placeholder: unit })
        .type(InputType.NUMBER_DECIMAL).height(40).layoutWeight(1)
        .fontColor(AppColors.textPrimary).placeholderColor(AppColors.textTertiary)
        .onChange((value: string) => {
          onChange(value);
          this.clearResult();
        })
      Text(unit).fontSize(13).fontColor(AppColors.textSecondary).width(68)
    }
    .width('100%')
    if (this.firstErrorFor(field).length > 0) {
      Text(this.firstErrorFor(field)).fontSize(12).fontColor(AppColors.danger).width('100%')
    }
  }
}
