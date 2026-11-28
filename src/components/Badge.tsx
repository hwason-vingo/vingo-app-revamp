// Figma: Badge (6:85) — Verified 6:70, Live 6:72, Ending 6:76, Deal 6:81, Sold 6:83.
import React from 'react';
import { StyleSheet, View, type StyleProp, type ViewStyle } from 'react-native';
import { Icon } from '../icons/Icon';
import { radius, shadow, spacing, useTheme, type ColorTokens } from '../theme';
import { Text } from './Text';

export type BadgeType = 'Verified' | 'Live' | 'Ending' | 'Deal' | 'Sold';

export interface BadgeProps {
  type?: BadgeType;
  /** Defaults per type: "Vingo verified", "Live", "Ending soon", "Deal", "Sold". */
  label?: string;
  style?: StyleProp<ViewStyle>;
}

const DEFAULT_LABEL: Record<BadgeType, string> = {
  Verified: 'Vingo verified', Live: 'Live', Ending: 'Ending soon', Deal: 'Deal', Sold: 'Sold',
};
const TEXT: Record<BadgeType, keyof ColorTokens> = {
  Verified: 'textPrimary', Live: 'textOnBrand', Ending: 'textLive', Deal: 'textBrand', Sold: 'textInverse',
};

export function Badge({ type = 'Verified', label, style }: BadgeProps) {
  const { colors } = useTheme();
  const bg =
    type === 'Sold' ? colors.bgInverse :
    type === 'Deal' ? colors.bgBrandSubtle :
    type === 'Live' ? colors.bgLive : colors.bgPrimary;
  const elevated = type === 'Verified' || type === 'Ending';
  return (
    <View style={[styles.base, { backgroundColor: bg }, elevated && shadow('card'), style]}>
      {type === 'Live' ? <Icon name={'live-dot' as any} size={12} color={colors.textOnBrand} /> : null}
      {type === 'Ending' ? <Icon name={'clock' as any} size={14} color={colors.iconLive} /> : null}
      <Text variant="captionStrong" color={TEXT[type]}>{label ?? DEFAULT_LABEL[type]}</Text>
    </View>
  );
}

const styles = StyleSheet.create({
  base: {
    height: 28, paddingHorizontal: spacing[12], gap: spacing[4], borderRadius: radius.full,
    flexDirection: 'row', alignItems: 'center', alignSelf: 'flex-start',
  },
});
