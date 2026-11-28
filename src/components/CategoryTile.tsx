/**
 * Figma: Category Tile (8:99) — Size=Small 8:91 (78x102), Size=Large 8:95 (112x136).
 */
import React from 'react';
import { Image, Pressable, StyleSheet, View, type StyleProp, type ViewStyle } from 'react-native';
import { objects3d } from '../assets/images';
import { radius, useTheme, type ColorTokens } from '../theme';
import { Text } from './Text';

export type CategoryTileSize = 'Small' | 'Large';
export type CategorySurface = Extract<
  keyof ColorTokens,
  'surfaceIris' | 'surfaceSky' | 'surfacePeach' | 'surfaceMint' | 'surfaceRose' | 'surfaceSun' | 'surfaceStone'
>;

export interface CategoryTileProps {
  size?: CategoryTileSize;
  label?: string;
  /** Key into `objects3d`. */
  object?: keyof typeof objects3d;
  /** Tint surface token (Figma default: surface/category/iris). */
  surface?: CategorySurface;
  onPress?: () => void;
  style?: StyleProp<ViewStyle>;
}

const DIM = {
  Small: { tile: 78, r: radius.lg, obj: { w: 64, h: 72, x: 7, y: 5 } },
  Large: { tile: 112, r: radius.xl, obj: { w: 96, h: 108, x: 8, y: 4 } },
} as const;

export function CategoryTile({
  size = 'Small',
  label = 'Phones',
  object = 'phone',
  surface = 'surfaceIris',
  onPress,
  style,
}: CategoryTileProps) {
  const { colors } = useTheme();
  const d = DIM[size];
  return (
    <Pressable onPress={onPress} style={[{ width: d.tile, gap: 8, alignItems: 'center' }, style]}>
      <View
        style={{
          width: d.tile,
          height: d.tile,
          borderRadius: d.r,
          backgroundColor: colors[surface],
          overflow: 'hidden',
        }}
      >
        <Image
          source={objects3d[object]}
          resizeMode="contain"
          style={[styles.obj, { left: d.obj.x, top: d.obj.y, width: d.obj.w, height: d.obj.h }]}
        />
      </View>
      <Text variant="captionStrong" style={styles.label}>
        {label}
      </Text>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  obj: { position: 'absolute', mixBlendMode: 'multiply' },
  label: { textAlign: 'center', alignSelf: 'stretch' },
});
