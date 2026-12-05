import {
  PlusJakartaSans_400Regular,
  PlusJakartaSans_500Medium,
  PlusJakartaSans_600SemiBold,
  PlusJakartaSans_700Bold,
  PlusJakartaSans_800ExtraBold,
} from '@expo-google-fonts/plus-jakarta-sans';
import { Manrope_500Medium, Manrope_700Bold } from '@expo-google-fonts/manrope';
import { Onest_600SemiBold } from '@expo-google-fonts/onest';
import type { FontWeight } from './tokens';

export const fontAssets = {
  PlusJakartaSans_Regular: PlusJakartaSans_400Regular,
  PlusJakartaSans_Medium: PlusJakartaSans_500Medium,
  PlusJakartaSans_SemiBold: PlusJakartaSans_600SemiBold,
  PlusJakartaSans_Bold: PlusJakartaSans_700Bold,
  PlusJakartaSans_ExtraBold: PlusJakartaSans_800ExtraBold,
  // Final homepage (Figma "Dev handoff · Final homepage") also uses Manrope + Onest.
  Manrope_Medium: Manrope_500Medium,
  Manrope_Bold: Manrope_700Bold,
  Onest_SemiBold: Onest_600SemiBold,
};

export const fontFamily: Record<FontWeight, string> = {
  Regular: 'PlusJakartaSans_Regular',
  Medium: 'PlusJakartaSans_Medium',
  SemiBold: 'PlusJakartaSans_SemiBold',
  Bold: 'PlusJakartaSans_Bold',
};

/** Weight 800 is used only by the 'vingo' wordmark (Figma Welcome 13:54 / C 72:1922); not part of the FontWeight token set. */
export const fontFamilyExtraBold = 'PlusJakartaSans_ExtraBold';
