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
  getGeometryPresets,
  validate
} from '../../domain/tools/radiation_ht/RadiationHt';
import {
  RadiationGeometryPreset,
  RadiationHtInput,
  RadiationHtOutput
} from '../../domain/tools/radiation_ht/RadiationHtTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { selectOption } from '../components/SelectOptions';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing, getSelectArrowModifier } from '../theme/Tokens';

@Component
export struct RadiationHtPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State modeIndex: number = 0;
  @State hotSurfaceTemperatureText: string = `${defaultInput().hotSurfaceTemperature}`;
  @State coldSurfaceTemperatureText: string = `${defaultInput().coldSurfaceTemperature}`;
  @State hotEmissivityText: string = `${defaultInput().hotEmissivity}`;
  @State coldEmissivityText: string = `${defaultInput().coldEmissivity}`;
  @State areaText: string = `${defaultInput().area}`;
  @State viewFactorText: string = `${defaultInput().viewFactor || 1}`;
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
  @State favorited: boolean = appStateStore.isFavorite('radiation-ht');

  private presets(): RadiationGeometryPreset[] {
    return getGeometryPresets();
  }

  private currentPreset(): RadiationGeometryPreset {
    return this.presets()[this.modeIndex] || this.presets()[0];
  }

  private applyMode(index: number): void {
    this.modeIndex = index;
    this.errors = [];
    this.hasResult = false;
  }

  private inputFromState(): RadiationHtInput {
    return {
      hotSurfaceTemperature: Number(this.hotSurfaceTemperatureText),
      coldSurfaceTemperature: Number(this.coldSurfaceTemperatureText),
      hotEmissivity: Number(this.hotEmissivityText),
      coldEmissivity: Number(this.coldEmissivityText),
      area: Number(this.areaText),
      geometryMode: this.currentPreset().id,
      viewFactor: Number(this.viewFactorText)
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

  private toHistoryRecord(result: CalcResult<RadiationHtInput, RadiationHtOutput>, formattedValue: string): HistoryRecord {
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
              appStateStore.toggleFavorite('radiation-ht');
              this.favorited = appStateStore.isFavorite('radiation-ht');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('辐射换热')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text('按灰体 Stefan-Boltzmann 定律估算表面辐射换热量、热流密度和等效 h_rad。')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        WarningBanner({
          warnings: [
            {
              level: 'info',
              code: 'RADIATION_SCOPE',
              message: 'V1 只处理表面辐射初算；复杂几何、多表面遮挡、参与性气体和对流耦合需要后续专用模型复核。'
            }
          ]
        })

        Column({ space: AppSpacing.md }) {
          Text('几何模式')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)
          Select(this.presets().map((item: RadiationGeometryPreset) => selectOption(item.name)))
            .selected(this.modeIndex)
            .value(this.currentPreset().name)
            .fontColor(AppColors.textPrimary)
            .selectedOptionFontColor(AppColors.textPrimary)
            .optionFontColor(AppColors.textPrimary)
            .selectedOptionBgColor(AppColors.accentSurface)
            .optionBgColor(AppColors.surface)
            .menuBackgroundColor(AppColors.surface)
            .arrowModifier(getSelectArrowModifier())
            .onSelect((index: number) => this.applyMode(index))
          Text(this.currentPreset().note)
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
          Text('辐射参数')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)
          this.numberInput('热面温度 T1', this.hotSurfaceTemperatureText, 'degC', 'hotSurfaceTemperature', (value: string) => {
            this.hotSurfaceTemperatureText = value;
            this.clearResult();
          })
          this.numberInput('冷面温度 T2', this.coldSurfaceTemperatureText, 'degC', 'coldSurfaceTemperature', (value: string) => {
            this.coldSurfaceTemperatureText = value;
            this.clearResult();
          })
          this.numberInput('热面发射率 eps1', this.hotEmissivityText, '(0~1]', 'hotEmissivity', (value: string) => {
            this.hotEmissivityText = value;
            this.clearResult();
          })
          this.numberInput('冷面发射率 eps2', this.coldEmissivityText, '(0~1]', 'coldEmissivity', (value: string) => {
            this.coldEmissivityText = value;
            this.clearResult();
          })
          this.numberInput('面积 A', this.areaText, 'm2', 'area', (value: string) => {
            this.areaText = value;
            this.clearResult();
          })
          if (this.currentPreset().id === 'general') {
            this.numberInput('角系数 F12', this.viewFactorText, '(0~1]', 'viewFactor', (value: string) => {
              this.viewFactorText = value;
              this.clearResult();
            })
          }
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Button('计算辐射换热')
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
        .onChange(onChange)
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
