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
  validate
} from '../../domain/tools/pipe_thermal_expansion/PipeThermalExpansion';
import {
  PipeThermalExpansionInput,
  PipeThermalExpansionOutput,
  PipeThermalMaterial
} from '../../domain/tools/pipe_thermal_expansion/PipeThermalExpansionTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { selectOption } from '../components/SelectOptions';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing, getSelectArrowModifier } from '../theme/Tokens';

@Component
export struct PipeThermalExpansionPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State materialIndex: number = 0;
  @State materialModified: boolean = false;
  @State lengthText: string = `${defaultInput().length}`;
  @State installationTemperatureText: string = `${defaultInput().installationTemperature}`;
  @State operatingTemperatureText: string = `${defaultInput().operatingTemperature}`;
  @State expansionCoefficientText: string = `${defaultInput().expansionCoefficient}`;
  @State youngModulusText: string = `${defaultInput().youngModulus}`;
  @State restraintFactorText: string = `${defaultInput().restraintFactor}`;
  @State allowableStressText: string = `${defaultInput().allowableStress}`;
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
  @State favorited: boolean = appStateStore.isFavorite('pipe-thermal-expansion');

  private materials(): PipeThermalMaterial[] {
    return getMaterialPresets();
  }

  private currentMaterial(): PipeThermalMaterial {
    return this.materials()[this.materialIndex] || this.materials()[0];
  }

  private applyMaterial(index: number): void {
    const selected = this.materials()[index] || this.materials()[0];
    this.materialIndex = index;
    this.materialModified = false;
    this.expansionCoefficientText = `${selected.expansionCoefficient}`;
    this.youngModulusText = `${selected.youngModulus}`;
    this.clearResult();
  }

  private parseRequired(value: string): number {
    return value.trim().length > 0 ? Number(value) : Number.NaN;
  }

  private inputFromState(): PipeThermalExpansionInput {
    const allowableStress = this.allowableStressText.trim().length > 0 ? Number(this.allowableStressText) : undefined;
    return {
      length: this.parseRequired(this.lengthText),
      installationTemperature: this.parseRequired(this.installationTemperatureText),
      operatingTemperature: this.parseRequired(this.operatingTemperatureText),
      expansionCoefficient: this.parseRequired(this.expansionCoefficientText),
      youngModulus: this.parseRequired(this.youngModulusText),
      restraintFactor: this.parseRequired(this.restraintFactorText),
      allowableStress,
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

  private toHistoryRecord(
    result: CalcResult<PipeThermalExpansionInput, PipeThermalExpansionOutput>,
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

  private updateCustomProperty(field: string, value: string): void {
    if (field === 'expansionCoefficient') {
      this.expansionCoefficientText = value;
    } else {
      this.youngModulusText = value;
    }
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
              appStateStore.toggleFavorite('pipe-thermal-expansion');
              this.favorited = appStateStore.isFavorite('pipe-thermal-expansion');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('管道热膨胀筛查')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text('估算均匀温差下的自由轴向位移与约束热应力。')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        WarningBanner({
          warnings: [{
            level: 'warning',
            code: 'SCREENING_SCOPE',
            message: '仅用于初步筛查，不替代管系柔性、疲劳、支吊架、补偿器、设备管口载荷及适用规范校核。'
          }]
        })

        Column({ space: AppSpacing.md }) {
          Text('材料参考')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)
          Select(this.materials().map((item: PipeThermalMaterial) => selectOption(item.name)))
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
          Text('工况与约束')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)
          this.numberInput('计算长度 L', this.lengthText, 'm', 'length', (value: string) => {
            this.lengthText = value;
          })
          this.numberInput('安装温度', this.installationTemperatureText, 'degC', 'installationTemperature', (value: string) => {
            this.installationTemperatureText = value;
          })
          this.numberInput('运行温度', this.operatingTemperatureText, 'degC', 'operatingTemperature', (value: string) => {
            this.operatingTemperatureText = value;
          })
          this.numberInput('线膨胀系数 alpha', this.expansionCoefficientText, 'x10^-6/K', 'expansionCoefficient', (value: string) => {
            this.updateCustomProperty('expansionCoefficient', value);
          })
          this.numberInput('弹性模量 E', this.youngModulusText, 'GPa', 'youngModulus', (value: string) => {
            this.updateCustomProperty('youngModulus', value);
          })
          this.numberInput('约束系数 R', this.restraintFactorText, '0..1', 'restraintFactor', (value: string) => {
            this.restraintFactorText = value;
          })
          this.numberInput('许用应力（可选）', this.allowableStressText, 'MPa', 'allowableStress', (value: string) => {
            this.allowableStressText = value;
          })
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Button('计算热膨胀')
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
        .width(128)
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
