// Home/Section · Because you viewed + Home/Rail card — Figma "04b · App product card (rail)" (Dev handoff · Final homepage).
// The live app's product card (Core / Product Card), same composition, on the Vingo design system.
// The grid card (Sections.tsx · PickedForYou) stays available as the alternative.
import React from 'react';
import { Image, type ImageSourcePropType, Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';
import { BlurView } from 'expo-blur';
import { SvgXml } from 'react-native-svg';
import { homeImages } from './assets';
import { homeIcons } from './icons';
import { HomeIcon } from './primitives';
import { F, t } from './tokens';

const P = homeImages.photo;
const R = {
  width: 148, photo: 148, radius: 16, gap: 8, textGap: 4, railGap: 12, inset: 16,
  ink: '#1A1A1A', sec: '#5E5E5E', ter: '#8C8C8C', white: '#FFFFFF', bg2: '#F2F2F2',
  trending: '#00681C', verifiedBg: '#31A7FE', // brand/blue/500
};

export type RailItem = { name: string; seller: string; condition: string; price: string; was?: string; image: ImageSourcePropType; likes?: number; wishlisted?: boolean; trending?: boolean; verified?: boolean; sold?: boolean };

const heartFilled = `<svg width="16" height="16" viewBox="0 0 18 18"><path d="M9 15.2s-6-3.6-6-8.1A3.3 3.3 0 0 1 9 5.2a3.3 3.3 0 0 1 6 1.9c0 4.5-6 8.1-6 8.1z" fill="#FF4C36"/></svg>`;
const verifiedWhite = homeIcons.verified.replace(/#0E9F4A/g, '#FFFFFF');

/** Home/Rail card — 148 photo with Trending tab + wishlist count; name, seller + Verified, condition, price + original. */
export function RailCard({ item }: { item: RailItem }) {
  return (
    <Pressable style={{ width: R.width, gap: R.gap }}>
      <View style={s.photo}>
        <Image source={item.image} style={{ width: R.photo, height: R.photo }} resizeMode="cover" />
        {item.sold ? <View style={[StyleSheet.absoluteFill, { backgroundColor: 'rgba(255,255,255,0.5)' }]} /> : null}
        {item.trending !== false || item.sold ? (
          <View style={s.tab}><Text style={t(F.pjs.bold, 11, item.sold ? R.ink : R.trending)}>{item.sold ? 'Sold' : 'Trending'}</Text></View>
        ) : null}
        <BlurView intensity={20} tint="light" style={s.wish}>
          <Text style={t(F.pjs.semibold, 12, R.ink)}>{item.likes ?? 1}</Text>
          {item.wishlisted ? <SvgXml xml={heartFilled} width={16} height={16} /> : <HomeIcon name="heart" size={16} />}
        </BlurView>
      </View>
      <View style={{ gap: R.textGap }}>
        <Text numberOfLines={1} style={t(F.pjs.semibold, 14, item.sold ? R.sec : R.ink, { lineHeight: 18 })}>{item.name}</Text>
        <View style={{ flexDirection: 'row', alignItems: 'center', gap: 6 }}>
          <Text style={t(F.pjs.medium, 13, R.ink)}>{item.seller}</Text>
          {item.verified !== false ? (
            <View style={s.verified}>
              <SvgXml xml={verifiedWhite} width={13} height={13} />
              <Text style={t(F.pjs.bold, 11, R.white)}>Verified</Text>
            </View>
          ) : null}
        </View>
        <Text style={t(F.pjs.medium, 12, R.sec)}>{item.condition}</Text>
        <View style={{ flexDirection: 'row', alignItems: 'baseline', gap: 6 }}>
          <Text style={t(F.pjs.extrabold, 15, R.ink, { lineHeight: 20 })}>{item.price}</Text>
          {item.was ? <Text style={[t(F.pjs.medium, 12, R.ter), { textDecorationLine: 'line-through' }]}>{item.was}</Text> : null}
        </View>
      </View>
    </Pressable>
  );
}

/** Home/Section · Because you viewed — two-line title + "View more →", then a horizontal rail. */
export function BecauseYouViewed({ title, items }: { title: string; items: RailItem[] }) {
  return (
    <View style={{ gap: 16 }}>
      <View style={s.head}>
        <Text style={[t(F.pjs.bold, 20, R.ink, { lineHeight: 26 }), { flex: 1 }]}>{title}</Text>
        <Pressable accessibilityRole="link" hitSlop={10} style={{ flexDirection: 'row', alignItems: 'center', gap: 4, paddingTop: 4 }}>
          <Text style={t(F.pjs.bold, 13, R.sec)}>View more</Text>
          <SvgXml xml={homeIcons.arrowRight14.replace(/#1A1A1A/g, R.sec)} width={14} height={14} />
        </Pressable>
      </View>
      <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={{ paddingHorizontal: R.inset, gap: R.railGap }}>
        {items.map((it) => <RailCard key={it.name} item={it} />)}
      </ScrollView>
    </View>
  );
}

export const RAIL_WATCHES: RailItem[] = [
  { name: 'Apple Watch Series 9', seller: 'Aditi', condition: 'Like new', price: '₹30,000', was: '₹51,900', image: P.appleWatch },
  { name: 'Galaxy Watch 6 Classic', seller: 'Rohan', condition: 'Good', price: '₹7,500', was: '₹20,300', image: P.galaxyWatch, likes: 2, wishlisted: true },
  { name: 'Casio Edifice chrono', seller: 'Meera', condition: 'Fair', price: '₹4,199', was: '₹8,100', image: P.casio },
];
export const RAIL_SPEAKERS: RailItem[] = [
  { name: 'Avant 906i speakers', seller: 'Kabir', condition: 'Like new', price: '₹22,000', was: '₹29,500', image: P.speakers },
  { name: 'Apple Watch Series 9', seller: 'Aditi', condition: 'Like new', price: '₹30,000', was: '₹51,900', image: P.appleWatch },
  { name: 'Casio Edifice chrono', seller: 'Meera', condition: 'Fair', price: '₹4,199', was: '₹8,100', image: P.casio },
];

const s = StyleSheet.create({
  photo: { width: R.photo, height: R.photo, borderRadius: R.radius, overflow: 'hidden', backgroundColor: R.bg2 },
  tab: { position: 'absolute', left: 0, top: 0, backgroundColor: R.white, paddingHorizontal: 10, paddingVertical: 5, borderBottomRightRadius: 12 },
  wish: {
    position: 'absolute', top: 8, right: 8, flexDirection: 'row', alignItems: 'center', gap: 4, paddingHorizontal: 8, paddingVertical: 4,
    borderRadius: 999, overflow: 'hidden', backgroundColor: 'rgba(255,255,255,0.88)',
  },
  verified: { flexDirection: 'row', alignItems: 'center', gap: 4, paddingLeft: 6, paddingRight: 8, paddingVertical: 3, borderRadius: 999, backgroundColor: R.verifiedBg },
  head: { flexDirection: 'row', alignItems: 'flex-start', gap: 12, paddingHorizontal: R.inset },
});
