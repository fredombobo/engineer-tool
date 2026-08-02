import { SymbolGlyphModifier } from '@kit.ArkUI';

export interface AppColorTokens {
  brand: string;
  brandDark: string;
  blue: string;
  green: string;
  orange: string;
  textPrimary: string;
  textSecondary: string;
  textTertiary: string;
  border: string;
  background: string;
  surface: string;
  surfaceSubtle: string;
  accentSurface: string;
  accentBorder: string;
  warningSurface: string;
  dangerSurface: string;
  warning: string;
  danger: string;
  info: string;
}

export interface AppSpacingTokens {
  xs: number;
  sm: number;
  md: number;
  lg: number;
  xl: number;
}

export type AppThemeId = 'teal' | 'berryGray' | 'night';

const TEAL_THEME: AppColorTokens = {
  brand: '#2457A6',
  brandDark: '#173B73',
  blue: '#2457A6',
  green: '#15803D',
  orange: '#C2410C',
  textPrimary: '#172033',
  textSecondary: '#526174',
  textTertiary: '#7B8798',
  border: '#D7DEE7',
  background: '#F6F8FA',
  surface: '#FFFFFF',
  surfaceSubtle: '#F1F5F9',
  accentSurface: '#EEF4FF',
  accentBorder: '#AFC7EE',
  warningSurface: '#FFF7ED',
  dangerSurface: '#FEF2F2',
  warning: '#B45309',
  danger: '#B91C1C',
  info: '#0369A1'
};

const BERRY_GRAY_THEME: AppColorTokens = {
  brand: '#A51482',
  brandDark: '#791060',
  blue: '#5B6B80',
  green: '#3F7A62',
  orange: '#A65F18',
  textPrimary: '#271B26',
  textSecondary: '#655766',
  textTertiary: '#837582',
  border: '#D9D3DA',
  background: '#F6F4F6',
  surface: '#FFFFFF',
  surfaceSubtle: '#EFEBF0',
  accentSurface: '#FAEFF7',
  accentBorder: '#D8A7CA',
  warningSurface: '#FFF6EA',
  dangerSurface: '#FDF0F2',
  warning: '#A75D0C',
  danger: '#B4233F',
  info: '#4B657E'
};

const NIGHT_THEME: AppColorTokens = {
  brand: '#5B8FE8',
  brandDark: '#B9D2FF',
  blue: '#38BDF8',
  green: '#4ADE80',
  orange: '#FDBA74',
  textPrimary: '#F1F5F9',
  textSecondary: '#B7C3D1',
  textTertiary: '#8492A6',
  border: '#344450',
  background: '#101417',
  surface: '#182126',
  surfaceSubtle: '#223038',
  accentSurface: '#172B4D',
  accentBorder: '#4169A8',
  warningSurface: '#3D2B1A',
  dangerSurface: '#412126',
  warning: '#FDBA74',
  danger: '#FDA4AF',
  info: '#7DD3FC'
};

function colorsForTheme(themeId: AppThemeId): AppColorTokens {
  if (themeId === 'berryGray') {
    return BERRY_GRAY_THEME;
  }
  if (themeId === 'night') {
    return NIGHT_THEME;
  }
  return TEAL_THEME;
}

export function getAppThemeColors(themeId: AppThemeId): AppColorTokens {
  return colorsForTheme(themeId);
}

export function getSelectArrowModifier(): SymbolGlyphModifier {
  const modifier = new SymbolGlyphModifier();
  modifier.fontColor([AppColors.textSecondary]);
  return modifier;
}

export const AppColors: AppColorTokens = {
  brand: TEAL_THEME.brand,
  brandDark: TEAL_THEME.brandDark,
  blue: TEAL_THEME.blue,
  green: TEAL_THEME.green,
  orange: TEAL_THEME.orange,
  textPrimary: TEAL_THEME.textPrimary,
  textSecondary: TEAL_THEME.textSecondary,
  textTertiary: TEAL_THEME.textTertiary,
  border: TEAL_THEME.border,
  background: TEAL_THEME.background,
  surface: TEAL_THEME.surface,
  surfaceSubtle: TEAL_THEME.surfaceSubtle,
  accentSurface: TEAL_THEME.accentSurface,
  accentBorder: TEAL_THEME.accentBorder,
  warningSurface: TEAL_THEME.warningSurface,
  dangerSurface: TEAL_THEME.dangerSurface,
  warning: TEAL_THEME.warning,
  danger: TEAL_THEME.danger,
  info: TEAL_THEME.info
};

export function applyAppTheme(themeId: AppThemeId): void {
  const theme = colorsForTheme(themeId);
  AppColors.brand = theme.brand;
  AppColors.brandDark = theme.brandDark;
  AppColors.blue = theme.blue;
  AppColors.green = theme.green;
  AppColors.orange = theme.orange;
  AppColors.textPrimary = theme.textPrimary;
  AppColors.textSecondary = theme.textSecondary;
  AppColors.textTertiary = theme.textTertiary;
  AppColors.border = theme.border;
  AppColors.background = theme.background;
  AppColors.surface = theme.surface;
  AppColors.surfaceSubtle = theme.surfaceSubtle;
  AppColors.accentSurface = theme.accentSurface;
  AppColors.accentBorder = theme.accentBorder;
  AppColors.warningSurface = theme.warningSurface;
  AppColors.dangerSurface = theme.dangerSurface;
  AppColors.warning = theme.warning;
  AppColors.danger = theme.danger;
  AppColors.info = theme.info;
}

export function getThemeLabel(themeId: AppThemeId): string {
  if (themeId === 'berryGray') {
    return '莓紫灰';
  }
  if (themeId === 'night') {
    return '夜间模式';
  }
  return '工业蓝浅色';
}

export const AppSpacing: AppSpacingTokens = {
  xs: 4,
  sm: 8,
  md: 12,
  lg: 16,
  xl: 24
};
