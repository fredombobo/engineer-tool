import { SourceStatus } from '../../core/Models';
import { PhModeOption } from './PhCalculatorTypes';

export const PH_SOURCE = 'Reference mini-program pH calculator formulas; 25 degC aqueous chemistry with Kw=1e-14. Strong acid/base paths use water-autoionization correction; weak acid/base paths use exact quadratic dissociation instead of the reference square-root approximation.';
export const PH_SOURCE_STATUS: SourceStatus = 'partial';
export const PH_TEMPERATURE_C = 25;
export const KW_25C = 1e-14;

export const PH_MODE_OPTIONS: PhModeOption[] = [
  { id: 'strong-acid', name: '强酸', description: '完全电离，含水自电离修正' },
  { id: 'strong-base', name: '强碱', description: '完全电离，含水自电离修正' },
  { id: 'weak-acid', name: '弱酸', description: '一元弱酸精确二次方程' },
  { id: 'weak-base', name: '弱碱', description: '一元弱碱精确二次方程' },
  { id: 'buffer', name: '缓冲液', description: 'Henderson-Hasselbalch 公式' }
];

export function getPhModeOptions(): PhModeOption[] {
  return PH_MODE_OPTIONS.slice();
}
