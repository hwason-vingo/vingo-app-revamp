import type { ImageSourcePropType } from 'react-native';

/** Exported from the Figma header "R4 · 5 · Freebie Fridays (expanded)" (184:1752) and Logo (132:147). */
export const eventAssets = {
  wordmark: require('../../../assets/images/logo-wordmark.png'),
  flame: require('../../../assets/images/3d-flame.png'),
  tag: require('../../../assets/images/3d-tag.png'),
  gavel: require('../../../assets/images/3d-gavel.png'),
  // Home "Drops of this week" card photo (Dev handoff 1558:30104).
  dropPhoto: require('../../../assets/images/photo-datsun-drop.jpg'),
  // Blister-pack cutout (transparent), Figma image fill used by the share cards.
  pack: require('../../../assets/images/cutout-datsun-pack.png'),
  // Similar listings on the final "Not this time" screen (Figma Assets, Photo/similar-*).
  similarSupra: require('../../../assets/images/photo-similar-supra.jpg'),
  similarLaurel: require('../../../assets/images/photo-similar-laurel.jpg'),
  similar911: require('../../../assets/images/photo-similar-nine11.jpg'),
} as const satisfies Record<string, ImageSourcePropType>;
