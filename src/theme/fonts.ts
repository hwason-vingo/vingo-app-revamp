import {
  PlusJakartaSans_400Regular,
  PlusJakartaSans_500Medium,
  PlusJakartaSans_600SemiBold,
  PlusJakartaSans_700Bold,
} from '@expo-google-fonts/plus-jakarta-sans';
import type { FontWeight } from './tokens';

export const fontAssets = {
  PlusJakartaSans_Regular: PlusJakartaSans_400Regular,
  PlusJakartaSans_Medium: PlusJakartaSans_500Medium,
  PlusJakartaSans_SemiBold: PlusJakartaSans_600SemiBold,
  PlusJakartaSans_Bold: PlusJakartaSans_700Bold,
};

export const fontFamily: Record<FontWeight, string> = {
  Regular: 'PlusJakartaSans_Regular',
  Medium: 'PlusJakartaSans_Medium',
  SemiBold: 'PlusJakartaSans_SemiBold',
  Bold: 'PlusJakartaSans_Bold',
};
