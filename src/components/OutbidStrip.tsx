// Figma: Outbid Strip (12:215) — 378x60 dark card with thumbnail + Raise.
import React from 'react';
import { Image, Pressable, StyleSheet, View, type ImageSourcePropType, type StyleProp, type ViewStyle } from 'react-native';
import { radius, shadow, useTheme } from '../theme';
import { Text } from './Text';

export interface OutbidStripProps {
  title?: string;
  detail: string;
  /** Listing thumbnail (from `photos` in src/assets/images.ts). */
  image?: ImageSourcePropType;
  onRaise?: () => void;
  onPress?: () => void;
  style?: StyleProp<ViewStyle>;
}

export function OutbidStrip({ title = "You've been outbid", detail, image, onRaise, onPress, style }: OutbidStripProps) {
  const { colors } = useTheme();
  return (
    <Pressable
      accessibilityRole="alert"
      onPress={onPress}
      style={[styles.root, { backgroundColor: colors.bgInverse }, shadow('floating'), style]}
    >
      {image ? <Image source={image} style={styles.thumb} /> : <View style={[styles.thumb, { backgroundColor: colors.bgTertiary }]} />}
      <View style={styles.texts}>
        <Text variant="bodySmallStrong" color="textInverse" numberOfLines={1}>{title}</Text>
        <Text variant="captionRegular" color="textTertiary" numberOfLines={1}>{detail}</Text>
      </View>
      <Pressable
        accessibilityRole="button"
        onPress={onRaise}
        style={[styles.raise, { backgroundColor: colors.bgPrimary }]}
      >
        <Text variant="labelButtonSmall">Raise</Text>
      </Pressable>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  root: {
    width: 378, maxWidth: '100%', height: 60, paddingHorizontal: 10, gap: 12, borderRadius: radius.lg,
    flexDirection: 'row', alignItems: 'center',
  },
  thumb: { width: 40, height: 40, borderRadius: 10 },
  texts: { flex: 1, minWidth: 1 },
  raise: { width: 72, height: 36, borderRadius: radius.full, alignItems: 'center', justifyContent: 'center' },
});
