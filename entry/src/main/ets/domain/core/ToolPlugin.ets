import { CalcResult, FormattedResult, ValidationResult } from './Models';

export interface ToolPlugin<TInput, TOutput> {
  defaultInput(): TInput;
  validate(input: TInput): ValidationResult;
  calculate(input: TInput): CalcResult<TInput, TOutput>;
  format(result: CalcResult<TInput, TOutput>): FormattedResult;
}
