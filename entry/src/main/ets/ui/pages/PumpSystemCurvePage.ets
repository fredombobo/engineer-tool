import { CalcResult, CalcWarning, FormattedSecondaryResult, HistoryRecord, ValidationIssue } from '../../domain/core/Models';
import { calculate, defaultInput, format, formatInputSummary, validate } from '../../domain/tools/pump_system_curve/PumpSystemCurve';
import { PumpSystemCurveInput, PumpSystemCurveOutput } from '../../domain/tools/pump_system_curve/PumpSystemCurveTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing } from '../theme/Tokens';

@Component
export struct PumpSystemCurvePage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};
  @State pumpShutoffHeadText: string = `${defaultInput().pumpShutoffHead}`;
  @State referenceFlowText: string = `${defaultInput().referenceFlow}`;
  @State pumpHeadAtReferenceText: string = `${defaultInput().pumpHeadAtReference}`;
  @State staticHeadText: string = `${defaultInput().staticHead}`;
  @State systemHeadAtReferenceText: string = `${defaultInput().systemHeadAtReference}`;
  @State densityText: string = `${defaultInput().density}`;
  @State efficiencyText: string = `${defaultInput().efficiency}`;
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
  @State favorited: boolean = appStateStore.isFavorite('pump-system-curve');

  private parseRequired(value: string): number {
    return value.trim().length > 0 ? Number(value) : Number.NaN;
  }

  private inputFromState(): PumpSystemCurveInput {
    return {
      pumpShutoffHead: this.parseRequired(this.pumpShutoffHeadText),
      referenceFlow: this.parseRequired(this.referenceFlowText),
      pumpHeadAtReference: this.parseRequired(this.pumpHeadAtReferenceText),
      staticHead: this.parseRequired(this.staticHeadText),
      systemHeadAtReference: this.parseRequired(this.systemHeadAtReferenceText),
      density: this.parseRequired(this.densityText),
      efficiency: this.parseRequired(this.efficiencyText)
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

  private toHistoryRecord(result: CalcResult<PumpSystemCurveInput, PumpSystemCurveOutput>, value: string): HistoryRecord {
    return { id: `${result.toolId}-${result.createdAt}`, toolId: result.toolId, toolName: result.title,
      inputSummary: formatInputSummary(result.inputs), resultSummary: value, createdAt: result.createdAt };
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
          Button('\u8FD4\u56DE').height(34).fontColor(AppColors.brandDark).backgroundColor(AppColors.surfaceSubtle)
            .border({ width: 1, color: AppColors.border }).borderRadius(6).onClick(() => this.onBack())
          Blank()
          Button(this.favorited ? '\u5DF2\u6536\u85CF' : '\u6536\u85CF').height(34).fontColor(AppColors.brandDark)
            .backgroundColor(this.favorited ? AppColors.accentSurface : AppColors.surfaceSubtle)
            .border({ width: 1, color: AppColors.border }).borderRadius(6).onClick(() => {
              appStateStore.toggleFavorite('pump-system-curve');
              this.favorited = appStateStore.isFavorite('pump-system-curve');
              this.onStateChange();
            })
        }.width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('泵系统曲线交点').fontSize(24).fontWeight(FontWeight.Bold).fontColor(AppColors.textPrimary)
          Text('用泵关死点/参考点和系统静扬程/参考点构造二次曲线并求交点。')
            .fontSize(14).fontColor(AppColors.textSecondary)
        }.width('100%').alignItems(HorizontalAlign.Start)

        WarningBanner({ warnings: [{ level: 'warning', code: 'CURVE_SCOPE',
          message: '仅为二次曲线筛查，不替代厂家完整 H-Q、效率、NPSHr、最小流量和现场测试。' }] })

        Column({ space: AppSpacing.md }) {
          Text('曲线定义与功率').fontSize(15).fontWeight(FontWeight.Medium).fontColor(AppColors.textPrimary)
          this.numberInput('泵关死扬程 H0', this.pumpShutoffHeadText, 'm', 'pumpShutoffHead', (v: string) => { this.pumpShutoffHeadText = v; })
          this.numberInput('共同参考流量', this.referenceFlowText, 'm3/h', 'referenceFlow', (v: string) => { this.referenceFlowText = v; })
          this.numberInput('泵参考点扬程', this.pumpHeadAtReferenceText, 'm', 'pumpHeadAtReference', (v: string) => { this.pumpHeadAtReferenceText = v; })
          this.numberInput('系统静扬程', this.staticHeadText, 'm', 'staticHead', (v: string) => { this.staticHeadText = v; })
          this.numberInput('系统参考点扬程', this.systemHeadAtReferenceText, 'm', 'systemHeadAtReference', (v: string) => { this.systemHeadAtReferenceText = v; })
          this.numberInput('介质密度', this.densityText, 'kg/m3', 'density', (v: string) => { this.densityText = v; })
          this.numberInput('交点泵效率', this.efficiencyText, '%', 'efficiency', (v: string) => { this.efficiencyText = v; })
        }.width('100%').padding(AppSpacing.lg).backgroundColor(AppColors.surface)
          .borderRadius(8).border({ width: 1, color: AppColors.border })

        Button('计算曲线交点').width('100%').height(44).backgroundColor(AppColors.brand).fontColor('#FFFFFF')
          .onClick(() => this.recalculate())
        if (this.hasResult) {
          ResultCard({ label: this.primaryLabel, value: this.primaryValue, unit: this.primaryUnit,
            statusText: this.primaryStatus, secondary: this.secondaryResults, source: this.resultSource })
          WarningBanner({ warnings: this.resultWarnings })
          FormulaTrace({ trace: this.resultTrace })
        }
      }.width('100%').padding(AppSpacing.lg)
    }.width('100%').height('100%').align(Alignment.TopStart).backgroundColor(AppColors.background)
  }

  @Builder
  private numberInput(label: string, valueText: string, unit: string, field: string, onChange: (value: string) => void) {
    Row({ space: AppSpacing.sm }) {
      Text(label).fontSize(14).fontColor(AppColors.textPrimary).width(128)
      TextInput({ text: valueText, placeholder: unit }).type(InputType.NUMBER_DECIMAL).height(40).layoutWeight(1)
        .fontColor(AppColors.textPrimary).placeholderColor(AppColors.textTertiary).onChange((value: string) => {
          onChange(value);
          this.clearResult();
        })
      Text(unit).fontSize(13).fontColor(AppColors.textSecondary).width(68)
    }.width('100%')
    if (this.firstErrorFor(field).length > 0) {
      Text(this.firstErrorFor(field)).fontSize(12).fontColor(AppColors.danger).width('100%')
    }
  }
}
