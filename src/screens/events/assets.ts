import type { ImageSourcePropType } from 'react-native';

/** Exported from the Figma header "R4 · 5 · Freebie Fridays (expanded)" (184:1752) and Logo (132:147). */
export const eventAssets = {
  wordmark: require('../../../assets/images/logo-wordmark.png'),
  flame: require('../../../assets/images/3d-flame.png'),
  tag: require('../../../assets/images/3d-tag.png'),
  gavel: require('../../../assets/images/3d-gavel.png'),
} as const satisfies Record<string, ImageSourcePropType>;
