/**
 * Figma: Listing Card (8:90) — variants
 *   Size=Rail/Type=Buy now (8:16, 164x232), Rail/Auction (8:28),
 *   Full/Buy now (8:42, 354x424), Full/Auction (8:65).
 */
import React, { useEffect, useState } from 'react';
import { Image, Pressable, StyleSheet, View, type ImageSourcePropType, type StyleProp, type ViewStyle } from 'react-native';
import { photos } from '../assets/images';
import { Icon } from '../icons/Icon';
import { neutral, radius, useTheme } from '../theme';
import { Badge } from './Badge';
import { Text } from './Text';

export type ListingCardSize = 'Rail' | 'Full';
export type ListingCardType = 'Buy now' | 'Auction';
export type ListingBadgeType = 'Verified' | 'Live' | 'Ending' | 'Deal' | 'Sold';

export interface ListingCardProps {
  size?: ListingCardSize;
  type?: ListingCardType;
  title?: string;
  /** Condition · area line. */
  meta?: string;
  price?: string;
  /** Text after the price: "★ 4.9" (Buy now) or "12 bids" (Auction). */
  priceNote?: string;
  /** Key into `photos` from src/assets/images.ts. */
  image?: keyof typeof photos;
  /** Any image source; overrides `image`. */
  source?: ImageSourcePropType;
  /** Photo badge. Defaults: Verified for Buy now, Live for Auction. `null` hides it. */
  badge?: ListingBadgeType | null;
  /** Overrides the badge label. Live badges default to `LIVE · <countdown>`. */
  badgeLabel?: string;
  /** Static countdown text for Live/Ending badges, e.g. "2h 14m". */
  countdown?: string;
  /** Epoch ms the auction ends; when set the countdown ticks live (every 30s). */
  endsAt?: number;
  /** Full size only: rating shown top-right of the title row, e.g. "4.92 (52)". */
  rating?: string;
  /** Full size only: number of photo pager dots. */
  pages?: number;
  /** Full size only: active pager dot. */
  pageIndex?: number;
  saved?: boolean;
  onToggleSave?: () => void;
  onPress?: () => void;
  style?: StyleProp<ViewStyle>;
}

export function formatCountdown(ms: number): string {
  const total = Math.max(0, Math.floor(ms / 60000));
  const d = Math.floor(total / 1440);
  const h = Math.floor((total % 1440) / 60);
  const m = total % 60;
  if (d > 0) return `${d}d ${h}h`;
  if (h > 0) return `${h}h ${m}m`;
  return `${m}m`;
}

function useCountdown(staticText: string, endsAt?: number) {
  const [now, setNow] = useState(() => Date.now());
  useEffect(() => {
    if (endsAt == null) return;
    setNow(Date.now());
    const id = setInterval(() => setNow(Date.now()), 30000);
    return () => clearInterval(id);
  }, [endsAt]);
  return endsAt == null ? staticText : formatCountdown(endsAt - now);
}

export function ListingCard({
  size = 'Rail',
  type = 'Buy now',
  title = 'iPhone 15 Pro, 256 GB',
  meta = 'Like new · Indiranagar',
  price = '₹62,000',
  priceNote = '★ 4.9',
  image = 'phone',
  source,
  badge,
  badgeLabel,
  countdown = '2h 14m',
  endsAt,
  rating = '4.92 (52)',
  pages = 5,
  pageIndex = 0,
  saved = false,
  onToggleSave,
  onPress,
  style,
}: ListingCardProps) {
  const { colors } = useTheme();
  const full = size === 'Full';
  const time = useCountdown(countdown, endsAt);
  const badgeType = badge === undefined ? (type === 'Auction' ? 'Live' : 'Verified') : badge;
  const label =
    badgeLabel ?? (badgeType === 'Live' ? `LIVE · ${time}` : badgeType === 'Ending' ? `Ends in ${time}` : undefined);
  const inset = full ? 14 : 10;
  const heart = full ? 26 : 22;

  return (
    <Pressable onPress={onPress} style={[full ? styles.full : styles.rail, style]}>
      <View style={[styles.photo, full ? styles.photoFull : styles.photoRail]}>
        <Image source={source ?? photos[image]} style={[StyleSheet.absoluteFill, { width: '100%', height: '100%' }]} resizeMode="cover" />
        {badgeType ? (
          <View style={{ position: 'absolute', left: inset, top: inset }}>
            <Badge type={badgeType} label={label} />
          </View>
        ) : null}
        <Pressable
          hitSlop={8}
          onPress={onToggleSave}
          style={{ position: 'absolute', right: inset, top: inset, width: heart, height: heart }}
        >
          <Icon name="heart" size={heart} color={saved ? colors.iconLive : neutral[0]} />
        </Pressable>
        {full ? (
          <View style={styles.pager}>
            {Array.from({ length: pages }).map((_, i) => (
              <View
                key={i}
                style={{
                  width: i === pageIndex ? 7 : 6,
                  height: i === pageIndex ? 7 : 6,
                  borderRadius: 4,
                  backgroundColor: neutral[0],
                  opacity: i === pageIndex ? 1 : 0.6,
                }}
              />
            ))}
          </View>
        ) : null}
      </View>

      {full ? (
        <View style={styles.textFull}>
          <View style={styles.titleRow}>
            <Text variant="bodyLargeStrong" numberOfLines={1} style={styles.flex}>
              {title}
            </Text>
            <View style={styles.rating}>
              <Icon name="star" size={12} color={colors.iconPrimary} />
              <Text variant="bodyMedium">{rating}</Text>
            </View>
          </View>
          <Text variant="bodyMedium" color="textSecondary" numberOfLines={1}>
            {meta}
          </Text>
          <View style={[styles.priceRow, { paddingTop: 4 }]}>
            <Text variant="bodyLargeStrong">{price}</Text>
            <Text variant="bodyMedium" color="textSecondary">
              {priceNote}
            </Text>
          </View>
        </View>
      ) : (
        <View style={styles.textRail}>
          <Text variant="bodySmallStrong" numberOfLines={1}>
            {title}
          </Text>
          <Text variant="captionRegular" color="textSecondary" numberOfLines={1}>
            {meta}
          </Text>
          <View style={[styles.priceRow, { paddingTop: 2 }]}>
            <Text variant="bodySmallStrong">{price}</Text>
            <Text variant="captionRegular" color="textSecondary">
              {priceNote}
            </Text>
          </View>
        </View>
      )}
    </Pressable>
  );
}

const styles = StyleSheet.create({
  rail: { width: 164, gap: 10 },
  full: { width: 354, gap: 12 },
  photo: { overflow: 'hidden' },
  photoRail: { width: 164, height: 164, borderRadius: radius.lg },
  photoFull: { width: '100%', height: 336, borderRadius: radius.xl },
  pager: {
    position: 'absolute',
    top: 316,
    left: 0,
    right: 0,
    height: 7,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: 6,
  },
  textRail: { gap: 2 },
  textFull: { gap: 2 },
  titleRow: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', gap: 8 },
  flex: { flexShrink: 1 },
  rating: { flexDirection: 'row', alignItems: 'center', gap: 4 },
  priceRow: { flexDirection: 'row', alignItems: 'baseline', gap: 4 },
});
