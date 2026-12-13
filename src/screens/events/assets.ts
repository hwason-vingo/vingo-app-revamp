import type { ImageSourcePropType } from 'react-native';

/** Exported from the Figma header "R4 · 5 · Freebie Fridays (expanded)" (184:1752) and Logo (132:147). */
export const eventAssets = {
  wordmark: require('../../../assets/images/logo-wordmark.png'),
  flame: require('../../../assets/images/3d-flame.png'),
  tag: require('../../../assets/images/3d-tag.png'),
  gavel: require('../../../assets/images/3d-gavel.png'),
  // End-of-bid results: product cut-out from the Freebie photo (1553:30270 · Photo) and 3D objects from Assets (4:2).
  datsun: require('../../../assets/images/hw-datsun-card.png'),
  trophy: require('../../../assets/images/3d-trophy.png'),
  hourglass: require('../../../assets/images/3d-hourglass.png'),
  stopwatch: require('../../../assets/images/3d-stopwatch.png'),
} as const satisfies Record<string, ImageSourcePropType>;
