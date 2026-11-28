// Bidding page — "Bids · live" (Figma 17:314): Live / Won / Lost / Offers lists.
import React, { useState } from 'react';
import { Image, Pressable, View } from 'react-native';
import { router } from 'expo-router';
import { Screen } from '../components/Screen';
import { Icon } from '../components/Icon';
import { Button, Chip, T } from '../components/ui';
import { C } from '../theme/tokens';
import { IMG, ImgKey } from '../data/images';

type Status = { icon: string; label: string; color: string; iconColor: string };
const OUTBID: Status = { icon: 'clock', label: 'Outbid', color: C.text.live, iconColor: C.icon.live };
const LEADING: Status = { icon: 'check', label: 'Leading', color: C.text.success, iconColor: C.icon.success };
const WON: Status = { icon: 'trophy', label: 'Won', color: C.text.brand, iconColor: C.icon.brand };
const LOST: Status = { icon: 'close', label: 'Lost', color: C.text.secondary, iconColor: C.icon.secondary };
const OFFER: Status = { icon: 'tag', label: 'Offer sent', color: C.text.warning, iconColor: C.text.warning };

type Row = { img: ImgKey; status: Status; title: string; sub: string; foot: string; cta?: { label: string; href: string }; href: string };
const LISTS: Record<string, Row[]> = {
  live: [
    { img: 'watch', status: OUTBID, title: 'Steel automatic, green dial', sub: '₹50,000 top bid · your max ₹49,500', foot: 'Ends in 47m', cta: { label: 'Raise', href: '/listing/watch' }, href: '/listing/watch' },
    { img: 'camera', status: LEADING, title: 'Mirrorless body + 24–70', sub: 'You lead at ₹54,000 · max ₹57,000', foot: 'Ends in 5h 10m', href: '/listing/camera' },
    { img: 'console', status: LEADING, title: 'Console, 2 controllers', sub: 'You lead at ₹31,500 · max ₹33,000', foot: 'Ends tomorrow, 9 PM', href: '/listing/console' },
  ],
  won: [
    { img: 'camera', status: WON, title: 'Mirrorless body + 24–70', sub: 'Won at ₹54,000 · paid with UPI', foot: 'Arriving tomorrow by 7 PM', href: '/won/camera' },
  ],
  lost: [
    { img: 'headphones', status: LOST, title: 'Over-ear ANC headphones', sub: 'Sold for ₹9,400 · your max ₹9,000', foot: 'Ended yesterday', cta: { label: 'Find similar', href: '/search' }, href: '/listing/headphones' },
  ],
  offers: [
    { img: 'phone', status: OFFER, title: 'iPhone 15 Pro, 256 GB', sub: 'You offered ₹58,000 · asking ₹62,000', foot: 'Seller usually replies in 1 hr', href: '/listing/phone' },
  ],
};
const TABS = [
  { key: 'live', label: 'Live · 3' },
  { key: 'won', label: 'Won · 1' },
  { key: 'lost', label: 'Lost' },
  { key: 'offers', label: 'Offers' },
];

export default function Bids() {
  const [tab, setTab] = useState('live');
  return (
    <Screen tab="bids">
      <View style={{ paddingTop: 16, paddingHorizontal: 24, gap: 20 }}>
        <T v="titleXL">Bids</T>
        <View style={{ flexDirection: 'row', gap: 8 }}>
          {TABS.map((t) => <Chip key={t.key} label={t.label} selected={t.key === tab} onPress={() => setTab(t.key)} />)}
        </View>
        {LISTS[tab].map((r) => <BidRow key={r.title + tab} r={r} />)}
        <View style={{ flexDirection: 'row', alignItems: 'center', gap: 10, paddingVertical: 12, paddingHorizontal: 16, borderRadius: 16, backgroundColor: C.bg.secondary }}>
          <Icon name="sparkle" size={18} color={C.icon.brand} />
          <T v="bodySmall" c={C.text.secondary} style={{ flex: 1 }}>
            {tab === 'won' ? 'Payment is held by Vingo until your item is delivered and checked.' : tab === 'offers' ? 'Sellers have 24 hours to accept, counter or decline your offer.' : 'Last-minute bids add 2 minutes to the clock, so nobody can snipe you.'}
          </T>
        </View>
      </View>
    </Screen>
  );
}

function BidRow({ r }: { r: Row }) {
  return (
    <Pressable onPress={() => router.push(r.href as any)} style={{ flexDirection: 'row', alignItems: 'center', gap: 14, paddingTop: 4, paddingBottom: 20, borderBottomWidth: 1, borderBottomColor: C.border.subtle }}>
      <Image source={IMG[r.img]} style={{ width: 88, height: 88, borderRadius: 14 }} />
      <View style={{ flex: 1, gap: 3 }}>
        <View style={{ flexDirection: 'row', alignItems: 'center', gap: 4 }}>
          <Icon name={r.status.icon} size={14} color={r.status.iconColor} />
          <T v="captionStrong" c={r.status.color}>{r.status.label}</T>
        </View>
        <T v="bodyMediumStrong">{r.title}</T>
        <T v="bodySmall" c={C.text.secondary}>{r.sub}</T>
        <T v="caption" c={C.text.secondary}>{r.foot}</T>
        {r.cta ? (
          <View style={{ alignSelf: 'flex-start' }}>
            <Button label={r.cta.label} variant="primary" size="small" onPress={() => router.push(r.cta!.href as any)} />
          </View>
        ) : null}
      </View>
    </Pressable>
  );
}
