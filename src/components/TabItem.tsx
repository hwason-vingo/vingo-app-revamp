// Figma: Tab Item (12:59) — Active 12:49 / Inactive 12:54. 72x52.
import React from 'react';
import { Pressable, StyleSheet, View } from 'react-native';
import { Icon } from '../icons/Icon';
import { radius, useTheme } from '../theme';
import { Text } from './Text';

export interface TabItemProps {
  /** Icon name from the Figma Icons page (search, heart, gavel, message, profile, today, listings, tag). */
  icon: string;
  label: string;
  active?: boolean;
  /** true = red dot, number = count pill. */
  badge?: boolean | number;
  onPress?: () => void;
  onLongPress?: () => void;
}

export function TabItem({ icon, label, active = false, badge, onPress, onLongPress }: TabItemProps) {
  const { colors } = useTheme();
  const hasBadge = badge === true || (typeof badge === 'number' && badge > 0);
  return (
    <Pressable
      accessibilityRole="tab"
      accessibilityState={{ selected: active }}
      accessibilityLabel={label}
      onPress={onPress}
      onLongPress={onLongPress}
      style={styles.root}
    >
      <Icon name={icon as any} size={24} color={active ? colors.iconBrand : colors.iconSecondary} />
      <Text variant="labelTab" color={active ? 'textBrand' : 'textSecondary'} style={active ? styles.activeLabel : undefined}>
        {label}
      </Text>
      {hasBadge ? (
        typeof badge === 'number' ? (
          <View style={[styles.count, { backgroundColor: colors.bgLive }]}>
            <Text variant="captionBadge" color="textOnBrand">{badge > 99 ? '99+' : badge}</Text>
          </View>
        ) : (
          // Figma "Badge dot": 8x8, 53px from item left, 3px from item top.
          <View style={[styles.dot, { backgroundColor: colors.bgLive }]} />
        )
      ) : null}
    </Pressable>
  );
}

const styles = StyleSheet.create({
  root: { width: 72, height: 52, alignItems: 'center', justifyContent: 'center', gap: 4 },
  // Active label is SemiBold in Figma (inactive Medium).
  activeLabel: { fontFamily: 'PlusJakartaSans_SemiBold' },
  dot: { position: 'absolute', left: 53, top: 3, width: 8, height: 8, borderRadius: 4 },
  count: {
    position: 'absolute', left: 50, top: 0, minWidth: 16, height: 16, borderRadius: radius.full,
    paddingHorizontal: 4, alignItems: 'center', justifyContent: 'center',
  },
});
