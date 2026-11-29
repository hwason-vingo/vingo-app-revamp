// Figma: Freebie · Collectible (229:719) card face, collection grid tiles (229:1118).
import React from 'react';
import { Animated, Image, Pressable, StyleSheet, View, type StyleProp, type ViewStyle } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { Text } from '../../components';
import { Icon, type IconName } from '../../icons/Icon';
import { avatars, photos } from '../../assets/images';
import { useTheme } from '../../theme';
import { formatClock, formatRupees, type Drop } from './data';

/** Decorative overlays on the photo (scrims + soft sheen) — not semantic tokens. */
const SHEEN = ['rgba(255,255,255,0)', 'rgba(255,255,255,0.28)', 'rgba(255,255,255,0)'] as const;
export const SCRIM_TOP = ['rgba(0,0,0,0.62)', 'rgba(0,0,0,0)'] as const;
export const SCRIM_BOTTOM = ['rgba(0,0,0,0)', 'rgba(0,0,0,0.78)'] as const;
export const ON_PHOTO = '#FFFFFF';

export interface CollectibleCardProps {
  drop: Drop;
  width: number;
  height: number;
  /** Mini = collection grid tile (title + price only). */
  mini?: boolean;
  price: number;
  bids: number;
  secondsLeft: number;
  /** 0 → 1 sweeps a soft light across the photo. */
  sheen?: Animated.Value;
  /** Scale pulse on the price when a new bid lands. */
  pricePop?: Animated.Value;
  onPress?: () => void;
  style?: StyleProp<ViewStyle>;
}

function Sheen({ progress, width, height }: { progress?: Animated.Value; width: number; height: number }) {
  if (!progress) return null;
  const tx = progress.interpolate({ inputRange: [0, 1], outputRange: [-width * 1.1, width * 1.1] });
  return (
    <Animated.View pointerEvents="none" style={[StyleSheet.absoluteFill, { overflow: 'hidden' }]}>
      <Animated.View style={{ position: 'absolute', top: -height * 0.3, left: width * 0.25, width: width * 0.5, height: height * 1.6, transform: [{ translateX: tx }, { rotate: '20deg' }] }}>
        <LinearGradient colors={SHEEN} start={{ x: 0, y: 0.5 }} end={{ x: 1, y: 0.5 }} style={StyleSheet.absoluteFill} />
      </Animated.View>
    </Animated.View>
  );
}

export function Glass({ icon, size }: { icon: IconName; size: number }) {
  return (
    <View style={[styles.glass, { width: size, height: size, borderRadius: size / 2 }]}>
      <Icon name={icon} size={size * 0.45} color={ON_PHOTO} />
    </View>
  );
}

export function SellerRow({ drop }: { drop: Drop }) {
  return (
    <View style={styles.row8}>
      <Image source={avatars[drop.avatar]} style={styles.avatar} />
      <View>
        <Text variant="bodySmallStrong" style={{ color: ON_PHOTO }}>{drop.seller}</Text>
        <Text variant="captionRegular" style={{ color: ON_PHOTO, opacity: 0.8 }}>{drop.sellerMeta}</Text>
      </View>
    </View>
  );
}

export function FollowPill() {
  return (
    <View style={styles.follow}>
      <Icon name="plus" size={12} color={ON_PHOTO} />
      <Text variant="captionStrong" style={{ color: ON_PHOTO }}>Follow</Text>
    </View>
  );
}

export function CollectibleCard({ drop, width, height, mini, price, bids, secondsLeft, sheen, pricePop, onPress, style }: CollectibleCardProps) {
  const { colors } = useTheme();
  const r = mini ? 18 : 26;
  const time = drop.live ? `Ends in ${formatClock(secondsLeft)}` : `Starts ${drop.startsAt}`;
  const priceLabel = drop.live ? `Current bid · ${bids} bids` : 'Starting bid';
  return (
    <Pressable onPress={onPress} style={[{ width, height, borderRadius: r, overflow: 'hidden', backgroundColor: colors.bgSecondary }, style]}>
      <Image source={photos[drop.photo]} style={{ position: 'absolute', left: 0, top: 0, width, height }} resizeMode="cover" />
      <LinearGradient colors={SCRIM_TOP} style={[styles.scrim, { top: 0, height: mini ? 120 : 210 }]} />
      <LinearGradient colors={SCRIM_BOTTOM} style={[styles.scrim, { bottom: 0, height: mini ? 120 : 230 }]} />
      <Sheen progress={sheen} width={width} height={height} />

      {!mini && (
        <View style={styles.seller}>
          <SellerRow drop={drop} />
          <FollowPill />
        </View>
      )}

      <View style={[styles.titleBlock, mini ? { top: 14, left: 8, right: 8 } : { top: 76, left: 20, right: 20 }]}>
        <Text variant={mini ? 'titleSmall' : 'titleXL'} style={{ color: ON_PHOTO, textAlign: 'center' }}>{drop.title}</Text>
        <Text variant={mini ? 'captionRegular' : 'captionStrong'} style={{ color: ON_PHOTO, opacity: 0.85, textAlign: 'center' }}>{time}</Text>
      </View>

      <View style={[styles.bottom, mini ? { left: 8, right: 8, bottom: 10 } : { left: 14, right: 14, bottom: 18 }]}>
        <View style={{ alignItems: 'center' }}>
          <Text variant="captionRegular" style={{ color: ON_PHOTO, opacity: 0.8 }}>{priceLabel}</Text>
          <Animated.View style={pricePop ? { transform: [{ scale: pricePop }] } : undefined}>
            <Text variant={mini ? 'priceLarge' : 'titleLarge'} style={{ color: ON_PHOTO }}>{formatRupees(price)}</Text>
          </Animated.View>
        </View>
        {!mini && (
          <View style={styles.controls}>
            <Glass icon="heart" size={40} />
            <View style={[styles.bidBtn, { backgroundColor: colors.bgPrimary }]}>
              <Icon name="gavel" size={24} color={colors.iconPrimary} />
            </View>
            <Glass icon="share" size={40} />
          </View>
        )}
      </View>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  scrim: { position: 'absolute', left: 0, right: 0 },
  seller: { position: 'absolute', top: 14, left: 14, right: 14, flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
  row8: { flexDirection: 'row', alignItems: 'center', gap: 8 },
  avatar: { width: 32, height: 32, borderRadius: 16, borderWidth: 1.5, borderColor: ON_PHOTO },
  follow: { flexDirection: 'row', alignItems: 'center', gap: 4, paddingLeft: 10, paddingRight: 12, paddingVertical: 5, borderRadius: 999, borderWidth: 1, borderColor: 'rgba(255,255,255,0.85)' },
  titleBlock: { position: 'absolute', alignItems: 'center', gap: 6 },
  bottom: { position: 'absolute', alignItems: 'center', gap: 14 },
  controls: { flexDirection: 'row', alignItems: 'center', gap: 28 },
  glass: { alignItems: 'center', justifyContent: 'center', backgroundColor: 'rgba(255,255,255,0.22)', borderWidth: 1, borderColor: 'rgba(255,255,255,0.45)' },
  bidBtn: { width: 60, height: 60, borderRadius: 30, alignItems: 'center', justifyContent: 'center', boxShadow: '0px 6px 16px rgba(0,0,0,0.25)' },
});
