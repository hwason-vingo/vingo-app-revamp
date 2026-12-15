// Final end-of-bid flow pieces: the "Still want one?" rail of similar listings (lost).
// The winner's slide-to-pay is gone: winners pay from the bid-won-pay sheet (src/screens/events/win).
// Figma: Dev handoff, "End of bid · Final · won / lost".
import React from 'react';
import { Image, Pressable, ScrollView, StyleSheet, View, type ImageSourcePropType, type ViewStyle } from 'react-native';
import { Text } from '../../../components';
import { fontFamily } from '../../../theme';
import { eventAssets } from '../assets';
import { useNav } from '../../../app/nav';
import { Y } from './fx';

type Similar = { img: ImageSourcePropType; name: string; meta: string; price: string };
const SIMILAR: Similar[] = [
  { img: eventAssets.similarSupra, name: 'Supra Turbo ’89', meta: 'Sealed · 1:64', price: '₹640' },
  { img: eventAssets.similarLaurel, name: 'Laurel 2000SGX', meta: 'Loose · 1:64', price: '₹720' },
  { img: eventAssets.similar911, name: '911 S ’69', meta: 'Loose · 1:64', price: '₹890' },
];

/** Listings that are available to buy now, for people who still want the car. */
export function SimilarRail() {
  const nav = useNav();
  return (
    <View>
      <View style={s.railHead}>
        <Text style={s.railTitle}>Still want one?</Text>
        <Pressable hitSlop={8} onPress={() => nav.go('similar-listings')}><Text style={s.seeAll}>See all</Text></Pressable>
      </View>
      <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={{ paddingHorizontal: 20, gap: 10, paddingBottom: 14 }} style={{ marginTop: 10, marginBottom: -14 }}>
        {SIMILAR.map((it) => (
          <Pressable key={it.name} onPress={() => nav.go('product')} style={({ pressed }) => [s.item, pressed && { transform: [{ scale: 0.98 }] }]}>
            <Image source={it.img} resizeMode="cover" style={s.itemImg} />
            <View style={{ flex: 1 }}>
              <Text numberOfLines={1} style={s.itemName}>{it.name}</Text>
              <Text style={s.itemMeta}>{it.meta}</Text>
              <Text style={s.itemPrice}>{it.price}</Text>
            </View>
          </Pressable>
        ))}
      </ScrollView>
    </View>
  );
}

const s = StyleSheet.create({
  railHead: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', paddingHorizontal: 20 },
  railTitle: { fontFamily: fontFamily.Bold, fontSize: 16, lineHeight: 20, color: Y.ink },
  seeAll: { fontFamily: fontFamily.Bold, fontSize: 13, lineHeight: 18, color: 'rgba(26,26,26,0.6)' },
  item: { width: 200, height: 80, borderRadius: 18, padding: 10, flexDirection: 'row', alignItems: 'center', gap: 10, backgroundColor: 'rgba(255,255,255,0.78)',
    borderWidth: 1, borderColor: 'rgba(255,255,255,0.95)', boxShadow: '0px 6px 20px rgba(140,38,26,0.08)' } as ViewStyle,
  itemImg: { width: 60, height: 60, borderRadius: 12, backgroundColor: '#F1EEEA' },
  itemName: { fontFamily: fontFamily.SemiBold, fontSize: 13, lineHeight: 17, color: Y.ink },
  itemMeta: { fontFamily: fontFamily.Medium, fontSize: 11, lineHeight: 15, color: Y.ink2, marginTop: 1 },
  itemPrice: { fontFamily: fontFamily.Bold, fontSize: 14, lineHeight: 18, color: Y.ink, marginTop: 2 },
});
