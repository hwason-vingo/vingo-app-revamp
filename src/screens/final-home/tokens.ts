import type { TextStyle } from 'react-native';

/**
 * Tokens for the final homepage, mirrored 1:1 from the Figma "Home" variable collection
 * (page "Dev handoff · Final homepage", 714:15). Keep names aligned with the Figma variable paths.
 */

export const F = {
  pjs: {
    regular: 'PlusJakartaSans_Regular',
    medium: 'PlusJakartaSans_Medium',
    semibold: 'PlusJakartaSans_SemiBold',
    bold: 'PlusJakartaSans_Bold',
    extrabold: 'PlusJakartaSans_ExtraBold',
  },
  manrope: { medium: 'Manrope_Medium', bold: 'Manrope_Bold' },
  onest: { semibold: 'Onest_SemiBold' },
} as const;

/** Text style helper: Figma "lineHeight 100" (auto) is left undefined. */
export const t = (fontFamily: string, fontSize: number, color: string, extra: TextStyle = {}): TextStyle => ({
  fontFamily,
  fontSize,
  color,
  ...extra,
});

export const CATEGORY_TABS = [
  'For You', 'Gaming', 'Watches', 'Electronics', 'Collectibles', 'Phones', 'Laptops', 'Cameras', 'Audio', 'Sneakers', 'Music',
] as const;
export type CategoryTab = (typeof CATEGORY_TABS)[number];

export const H = {
  page: { bodyPaddingTop: 28, sectionGap: 36, paddingBottom: 36 },
  header: {
    height: 394,
    canvas: 371,
    statusBar: 47,
    fg: '#1A1A1A',
    theme: {
      'For You': '#83CAFE',
      Gaming: '#CBACF8',
      Watches: '#6CE2B4',
      Electronics: '#C1E5FF',
      Collectibles: '#FDB9DF',
      Phones: '#FF9486',
      Laptops: '#FFE97F',
      Cameras: '#E5D6FC',
      Audio: '#FFF4BF',
      Sneakers: '#B5F0D9',
      Music: '#FEDCEF',
    } satisfies Record<CategoryTab, string>,
    fade: {
      colors: ['rgba(255,255,255,0)', 'rgba(255,255,255,0.3)', 'rgba(255,255,255,0.55)', 'rgba(255,255,255,0.86)', '#FFFFFF'] as const,
      locations: [0, 0.45, 0.7, 0.88, 1] as const,
    },
    topBar: { height: 52, paddingX: 16, paddingTop: 4 },
    signIn: { bg: '#1A1A1A', fg: '#FFFFFF', height: 36, paddingX: 16 },
    search: { bg: '#FFFFFF', fg: '#1A1A1A', height: 58, gap: 8, marginX: 16, shadow: '0px 2px 6px rgba(0,0,0,0.05), 0px 6px 20px rgba(0,0,0,0.08)' },
    pillRow: { gap: 10, paddingTop: 16, paddingBottom: 22, paddingX: 16 },
    pill: {
      height: 42, gap: 6, paddingLeft: 8, paddingRight: 16, icon: 28,
      selectedBg: '#FFFFFF', defaultBg: 'rgba(255,255,255,0.55)', fg: '#1A1A1A',
      shadow: '0px 2px 4px rgba(0,0,0,0.06), 0px 10px 22px rgba(0,0,0,0.12)',
    },
    tabRow: { gap: 6, paddingTop: 14, paddingBottom: 16, paddingX: 10 },
    tab: {
      width: 72, height: 59, gap: 5, paddingY: 8, radius: 16, icon: 22,
      selectedBg: '#FFFFFF', fg: '#1A1A1A', shadow: '0px 2px 4px rgba(0,0,0,0.06), 0px 10px 20px rgba(0,0,0,0.1)',
    },
  },
  banner: {
    width: 324, height: 270, radius: 24, gap: 12, paddingX: 16, fallback: '#222222',
    contentGap: 6, inset: 20, title: '#FFFFFF',
    eyebrow: { plum: '#CBACF8', forest: '#6CE2B4' },
    scrim: {
      plum: ['rgba(26,8,51,0.96)', 'rgba(26,8,51,0.78)', 'rgba(26,8,51,0.18)', 'rgba(26,8,51,0)'] as const,
      forest: ['rgba(3,36,24,0.96)', 'rgba(3,36,24,0.78)', 'rgba(3,36,24,0.18)', 'rgba(3,36,24,0)'] as const,
      locations: [0, 0.38, 0.72, 1] as const,
    },
    cta: { bg: '#FFFFFF', fg: '#1A1A1A', height: 38, paddingX: 16, gap: 6 },
    dots: { active: '#1A1A1A', inactive: '#D1D1D1', gap: 5, paddingTop: 12 },
  },
  section: {
    bg: '#FFFFFF', paddingX: 20, gap: 14, stackGap: 16, titleGap: 2,
    title: '#222222', subtitle: '#6A6A6A', link: '#222222', actionBg: '#EBEBEB',
  },
  card: {
    width: 177, photoHeight: 196, photoRadius: 20, gap: 10, textGap: 4, rowGap: 6,
    title: '#222222', price: '#222222', was: '#9A9A9A',
    wishlistBg: 'rgba(255,255,255,0.88)', wishlistSize: 32,
    verifiedBg: 'rgba(255,255,255,0.9)', verifiedFg: '#1E1E1E',
    saveBg: '#EAF7EE', saveFg: '#008A05',
    grid: { rowGap: 22, columnGap: 8 },
  },
  category: {
    itemWidth: 64, circle: 64, image: 48, gap: 6, rowGap: 14, label: '#222222',
    tint: { Phones: '#E6F1FF', Watches: '#E3F5EA', Gaming: '#FFE9EF', Audio: '#FFEEE2', Cameras: '#EEEAFF', Laptops: '#FFF5D6', Sneakers: '#F2F2F2', Music: '#FFF0F3' },
  },
  collection: { width: 111, bg: '#C1E5FF', radius: 16, padding: 8, paddingBottom: 12, gap: 8, thumb: 45, thumbRadius: 10, thumbGap: 4, rowGap: 12, more: '#5E5E5E', title: '#1A1A1A' },
  recent: {
    name: '#222222', price: '#222222', discount: '#008A05', railGap: 10,
    card: { width: 132, photoHeight: 124, photoRadius: 16, gap: 6, priceGap: 5 },
    compact: { bg: '#F5F5F5', railGap: 8, radius: 18, paddingLeft: 6, paddingRight: 14, paddingY: 6, gap: 10, photo: 52, photoRadius: 13, textGap: 1, textWidth: 120 },
  },
  condition: {
    radius: 12, paddingLeft: 7, paddingRight: 8, paddingY: 3, gap: 5, dot: 6, inset: 8,
    // glass chip (Figma Dec 18): ink 32% + 8px background blur + 1px white rim 28%, white label
    bg: 'rgba(26,26,26,0.32)', rim: 'rgba(255,255,255,0.28)', fg: '#FFFFFF',
    'Like new': { dot: '#0ACE82', text: '#0E7A3A' },
    Good: { dot: '#31A7FE', text: '#1D4ED8' },
    Fair: { dot: '#FFDA2A', text: '#B45F06' },
  },
  sold: {
    ring: '#E8174A', ringWidth: 2, pillBg: '#E8174A', pillFg: '#FFFFFF', pillBorder: '#FFFFFF', pillRadius: 8, pillPaddingX: 8, pillPaddingY: 2, overlap: 10,
    itemWidth: 76, itemGap: 6, photo: 76, name: '#6A6A6A', price: '#E8174A', rowGap: 14,
    cta: { height: 50, radius: 28, border: '#222222', borderWidth: 1.5, fg: '#222222' },
  },
  collector: {
    marginX: 20, bg: '#F6F6F6', border: '#E8E8E8', radius: 26, paddingTop: 14, paddingX: 14, paddingBottom: 12, gap: 12,
    tile: 72, tileRadius: 22, photo: 58, photoRadius: 16, photoInsetTop: 6,
    tileShadow: '0px 6px 12px rgba(0,0,0,0.14)', tileHighlight: 'inset 0px 2px 0px rgba(255,255,255,0.6)',
    tints: {
      blue: ['#31A7FE', '#2889D0'], green: ['#0ACE82', '#08A96B'], pink: ['#FB8BC9', '#CE72A5'], yellow: ['#FFDA2A', '#D1B322'],
    } as const,
    avatar: { size: 24, bg: '#1A1A1A', fg: '#FFFFFF', border: '#FFFFFF', overlap: 12 },
    footerGap: 8, title: '#1A1A1A', subtitle: '#5E5E5E',
    more: { bg: '#FFFFFF', fg: '#5E5E5E', paddingX: 10, paddingY: 6, radius: 15 },
    seeAll: { bg: '#FFFFFF', border: '#E8E8E8', fg: '#1A1A1A', height: 32, paddingX: 14, radius: 16 },
  },
  sellBanner: {
    marginX: 20, height: 132, start: '#1B1B1F', end: '#2A2340', radius: 26, paddingLeft: 22, paddingRight: 6, paddingBottom: 2,
    image: 120, imageOverlap: 16, textPaddingTop: 24, textPaddingBottom: 16, textGap: 16, titleGap: 3,
    title: '#FFFFFF', subtitle: '#B9B4CC',
    button: { bg: '#FFFFFF', fg: '#161616', height: 32, paddingX: 14, radius: 20 },
  },
  sellCat: {
    title: '#161616', titleGap: 3, link: '#5A2EF5', linkGap: 4, gridGap: 8,
    tile: { width: 115, height: 110, radius: 22, paddingTop: 14, paddingBottom: 12, gap: 8, image: 60, label: '#161616' },
    tint: { Phone: '#E6F1FF', Watch: '#E3F5EA', Laptop: '#EEEAFF', Console: '#FFE9EF', Audio: '#FFEEE2', Camera: '#FFF5D6' },
  },
  nav: {
    margin: 16, height: 60, padding: 4, radius: 999, bg: '#FFFFFF', clearance: 92,
    /** Not in Figma (pill has no effect there) — added so the white pill reads over white content. */
    shadow: '0px 2px 6px rgba(26,26,26,0.06), 0px 10px 28px rgba(26,26,26,0.12)', // Figma effect style Home/Nav bar
    bubbleShadow: '0px 1px 2px rgba(26,26,26,0.06), 0px 4px 10px rgba(26,26,26,0.10)', // Home/Nav selected glass drop shadows
    item: { width: 72, height: 52, paddingX: 16, paddingY: 2, gap: 2, icon: 20, fg: '#3F4552', selectedFg: '#A875F4', selectedBg: '#E5D6FC' }, // Figma: #E5D6FC @20% + glass effect; renders as solid lilac
  },
} as const;
