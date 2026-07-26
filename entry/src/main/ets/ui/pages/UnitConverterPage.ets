import {
  CalcResult,
  CalcWarning,
  FormattedSecondaryResult,
  HistoryRecord,
  UnitCategory,
  UnitDefinition,
  ValidationIssue
} from '../../domain/core/Models';
import {
  calculate,
  defaultInput,
  format,
  formatValue,
  getCategories,
  getUnitsForCategory,
  swapInput,
  validate
} from '../../domain/tools/unit_converter/UnitConverter';
import { UnitConverterInput, UnitConverterOutput } from '../../domain/tools/unit_converter/UnitConverterTypes';
import { appStateStore } from '../../storage/AppStateStore';
import { AppColors, AppSpacing, getSelectArrowModifier } from '../theme/Tokens';
import { FormulaTrace } from '../components/FormulaTrace';
import { ResultCard } from '../components/ResultCard';
import { UnitInput } from '../components/UnitInput';
import { WarningBanner } from '../components/WarningBanner';
import { ActionButton } from '../components/ActionButton';

interface CategorySelectOption {
  value: string;
  icon: string;
}

interface NormalizedUnits {
  fromUnit: string;
  toUnit: string;
}

@Component
export struct UnitConverterPage {
  onBack: () => void = () => {};
  onStateChange: () => void = () => {};

  @State input: UnitConverterInput = defaultInput();
  @State inputText: string = '1';
  @State atmPressureText: string = '101.325';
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
  @State favorited: boolean = appStateStore.isFavorite('unit-converter');

  private categoryOptions(): UnitCategory[] {
    return getCategories();
  }

  private categorySelectOptions(): CategorySelectOption[] {
    const options: CategorySelectOption[] = [];
    this.categoryOptions().forEach((category: UnitCategory) => {
      options.push({ value: category.name, icon: '' });
    });
    return options;
  }

  private currentCategoryIndex(): number {
    return Math.max(0, this.categoryOptions().findIndex((category: UnitCategory) => category.id === this.input.category));
  }

  private currentCategory(): UnitCategory {
    return this.categoryOptions().find((item: UnitCategory) => item.id === this.input.category) ?? this.categoryOptions()[0];
  }

  private currentCategoryName(): string {
    const category = this.currentCategory();
    return category ? category.name : '未知分类';
  }

  private currentUnits(): UnitDefinition[] {
    return getUnitsForCategory(this.input.category);
  }

  private normalizedUnits(category: string, fromUnit: string, toUnit: string): NormalizedUnits {
    const units = getUnitsForCategory(category);
    const categoryConfig = this.categoryOptions().find((item: UnitCategory) => item.id === category) ?? this.categoryOptions()[0];
    if (units.length === 0) {
      return {
        fromUnit: categoryConfig.defaultFrom,
        toUnit: categoryConfig.defaultTo
      };
    }
    const safeFrom = units.find((item: UnitDefinition) => item.symbol === fromUnit);
    const safeTo = units.find((item: UnitDefinition) => item.symbol === toUnit);
    return {
      fromUnit: safeFrom ? fromUnit : categoryConfig.defaultFrom,
      toUnit: safeTo ? toUnit : categoryConfig.defaultTo
    };
  }

  private currentInput(): UnitConverterInput {
    const normalized = this.normalizedUnits(this.input.category, this.input.fromUnit, this.input.toUnit);
    return {
      category: this.input.category,
      value: Number(this.inputText),
      fromUnit: normalized.fromUnit,
      toUnit: normalized.toUnit,
      isGauge: this.input.isGauge,
      targetIsGauge: this.input.targetIsGauge,
      atmPressure: Number(this.atmPressureText),
      displayPrecision: this.input.displayPrecision
    };
  }

  private clearResult(): void {
    this.hasResult = false;
    this.errors = [];
  }

  private updateSelection(fromUnit: string, toUnit: string, isGauge: boolean, targetIsGauge: boolean): void {
    const normalized = this.normalizedUnits(this.input.category, fromUnit, toUnit);
    this.input = {
      category: this.input.category,
      value: this.input.value,
      fromUnit: normalized.fromUnit,
      toUnit: normalized.toUnit,
      isGauge,
      targetIsGauge,
      atmPressure: this.input.atmPressure,
      displayPrecision: this.input.displayPrecision
    };
  }

  private renderResult(nextResult: CalcResult<UnitConverterInput, UnitConverterOutput>, addHistory: boolean): void {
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
    if (addHistory) {
      appStateStore.addHistory(this.toHistoryRecord(nextResult, formatted.primary.value));
      this.onStateChange();
    }
  }

  private selectCategory(index: number): void {
    const selected = this.categoryOptions()[index];
    if (!selected) {
      return;
    }
    this.input = {
      category: selected.id,
      value: this.input.value,
      fromUnit: selected.defaultFrom,
      toUnit: selected.defaultTo,
      isGauge: false,
      targetIsGauge: false,
      atmPressure: this.input.atmPressure,
      displayPrecision: this.input.displayPrecision
    };
    this.inputText = formatValue(this.input.value, this.input.displayPrecision);
    this.clearResult();
  }

  private swapUnits(): void {
    const current = this.currentInput();
    const validation = validate(current);
    if (!validation.valid) {
      this.errors = validation.errors;
      this.hasResult = false;
      return;
    }

    const swapped = swapInput(current);
    const normalizedSwapped = this.normalizedUnits(swapped.category, swapped.fromUnit, swapped.toUnit);
    this.input = {
      category: swapped.category,
      value: swapped.value,
      fromUnit: normalizedSwapped.fromUnit,
      toUnit: normalizedSwapped.toUnit,
      isGauge: swapped.isGauge,
      targetIsGauge: swapped.targetIsGauge,
      atmPressure: swapped.atmPressure,
      displayPrecision: swapped.displayPrecision
    };
    this.inputText = formatValue(swapped.value, swapped.displayPrecision);
    this.atmPressureText = formatValue(swapped.atmPressure, 3);
    this.errors = [];
    this.renderResult(calculate(swapped), false);
  }

  private recalculate(): void {
    const nextInput = this.currentInput();
    const normalized = this.normalizedUnits(nextInput.category, nextInput.fromUnit, nextInput.toUnit);
    if (normalized.fromUnit !== nextInput.fromUnit || normalized.toUnit !== nextInput.toUnit) {
      this.updateSelection(normalized.fromUnit, normalized.toUnit, nextInput.isGauge, nextInput.targetIsGauge);
      return;
    }

    this.input = nextInput;
    const validation = validate(nextInput);
    this.errors = validation.errors;
    if (!validation.valid) {
      this.hasResult = false;
      return;
    }
    this.renderResult(calculate(nextInput), true);
  }

  private toHistoryRecord(result: CalcResult<UnitConverterInput, UnitConverterOutput>, formattedValue: string): HistoryRecord {
    const fromBasis = result.inputs.category === 'pressure' ? (result.inputs.isGauge ? '(g)' : '(a)') : '';
    const toBasis = result.inputs.category === 'pressure' ? (result.inputs.targetIsGauge ? '(g)' : '(a)') : '';
    return {
      id: `${result.toolId}-${result.createdAt}`,
      toolId: result.toolId,
      toolName: result.title,
      inputSummary: `${result.inputs.value} ${result.inputs.fromUnit}${fromBasis} -> ${result.inputs.toUnit}${toBasis}`,
      resultSummary: `${formattedValue} ${result.outputs.convertedUnit}`,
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
          ActionButton({ label: '返回', buttonHeight: 34, onAction: () => this.onBack() })
          Blank()
          ActionButton({
            label: this.favorited ? '已收藏' : '收藏',
            buttonHeight: 34,
            onAction: () => {
              appStateStore.toggleFavorite('unit-converter');
              this.favorited = appStateStore.isFavorite('unit-converter');
              this.onStateChange();
            }
          })
        }
        .width('100%')

        Column({ space: AppSpacing.sm }) {
          Text('单位换算').fontSize(24).fontWeight(FontWeight.Bold).fontColor(AppColors.textPrimary)
          Text('按工程场景快速换算单位，支持压力基准、标准流量和速度等常用量纲。').fontSize(14).fontColor(AppColors.textSecondary)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        Select(this.categorySelectOptions())
          .selected(this.currentCategoryIndex())
          .value(this.currentCategoryName())
          .fontColor(AppColors.textPrimary)
          .selectedOptionFontColor(AppColors.textPrimary)
          .optionFontColor(AppColors.textPrimary)
          .selectedOptionBgColor(AppColors.accentSurface)
          .optionBgColor(AppColors.surface)
          .menuBackgroundColor(AppColors.surface)
          .arrowModifier(getSelectArrowModifier())
          .onSelect((index: number) => this.selectCategory(index))

        UnitInput({
          label: '待转换数值',
          valueText: this.inputText,
          selectedUnit: this.input.fromUnit,
          units: this.currentUnits(),
          error: this.firstErrorFor('value'),
          onValueChange: (value: string) => {
            this.inputText = value;
            this.clearResult();
          },
          onUnitChange: (unitSymbol: string) => {
            this.updateSelection(unitSymbol, this.input.toUnit, this.input.isGauge, this.input.targetIsGauge);
            this.clearResult();
          }
        })

        UnitInput({
          label: '目标单位',
          valueText: '',
          selectedUnit: this.input.toUnit,
          units: this.currentUnits(),
          error: this.firstErrorFor('toUnit'),
          showValueInput: false,
          onValueChange: () => {},
          onUnitChange: (unitSymbol: string) => {
            this.updateSelection(this.input.fromUnit, unitSymbol, this.input.isGauge, this.input.targetIsGauge);
            this.clearResult();
          }
        })

        if (this.input.category === 'pressure') {
          Column({ space: AppSpacing.sm }) {
            Text('压力参数').fontSize(15).fontWeight(FontWeight.Medium).fontColor(AppColors.textPrimary)
            Row({ space: AppSpacing.sm }) {
              Text('输入为表压').fontSize(13).fontColor(AppColors.textSecondary).layoutWeight(1)
              Toggle({ type: ToggleType.Switch, isOn: this.input.isGauge })
                .onChange((isOn: boolean) => {
                  this.updateSelection(this.input.fromUnit, this.input.toUnit, isOn, this.input.targetIsGauge);
                  this.clearResult();
                })
            }
            .width('100%')
            Row({ space: AppSpacing.sm }) {
              Text('输出为表压').fontSize(13).fontColor(AppColors.textSecondary).layoutWeight(1)
              Toggle({ type: ToggleType.Switch, isOn: this.input.targetIsGauge })
                .onChange((isOn: boolean) => {
                  this.updateSelection(this.input.fromUnit, this.input.toUnit, this.input.isGauge, isOn);
                  this.clearResult();
                })
            }
            .width('100%')
            Row({ space: AppSpacing.sm }) {
              Text('大气压').fontSize(13).fontColor(AppColors.textSecondary).width(72)
              TextInput({ text: this.atmPressureText, placeholder: '101.325' })
                .type(InputType.NUMBER_DECIMAL)
                .layoutWeight(1)
                .height(40)
                .fontColor(AppColors.textPrimary)
                .placeholderColor(AppColors.textTertiary)
                .onChange((value: string) => {
                  this.atmPressureText = value;
                  this.clearResult();
                })
              Text('kPa').fontSize(13).fontColor(AppColors.textSecondary).width(42)
            }
            .width('100%')
            if (this.firstErrorFor('atmPressure').length > 0) {
              Text(this.firstErrorFor('atmPressure')).fontSize(12).fontColor(AppColors.danger)
            }
          }
          .width('100%')
          .padding(AppSpacing.lg)
          .backgroundColor(AppColors.surface)
          .borderRadius(8)
          .border({ width: 1, color: AppColors.border })
        }

        Row({ space: AppSpacing.sm }) {
          ActionButton({ label: '交换', buttonHeight: 44, onAction: () => this.swapUnits() }).layoutWeight(1)
          ActionButton({ label: '计算', tone: 'primary', buttonHeight: 44, onAction: () => this.recalculate() }).layoutWeight(1)
        }
        .width('100%')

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
}
