/**
 * Figma: Collection Tile (8:100) — 111 wide; sky surface, two 45px photos, "+N more", label.
 * Explore/Buy usages (15:303, 15:309, 15:315) are the same component with other copy/height.
 */
import React from 'react';
import { Image, Pressable, StyleSheet, View, type StyleProp, type ViewStyle } from 'react-native';
import { photos } from '../assets/images';
import { radius, useTheme } from '../theme';
import type { CategorySurface } from './CategoryTile';
import { Text } from './Text';

export interface CollectionTileProps {
  label?: string;
  more?: string;
  /** Two keys into `photos`. */
  images?: [keyof typeof photos, keyof typeof photos];
  /** Tint token (sky for Watching, iris for Recently viewed in the Buy page). */
  surface?: CategorySurface;
  /** Fixed height (some usages are 113 tall); omit to hug content (129). */
  height?: number;
  onPress?: () => void;
  style?: StyleProp<ViewStyle>;
}

export function CollectionTile({
  label = 'Watching for you',
  more = '+6 more',
  images = ['camera', 'watch'],
  surface = 'surfaceSky',
  height,
  onPress,
  style,
}: CollectionTileProps) {
  const { colors } = useTheme();
  return (
    <Pressable
      onPress={onPress}
      style={[
        styles.root,
        { backgroundColor: colors[surface], height },
        style,
      ]}
    >
      <View style={styles.photos}>
        <Image source={photos[images[0]]} style={styles.photo} resizeMode="cover" />
        <Image source={photos[images[1]]} style={styles.photo} resizeMode="cover" />
      </View>
      <Text variant="captionRegular" color="textSecondary">
        {more}
      </Text>
      <Text variant="captionStrong" style={styles.label}>
        {label}
      </Text>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  root: {
    width: 111,
    alignItems: 'center',
    gap: 8,
    paddingTop: 8,
    paddingBottom: 12,
    paddingHorizontal: 8,
    borderRadius: radius.lg,
  },
  photos: { flexDirection: 'row', gap: 4 },
  photo: { width: 45, height: 45, borderRadius: 10 },
  label: { textAlign: 'center', alignSelf: 'stretch' },
});
