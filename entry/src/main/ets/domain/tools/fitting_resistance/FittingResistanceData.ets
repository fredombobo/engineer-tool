import { FittingOption } from './FittingResistanceTypes';

export const FITTING_RESISTANCE_SOURCE = 'Crane TP 410 / 化工工艺设计手册常用管件 K 值与 Le/D 表';
export const FITTING_RESISTANCE_SOURCE_STATUS = 'partial';

export const FITTING_OPTIONS: FittingOption[] = [
  { id: 'elbow_90_short', name: '90°弯头 r/d=1.0', size: '标准', kValue: 0.35, leOverD: 17, sourceStatus: 'verified', note: '参考表原值迁移' },
  { id: 'elbow_90_long', name: '90°弯头 r/d=1.5', size: '标准', kValue: 0.25, leOverD: 14, sourceStatus: 'verified', note: '参考表原值迁移' },
  { id: 'elbow_45', name: '45°弯头', size: '标准', kValue: 0.20, leOverD: 10, sourceStatus: 'verified', note: '参考表原值迁移' },
  { id: 'tee_run', name: '三通直通', size: '标准', kValue: 0.30, leOverD: 12, sourceStatus: 'verified', note: '参考表原值迁移' },
  { id: 'tee_branch', name: '三通分支', size: '标准', kValue: 0.70, leOverD: 40, sourceStatus: 'verified', note: '参考表原值迁移' },
  { id: 'gate_valve_open', name: '闸阀 全开', size: '标准', kValue: 0.15, leOverD: 8, sourceStatus: 'verified', note: '参考表原值迁移' },
  { id: 'globe_valve_open', name: '截止阀 全开', size: '标准', kValue: 8.0, leOverD: 340, sourceStatus: 'partial', note: '工程评审指出参考源码 K=4.0 偏低，按 Crane 6~10 区间取保守值 8.0' },
  { id: 'ball_valve_open', name: '球阀 全开', size: '标准', kValue: 0.05, leOverD: 3, sourceStatus: 'verified', note: '参考表原值迁移' },
  { id: 'butterfly_valve_open', name: '蝶阀 全开', size: '标准', kValue: 0.30, leOverD: 17, sourceStatus: 'verified', note: '参考表原值迁移' },
  { id: 'swing_check_valve', name: '止回阀 旋启式', size: '标准', kValue: 2.0, leOverD: 100, sourceStatus: 'verified', note: '参考表原值迁移' },
  { id: 'lift_check_valve', name: '止回阀 升降式', size: '标准', kValue: 8.0, leOverD: 400, sourceStatus: 'partial', note: '工程评审指出参考源码 K=5.0 偏低，按 6~12 区间取中值 8.0' },
  { id: 'sudden_expansion', name: '突然扩大 面积比2:1', size: '标准', kValue: 0.55, leOverD: 30, sourceStatus: 'verified', note: '参考表原值迁移' },
  { id: 'sudden_contraction', name: '突然缩小 面积比2:1', size: '标准', kValue: 0.30, leOverD: 15, sourceStatus: 'verified', note: '参考表原值迁移' },
  { id: 'pipe_entrance_sharp', name: '管入口 平齐', size: '标准', kValue: 0.50, leOverD: 25, sourceStatus: 'verified', note: '参考表原值迁移' },
  { id: 'pipe_entrance_rounded', name: '管入口 圆角', size: '标准', kValue: 0.10, leOverD: 5, sourceStatus: 'verified', note: '参考表原值迁移' },
  { id: 'pipe_exit', name: '管出口', size: '标准', kValue: 1.00, leOverD: 50, sourceStatus: 'verified', note: '参考表原值迁移' },
  { id: 'y_strainer', name: 'Y 型过滤器', size: '标准', kValue: 3.0, leOverD: 150, sourceStatus: 'verified', note: '参考表原值迁移' },
  { id: 'orifice_meter', name: '流量计 孔板', size: '标准', kValue: 4.0, leOverD: 200, sourceStatus: 'verified', note: '参考表原值迁移' },
  { id: 'full_bore_ball_valve', name: '全径球阀', size: '标准', kValue: 0.04, leOverD: 2, sourceStatus: 'verified', note: '参考表原值迁移' },
  { id: 'plug_valve', name: '旋塞阀', size: '标准', kValue: 0.50, leOverD: 25, sourceStatus: 'verified', note: '参考表原值迁移' },
  { id: 'angle_valve_open', name: '角阀 全开', size: '标准', kValue: 2.0, leOverD: 100, sourceStatus: 'verified', note: '参考表原值迁移' }
];

export function findFittingOption(typeId: string): FittingOption | undefined {
  return FITTING_OPTIONS.find((item: FittingOption) => item.id === typeId);
}
