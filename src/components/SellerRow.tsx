/**
 * Figma: Seller Row (11:30) — 354 wide, 44px avatar with verified tick, name + meta.
 */
import React from 'react';
import { Image, Pressable, StyleSheet, View, type StyleProp, type ViewStyle } from 'react-native';
import { avatars } from '../assets/images';
import { Icon } from '../icons/Icon';
import { useTheme } from '../theme';
import { Text } from './Text';

export interface SellerRowProps {
  name?: string;
  meta?: string;
  /** Key into `avatars`. */
  avatar?: keyof typeof avatars;
  verified?: boolean;
  onPress?: () => void;
  style?: StyleProp<ViewStyle>;
}

export function SellerRow({
  name = 'Sold by Arjun',
  meta = 'Top seller · 46 sales · replies in 1 hr',
  avatar = 'arjun',
  verified = true,
  onPress,
  style,
}: SellerRowProps) {
  const { colors } = useTheme();
  return (
    <Pressable onPress={onPress} style={[styles.root, style]}>
      <View style={styles.avatarBox}>
        <Image source={avatars[avatar]} style={styles.avatar} />
        {verified ? (
          <View style={[styles.tick, { backgroundColor: colors.bgPrimary }]}>
            <Icon name="verified" size={16} color={colors.iconBrand} />
          </View>
        ) : null}
      </View>
      <View style={styles.texts}>
        <Text variant="bodyMediumStrong" numberOfLines={1}>
          {name}
        </Text>
        <Text variant="bodySmall" color="textSecondary" numberOfLines={1}>
          {meta}
        </Text>
      </View>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  root: { width: 354, flexDirection: 'row', alignItems: 'center', gap: 14 },
  avatarBox: { width: 44, height: 44 },
  avatar: { width: 44, height: 44, borderRadius: 22 },
  tick: {
    position: 'absolute',
    left: 28,
    top: 28,
    width: 20,
    height: 20,
    borderRadius: 10,
    alignItems: 'center',
    justifyContent: 'center',
  },
  texts: { flex: 1, minWidth: 1, gap: 2 },
});
