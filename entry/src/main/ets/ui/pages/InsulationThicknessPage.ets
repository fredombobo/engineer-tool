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
} from '../../domain/tools/insulation_thickness/InsulationThickness';
import {
  InsulationMaterial,
  InsulationThicknessInput,
  InsulationThicknessOutput
} from '../../domain/tools/insulation_thickness/InsulationThicknessTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { selectOption } from '../components/SelectOptions';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing, getSelectArrowModifier } from '../theme/Tokens';

@Component
export struct InsulationThicknessPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State materialIndex: number = 0;
  @State thermalConductivityText: string = `${defaultInput().thermalConductivity}`;
  @State innerTemperatureText: string = `${defaultInput().innerTemperature}`;
  @State ambientTemperatureText: string = `${defaultInput().ambientTemperature}`;
  @State outerConvectionCoefficientText: string = `${defaultInput().outerConvectionCoefficient}`;
  @State maxHeatLossText: string = `${defaultInput().maxHeatLoss}`;
  @State pipeOuterDiameterText: string = `${defaultInput().pipeOuterDiameter || 100}`;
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
  @State favorited: boolean = appStateStore.isFavorite('insulation-thickness');

  private materials(): InsulationMaterial[] {
    return getMaterialPresets();
  }

  private currentMaterial(): InsulationMaterial {
    return this.materials()[this.materialIndex] || this.materials()[0];
  }

  private applyMaterial(index: number): void {
    const selected = this.materials()[index] || this.materials()[0];
    const input = inputFromMaterial(selected);
    this.materialIndex = index;
    this.thermalConductivityText = `${input.thermalConductivity}`;
    this.errors = [];
    this.hasResult = false;
  }

  private inputFromState(): InsulationThicknessInput {
    const pipeOuterDiameter = this.pipeOuterDiameterText.trim().length > 0 ? Number(this.pipeOuterDiameterText) : undefined;
    return {
      thermalConductivity: Number(this.thermalConductivityText),
      innerTemperature: Number(this.innerTemperatureText),
      ambientTemperature: Number(this.ambientTemperatureText),
      outerConvectionCoefficient: Number(this.outerConvectionCoefficientText),
      maxHeatLoss: Number(this.maxHeatLossText),
      pipeOuterDiameter,
      materialId: this.currentMaterial().id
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

  private toHistoryRecord(result: CalcResult<InsulationThicknessInput, InsulationThicknessOutput>, formattedValue: string): HistoryRecord {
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
              appStateStore.toggleFavorite('insulation-thickness');
              this.favorited = appStateStore.isFavorite('insulation-thickness');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('保温层厚度')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text('按允许热损失估算单层保温厚度和外表面温度。')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        WarningBanner({
          warnings: [
            {
              level: 'info',
              code: 'PLANE_WALL_SCOPE',
              message: 'V1 使用平壁热阻近似；管道圆筒、多层保温、辐射和金属保护层需要后续专用模型复核。'
            }
          ]
        })

        Column({ space: AppSpacing.md }) {
          Text('材料预设')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)
          Select(this.materials().map((item: InsulationMaterial) => selectOption(item.name)))
            .selected(this.materialIndex)
            .value(this.currentMaterial().name)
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
          Text('保温参数')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)
          this.numberInput('导热系数 k', this.thermalConductivityText, 'W/(m*K)', 'thermalConductivity', (value: string) => {
            this.thermalConductivityText = value;
            this.clearResult();
          })
          this.numberInput('介质温度', this.innerTemperatureText, 'degC', 'innerTemperature', (value: string) => {
            this.innerTemperatureText = value;
            this.clearResult();
          })
          this.numberInput('环境温度', this.ambientTemperatureText, 'degC', 'ambientTemperature', (value: string) => {
            this.ambientTemperatureText = value;
            this.clearResult();
          })
          this.numberInput('外部对流 h', this.outerConvectionCoefficientText, 'W/(m2*K)', 'outerConvectionCoefficient', (value: string) => {
            this.outerConvectionCoefficientText = value;
            this.clearResult();
          })
          this.numberInput('允许热损失', this.maxHeatLossText, 'W/m2', 'maxHeatLoss', (value: string) => {
            this.maxHeatLossText = value;
            this.clearResult();
          })
          this.numberInput('管道外径 D', this.pipeOuterDiameterText, 'mm', 'pipeOuterDiameter', (value: string) => {
            this.pipeOuterDiameterText = value;
            this.clearResult();
          })
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Button('计算保温厚度')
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
