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
  getMaterialPresets,
  inputFromMaterial,
  validate
} from '../../domain/tools/heat_conduction/HeatConduction';
import {
  HeatConductionInput,
  HeatConductionMaterial,
  HeatConductionOutput
} from '../../domain/tools/heat_conduction/HeatConductionTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { selectOption } from '../components/SelectOptions';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing, getSelectArrowModifier } from '../theme/Tokens';

@Component
export struct HeatConductionPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State materialIndex: number = 0;
  @State materialModified: boolean = false;
  @State thermalConductivityText: string = `${defaultInput().thermalConductivity}`;
  @State areaText: string = `${defaultInput().area}`;
  @State temperatureDifferenceText: string = `${defaultInput().temperatureDifference}`;
  @State thicknessText: string = `${defaultInput().thickness}`;
  @State meanTemperatureText: string = `${defaultInput().meanTemperature}`;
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
  @State favorited: boolean = appStateStore.isFavorite('heat-conduction');

  private materials(): HeatConductionMaterial[] {
    return getMaterialPresets();
  }

  private currentMaterial(): HeatConductionMaterial {
    return this.materials()[this.materialIndex] || this.materials()[0];
  }

  private applyMaterial(index: number): void {
    const selected = this.materials()[index] || this.materials()[0];
    const input = inputFromMaterial(selected);
    this.materialIndex = index;
    this.materialModified = false;
    this.thermalConductivityText = `${input.thermalConductivity}`;
    this.meanTemperatureText = `${input.meanTemperature}`;
    this.clearResult();
  }

  private inputFromState(): HeatConductionInput {
    return {
      thermalConductivity: Number(this.thermalConductivityText),
      area: Number(this.areaText),
      temperatureDifference: Number(this.temperatureDifferenceText),
      thickness: Number(this.thicknessText),
      meanTemperature: Number(this.meanTemperatureText),
      materialId: this.materialModified ? undefined : this.currentMaterial().id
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

  private toHistoryRecord(result: CalcResult<HeatConductionInput, HeatConductionOutput>, formattedValue: string): HistoryRecord {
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

  private updateCustomConductivity(value: string): void {
    this.thermalConductivityText = value;
    this.materialModified = true;
    this.clearResult();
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
              appStateStore.toggleFavorite('heat-conduction');
              this.favorited = appStateStore.isFavorite('heat-conduction');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('热传导计算')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text('按 Fourier 定律估算单层平壁一维稳态导热热流量。')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        WarningBanner({
          warnings: [
            {
              level: 'info',
              code: 'PLANE_WALL_ONLY',
              message: 'V1 仅覆盖单层平壁导热；多层、圆筒、球壳、接触热阻、对流和辐射请使用后续专用模型复核。'
            }
          ]
        })

        Column({ space: AppSpacing.md }) {
          Text('材料预设')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          Select(this.materials().map((item: HeatConductionMaterial) => selectOption(item.name)))
            .selected(this.materialIndex)
            .value(this.materialModified ? '自定义材料' : this.currentMaterial().name)
            .fontColor(AppColors.textPrimary)
            .selectedOptionFontColor(AppColors.textPrimary)
            .optionFontColor(AppColors.textPrimary)
            .selectedOptionBgColor(AppColors.accentSurface)
            .optionBgColor(AppColors.surface)
            .menuBackgroundColor(AppColors.surface)
            .arrowModifier(getSelectArrowModifier())
            .onSelect((index: number) => this.applyMaterial(index))
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Column({ space: AppSpacing.md }) {
          Text('导热参数')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)
          this.numberInput('导热系数 k', this.thermalConductivityText, 'W/(m*K)', 'thermalConductivity', (value: string) => {
            this.updateCustomConductivity(value);
          })
          this.numberInput('传热面积 A', this.areaText, 'm2', 'area', (value: string) => {
            this.areaText = value;
          })
          this.numberInput('温差 dT', this.temperatureDifferenceText, 'K', 'temperatureDifference', (value: string) => {
            this.temperatureDifferenceText = value;
          })
          this.numberInput('壁厚 delta', this.thicknessText, 'm', 'thickness', (value: string) => {
            this.thicknessText = value;
          })
          this.numberInput('材料平均温度', this.meanTemperatureText, 'degC', 'meanTemperature', (value: string) => {
            this.meanTemperatureText = value;
          })
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Button('计算热流量')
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
        .width(112)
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
        .width(84)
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
