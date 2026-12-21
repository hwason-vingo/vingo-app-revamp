/**
 * Vingo design tokens — transcribed 1:1 from the Figma "Tokens" page
 * (file 5O9okqX3nC2RU5GPTQ0YRO, node 2:3 / frame 20:68).
 * Primitives → semantic colour (Light / Dark) → dimension.
 * Do not hardcode hex values in screens; use `useTheme().colors`.
 */

// ── Primitive ramps (Figma 20:389) ────────────────────────────────────────
export const iris = {
  50: '#F4F1FF', 100: '#E8E2FF', 200: '#D0C4FF', 300: '#AE9AFF', 400: '#8B6CFF',
  500: '#6E47FF', 600: '#5A2EF5', 700: '#4A20D6', 800: '#3A18A8', 900: '#24106B',
} as const;

export const neutral = {
  0: '#FFFFFF', 25: '#F7F7F7', 50: '#F2F2F2', 100: '#EBEBEB', 200: '#DDDDDD',
  300: '#B0B0B0', 400: '#929292', 500: '#6A6A6A', 600: '#484848', 700: '#3A3A3A',
  800: '#2A2A2A', 850: '#1E1E1E', 900: '#222222', 950: '#121212', 1000: '#000000',
} as const;

// ── Semantic colour (Light / Dark) ────────────────────────────────────────
export interface ColorTokens {
  // background
  bgPrimary: string; bgSecondary: string; bgTertiary: string; bgInverse: string;
  bgBrand: string; bgBrandPressed: string; bgBrandSubtle: string;
  bgLive: string; bgLiveSubtle: string; bgSuccessSubtle: string;
  bgErrorSubtle: string; bgWarningSubtle: string;
  bgScrim: string; bgGlass: string;
  // category surfaces
  surfaceIris: string; surfaceSky: string; surfacePeach: string; surfaceMint: string;
  surfaceRose: string; surfaceSun: string; surfaceStone: string;
  // text
  textPrimary: string; textSecondary: string; textTertiary: string; textInverse: string;
  textOnBrand: string; textBrand: string; textLive: string; textSuccess: string;
  textError: string; textWarning: string;
  // border
  borderDefault: string; borderSubtle: string; borderStrong: string; borderBrand: string;
  borderError: string;
  // icon
  iconPrimary: string; iconSecondary: string; iconTertiary: string; iconInverse: string;
  iconBrand: string; iconLive: string; iconSuccess: string;
}

export const lightColors: ColorTokens = {
  bgPrimary: '#FFFFFF', bgSecondary: '#F7F7F7', bgTertiary: '#EBEBEB', bgInverse: '#222222',
  bgBrand: '#5A2EF5', bgBrandPressed: '#4A20D6', bgBrandSubtle: '#F4F1FF',
  bgLive: '#E8174A', bgLiveSubtle: '#FFF0F3', bgSuccessSubtle: '#EAF7EE',
  bgErrorSubtle: '#FFF1EE', bgWarningSubtle: '#FFF6E5',
  bgScrim: 'rgba(0,0,0,0.4)', bgGlass: 'rgba(255,255,255,0.72)',
  surfaceIris: '#EEEAFF', surfaceSky: '#E6F1FF', surfacePeach: '#FFEEE2', surfaceMint: '#E3F5EA',
  surfaceRose: '#FFE9EF', surfaceSun: '#FFF5D6', surfaceStone: '#F1EEE9',
  textPrimary: '#222222', textSecondary: '#6A6A6A', textTertiary: '#929292', textInverse: '#FFFFFF',
  textOnBrand: '#FFFFFF', textBrand: '#5A2EF5', textLive: '#E8174A', textSuccess: '#008A05',
  textError: '#C13515', textWarning: '#B45F06',
  borderDefault: '#DDDDDD', borderSubtle: '#EBEBEB', borderStrong: '#222222', borderBrand: '#5A2EF5',
  borderError: '#C13515',
  iconPrimary: '#222222', iconSecondary: '#6A6A6A', iconTertiary: '#B0B0B0', iconInverse: '#FFFFFF',
  iconBrand: '#5A2EF5', iconLive: '#E8174A', iconSuccess: '#008A05',
};

export const darkColors: ColorTokens = {
  bgPrimary: '#121212', bgSecondary: '#1E1E1E', bgTertiary: '#2A2A2A', bgInverse: '#FFFFFF',
  bgBrand: '#6E47FF', bgBrandPressed: '#5A2EF5', bgBrandSubtle: '#24106B',
  bgLive: '#E8174A', bgLiveSubtle: '#3A1F28', bgSuccessSubtle: '#1D3326',
  bgErrorSubtle: '#3A1F28', bgWarningSubtle: '#38311A',
  bgScrim: 'rgba(0,0,0,0.6)', bgGlass: 'rgba(255,255,255,0.16)',
  surfaceIris: '#2A2346', surfaceSky: '#1C2B3D', surfacePeach: '#3A2A20', surfaceMint: '#1D3326',
  surfaceRose: '#3A1F28', surfaceSun: '#38311A', surfaceStone: '#2E2B27',
  textPrimary: '#FFFFFF', textSecondary: '#B0B0B0', textTertiary: '#6A6A6A', textInverse: '#222222',
  textOnBrand: '#FFFFFF', textBrand: '#AE9AFF', textLive: '#E8174A', textSuccess: '#3DBE5A',
  textError: '#FF6B4A', textWarning: '#F5A524',
  borderDefault: '#3A3A3A', borderSubtle: '#2A2A2A', borderStrong: '#FFFFFF', borderBrand: '#8B6CFF',
  borderError: '#FF6B4A',
  iconPrimary: '#FFFFFF', iconSecondary: '#B0B0B0', iconTertiary: '#484848', iconInverse: '#222222',
  iconBrand: '#AE9AFF', iconLive: '#E8174A', iconSuccess: '#3DBE5A',
};

// ── Spacing (Figma 20:542 — "page margin 24, section gap 40") ─────────────
export const spacing = {
  2: 2, 4: 4, 6: 6, 8: 8, 12: 12, 16: 16, 20: 20, 24: 24, 32: 32, 40: 40, 48: 48, 64: 64,
  pageMargin: 24,
  sectionGap: 40,
} as const;

// ── Radius (Figma 20:581) ─────────────────────────────────────────────────
export const radius = {
  none: 0, xs: 4, sm: 8, md: 12, lg: 16, xl: 20, '2xl': 28, sheet: 32, full: 999,
} as const;

// ── Elevation (Figma 20:611) ──────────────────────────────────────────────
// Each level: array of layered shadows (first = lowest). `native` is a single
// RN shadow approximation; `web` is the exact CSS box-shadow string.
export type Shadow = { x: number; y: number; blur: number; spread?: number; color: string };
export const elevation = {
  hairline: [{ x: 0, y: 0, blur: 0, spread: 1, color: 'rgba(0,0,0,0.08)' }],
  card: [
    { x: 0, y: 1, blur: 2, color: 'rgba(0,0,0,0.06)' },
    { x: 0, y: 4, blur: 16, color: 'rgba(0,0,0,0.08)' },
  ],
  search: [
    { x: 0, y: 2, blur: 6, color: 'rgba(0,0,0,0.06)' },
    { x: 0, y: 6, blur: 24, color: 'rgba(0,0,0,0.10)' },
  ],
  floating: [
    { x: 0, y: 4, blur: 12, color: 'rgba(0,0,0,0.10)' },
    { x: 0, y: 12, blur: 40, color: 'rgba(0,0,0,0.16)' },
  ],
  sheet: [{ x: 0, y: -4, blur: 24, color: 'rgba(0,0,0,0.12)' }],
  glassChip: [
    { x: 0, y: 1, blur: 3, color: 'rgba(0,0,0,0.06)' },
    { x: 0, y: 4, blur: 12, color: 'rgba(0,0,0,0.10)' },
  ],
} as const satisfies Record<string, readonly Shadow[]>;
export type ElevationName = keyof typeof elevation;

// ── Typography (Figma 20:468 — Plus Jakarta Sans, Airbnb Cereal stand-in) ─
export type FontWeight = 'Regular' | 'Medium' | 'SemiBold' | 'Bold';
export interface TextStyleToken {
  fontSize: number; lineHeight: number; weight: FontWeight; letterSpacing: number;
}
const t = (fontSize: number, lineHeight: number, weight: FontWeight, letterSpacing = 0): TextStyleToken =>
  ({ fontSize, lineHeight, weight, letterSpacing });

export const typography = {
  displayLarge: t(34, 40, 'Bold', -0.8),
  displayNumber: t(56, 60, 'Bold', -1.6),
  titleXL: t(28, 32, 'SemiBold', -0.5),
  titleLarge: t(24, 28, 'SemiBold', -0.4),
  titleMedium: t(20, 24, 'SemiBold', -0.2),
  titleSmall: t(18, 24, 'SemiBold', -0.2),
  headingSection: t(20, 24, 'SemiBold', -0.3),
  headingCard: t(15, 20, 'SemiBold', -0.1),
  bodyLarge: t(16, 24, 'Regular'),
  bodyLargeStrong: t(16, 24, 'SemiBold'),
  bodyMedium: t(14, 20, 'Regular'),
  bodyMediumStrong: t(14, 20, 'SemiBold'),
  bodySmall: t(13, 18, 'Regular'),
  bodySmallStrong: t(13, 18, 'SemiBold'),
  captionRegular: t(12, 16, 'Regular'),
  captionStrong: t(12, 16, 'SemiBold'),
  captionBadge: t(11, 14, 'Bold', 0.1),
  labelTab: t(10, 12, 'Medium', 0.1),
  labelButton: t(16, 20, 'SemiBold'),
  labelButtonSmall: t(14, 18, 'SemiBold'),
  labelChip: t(14, 18, 'Medium'),
  priceLarge: t(18, 22, 'SemiBold', -0.2),
  priceMedium: t(15, 20, 'SemiBold'),
  priceBid: t(40, 44, 'Bold', -1.2),
} as const satisfies Record<string, TextStyleToken>;
export type TypographyName = keyof typeof typography;

/**
 * Plus Jakarta Sans glyphs (ascenders + descenders like g, j, p, q, y) are
 * ~1.26 × fontSize tall. Several display/title tokens use tighter line heights
 * (1.1–1.2). That's fine for free-flowing text, but a truncated <Text>
 * (numberOfLines) clips to its line box, cutting off the bottom of the "g".
 * `Text` enforces this ratio as the minimum line height whenever it truncates.
 */
export const textSafety = {
  minClippedLineHeightRatio: 1.28,
} as const;

/** Layout constants shared by every frame (Figma frames are 402 × 874). */
export const layout = {
  frameWidth: 402,
  frameHeight: 874,
  statusBarHeight: 62,
  tabBarHeight: 83,
  homeIndicatorHeight: 34,
} as const;
