// Figma: Top Bar (12:190) — Overlay 12:165 / Solid 12:179. 402x56.
import React from 'react';
import { Pressable, StyleSheet, View } from 'react-native';
import { Icon } from '../icons/Icon';
import { layout, radius, shadow, useTheme } from '../theme';

export type TopBarType = 'Overlay' | 'Solid';

export interface TopBarProps {
  type?: TopBarType;
  onBack?: () => void;
  onShare?: () => void;
  onFavorite?: () => void;
  /** Tints the heart with iconLive. */
  favorited?: boolean;
  width?: number;
}

export function TopBar({ type = 'Overlay', onBack, onShare, onFavorite, favorited, width = layout.frameWidth }: TopBarProps) {
  const { colors } = useTheme();
  const overlay = type === 'Overlay';
  const size = overlay ? 18 : 20;
  const heartColor = favorited ? colors.iconLive : colors.iconPrimary;

  const Btn = ({ name, onPress, label, color }: { name: string; onPress?: () => void; label: string; color: string }) => (
    <Pressable
      accessibilityRole="button"
      accessibilityLabel={label}
      onPress={onPress}
      hitSlop={overlay ? 4 : 12}
      style={overlay ? [styles.circle, { backgroundColor: colors.bgPrimary }, shadow('card')] : undefined}
    >
      <Icon name={name as any} size={size} color={color} />
    </Pressable>
  );

  return (
    <View
      style={[
        styles.root,
        { width },
        overlay
          ? { paddingHorizontal: 16 }
          : { paddingHorizontal: 24, backgroundColor: colors.bgPrimary, borderBottomWidth: 1, borderBottomColor: colors.borderSubtle },
      ]}
    >
      <Btn name="arrow-left" label="Back" onPress={onBack} color={colors.iconPrimary} />
      <View style={[styles.right, { gap: overlay ? 12 : 24 }]}>
        <Btn name="share" label="Share" onPress={onShare} color={colors.iconPrimary} />
        <Btn name="heart" label="Save" onPress={onFavorite} color={heartColor} />
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  root: { height: 56, flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
  right: { flexDirection: 'row' },
  circle: { width: 36, height: 36, borderRadius: radius.full, alignItems: 'center', justifyContent: 'center' },
});
