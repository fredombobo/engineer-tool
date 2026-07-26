import { SourceStatus } from '../../core/Models';

export type PipeStandardId = 'GB' | 'HG' | 'ASME';

export interface PipeSpecRecord {
  dn: number;
  nps: string;
  od: number;
  schedule: string;
  wallThickness: number;
  id: number;
}

export interface PipeStandardData {
  id: PipeStandardId;
  label: string;
  standard: string;
  description: string;
  sourceStatus: SourceStatus;
  records: PipeSpecRecord[];
}

export interface VelocityRange {
  mediaType: string;
  condition: string;
  minVelocity: number;
  maxVelocity: number;
  recommendedVelocity: number;
}

const GB_RECORDS: PipeSpecRecord[] = [
  { dn: 15, nps: '1/2"', od: 21.3, schedule: 'Sch5S', wallThickness: 1.6, id: 18.1 },
  { dn: 15, nps: '1/2"', od: 21.3, schedule: 'Sch40', wallThickness: 2.77, id: 15.76 },
  { dn: 15, nps: '1/2"', od: 21.3, schedule: 'Sch80', wallThickness: 3.73, id: 13.84 },
  { dn: 20, nps: '3/4"', od: 26.9, schedule: 'Sch5S', wallThickness: 1.6, id: 23.7 },
  { dn: 20, nps: '3/4"', od: 26.9, schedule: 'Sch40', wallThickness: 2.87, id: 21.16 },
  { dn: 20, nps: '3/4"', od: 26.9, schedule: 'Sch80', wallThickness: 3.91, id: 19.08 },
  { dn: 25, nps: '1"', od: 33.7, schedule: 'Sch5S', wallThickness: 1.6, id: 30.5 },
  { dn: 25, nps: '1"', od: 33.7, schedule: 'Sch40', wallThickness: 3.38, id: 26.94 },
  { dn: 25, nps: '1"', od: 33.7, schedule: 'Sch80', wallThickness: 4.55, id: 24.6 },
  { dn: 32, nps: '1-1/4"', od: 42.4, schedule: 'Sch5S', wallThickness: 1.6, id: 39.2 },
  { dn: 32, nps: '1-1/4"', od: 42.4, schedule: 'Sch40', wallThickness: 3.56, id: 35.28 },
  { dn: 32, nps: '1-1/4"', od: 42.4, schedule: 'Sch80', wallThickness: 4.85, id: 32.7 },
  { dn: 40, nps: '1-1/2"', od: 48.3, schedule: 'Sch5S', wallThickness: 1.6, id: 45.1 },
  { dn: 40, nps: '1-1/2"', od: 48.3, schedule: 'Sch40', wallThickness: 3.68, id: 40.94 },
  { dn: 40, nps: '1-1/2"', od: 48.3, schedule: 'Sch80', wallThickness: 5.08, id: 38.14 },
  { dn: 50, nps: '2"', od: 60.3, schedule: 'Sch5S', wallThickness: 1.6, id: 57.1 },
  { dn: 50, nps: '2"', od: 60.3, schedule: 'Sch40', wallThickness: 3.91, id: 52.48 },
  { dn: 50, nps: '2"', od: 60.3, schedule: 'Sch80', wallThickness: 5.54, id: 49.22 },
  { dn: 65, nps: '2-1/2"', od: 76.1, schedule: 'Sch40', wallThickness: 5.16, id: 65.78 },
  { dn: 65, nps: '2-1/2"', od: 76.1, schedule: 'Sch80', wallThickness: 7.01, id: 62.08 },
  { dn: 80, nps: '3"', od: 88.9, schedule: 'Sch40', wallThickness: 5.49, id: 77.92 },
  { dn: 80, nps: '3"', od: 88.9, schedule: 'Sch80', wallThickness: 7.62, id: 73.66 },
  { dn: 100, nps: '4"', od: 114.3, schedule: 'Sch40', wallThickness: 6.02, id: 102.26 },
  { dn: 100, nps: '4"', od: 114.3, schedule: 'Sch80', wallThickness: 8.56, id: 97.18 },
  { dn: 125, nps: '5"', od: 139.7, schedule: 'Sch40', wallThickness: 6.55, id: 126.6 },
  { dn: 125, nps: '5"', od: 139.7, schedule: 'Sch80', wallThickness: 9.53, id: 120.64 },
  { dn: 150, nps: '6"', od: 168.3, schedule: 'Sch40', wallThickness: 7.11, id: 154.08 },
  { dn: 150, nps: '6"', od: 168.3, schedule: 'Sch80', wallThickness: 10.97, id: 146.36 },
  { dn: 200, nps: '8"', od: 219.1, schedule: 'Sch40', wallThickness: 8.18, id: 202.74 },
  { dn: 200, nps: '8"', od: 219.1, schedule: 'Sch80', wallThickness: 12.7, id: 193.7 },
  { dn: 250, nps: '10"', od: 273.0, schedule: 'Sch40', wallThickness: 9.27, id: 254.46 },
  { dn: 250, nps: '10"', od: 273.0, schedule: 'Sch80', wallThickness: 12.7, id: 247.6 },
  { dn: 300, nps: '12"', od: 323.9, schedule: 'Sch40', wallThickness: 10.31, id: 303.28 },
  { dn: 300, nps: '12"', od: 323.9, schedule: 'Sch80', wallThickness: 12.7, id: 298.5 },
  { dn: 350, nps: '14"', od: 355.6, schedule: 'Sch40', wallThickness: 11.13, id: 333.34 },
  { dn: 400, nps: '16"', od: 406.4, schedule: 'Sch40', wallThickness: 12.7, id: 381.0 },
  { dn: 450, nps: '18"', od: 457.2, schedule: 'Sch40', wallThickness: 14.27, id: 428.66 },
  { dn: 500, nps: '20"', od: 508.0, schedule: 'Sch40', wallThickness: 15.09, id: 477.82 },
  { dn: 600, nps: '24"', od: 609.6, schedule: 'Sch40', wallThickness: 17.48, id: 574.64 }
];

const HG_RECORDS: PipeSpecRecord[] = [
  { dn: 15, nps: '1/2"', od: 18, schedule: 'Sch40', wallThickness: 2.5, id: 13.0 },
  { dn: 20, nps: '3/4"', od: 25, schedule: 'Sch40', wallThickness: 3.0, id: 19.0 },
  { dn: 25, nps: '1"', od: 32, schedule: 'Sch40', wallThickness: 3.0, id: 26.0 },
  { dn: 32, nps: '1-1/4"', od: 38, schedule: 'Sch40', wallThickness: 3.0, id: 32.0 },
  { dn: 40, nps: '1-1/2"', od: 45, schedule: 'Sch40', wallThickness: 3.5, id: 38.0 },
  { dn: 50, nps: '2"', od: 57, schedule: 'Sch40', wallThickness: 3.5, id: 50.0 },
  { dn: 65, nps: '2-1/2"', od: 76, schedule: 'Sch40', wallThickness: 4.0, id: 68.0 },
  { dn: 80, nps: '3"', od: 89, schedule: 'Sch40', wallThickness: 4.0, id: 81.0 },
  { dn: 100, nps: '4"', od: 108, schedule: 'Sch40', wallThickness: 4.0, id: 100.0 },
  { dn: 125, nps: '5"', od: 133, schedule: 'Sch40', wallThickness: 4.0, id: 125.0 },
  { dn: 150, nps: '6"', od: 159, schedule: 'Sch40', wallThickness: 4.5, id: 150.0 },
  { dn: 200, nps: '8"', od: 219, schedule: 'Sch40', wallThickness: 6.0, id: 207.0 },
  { dn: 250, nps: '10"', od: 273, schedule: 'Sch40', wallThickness: 7.0, id: 259.0 },
  { dn: 300, nps: '12"', od: 325, schedule: 'Sch40', wallThickness: 8.0, id: 309.0 },
  { dn: 350, nps: '14"', od: 377, schedule: 'Sch40', wallThickness: 9.0, id: 359.0 },
  { dn: 400, nps: '16"', od: 426, schedule: 'Sch40', wallThickness: 10.0, id: 406.0 },
  { dn: 450, nps: '18"', od: 478, schedule: 'Sch40', wallThickness: 11.0, id: 456.0 },
  { dn: 500, nps: '20"', od: 530, schedule: 'Sch40', wallThickness: 12.0, id: 506.0 },
  { dn: 600, nps: '24"', od: 630, schedule: 'Sch40', wallThickness: 14.0, id: 602.0 }
];

const ASME_RECORDS: PipeSpecRecord[] = [
  { dn: 15, nps: '1/2"', od: 21.34, schedule: 'Sch40', wallThickness: 2.77, id: 15.8 },
  { dn: 15, nps: '1/2"', od: 21.34, schedule: 'Sch80', wallThickness: 3.73, id: 13.88 },
  { dn: 20, nps: '3/4"', od: 26.67, schedule: 'Sch40', wallThickness: 2.87, id: 20.93 },
  { dn: 20, nps: '3/4"', od: 26.67, schedule: 'Sch80', wallThickness: 3.91, id: 18.85 },
  { dn: 25, nps: '1"', od: 33.4, schedule: 'Sch40', wallThickness: 3.38, id: 26.64 },
  { dn: 25, nps: '1"', od: 33.4, schedule: 'Sch80', wallThickness: 4.55, id: 24.3 },
  { dn: 40, nps: '1-1/2"', od: 48.26, schedule: 'Sch40', wallThickness: 3.68, id: 40.9 },
  { dn: 40, nps: '1-1/2"', od: 48.26, schedule: 'Sch80', wallThickness: 5.08, id: 38.1 },
  { dn: 50, nps: '2"', od: 60.33, schedule: 'Sch40', wallThickness: 3.91, id: 52.51 },
  { dn: 50, nps: '2"', od: 60.33, schedule: 'Sch80', wallThickness: 5.54, id: 49.25 },
  { dn: 80, nps: '3"', od: 88.9, schedule: 'Sch40', wallThickness: 5.49, id: 77.92 },
  { dn: 80, nps: '3"', od: 88.9, schedule: 'Sch80', wallThickness: 7.62, id: 73.66 },
  { dn: 100, nps: '4"', od: 114.3, schedule: 'Sch40', wallThickness: 6.02, id: 102.26 },
  { dn: 100, nps: '4"', od: 114.3, schedule: 'Sch80', wallThickness: 8.56, id: 97.18 },
  { dn: 150, nps: '6"', od: 168.28, schedule: 'Sch40', wallThickness: 7.11, id: 154.06 },
  { dn: 150, nps: '6"', od: 168.28, schedule: 'Sch80', wallThickness: 10.97, id: 146.34 },
  { dn: 200, nps: '8"', od: 219.08, schedule: 'Sch40', wallThickness: 8.18, id: 202.72 },
  { dn: 200, nps: '8"', od: 219.08, schedule: 'Sch80', wallThickness: 12.7, id: 193.68 },
  { dn: 250, nps: '10"', od: 273.05, schedule: 'Sch40', wallThickness: 9.27, id: 254.51 },
  { dn: 300, nps: '12"', od: 323.85, schedule: 'Sch40', wallThickness: 10.31, id: 303.23 },
  { dn: 350, nps: '14"', od: 355.6, schedule: 'Sch40', wallThickness: 11.13, id: 333.34 },
  { dn: 400, nps: '16"', od: 406.4, schedule: 'Sch40', wallThickness: 12.7, id: 381.0 },
  { dn: 450, nps: '18"', od: 457.2, schedule: 'Sch40', wallThickness: 14.27, id: 428.66 },
  { dn: 500, nps: '20"', od: 508.0, schedule: 'Sch40', wallThickness: 15.09, id: 477.82 },
  { dn: 600, nps: '24"', od: 609.6, schedule: 'Sch40', wallThickness: 17.48, id: 574.64 }
];

export const PIPE_STANDARDS: PipeStandardData[] = [
  {
    id: 'GB',
    label: 'GB/T 17395',
    standard: 'GB/T 17395-2008',
    description: '无缝钢管尺寸、外形、重量及允许偏差',
    sourceStatus: 'verified',
    records: GB_RECORDS
  },
  {
    id: 'HG',
    label: 'HG/T 20553',
    standard: 'GB/T 17395-2008 / HG/T 20553-2011',
    description: '化工行业常用钢管规格 (HG系列, II系列)',
    sourceStatus: 'verified',
    records: HG_RECORDS
  },
  {
    id: 'ASME',
    label: 'ASME B36',
    standard: 'ASME B36.10M / B36.19M',
    description: '美标焊接和无缝钢管',
    sourceStatus: 'verified',
    records: ASME_RECORDS
  }
];

export const VELOCITY_RECOMMENDED: VelocityRange[] = [
  { mediaType: '水(一般管道)', condition: 'DN≤50', minVelocity: 0.5, maxVelocity: 2.0, recommendedVelocity: 1.5 },
  { mediaType: '水(一般管道)', condition: 'DN50-200', minVelocity: 1.0, maxVelocity: 3.0, recommendedVelocity: 2.0 },
  { mediaType: '水(一般管道)', condition: 'DN>200', minVelocity: 1.5, maxVelocity: 4.0, recommendedVelocity: 2.5 },
  { mediaType: '水(泵进口)', condition: '所有', minVelocity: 0.5, maxVelocity: 2.0, recommendedVelocity: 1.0 },
  { mediaType: '水(泵出口)', condition: '所有', minVelocity: 1.5, maxVelocity: 3.5, recommendedVelocity: 2.5 },
  { mediaType: '饱和蒸汽', condition: 'DN≤50', minVelocity: 15, maxVelocity: 25, recommendedVelocity: 20 },
  { mediaType: '饱和蒸汽', condition: 'DN50-200', minVelocity: 20, maxVelocity: 35, recommendedVelocity: 28 },
  { mediaType: '饱和蒸汽', condition: 'DN>200', minVelocity: 25, maxVelocity: 45, recommendedVelocity: 35 },
  { mediaType: '压缩空气', condition: '所有', minVelocity: 8, maxVelocity: 20, recommendedVelocity: 12 },
  { mediaType: '氢气', condition: '所有', minVelocity: 6, maxVelocity: 12, recommendedVelocity: 8 },
  { mediaType: '氯气', condition: '所有', minVelocity: 5, maxVelocity: 10, recommendedVelocity: 7 },
  { mediaType: '氧气', condition: '所有', minVelocity: 5, maxVelocity: 8, recommendedVelocity: 6 },
  { mediaType: '硫酸', condition: '所有', minVelocity: 0.8, maxVelocity: 2.0, recommendedVelocity: 1.2 },
  { mediaType: '盐酸', condition: '所有', minVelocity: 1.0, maxVelocity: 2.5, recommendedVelocity: 1.5 },
  { mediaType: 'NaOH溶液', condition: '所有', minVelocity: 1.0, maxVelocity: 2.5, recommendedVelocity: 1.5 },
  { mediaType: 'NaCl溶液', condition: '所有', minVelocity: 1.0, maxVelocity: 3.0, recommendedVelocity: 2.0 },
  { mediaType: '油品', condition: '所有', minVelocity: 0.5, maxVelocity: 2.5, recommendedVelocity: 1.5 },
  { mediaType: '自然循环(重力流)', condition: '所有', minVelocity: 0.3, maxVelocity: 1.0, recommendedVelocity: 0.5 }
];

export function getStandard(id: PipeStandardId): PipeStandardData {
  const found = PIPE_STANDARDS.find((item: PipeStandardData) => item.id === id);
  return found || PIPE_STANDARDS[0];
}

export function getSchedules(id: PipeStandardId): string[] {
  const records = getStandard(id).records;
  const result: string[] = ['ALL'];
  records.forEach((record: PipeSpecRecord) => {
    if (!result.includes(record.schedule)) {
      result.push(record.schedule);
    }
  });
  return result;
}

export function getVelocityRanges(mediaType: string): VelocityRange[] {
  if (!mediaType || mediaType === '不校核') {
    return [];
  }
  return VELOCITY_RECOMMENDED.filter((range: VelocityRange) =>
    range.mediaType.includes(mediaType) || mediaType.includes(range.mediaType)
  );
}

