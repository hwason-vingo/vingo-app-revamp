/**
 * Figma: Moment Card (8:126) — Student budget 8:106, Creator kit 8:111, Game night 8:116, Gift it 8:121.
 * 156x196 (pass `width` ~171 for the categories hub).
 */
import React from 'react';
import { Image, Pressable, StyleSheet, View, type StyleProp, type ViewStyle } from 'react-native';
import { objects3d } from '../assets/images';
import { radius, useTheme, type ColorTokens } from '../theme';
import { Text } from './Text';

export type MomentTheme = 'Student budget' | 'Creator kit' | 'Game night' | 'Gift it';

interface ThemeDef {
  surface: keyof ColorTokens;
  promise: string;
  /** Promise line top offset (2-line titles push it down). */
  promiseTop: number;
  /** Tilted object (right) and small left object. */
  tilted: keyof typeof objects3d;
  left: keyof typeof objects3d;
}

const THEMES: Record<MomentTheme, ThemeDef> = {
  'Student budget': { surface: 'surfaceSun', promise: 'Laptops & phones under ₹25k', promiseTop: 64, tilted: 'laptop', left: 'phone' },
  'Creator kit': { surface: 'surfacePeach', promise: 'Cameras, mics, lights', promiseTop: 40, tilted: 'camera', left: 'headphones' },
  'Game night': { surface: 'surfaceMint', promise: 'Consoles from ₹18k', promiseTop: 40, tilted: 'controller', left: 'headphones' },
  'Gift it': { surface: 'surfaceRose', promise: 'Under ₹5,000, delivered tomorrow', promiseTop: 40, tilted: 'watch', left: 'sneaker' },
};

export interface MomentCardProps {
  theme?: MomentTheme;
  /** Override the title (defaults to the theme name). */
  title?: string;
  /** Override the promise line. */
  promise?: string;
  width?: number;
  onPress?: () => void;
  style?: StyleProp<ViewStyle>;
}

export function MomentCard({ theme = 'Student budget', title, promise, width = 156, onPress, style }: MomentCardProps) {
  const { colors } = useTheme();
  const t = THEMES[theme];
  const dx = 0; // Figma keeps the title/promise width (128) and object cluster positions on the wider 171 hub cards
  return (
    <Pressable
      onPress={onPress}
      style={[styles.root, { width, backgroundColor: colors[t.surface] }, style]}
    >
      <Text variant="titleSmall" style={[styles.title, { width: 128 + dx }]}>
        {title ?? theme}
      </Text>
      <Text variant="captionRegular" color="textSecondary" style={[styles.promise, { top: t.promiseTop, width: 128 + dx }]}>
        {promise ?? t.promise}
      </Text>
      <View style={[styles.tiltedBox, { left: 47.72 + dx }]}>
        <Image source={objects3d[t.tilted]} resizeMode="contain" style={styles.tilted} />
      </View>
      <Image source={objects3d[t.left]} resizeMode="contain" style={styles.small} />
    </Pressable>
  );
}

const styles = StyleSheet.create({
  root: { height: 196, borderRadius: radius.xl, overflow: 'hidden' },
  title: { position: 'absolute', left: 14, top: 14 },
  promise: { position: 'absolute', left: 14 },
  tiltedBox: {
    position: 'absolute',
    top: 92,
    width: 119.271,
    height: 130.335,
    alignItems: 'center',
    justifyContent: 'center',
    mixBlendMode: 'multiply',
  },
  tilted: { width: 104, height: 117, transform: [{ rotate: '8deg' }] },
  small: { position: 'absolute', left: 8, top: 112, width: 76, height: 85, mixBlendMode: 'multiply' },
});
