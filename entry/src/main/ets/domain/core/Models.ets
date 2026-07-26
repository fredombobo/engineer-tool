export type WarningLevel = 'info' | 'warning' | 'danger';
export type SourceStatus = 'verified' | 'partial' | 'source_required';
export type ToolStatus = 'implemented' | 'pending';

export interface UnitValue {
  value: number;
  unit: string;
}

export interface CalcWarning {
  level: WarningLevel;
  code: string;
  message: string;
}

export interface NormalizedInput {
  key: string;
  value: string;
}

export interface CalcResult<TInput, TOutput> {
  toolId: string;
  title: string;
  inputs: TInput;
  normalizedInputs: NormalizedInput[];
  assumptions: string[];
  formulaTrace: string[];
  outputs: TOutput;
  warnings: CalcWarning[];
  createdAt: string;
}

export interface ValidationIssue {
  field: string;
  code: string;
  message: string;
}

export interface ValidationResult {
  valid: boolean;
  errors: ValidationIssue[];
}

export interface UnitDefinition {
  symbol: string;
  name: string;
  factorToSI: number;
  offsetToSI: number;
  allowNegative: boolean;
  precision: number;
}

export interface UnitCategory {
  id: string;
  name: string;
  source: string;
  sourceStatus: SourceStatus;
  defaultFrom: string;
  defaultTo: string;
  units: UnitDefinition[];
}

export interface ToolMeta {
  id: string;
  name: string;
  moduleId: string;
  moduleName: string;
  description: string;
  status: ToolStatus;
}

export interface ToolModule {
  id: string;
  name: string;
  color: string;
  tools: ToolMeta[];
}

export interface FormattedPrimaryResult {
  label: string;
  value: string;
  unit: string;
  statusText: string;
}

export interface FormattedSecondaryResult {
  label: string;
  value: string;
  unit: string;
}

export interface FormattedResult {
  primary: FormattedPrimaryResult;
  secondary: FormattedSecondaryResult[];
  trace: string[];
  source: string;
}

export interface HistoryRecord {
  id: string;
  toolId: string;
  toolName: string;
  inputSummary: string;
  resultSummary: string;
  createdAt: string;
}

export interface FavoriteState {
  toolIds: string[];
}
