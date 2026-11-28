/**
 * Figma: Seller Card (11:40) — 354 wide, floating elevation, avatar + 3 stats.
 */
import React from 'react';
import { Image, StyleSheet, View, type StyleProp, type ViewStyle } from 'react-native';
import { avatars } from '../assets/images';
import { Icon } from '../icons/Icon';
import { radius, shadow, useTheme } from '../theme';
import { Text } from './Text';

export interface SellerStat {
  value: string;
  label: string;
}

export interface SellerCardProps {
  name?: string;
  tagline?: string;
  /** Key into `avatars`. */
  avatar?: keyof typeof avatars;
  stats?: SellerStat[];
  style?: StyleProp<ViewStyle>;
}

const DEFAULT_STATS: SellerStat[] = [
  { value: '46', label: 'Sales' },
  { value: '4.9★', label: 'Rating' },
  { value: '2', label: 'Years selling' },
];

export function SellerCard({
  name = 'Arjun Mehta',
  tagline = 'Top seller',
  avatar = 'arjun',
  stats = DEFAULT_STATS,
  style,
}: SellerCardProps) {
  const { colors } = useTheme();
  return (
    <View style={[styles.root, shadow('floating'), { backgroundColor: colors.bgPrimary }, style]}>
      <View style={styles.left}>
        <View style={styles.avatarBox}>
          <Image source={avatars[avatar]} style={styles.avatar} />
          <View style={[styles.tick, { backgroundColor: colors.bgBrand }]}>
            <Icon name="verified" size={18} color={colors.textOnBrand} />
          </View>
        </View>
        <Text variant="titleMedium">{name}</Text>
        <Text variant="captionStrong" color="textSecondary">
          {tagline}
        </Text>
      </View>
      <View style={styles.stats}>
        {stats.map((s, i) => (
          <React.Fragment key={s.label}>
            {i > 0 ? <View style={[styles.divider, { backgroundColor: colors.borderDefault }]} /> : null}
            <View style={styles.stat}>
              <Text variant="titleSmall">{s.value}</Text>
              <Text variant="captionRegular" color="textSecondary">
                {s.label}
              </Text>
            </View>
          </React.Fragment>
        ))}
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  root: { width: 354, flexDirection: 'row', alignItems: 'center', gap: 24, padding: 24, borderRadius: radius['2xl'] },
  left: { flex: 1, minWidth: 1, alignItems: 'center', gap: 6 },
  avatarBox: { width: 88, height: 88 },
  avatar: { width: 88, height: 88, borderRadius: 44 },
  tick: {
    position: 'absolute',
    left: 62,
    top: 60,
    width: 28,
    height: 28,
    borderRadius: 14,
    alignItems: 'center',
    justifyContent: 'center',
  },
  stats: { width: 104, gap: 12 },
  stat: { gap: 2 },
  divider: { height: 1, alignSelf: 'stretch' },
});
