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
  getGasPresets,
  validate
} from '../../domain/tools/choked_flow/ChokedFlow';
import {
  ChokedFlowGasPreset,
  ChokedFlowInput,
  ChokedFlowOutput
} from '../../domain/tools/choked_flow/ChokedFlowTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { selectOption } from '../components/SelectOptions';
import { WarningBanner } from '../components/WarningBanner';
import { AppColors, AppSpacing, getSelectArrowModifier } from '../theme/Tokens';

@Component
export struct ChokedFlowPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State gasIndex: number = 0;
  @State p1Text: string = `${defaultInput().p1}`;
  @State p2Text: string = `${defaultInput().p2}`;
  @State xTText: string = `${defaultInput().xT}`;
  @State kText: string = `${defaultInput().k}`;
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
  @State favorited: boolean = appStateStore.isFavorite('choked-flow');

  private gasPresets(): ChokedFlowGasPreset[] {
    return getGasPresets();
  }

  private currentGas(): ChokedFlowGasPreset {
    return this.gasPresets()[this.gasIndex] || this.gasPresets()[0];
  }

  private applyGas(index: number): void {
    const selected = this.gasPresets()[index] || this.gasPresets()[0];
    this.gasIndex = index;
    this.kText = `${selected.k}`;
    this.clearResult();
  }

  private customGasIndex(): number {
    const index = this.gasPresets().findIndex((item: ChokedFlowGasPreset) => item.id === 'custom');
    return index >= 0 ? index : this.gasPresets().length - 1;
  }

  private clearResult(): void {
    this.errors = [];
    this.hasResult = false;
    this.resultWarnings = [];
    this.resultTrace = [];
  }

  private updateCustomK(value: string): void {
    this.kText = value;
    this.gasIndex = this.customGasIndex();
    this.clearResult();
  }

  private inputFromState(): ChokedFlowInput {
    return {
      p1: Number(this.p1Text),
      p2: Number(this.p2Text),
      xT: Number(this.xTText),
      k: Number(this.kText),
      gasId: this.currentGas().id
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
    appStateStore.addHistory(this.toHistoryRecord(nextResult, formatted.primary.value));
    this.onStateChange();
  }

  private toHistoryRecord(result: CalcResult<ChokedFlowInput, ChokedFlowOutput>, formattedValue: string): HistoryRecord {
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
              appStateStore.toggleFavorite('choked-flow');
              this.favorited = appStateStore.isFavorite('choked-flow');
              this.onStateChange();
            })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('气体阻塞流判断')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.textPrimary)
          Text('按 ISA 75.01.01 xT 系数法判断调节阀气体工况是否进入阻塞流。')
            .fontSize(14)
            .fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        WarningBanner({
          warnings: [
            {
              level: 'warning',
              code: 'CHOKED_FLOW_SCOPE',
              message: '阻塞流判定只说明临界压差状态；危险介质或正式调节阀选型需结合阀型、xT、噪声、出口马赫数和厂家数据复核。'
            }
          ]
        })

        Column({ space: AppSpacing.md }) {
          Text('气体类型')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          Select(this.gasPresets().map((item: ChokedFlowGasPreset) => selectOption(`${item.name} k=${item.k}`)))
            .selected(this.gasIndex)
            .value(`${this.currentGas().name} k=${this.currentGas().k}`)
            .fontColor(AppColors.textPrimary)
            .selectedOptionFontColor(AppColors.textPrimary)
            .optionFontColor(AppColors.textPrimary)
            .selectedOptionBgColor(AppColors.accentSurface)
            .optionBgColor(AppColors.surface)
            .menuBackgroundColor(AppColors.surface)
            .arrowModifier(getSelectArrowModifier())
            .onSelect((index: number) => this.applyGas(index))
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Column({ space: AppSpacing.md }) {
          Text('工况参数')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppColors.textPrimary)

          this.numberInput('上游压力 P1', this.p1Text, 'kPa(abs)', 'p1', (value: string) => {
            this.p1Text = value;
            this.clearResult();
          })
          this.numberInput('下游压力 P2', this.p2Text, 'kPa(abs)', 'p2', (value: string) => {
            this.p2Text = value;
            this.clearResult();
          })
          this.numberInput('xT 系数', this.xTText, '(0~1)', 'xT', (value: string) => {
            this.xTText = value;
            this.clearResult();
          })
          this.numberInput('绝热指数 k', this.kText, '', 'k', (value: string) => {
            this.updateCustomK(value);
          })
        }
        .width('100%')
        .padding(AppSpacing.lg)
        .backgroundColor(AppColors.surface)
        .borderRadius(8)
        .border({ width: 1, color: AppColors.border })

        Button('判断阻塞流')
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
