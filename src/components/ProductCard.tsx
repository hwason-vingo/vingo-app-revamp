/**
 * Figma: Home/Product card (930:983, Dev handoff · Final homepage, section 04).
 * Variants Wishlist=Off|On × Condition=Like new|Good|Fair|Sealed. 177 × 268 at rest; width can flex
 * (the photo fills it), e.g. 169 in the Events "See all" grid.
 */
import React from 'react';
import { Image, Pressable, StyleSheet, View, type ImageSourcePropType, type StyleProp, type ViewStyle } from 'react-native';
import { Icon } from '../icons/Icon';
import { fontFamily, fontFamilyExtraBold } from '../theme';
import { Text } from './Text';

export type ProductCondition = 'Like new' | 'Good' | 'Fair' | 'Sealed';

/** card/condition/* */
export const CONDITION_COLOR: Record<ProductCondition, string> = {
  'Like new': '#0E7A3A',
  Good: '#1D4ED8',
  Fair: '#B45F06',
  Sealed: '#5A2EF5',
};

/** card/* tokens */
const C = {
  title: '#222222', // card/title
  price: '#222222', // card/price
  was: '#9A9A9A', // card/was
  save: '#008A05', // card/save/fg
  separator: '#B0B0B0', // card/separator
  meta: '#6A6A6A', // card/meta
  wishlistBg: '#FFFFFF', // card/wishlist/bg
  wishlistIcon: '#222222',
  wishlistActive: '#FF4C36', // card/wishlist/icon-active
};

export interface ProductCardProps {
  source: ImageSourcePropType;
  title: string;
  condition: ProductCondition;
  price: string;
  /** Original price, shown struck out. */
  was?: string;
  /** e.g. "Save ₹7,500". */
  save?: string;
  /** e.g. "★ 4.8 · Near you". */
  meta?: string;
  wishlisted?: boolean;
  onToggleWishlist?: () => void;
  onPress?: () => void;
  width?: number;
  style?: StyleProp<ViewStyle>;
}

export function ProductCard({
  source, title, condition, price, was, save, meta, wishlisted = false, onToggleWishlist, onPress, width = 177, style,
}: ProductCardProps) {
  return (
    // No button role on the card itself: the wishlist button sits inside it, and web can't nest <button>s.
    <Pressable
      onPress={onPress}
      style={({ pressed }) => [{ width, gap: 10 }, pressed && { transform: [{ scale: 0.98 }] }, style]}
    >
      <View style={s.photo}>
        <Image source={source} resizeMode="cover" style={[StyleSheet.absoluteFill, { width: '100%', height: '100%' }]} />
        <Pressable
          accessibilityRole="button"
          accessibilityLabel={wishlisted ? 'Remove from wishlist' : 'Add to wishlist'}
          hitSlop={8}
          onPress={onToggleWishlist}
          style={s.wishlist}
        >
          <Icon name={wishlisted ? 'heart-filled' : 'heart'} size={18} color={wishlisted ? C.wishlistActive : C.wishlistIcon} />
        </Pressable>
        <View style={[s.condition, { backgroundColor: CONDITION_COLOR[condition] }]}>
          <View style={s.dot} />
          <Text style={s.conditionLabel}>{condition}</Text>
        </View>
      </View>

      <View style={{ gap: 4 }}>
        <Text numberOfLines={1} style={s.title}>{title}</Text>
        <View style={s.row}>
          <Text style={s.price}>{price}</Text>
          {was ? <Text style={s.was}>{was}</Text> : null}
        </View>
        {save || meta ? (
          <View style={s.row}>
            {save ? <Text style={s.save}>{save}</Text> : null}
            {save && meta ? <Text style={s.separator}>·</Text> : null}
            {meta ? <Text numberOfLines={1} style={s.meta}>{meta}</Text> : null}
          </View>
        ) : null}
      </View>
    </Pressable>
  );
}

const s = StyleSheet.create({
  photo: { height: 196, borderRadius: 20, overflow: 'hidden', backgroundColor: '#F1F1F1' },
  wishlist: { position: 'absolute', top: 10, right: 10, width: 32, height: 32, borderRadius: 16, backgroundColor: C.wishlistBg, alignItems: 'center', justifyContent: 'center' },
  condition: { position: 'absolute', left: 10, bottom: 10, height: 22, borderRadius: 999, paddingLeft: 8, paddingRight: 9, flexDirection: 'row', alignItems: 'center', gap: 5 },
  dot: { width: 6, height: 6, borderRadius: 3, backgroundColor: '#FFFFFF' },
  conditionLabel: { fontFamily: fontFamily.Bold, fontSize: 11, lineHeight: 14, color: '#FFFFFF' },
  // Home/Card title · price · was · save strong · meta
  title: { fontFamily: fontFamily.SemiBold, fontSize: 14, lineHeight: 18, color: C.title },
  row: { flexDirection: 'row', alignItems: 'baseline', gap: 6 },
  price: { fontFamily: fontFamilyExtraBold, fontSize: 17, lineHeight: 21, color: C.price },
  was: { fontFamily: fontFamily.Medium, fontSize: 12, lineHeight: 15, color: C.was, textDecorationLine: 'line-through' },
  save: { fontFamily: fontFamily.Bold, fontSize: 12, lineHeight: 15, color: C.save },
  separator: { fontFamily: fontFamily.Medium, fontSize: 12, lineHeight: 15, color: C.separator },
  meta: { flexShrink: 1, fontFamily: fontFamily.Medium, fontSize: 12, lineHeight: 15, color: C.meta },
});
