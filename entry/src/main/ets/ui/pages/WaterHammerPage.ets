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
  getFluidPresets,
  getPipeMaterialPresets,
  validate
} from '../../domain/tools/water_hammer/WaterHammer';
import {
  FluidPreset,
  PipeMaterialPreset,
  WaterHammerInput,
  WaterHammerOutput,
  WaterHammerWaveMode
} from '../../domain/tools/water_hammer/WaterHammerTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { selectOption } from '../components/SelectOptions';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing, getSelectArrowModifier } from '../theme/Tokens';

@Component
export struct WaterHammerPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State fluidIndex: number = 0;
  @State pipeIndex: number = 0;
  @State waveMode: WaterHammerWaveMode = defaultInput().waveMode;
  @State densityText: string = `${defaultInput().density}`;
  @State bulkModulusText: string = `${defaultInput().bulkModulus}`;
  @State diameterText: string = `${defaultInput().pipeDiameter}`;
  @State wallThicknessText: string = `${defaultInput().wallThickness}`;
  @State elasticModulusText: string = `${defaultInput().pipeElasticModulus}`;
  @State supportText: string = `${defaultInput().supportCoefficient}`;
  @State velocityChangeText: string = `${defaultInput().velocityChange}`;
  @State lengthText: string = `${defaultInput().pipeLength}`;
  @State closureTimeText: string = `${defaultInput().closureTime}`;
  @State initialPressureText: string = `${defaultInput().initialPressure}`;
  @State manualWaveSpeedText: string = `${defaultInput().manualWaveSpeed}`;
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
  @State favorited: boolean = appStateStore.isFavorite('water-hammer');

  private fluids(): FluidPreset[] {
    return getFluidPresets();
  }

  private pipeMaterials(): PipeMaterialPreset[] {
    return getPipeMaterialPresets();
  }

  private fluidAt(index: number): FluidPreset {
    const selected = this.fluids()[index];
    return selected ? selected : this.fluids()[0];
  }

  private pipeAt(index: number): PipeMaterialPreset {
    const selected = this.pipeMaterials()[index];
    return selected ? selected : this.pipeMaterials()[0];
  }

  private applyFluid(index: number): void {
    const selected = this.fluidAt(index);
    this.fluidIndex = index;
    this.densityText = `${selected.density}`;
    this.bulkModulusText = `${selected.bulkModulus}`;
    this.clearResult();
  }

  private applyPipe(index: number): void {
    const selected = this.pipeAt(index);
    this.pipeIndex = index;
    this.elasticModulusText = `${selected.elasticModulus}`;
    this.clearResult();
  }

  private inputFromState(): WaterHammerInput {
    return {
      fluidPresetId: this.fluidAt(this.fluidIndex).id,
      pipeMaterialId: this.pipeAt(this.pipeIndex).id,
      waveMode: this.waveMode,
      density: Number(this.densityText),
      bulkModulus: Number(this.bulkModulusText),
      pipeDiameter: Number(this.diameterText),
      wallThickness: Number(this.wallThicknessText),
      pipeElasticModulus: Number(this.elasticModulusText),
      supportCoefficient: Number(this.supportText),
      velocityChange: Number(this.velocityChangeText),
      pipeLength: Number(this.lengthText),
      closureTime: Number(this.closureTimeText),
      initialPressure: Number(this.initialPressureText),
      manualWaveSpeed: Number(this.manualWaveSpeedText)
    };
  }

  private markFluidCustom(): void {
    this.fluidIndex = this.fluids().length - 1;
  }

  private markPipeCustom(): void {
    this.pipeIndex = this.pipeMaterials().length - 1;
  }

  private clearResult(): void {
    this.errors = [];
    this.hasResult = false;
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

  private toHistoryRecord(result: CalcResult<WaterHammerInput, WaterHammerOutput>, formattedValue: string): HistoryRecord {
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
              appStateStore.toggleFavorite('water-hammer');
              this.favorited = appStateStore.isFavorite('water-hammer');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('水锤压力计算')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text('按 Joukowsky 方程估算阀门快速关闭或流速突变引起的瞬态压力升高。')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        Column({ space: AppSpacing.md }) {
          Text('流体参数')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          Select(this.fluids().map((item: FluidPreset) => selectOption(item.name)))
            .selected(this.fluidIndex)
            .value(this.fluidAt(this.fluidIndex).name)
            .fontColor(AppColors.textPrimary)
            .selectedOptionFontColor(AppColors.textPrimary)
            .optionFontColor(AppColors.textPrimary)
            .selectedOptionBgColor(AppColors.accentSurface)
            .optionBgColor(AppColors.surface)
            .menuBackgroundColor(AppColors.surface)
            .arrowModifier(getSelectArrowModifier())
            .onSelect((index: number) => this.applyFluid(index))

          this.numberInput('密度 rho', this.densityText, 'kg/m3', 'density', (value: string) => {
            this.densityText = value;
            this.markFluidCustom();
            this.clearResult();
          })
          if (this.waveMode === 'auto') {
            this.numberInput('体积模量 K', this.bulkModulusText, 'GPa', 'bulkModulus', (value: string) => {
              this.bulkModulusText = value;
              this.markFluidCustom();
              this.clearResult();
            })
          }
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        if (this.waveMode === 'auto') {
          Column({ space: AppSpacing.md }) {
          Text('管道参数')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          Select(this.pipeMaterials().map((item: PipeMaterialPreset) => selectOption(item.name)))
            .selected(this.pipeIndex)
            .value(this.pipeAt(this.pipeIndex).name)
            .fontColor(AppColors.textPrimary)
            .selectedOptionFontColor(AppColors.textPrimary)
            .optionFontColor(AppColors.textPrimary)
            .selectedOptionBgColor(AppColors.accentSurface)
            .optionBgColor(AppColors.surface)
            .menuBackgroundColor(AppColors.surface)
            .arrowModifier(getSelectArrowModifier())
            .onSelect((index: number) => this.applyPipe(index))

            this.numberInput('内径 D', this.diameterText, 'm', 'pipeDiameter', (value: string) => { this.diameterText = value; this.clearResult(); })
            this.numberInput('壁厚 t', this.wallThicknessText, 'm', 'wallThickness', (value: string) => { this.wallThicknessText = value; this.clearResult(); })
            this.numberInput('弹性模量 Ep', this.elasticModulusText, 'GPa', 'pipeElasticModulus', (value: string) => {
              this.elasticModulusText = value;
              this.markPipeCustom();
              this.clearResult();
            })
            this.numberInput('约束修正 Cs', this.supportText, '', 'supportCoefficient', (value: string) => { this.supportText = value; this.clearResult(); })
          }
          .width('100%')
          .padding(AppSpacing.lg)
          .backgroundColor(AppColors.surface)
          .borderRadius(8)
          .border({ width: 1, color: AppColors.border })
        }

        Column({ space: AppSpacing.md }) {
          Text('波速')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          Row({ space: AppSpacing.sm }) {
            this.toggleButton('自动', this.waveMode === 'auto', () => { this.waveMode = 'auto'; this.clearResult(); })
            this.toggleButton('手动', this.waveMode === 'manual', () => { this.waveMode = 'manual'; this.clearResult(); })
          }
          .width('100%')

          if (this.waveMode === 'manual') {
            this.numberInput('波速 a', this.manualWaveSpeedText, 'm/s', 'manualWaveSpeed', (value: string) => { this.manualWaveSpeedText = value; this.clearResult(); })
          }
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Column({ space: AppSpacing.md }) {
          Text('工况')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          this.numberInput('流速降低量 Δv', this.velocityChangeText, 'm/s', 'velocityChange', (value: string) => { this.velocityChangeText = value; this.clearResult(); })
          this.numberInput('管道长度 L', this.lengthText, 'm', 'pipeLength', (value: string) => { this.lengthText = value; this.clearResult(); })
          this.numberInput('关阀时间', this.closureTimeText, 's', 'closureTime', (value: string) => { this.closureTimeText = value; this.clearResult(); })
          this.numberInput('初始压力 P0', this.initialPressureText, 'MPa', 'initialPressure', (value: string) => { this.initialPressureText = value; this.clearResult(); })
          Text('关阀时间填 0 表示瞬时关闭；大于临界时间时按慢关阀近似估算有效压力升高。')
            .fontSize(12)
            .fontColor(AppColors.textSecondary)
            .width('100%')
          Text('最大瞬态压力与 P0 使用同一压力基准；请勿混用表压和绝压。')
            .fontSize(12)
            .fontColor(AppColors.textSecondary)
            .width('100%')
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Button('计算水锤')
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
  private toggleButton(label: string, active: boolean, onClick: () => void) {
    Button(label)
      .height(36)
      .layoutWeight(1)
      .backgroundColor(active ? AppColors.blue : AppColors.background)
      .fontColor(active ? '#FFFFFF' : AppColors.textPrimary)
      .onClick(onClick)
  }

  @Builder
  private numberInput(label: string, valueText: string, unit: string, field: string, onChange: (value: string) => void) {
    Row({ space: AppSpacing.sm }) {
      Text(label)
        .fontSize(14)
        .fontColor(AppColors.textPrimary)
        .width(94)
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
        .width(66)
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
