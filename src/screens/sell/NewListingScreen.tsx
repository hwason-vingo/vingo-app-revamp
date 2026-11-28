/** Figma: "Selling · New listing, photos" (18:492). */
import React, { useState } from 'react';
import { Image, Pressable, StyleSheet, View } from 'react-native';
import { photos } from '../../assets/images';
import { ScreenFrame, useChrome } from '../../app/chrome';
import { useNav } from '../../app/nav';
import { Icon } from '../../icons/Icon';
import { Badge, Button, Text } from '../../components';
import { radius, useTheme } from '../../theme';
import { NEW_LISTING } from './data';

export function NewListingScreen() {
  const { colors } = useTheme();
  const chrome = useChrome();
  const nav = useNav();
  // slot 0 = cover, 1 = small photo, 2 = camera slot, 3..5 = plus slots
  const [filled, setFilled] = useState<boolean[]>([true, true, false, false, false, false]);
  const count = filled.filter(Boolean).length;
  const add = (i: number) => setFilled((f) => f.map((v, j) => (j === i ? true : v)));

  const small = (i: number, icon: 'camera' | 'plus') =>
    filled[i] ? (
      <Image source={photos[NEW_LISTING.photo]} style={styles.small} resizeMode="cover" />
    ) : (
      <Pressable accessibilityLabel="Add photo" onPress={() => add(i)}
        style={[styles.small, styles.empty, { borderColor: colors.borderDefault }]}>
        <Icon name={icon} size={24} color={colors.iconSecondary} />
      </Pressable>
    );

  return (
    <ScreenFrame statusBar="Dark" homeIndicator>
      <View style={{ paddingTop: chrome.top + 12, paddingHorizontal: 24 }}>
        <View style={styles.header}>
          <Pressable accessibilityLabel="Close" onPress={() => nav.back()}>
            <Icon name="close" size={22} color={colors.iconPrimary} />
          </Pressable>
          <Text variant="bodySmallStrong" color="textSecondary">{NEW_LISTING.step}</Text>
          <Pressable onPress={() => nav.back()}>
            <Text variant="bodySmallStrong" style={styles.underline}>Save & exit</Text>
          </Pressable>
        </View>
        <View style={[styles.track, { backgroundColor: colors.bgTertiary }]}>
          <View style={[styles.fillBar, { backgroundColor: colors.bgInverse }]} />
        </View>
        <View style={styles.titleBlock}>
          <Text variant="titleXL">{NEW_LISTING.title}</Text>
          <Text variant="bodyMedium" color="textSecondary">{NEW_LISTING.body}</Text>
        </View>

        <View style={styles.grid}>
          <View style={styles.gridTop}>
            {filled[0] ? (
              <View style={styles.big}>
                <Image source={photos[NEW_LISTING.photo]} style={styles.bigImg} resizeMode="cover" />
                <Badge type="Verified" label="Cover" style={styles.cover} />
              </View>
            ) : (
              <Pressable onPress={() => add(0)} style={[styles.big, styles.empty, { borderColor: colors.borderDefault }]}>
                <Icon name="camera" size={24} color={colors.iconSecondary} />
              </Pressable>
            )}
            <View style={styles.rightCol}>
              {small(1, 'camera')}
              {small(2, 'camera')}
            </View>
          </View>
          <View style={styles.gridRow}>
            {small(3, 'plus')}
            {small(4, 'plus')}
            {small(5, 'plus')}
          </View>
        </View>

        <View style={[styles.tip, { backgroundColor: colors.bgBrandSubtle }]}>
          <Icon name="sparkle" size={18} color={colors.iconBrand} />
          <Text variant="bodySmall" style={styles.tipText}>{NEW_LISTING.tip}</Text>
        </View>
      </View>

      <View style={[styles.bar, { height: 78 + chrome.bottom, backgroundColor: colors.bgPrimary, borderTopColor: colors.borderSubtle }]}>
        <Text variant="bodyMediumStrong" style={styles.count}>{`${count} of ${NEW_LISTING.required} added`}</Text>
        <Button label="Next: details" variant="Dark" size="Large" />
      </View>
    </ScreenFrame>
  );
}

const styles = StyleSheet.create({
  header: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', height: 22 },
  underline: { textDecorationLine: 'underline' },
  track: { height: 4, borderRadius: 2, marginTop: 16 },
  fillBar: { width: 88, height: 4, borderRadius: 2 },
  titleBlock: { marginTop: 24, gap: 8 },
  grid: { marginTop: 28, gap: 12 },
  gridTop: { flexDirection: 'row', gap: 12 },
  big: { width: 228, height: 228, borderRadius: radius.lg, overflow: 'hidden', alignItems: 'center', justifyContent: 'center' },
  bigImg: { width: 228, height: 228 },
  cover: { position: 'absolute', left: 10, top: 10 },
  rightCol: { gap: 8 },
  gridRow: { flexDirection: 'row', gap: 12 },
  small: { width: 110, height: 110, borderRadius: radius.lg },
  empty: { borderWidth: 1.5, borderStyle: 'dashed', alignItems: 'center', justifyContent: 'center' },
  tip: { marginTop: 22, flexDirection: 'row', alignItems: 'center', gap: 10, paddingHorizontal: 16, paddingVertical: 12, borderRadius: radius.lg },
  tipText: { width: 290 },
  bar: {
    position: 'absolute', left: 0, right: 0, bottom: 0, borderTopWidth: 1,
    paddingHorizontal: 24, paddingTop: 13, flexDirection: 'row', alignItems: 'flex-start', justifyContent: 'space-between',
  },
  count: { marginTop: 16 },
});
