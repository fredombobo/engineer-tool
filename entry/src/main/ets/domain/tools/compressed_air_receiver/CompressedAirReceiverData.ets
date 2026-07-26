export const COMPRESSED_AIR_SOURCE: string =
  'U.S. DOE Improving Compressed Air System Performance receiver-storage and pressure-decay guidance';
export const COMPRESSED_AIR_SOURCE_STATUS = 'partial';

export interface CompressedAirModeOption { id: string; name: string; }

const MODES: CompressedAirModeOption[] = [
  { id: 'available_storage', name: '可用标准储气量' },
  { id: 'receiver_size', name: '反算储气罐容积' },
  { id: 'pressure_decay_leak', name: '压降法估算泄漏' }
];

export function getCompressedAirModes(): CompressedAirModeOption[] { return MODES; }
