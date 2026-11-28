/** Figma: "Selling · Offers" (18:382). Accept / Counter / Decline are wired to local state. */
import React, { useState } from 'react';
import { Image, Pressable, ScrollView, StyleSheet, View } from 'react-native';
import { avatars, photos } from '../../assets/images';
import { useChrome } from '../../app/chrome';
import { Icon } from '../../icons/Icon';
import { Button, Chip, Text } from '../../components';
import { radius, useTheme } from '../../theme';
import { OFFERS, OFFERS_NOTE, OFFER_ITEM, type Offer, type OfferStatus } from './data';

const TABS: { status: OfferStatus; label: string }[] = [
  { status: 'waiting', label: 'Waiting' },
  { status: 'countered', label: 'Countered' },
  { status: 'accepted', label: 'Accepted' },
];

export function OffersScreen() {
  const { colors } = useTheme();
  const chrome = useChrome();
  const [offers, setOffers] = useState<Offer[]>(OFFERS);
  const [tab, setTab] = useState<OfferStatus>('waiting');
  const waiting = offers.filter((o) => o.status === 'waiting').length;
  const visible = offers.filter((o) => o.status === tab);
  const setStatus = (id: string, status: OfferStatus) =>
    setOffers((l) => l.map((o) => (o.id === id ? { ...o, status } : o)));
  const decline = (id: string) => setOffers((l) => l.filter((o) => o.id !== id));

  return (
    <ScrollView
      showsVerticalScrollIndicator={false}
      contentContainerStyle={{ paddingTop: chrome.top + 12, paddingBottom: chrome.tabBar + 24, paddingHorizontal: 24 }}
    >
      <View style={styles.col}>
        <Text variant="titleXL">Offers</Text>
        <View style={styles.chips}>
          {TABS.map((t) => (
            <Chip
              key={t.status}
              label={t.status === 'waiting' ? `${t.label} · ${waiting}` : t.label}
              state={tab === t.status ? 'Selected' : 'Default'}
              onPress={() => setTab(t.status)}
            />
          ))}
        </View>
        <View style={styles.item}>
          <Image source={photos[OFFER_ITEM.photo]} style={styles.itemImg} resizeMode="cover" />
          <View style={styles.itemText}>
            <Text variant="bodyLargeStrong">{OFFER_ITEM.title}</Text>
            <Text variant="bodySmall" color="textSecondary">{OFFER_ITEM.meta}</Text>
          </View>
        </View>
        {visible.map((o) => (
          <View key={o.id} style={[styles.offer, { borderTopColor: colors.borderSubtle }]}>
            <View style={styles.who}>
              <Image source={avatars[o.avatar]} style={styles.avatar} />
              <View style={styles.whoText}>
                <Text variant="bodyMediumStrong">{`${o.name} offered ${o.amount}`}</Text>
                <Text variant="captionRegular" color="textSecondary">{o.meta}</Text>
              </View>
            </View>
            {o.quote ? <Text variant="bodySmall" color="textSecondary" style={styles.quote}>{o.quote}</Text> : null}
            {o.status === 'waiting' ? (
              <View style={styles.btns}>
                <Button label="Accept" variant="Dark" size="Small" onPress={() => setStatus(o.id, 'accepted')} />
                <Button label="Counter" variant="Secondary" size="Small" onPress={() => setStatus(o.id, 'countered')} />
                <Pressable onPress={() => decline(o.id)} style={styles.decline} accessibilityRole="button">
                  <Text variant="bodySmallStrong" color="textSecondary" style={styles.underline}>Decline</Text>
                </Pressable>
              </View>
            ) : null}
          </View>
        ))}
        <View style={[styles.note, { backgroundColor: colors.bgSecondary }]}>
          <Icon name="sparkle" size={18} color={colors.iconBrand} />
          <Text variant="bodySmall" color="textSecondary" style={styles.noteText}>{OFFERS_NOTE}</Text>
        </View>
      </View>
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  col: { gap: 20, width: 354 },
  chips: { flexDirection: 'row', gap: 8 },
  item: { flexDirection: 'row', alignItems: 'center', gap: 14 },
  itemImg: { width: 64, height: 64, borderRadius: 14 },
  itemText: { gap: 2, flex: 1, minWidth: 1 },
  offer: { borderTopWidth: 1, paddingVertical: 16, gap: 12 },
  who: { flexDirection: 'row', alignItems: 'center', gap: 12 },
  avatar: { width: 40, height: 40, borderRadius: 20 },
  whoText: { flex: 1, minWidth: 1 },
  quote: { width: 300 },
  btns: { flexDirection: 'row', alignItems: 'center', gap: 8 },
  decline: { paddingLeft: 8 },
  underline: { textDecorationLine: 'underline' },
  note: { flexDirection: 'row', alignItems: 'center', gap: 10, paddingHorizontal: 16, paddingVertical: 12, borderRadius: radius.lg },
  noteText: { width: 290 },
});
