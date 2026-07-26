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
  getGravityFlowMedia,
  validate
} from '../../domain/tools/gravity_flow/GravityFlow';
import {
  GravityFlowInput,
  GravityFlowMedium,
  GravityFlowMediumId,
  GravityFlowOutput
} from '../../domain/tools/gravity_flow/GravityFlowTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { selectOption } from '../components/SelectOptions';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing, getSelectArrowModifier } from '../theme/Tokens';

@Component
export struct GravityFlowPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State mediumIndex: number = 0;
  @State concentrationText: string = `${defaultInput().concentration}`;
  @State temperatureText: string = `${defaultInput().temperature}`;
  @State headText: string = `${defaultInput().head}`;
  @State diameterText: string = `${defaultInput().innerDiameter}`;
  @State lengthText: string = `${defaultInput().pipeLength}`;
  @State roughnessText: string = `${defaultInput().roughness}`;
  @State localKText: string = `${defaultInput().localK}`;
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
  @State favorited: boolean = appStateStore.isFavorite('gravity-flow');

  private mediaOptions(): GravityFlowMedium[] {
    return getGravityFlowMedia();
  }

  private selectedMedium(): GravityFlowMedium {
    const selected = this.mediaOptions()[this.mediumIndex];
    return selected ? selected : this.mediaOptions()[0];
  }

  private defaultConcentrationFor(medium: GravityFlowMedium): string {
    if (medium.concentrationRange === undefined) {
      return '0';
    }
    return `${medium.concentrationRange[0]}`;
  }

  private inputFromState(): GravityFlowInput {
    return {
      medium: this.selectedMedium().id as GravityFlowMediumId,
      concentration: Number(this.concentrationText),
      temperature: Number(this.temperatureText),
      head: Number(this.headText),
      innerDiameter: Number(this.diameterText),
      pipeLength: Number(this.lengthText),
      roughness: Number(this.roughnessText),
      localK: Number(this.localKText)
    };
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

  private toHistoryRecord(result: CalcResult<GravityFlowInput, GravityFlowOutput>, formattedValue: string): HistoryRecord {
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
              appStateStore.toggleFavorite('gravity-flow');
              this.favorited = appStateStore.isFavorite('gravity-flow');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('重力流计算')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text('按可用水头、沿程阻力和局部阻力迭代估算满管重力流量。')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        Column({ space: AppSpacing.md }) {
          Text('介质')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          Select(this.mediaOptions().map((item: GravityFlowMedium) => selectOption(item.name)))
            .selected(this.mediumIndex)
            .value(this.selectedMedium().name)
            .fontColor(AppColors.textPrimary)
            .selectedOptionFontColor(AppColors.textPrimary)
            .optionFontColor(AppColors.textPrimary)
            .selectedOptionBgColor(AppColors.accentSurface)
            .optionBgColor(AppColors.surface)
            .menuBackgroundColor(AppColors.surface)
            .arrowModifier(getSelectArrowModifier())
            .onSelect((index: number) => {
              this.mediumIndex = index;
              this.concentrationText = this.defaultConcentrationFor(this.selectedMedium());
              this.clearResult();
            })

          this.numberInput('浓度', this.concentrationText, this.selectedMedium().concentrationUnit, 'concentration', (value: string) => { this.concentrationText = value; this.clearResult(); })
          this.numberInput('温度', this.temperatureText, 'degC', 'temperature', (value: string) => { this.temperatureText = value; this.clearResult(); })
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Column({ space: AppSpacing.md }) {
          Text('管道与水头')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          this.numberInput('水位差', this.headText, 'm', 'head', (value: string) => { this.headText = value; this.clearResult(); })
          this.numberInput('内径', this.diameterText, 'mm', 'innerDiameter', (value: string) => { this.diameterText = value; this.clearResult(); })
          this.numberInput('管长', this.lengthText, 'm', 'pipeLength', (value: string) => { this.lengthText = value; this.clearResult(); })
          this.numberInput('粗糙度', this.roughnessText, 'mm', 'roughness', (value: string) => { this.roughnessText = value; this.clearResult(); })
          this.numberInput('局部ΣK', this.localKText, '', 'localK', (value: string) => { this.localKText = value; this.clearResult(); })
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Button('计算重力流量')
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
        .width(76)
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
        .width(58)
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
