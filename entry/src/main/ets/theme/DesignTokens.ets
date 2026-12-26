/**
 * 「东方光韵 · Luminous Orbital」 HarmonyOS NEXT Design System
 *
 * A bespoke visual language built for HarmonyOS NEXT:
 * - Warm Porcelain Light (宣纸晨光) & Obsidian Glass Dark (星夜琉璃)
 * - Oriental Mineral Accent Palette (东方矿物色系) with matched luminous glow stops
 * - Harmonized continuous radii, layered translucency, and tactile spring timings
 */

export interface ThemePalette {
  isDark: boolean;
  // Surfaces
  pageBg: string;
  pageBgSecondary: string;
  cardBg: string;
  cardBgElevated: string;
  cardBorder: string;
  glassBg: string;
  glassBorder: string;
  pillBg: string;
  pillActiveBg: string;
  // Typography
  textPrimary: string;
  textSecondary: string;
  textTertiary: string;
  textOnAccent: string;
  // Brand & Semantic
  brandPrimary: string;
  brandGlow: string;
  success: string;
  warning: string;
  danger: string;
  // Canvas & Ring Tracks
  ringTrack: string;
  divider: string;
  heatmapEmpty: string;
  shadowColor: string;
}

export interface MineralTone {
  id: string;
  name: string;
  primary: string;
  glow: string;
  softLight: string;
  softDark: string;
}

export const MINERAL_TONES: MineralTone[] = [
  {
    id: 'azure',
    name: '鸿蒙蔚蓝',
    primary: '#0A59F7',
    glow: '#38BDF8',
    softLight: '#EAF2FF',
    softDark: '#132444'
  },
  {
    id: 'jade',
    name: '翡翠青瓷',
    primary: '#0D9488',
    glow: '#2DD4BF',
    softLight: '#E6FAF7',
    softDark: '#0F2E2C'
  },
  {
    id: 'amber',
    name: '琥珀晨光',
    primary: '#D97706',
    glow: '#FBBF24',
    softLight: '#FEF5E7',
    softDark: '#33240F'
  },
  {
    id: 'coral',
    name: '珊瑚朱砂',
    primary: '#E11D48',
    glow: '#FB7185',
    softLight: '#FDECF0',
    softDark: '#36131E'
  },
  {
    id: 'iris',
    name: '紫藤暮烟',
    primary: '#7C3AED',
    glow: '#A78BFA',
    softLight: '#F2ECFE',
    softDark: '#23173D'
  },
  {
    id: 'indigo',
    name: '黛青星夜',
    primary: '#2563EB',
    glow: '#60A5FA',
    softLight: '#ECF3FF',
    softDark: '#142240'
  }
];

export const LIGHT_PALETTE: ThemePalette = {
  isDark: false,
  pageBg: '#F6F5F0',          // 宣纸暖白
  pageBgSecondary: '#EEECE4',
  cardBg: '#FFFFFF',
  cardBgElevated: '#FDFCF9',
  cardBorder: '#12000000',
  glassBg: '#E6FFFFFF',
  glassBorder: '#24FFFFFF',
  pillBg: '#ECEAE2',
  pillActiveBg: '#161A26',
  textPrimary: '#161A26',
  textSecondary: '#5A6173',
  textTertiary: '#8D93A3',
  textOnAccent: '#FFFFFF',
  brandPrimary: '#0A59F7',
  brandGlow: '#38BDF8',
  success: '#0D9488',
  warning: '#D97706',
  danger: '#E11D48',
  ringTrack: '#EBE9E1',
  divider: '#0F000000',
  heatmapEmpty: '#E8E6DE',
  shadowColor: '#14161A26'
};

export const DARK_PALETTE: ThemePalette = {
  isDark: true,
  pageBg: '#0B0F1A',          // 星夜琉璃深蓝黑
  pageBgSecondary: '#111829',
  cardBg: '#151D30',
  cardBgElevated: '#1B253D',
  cardBorder: '#1FFFFFFF',
  glassBg: '#CC151D30',
  glassBorder: '#29FFFFFF',
  pillBg: '#1C253B',
  pillActiveBg: '#F4F6FA',
  textPrimary: '#F4F6FA',
  textSecondary: '#9BA6BE',
  textTertiary: '#636E87',
  textOnAccent: '#0B0F1A',
  brandPrimary: '#3B82F6',
  brandGlow: '#38BDF8',
  success: '#2DD4BF',
  warning: '#FBBF24',
  danger: '#FB7185',
  ringTrack: '#25314D',
  divider: '#17FFFFFF',
  heatmapEmpty: '#1D2740',
  shadowColor: '#40000000'
};

export class DesignTokens {
  static readonly RADIUS_CARD: number = 24;
  static readonly RADIUS_SUBCARD: number = 18;
  static readonly RADIUS_PILL: number = 999;
  static readonly SPACE_XS: number = 6;
  static readonly SPACE_SM: number = 10;
  static readonly SPACE_MD: number = 16;
  static readonly SPACE_LG: number = 22;
  static readonly SPACE_XL: number = 28;

  static getPalette(isDark: boolean): ThemePalette {
    return isDark ? DARK_PALETTE : LIGHT_PALETTE;
  }

  static getMineralTone(toneId: string): MineralTone {
    for (let i = 0; i < MINERAL_TONES.length; i++) {
      if (MINERAL_TONES[i].id === toneId) {
        return MINERAL_TONES[i];
      }
    }
    return MINERAL_TONES[0];
  }

  static getSoftToneBg(toneId: string, isDark: boolean): string {
    const tone = DesignTokens.getMineralTone(toneId);
    return isDark ? tone.softDark : tone.softLight;
  }
}
