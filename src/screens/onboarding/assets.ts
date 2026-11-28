import type { ImageSourcePropType } from 'react-native';

/** Images used only by the Onboarding frames (downloaded from Figma). */
export const onboardingAssets = {
  /** 05 Your area — dashed delivery-radius disc (13:264), 170 × 170 @2x. */
  areaRadius: require('../../../assets/images/onboarding-area-radius.png') as ImageSourcePropType,
  /** C · 04 Your area — dashed radius ring (46:532), 220 × 220 @2x. */
  areaRing: require('../../../assets/images/onboarding-area-ring.png') as ImageSourcePropType,
};
