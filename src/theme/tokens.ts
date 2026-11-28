// Vingo design tokens — mirrored 1:1 from the Figma "Tokens" variables & styles.
import { Platform, TextStyle, ViewStyle } from 'react-native';

export const light = {
  bg: { primary: '#ffffff', secondary: '#f7f7f7', tertiary: '#ebebeb', inverse: '#222222', brand: '#5a2ef5', brandPressed: '#4a20d6', brandSubtle: '#f4f1ff', live: '#e8174a', liveSubtle: '#fff0f3', successSubtle: '#eaf7ee', errorSubtle: '#fff1ee', warningSubtle: '#fff6e5', scrim: 'rgba(0,0,0,0.40)', glass: 'rgba(255,255,255,0.72)' },
  surface: { iris: '#eeeaff', sky: '#e6f1ff', peach: '#ffeee2', mint: '#e3f5ea', rose: '#ffe9ef', sun: '#fff5d6', stone: '#f1eee9' },
  text: { primary: '#222222', secondary: '#6a6a6a', tertiary: '#929292', inverse: '#ffffff', onBrand: '#ffffff', brand: '#5a2ef5', live: '#e8174a', success: '#008a05', error: '#c13515', warning: '#b45f06' },
  border: { default: '#dddddd', subtle: '#ebebeb', strong: '#222222', brand: '#5a2ef5', error: '#c13515' },
  icon: { primary: '#222222', secondary: '#6a6a6a', tertiary: '#b0b0b0', inverse: '#ffffff', brand: '#5a2ef5', live: '#e8174a', success: '#008a05' },
};
// Dark mode values (used for on-colour headers, e.g. the Home tab's iris header)
export const dark = {
  bg: { ...light.bg, primary: '#121212', secondary: '#1e1e1e', tertiary: '#2a2a2a', inverse: '#ffffff', brand: '#6e47ff', glass: 'rgba(255,255,255,0.16)' },
  text: { ...light.text, primary: '#ffffff', secondary: '#b0b0b0', tertiary: '#6a6a6a', inverse: '#222222', brand: '#ae9aff' },
  icon: { ...light.icon, primary: '#ffffff', secondary: '#b0b0b0', inverse: '#222222' },
};
export const C = light;

export const prim = {
  n0: '#ffffff', n25: '#f7f7f7', n50: '#f2f2f2', n100: '#ebebeb', n200: '#dddddd', n300: '#b0b0b0', n400: '#929292', n500: '#6a6a6a', n600: '#484848', n700: '#3a3a3a', n800: '#2a2a2a', n900: '#222222', n950: '#121212',
  iris50: '#f4f1ff', iris100: '#e8e2ff', iris200: '#d0c4ff', iris300: '#ae9aff', iris400: '#8b6cff', iris500: '#6e47ff', iris600: '#5a2ef5', iris700: '#4a20d6', iris800: '#3a18a8', iris900: '#24106b',
  live50: '#fff0f3', live500: '#e8174a', green50: '#eaf7ee', green600: '#008a05', green400: '#3dbe5a', amber50: '#fff6e5', amber400: '#f5a524', amber600: '#b45f06',
  white16: 'rgba(255,255,255,0.16)', white72: 'rgba(255,255,255,0.72)', black8: 'rgba(0,0,0,0.08)', black40: 'rgba(0,0,0,0.40)',
};

export const space = { s2: 2, s4: 4, s6: 6, s8: 8, s12: 12, s16: 16, s20: 20, s24: 24, s32: 32, s40: 40, s48: 48, s64: 64, page: 24, section: 40 };
export const radius = { xs: 4, sm: 8, md: 12, lg: 16, xl: 20, xxl: 28, sheet: 32, full: 999 };

export const F = { regular: 'PlusJakartaSans_400Regular', medium: 'PlusJakartaSans_500Medium', semibold: 'PlusJakartaSans_600SemiBold', bold: 'PlusJakartaSans_700Bold' };
const t = (fontFamily: string, fontSize: number, lineHeight: number, letterSpacing = 0): TextStyle => ({ fontFamily, fontSize, lineHeight, letterSpacing });
export const type = {
  displayLarge: t(F.bold, 34, 40, -0.8),
  displayNumber: t(F.bold, 56, 60, -1.6),
  titleXL: t(F.semibold, 28, 32, -0.5),
  titleLarge: t(F.semibold, 24, 28, -0.4),
  titleMedium: t(F.semibold, 20, 24, -0.2),
  titleSmall: t(F.semibold, 18, 24, -0.2),
  headingSection: t(F.semibold, 20, 24, -0.3),
  headingCard: t(F.semibold, 15, 20, -0.1),
  bodyLarge: t(F.regular, 16, 24),
  bodyLargeStrong: t(F.semibold, 16, 24),
  bodyMedium: t(F.regular, 14, 20),
  bodyMediumStrong: t(F.semibold, 14, 20),
  bodySmall: t(F.regular, 13, 18),
  bodySmallStrong: t(F.semibold, 13, 18),
  caption: t(F.regular, 12, 16),
  captionStrong: t(F.semibold, 12, 16),
  captionBadge: t(F.bold, 11, 14, 0.1),
  labelTab: t(F.medium, 10, 12, 0.1),
  labelTabActive: t(F.semibold, 10, 12, 0.1),
  labelButton: t(F.semibold, 16, 20),
  labelButtonSmall: t(F.semibold, 14, 18),
  labelChip: t(F.medium, 14, 18),
  priceLarge: t(F.semibold, 18, 22, -0.2),
  priceMedium: t(F.semibold, 15, 20),
  priceBid: t(F.bold, 40, 44, -1.2),
};

// Effect styles (Elevation/*). Web uses boxShadow for exact multi-layer shadows.
const shadow = (web: string, native: ViewStyle): ViewStyle => (Platform.OS === 'web' ? ({ boxShadow: web } as ViewStyle) : native);
export const elevation = {
  hairline: shadow('0 0 0 1px rgba(0,0,0,0.08)', { borderWidth: StyleSheetHairline(), borderColor: 'rgba(0,0,0,0.08)' }),
  card: shadow('0 1px 2px rgba(0,0,0,0.06), 0 4px 16px rgba(0,0,0,0.08)', { shadowColor: '#000', shadowOpacity: 0.1, shadowRadius: 8, shadowOffset: { width: 0, height: 4 }, elevation: 3 }),
  search: shadow('0 2px 6px rgba(0,0,0,0.06), 0 6px 24px rgba(0,0,0,0.10)', { shadowColor: '#000', shadowOpacity: 0.12, shadowRadius: 12, shadowOffset: { width: 0, height: 6 }, elevation: 5 }),
  floating: shadow('0 4px 12px rgba(0,0,0,0.10), 0 12px 40px rgba(0,0,0,0.16)', { shadowColor: '#000', shadowOpacity: 0.18, shadowRadius: 20, shadowOffset: { width: 0, height: 12 }, elevation: 10 }),
  sheet: shadow('0 -4px 24px rgba(0,0,0,0.12)', { shadowColor: '#000', shadowOpacity: 0.12, shadowRadius: 12, shadowOffset: { width: 0, height: -4 }, elevation: 12 }),
};
function StyleSheetHairline() { return 1; }
