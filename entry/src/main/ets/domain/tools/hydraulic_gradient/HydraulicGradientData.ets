import { ChannelPreset } from './HydraulicGradientTypes';

export const HYDRAULIC_GRADIENT_SOURCE = 'Manning open-channel formula; reference mini-program tool hydraulic-gradient';
export const HYDRAULIC_GRADIENT_SOURCE_STATUS = 'partial';

export const CHANNEL_PRESETS: ChannelPreset[] = [
  { id: 'concrete_channel', name: '混凝土渠', shape: 'trapezoidal', roughnessN: 0.013, sourceStatus: 'partial' },
  { id: 'masonry_channel', name: '浆砌石渠', shape: 'trapezoidal', roughnessN: 0.025, sourceStatus: 'partial' },
  { id: 'earth_channel_straight', name: '土渠 直顺', shape: 'trapezoidal', roughnessN: 0.022, sourceStatus: 'partial' },
  { id: 'earth_channel_curved', name: '土渠 弯曲', shape: 'trapezoidal', roughnessN: 0.030, sourceStatus: 'partial' },
  { id: 'steel_pipe', name: '钢管', shape: 'circular', roughnessN: 0.012, sourceStatus: 'partial' },
  { id: 'cast_iron_pipe', name: '铸铁管', shape: 'circular', roughnessN: 0.013, sourceStatus: 'partial' },
  { id: 'concrete_pipe', name: '混凝土管', shape: 'circular', roughnessN: 0.014, sourceStatus: 'partial' },
  { id: 'plastic_pipe', name: '塑料管', shape: 'circular', roughnessN: 0.009, sourceStatus: 'partial' }
];
