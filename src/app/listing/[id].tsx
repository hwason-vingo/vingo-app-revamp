// Bidding page — "Product · auction (full scroll)" (Figma 17:2) + "Bid sheet · set max bid" (17:237).
import React, { useEffect, useRef, useState } from 'react';
import { Animated, Easing, Image, PanResponder, Platform, Pressable, ScrollView, StyleSheet, View, useWindowDimensions } from 'react-native';
import { router, useLocalSearchParams } from 'expo-router';
import { Screen } from '../../components/Screen';
import { Icon } from '../../components/Icon';
import { ActionFooter, Badge, BidStepper, Button, Chip, Listing, ListingCard, SheetHeader, T, TopBar } from '../../components/ui';
import { HighlightRow, RatingTrio, SellerCard, SellerRow } from '../../components/listingParts';
import { HomeIndicator } from '../../components/chrome';
import { C, elevation } from '../../theme/tokens';
import { IMG, ImgKey } from '../../data/images';
import { LISTINGS } from '../../data/listings';

const NATIVE = Platform.OS !== 'web';
const inr = (n: number) => '₹' + n.toLocaleString('en-IN');

// "More like this" cards shown on the watch page (Figma 17:2)
const EXTRA: Record<string, Listing> = {
  diver: { id: 'diver', img: 'watch', title: 'Steel diver, black dial', meta: 'Good · Jayanagar', price: '₹39,000', note: '6 bids', live: 'LIVE · 5h' },
  field: { id: 'watch2', img: 'watch', title: 'Field watch, 38 mm', meta: 'Like new · HSR', price: '₹22,500', note: '★ 4.8' },
};

type Detail = {
  title: string; sub: string; meta: string; rating: string; bids: number; current: number; buyNow: number; ends: string;
  history: [string, string][]; seller: { img: ImgKey; first: string; name: string; sales: number; rating: string; years: number };
  about: string; more: string; deliveryFrom: string; checks: string;
};
const WATCH: Detail = {
  title: 'Steel automatic, green dial', sub: 'Pre-owned watch in Koramangala, Bengaluru', meta: 'Excellent · box and papers · 2021 · 40 mm',
  rating: '4.9', bids: 14, current: 48500, buyNow: 56000, ends: '2h 14m',
  history: [['r***4', '₹48,500 · 2 min ago'], ['s***a', '₹48,000 · 9 min ago'], ['k***1', '₹47,500 · 21 min ago']],
  seller: { img: 'arjun', first: 'Arjun', name: 'Arjun Mehta', sales: 46, rating: '4.9★', years: 2 },
  about: 'Bought in 2021 from an authorised dealer. Serviced in March 2025, keeps about +4 s a day. Small desk-diving marks on the clasp, crystal is perfect. Comes with box, papers and two extra links.',
  more: 'Sapphire crystal, 100 m water resistance, 70-hour power reserve. Original bracelet sized for a 17 cm wrist; the two extra links are included. Happy to show it running on a call before you bid.',
  deliveryFrom: 'Arjun', checks: 'movement, case and papers',
};

function detailFor(id: string): Detail {
  if (id === 'watch') return WATCH;
  const l = LISTINGS[id] ?? EXTRA[id] ?? LISTINGS.watch;
  const [cond, area] = l.meta.split(' · ');
  const price = parseInt(l.price.replace(/[^0-9]/g, ''), 10) || 10000;
  const bids = parseInt(l.note, 10) || 0;
  const sellers: { img: ImgKey; first: string; name: string }[] = [{ img: 'priya', first: 'Priya', name: 'Priya Nair' }, { img: 'kabir', first: 'Kabir', name: 'Kabir Rao' }, { img: 'meera', first: 'Meera', name: 'Meera Iyer' }];
  const s = sellers[id.length % 3];
  return {
    ...WATCH,
    title: l.title, sub: `Pre-owned in ${area ?? 'Bengaluru'}, Bengaluru`, meta: `${cond} · re-verified by Vingo`,
    rating: (l.rating ?? '4.8').slice(0, 3), bids, current: price, buyNow: Math.round((price * 1.15) / 500) * 500, ends: l.live?.replace('LIVE · ', '') ?? '',
    history: bids ? [['a***2', `${inr(price)} · 4 min ago`], ['m***n', `${inr(price - 500)} · 18 min ago`], ['v***7', `${inr(price - 1000)} · 1 hr ago`]] : [],
    seller: { ...s, sales: 12 + id.length * 3, rating: '4.8★', years: 1 + (id.length % 3) },
    about: `${l.title}, ${cond.toLowerCase()} condition. Used carefully and kept in a case; all original accessories are included. Re-verified at the Vingo hub before it ships.`,
    more: 'Pick-up and delivery are handled by Vingo. If it is not as described you get a full refund.',
    deliveryFrom: s.first, checks: 'condition, function and accessories',
  };
}

export default function ListingPage() {
  const { id: rawId } = useLocalSearchParams<{ id?: string }>();
  const id = rawId && (LISTINGS[rawId] || EXTRA[rawId]) ? rawId : 'watch';
  const item = LISTINGS[id] ?? EXTRA[id];
  const d = detailFor(id);
  const auction = !!item.live;
  const [sheet, setSheet] = useState<null | 'bid' | 'buy'>(null);
  const [dark, setDark] = useState(false);
  const [saved, setSaved] = useState(false);
  const [more, setMore] = useState(false);

  return (
    <Screen
      scroll={false}
      padTop={false}
      statusStyle={sheet || !dark ? 'light' : 'dark'}
      footer={
        auction ? (
          <ActionFooter price={inr(d.current)} line1={`Current bid · ${d.bids} bids`} line2={`Ends in ${d.ends}`} live cta="Place bid" onPress={() => setSheet('bid')} />
        ) : (
          <ActionFooter price={inr(d.current)} line1="Buy now · free delivery" line2="Arrives tomorrow" cta="Buy now" onPress={() => setSheet('buy')} />
        )
      }
      overlay={
        <>
          {!sheet ? <TopBar kind="overlay" style={{ position: 'absolute', top: 58, left: 0, right: 0 }} onBack={() => (router.canGoBack() ? router.back() : router.replace('/home'))} onSave={() => setSaved((x) => !x)} /> : null}
          {saved && !sheet ? <View pointerEvents="none" style={{ position: 'absolute', top: 58 + 10 + 9, right: 16 + 9 }}><Icon name="heart-filled" size={18} color={C.icon.live} /></View> : null}
          {sheet ? <BidSheet d={d} img={item.img} auction={sheet === 'bid'} buyPrice={auction ? d.buyNow : d.current} onClose={() => setSheet(null)} /> : null}
        </>
      }
    >
      <ScrollView style={{ flex: 1 }} showsVerticalScrollIndicator={false} scrollEventThrottle={16} onScroll={(e) => setDark(e.nativeEvent.contentOffset.y > 340)}>
        <Gallery img={item.img} />
        <View style={st.sheet}>
          <View style={{ alignSelf: 'stretch', gap: 8 }}>
            <T v="titleXL" style={{ textAlign: 'center' }}>{d.title}</T>
            <T v="bodyMedium" style={{ textAlign: 'center' }}>{d.sub}</T>
            <T v="bodyMedium" c={C.text.secondary} style={{ textAlign: 'center' }}>{d.meta}</T>
          </View>
          <RatingTrio rating={d.rating} count={auction ? String(d.bids) : String(12 + id.length)} countLabel={auction ? 'Bids' : 'Watching'} />

          {/* Live auction card */}
          <View style={st.auction}>
            <View style={{ flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center' }}>
              <View style={{ gap: 2 }}>
                <T v="caption" c={C.text.secondary}>{auction ? 'Current bid' : 'Price'}</T>
                <T v="titleLarge">{inr(d.current)}</T>
              </View>
              {auction ? <Badge kind="live" label={`Ends in ${d.ends}`} /> : <Badge kind="deal" label="Buy now" />}
            </View>
            {d.history.length ? (
              <View style={{ gap: 8 }}>
                {d.history.map(([who, what]) => (
                  <View key={who} style={{ flexDirection: 'row', justifyContent: 'space-between' }}>
                    <T v="bodySmall">{who}</T>
                    <T v="bodySmall" c={C.text.secondary}>{what}</T>
                  </View>
                ))}
              </View>
            ) : null}
            <View style={{ flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center', paddingTop: 12, borderTopWidth: 1, borderTopColor: C.border.subtle }}>
              <T v="bodyMediumStrong">{auction ? `Or buy it now for ${inr(d.buyNow)}` : 'Or make an offer'}</T>
              <Pressable hitSlop={8} onPress={() => (auction ? setSheet('buy') : router.push('/messages'))}>
                <T v="bodyMediumStrong" style={{ textDecorationLine: 'underline' }}>{auction ? 'Buy now' : 'Offer'}</T>
              </Pressable>
            </View>
          </View>

          <View style={st.rule} />
          <View style={{ alignSelf: 'stretch', gap: 24 }}>
            <HighlightRow icon="verified" title="Re-verified by Vingo" body={`Our hub checks ${d.checks} before it ships. Not as described? Full refund.`} />
            <HighlightRow icon="truck" title="Delivered tomorrow by 7 PM" body={`We pick it up from ${d.deliveryFrom} and bring it to your door. Free.`} />
            <HighlightRow icon="returns" title="3-day returns" body="Change your mind after delivery? Send it back within 3 days." />
          </View>
          <View style={st.rule} />
          <SellerRow img={d.seller.img} title={`Sold by ${d.seller.first}`} sub={`Top seller · ${d.seller.sales} sales · replies in 1 hr`} />
          <View style={st.rule} />

          <View style={{ alignSelf: 'stretch', gap: 12 }}>
            <T v="titleMedium">About this item</T>
            <T v="bodyLarge">{d.about}</T>
            {more ? <T v="bodyLarge">{d.more}</T> : null}
            <Button label={more ? 'Show less' : 'Show more'} variant="tertiary" size="medium" onPress={() => setMore((x) => !x)} />
          </View>
          <View style={st.rule} />

          <View style={{ alignSelf: 'stretch', gap: 16 }}>
            <T v="titleMedium">Meet the seller</T>
            <SellerCard img={d.seller.img} name={d.seller.name} role="Top seller" stats={[{ value: String(d.seller.sales), label: 'Sales' }, { value: d.seller.rating, label: 'Rating' }, { value: String(d.seller.years), label: 'Years selling' }]} />
            <View style={{ alignSelf: 'flex-start' }}>
              <Button label={`Message ${d.seller.first}`} variant="secondary" size="medium" onPress={() => router.push('/messages')} />
            </View>
          </View>
          <View style={st.rule} />

          <View style={{ alignSelf: 'stretch', gap: 16 }}>
            <T v="titleMedium">More like this</T>
            <View style={{ flexDirection: 'row', justifyContent: 'space-between' }}>
              {[EXTRA.diver, EXTRA.field].map((l) => <ListingCard key={l.title} item={l} onPress={() => router.push(`/listing/${l.id}`)} />)}
            </View>
          </View>
        </View>
      </ScrollView>
    </Screen>
  );
}

function Gallery({ img }: { img: ImgKey }) {
  const { width } = useWindowDimensions();
  const w = Math.min(width, 430);
  return (
    <View style={{ height: 430 }}>
      <Image source={IMG[img]} style={{ width: w, height: 430 }} resizeMode="cover" />
      <View style={{ position: 'absolute', right: 24, top: 370, height: 24, paddingHorizontal: 10, borderRadius: 8, backgroundColor: 'rgba(0,0,0,0.55)', justifyContent: 'center' }}>
        <T v="captionStrong" c={C.text.onBrand}>1 / 12</T>
      </View>
    </View>
  );
}

// ---------------- Bid sheet ----------------
const STEP = 500;
function BidSheet({ d, img, auction, buyPrice, onClose }: { d: Detail; img: ImgKey; auction: boolean; buyPrice: number; onClose: () => void }) {
  const min = d.current + STEP;
  const [max, setMax] = useState(min + STEP);
  const anim = useRef(new Animated.Value(0)).current;
  useEffect(() => {
    Animated.timing(anim, { toValue: 1, duration: 320, easing: Easing.out(Easing.cubic), useNativeDriver: NATIVE }).start();
  }, []);
  const close = () => Animated.timing(anim, { toValue: 0, duration: 220, easing: Easing.in(Easing.cubic), useNativeDriver: NATIVE }).start(() => onClose());
  const picks = [min, min + STEP, min + 3 * STEP];
  const title = auction ? 'Place a bid' : 'Buy now';
  const price = buyPrice;
  const pay = auction ? max : price;

  return (
    <View style={[StyleSheet.absoluteFill, { zIndex: 60 }]}>
      <Animated.View style={[StyleSheet.absoluteFill, { backgroundColor: C.bg.scrim, opacity: anim }]}>
        <Pressable accessibilityLabel="Close sheet" style={{ flex: 1 }} onPress={close} />
      </Animated.View>
      <Animated.View style={[st.bidSheet, auction && { height: 729 }, elevation.sheet, { transform: [{ translateY: anim.interpolate({ inputRange: [0, 1], outputRange: [729, 0] }) }] }]}>
        <View style={{ height: 72 }}>
          <SheetHeader title={title} onClose={close} />
        </View>
        <View style={{ paddingTop: 8, paddingHorizontal: 24, paddingBottom: 40, gap: 20 }}>
          <View style={{ flexDirection: 'row', alignItems: 'center', gap: 14 }}>
            <Image source={IMG[img]} style={{ width: 56, height: 56, borderRadius: 12 }} />
            <View style={{ gap: 2, flex: 1 }}>
              <T v="bodyMediumStrong" numberOfLines={1}>{d.title}</T>
              <T v="bodySmall" c={C.text.secondary}>{auction ? `Current bid ${inr(d.current)} · ${d.bids} bids` : `Buy now ${inr(price)} · free delivery`}</T>
              <T v="captionStrong" c={auction ? C.text.live : C.text.success}>{auction ? `Ends in ${d.ends}` : 'Arrives tomorrow by 7 PM'}</T>
            </View>
          </View>
          <View style={{ height: 1, backgroundColor: C.border.subtle }} />
          {auction ? (
            <>
              <BidStepper value={inr(max)} canMinus={max > min} onMinus={() => setMax((v) => Math.max(min, v - STEP))} onPlus={() => setMax((v) => v + STEP)} />
              <View style={{ flexDirection: 'row', justifyContent: 'center', gap: 8 }}>
                {picks.map((p) => <Chip key={p} label={inr(p)} selected={p === max} onPress={() => setMax(p)} />)}
              </View>
              <View style={{ flexDirection: 'row', gap: 12, paddingVertical: 14, paddingHorizontal: 16, borderRadius: 16, backgroundColor: C.bg.brandSubtle }}>
                <Icon name="sparkle" size={20} color={C.icon.brand} />
                <T v="bodySmall" style={{ flex: 1 }}>Vingo bids for you, ₹500 at a time, up to {inr(max)}. If nobody bids higher you could win at {inr(min)}.</T>
              </View>
            </>
          ) : null}
          <View style={{ gap: 8 }}>
            <Row l={auction ? 'Item, if you win' : 'Item'} r={auction ? `up to ${inr(max)}` : inr(price)} />
            <Row l="Vingo verification" r="Free" />
            <Row l="Delivery tomorrow" r="Free" />
            <Row l={auction ? 'You pay at most' : 'You pay'} r={inr(pay)} strong />
          </View>
          <SlideToConfirm label={auction ? 'Slide to place bid' : 'Slide to buy now'} onDone={() => router.replace('/bids')} />
          <T v="caption" c={C.text.secondary} style={{ textAlign: 'center' }}>
            {auction ? 'Bids are binding. You can raise your max any time before the auction ends.' : 'Paid securely with UPI and held by Vingo until delivery.'}
          </T>
        </View>
        <HomeIndicator />
      </Animated.View>
    </View>
  );
}
function Row({ l, r, strong }: { l: string; r: string; strong?: boolean }) {
  return (
    <View style={{ flexDirection: 'row', justifyContent: 'space-between' }}>
      <T v={strong ? 'bodyMediumStrong' : 'bodyMedium'} c={strong ? C.text.primary : C.text.secondary}>{l}</T>
      <T v={strong ? 'bodyMediumStrong' : 'bodyMedium'}>{r}</T>
    </View>
  );
}

// "Slide to confirm" — drag the knob to the end (or tap the track) to confirm.
const TRACK = 354;
const KNOB = 52;
function SlideToConfirm({ label, onDone }: { label: string; onDone: () => void }) {
  const x = useRef(new Animated.Value(0)).current;
  const end = TRACK - KNOB - 8;
  const done = useRef(false);
  const finish = () => {
    if (done.current) return;
    done.current = true;
    Animated.timing(x, { toValue: end, duration: 180, useNativeDriver: false }).start(() => setTimeout(onDone, 120));
  };
  const pan = useRef(
    PanResponder.create({
      onStartShouldSetPanResponder: () => true,
      onMoveShouldSetPanResponder: () => true,
      onPanResponderMove: (_, g) => x.setValue(Math.max(0, Math.min(end, g.dx))),
      onPanResponderRelease: (_, g) => {
        if (g.dx > end * 0.7 || Math.abs(g.dx) < 4) finish();
        else Animated.spring(x, { toValue: 0, useNativeDriver: false }).start();
      },
    }),
  ).current;
  const labelOpacity = x.interpolate({ inputRange: [0, end * 0.6], outputRange: [1, 0], extrapolate: 'clamp' });
  return (
    <Pressable accessibilityRole="button" accessibilityLabel={label} onPress={finish} style={{ height: 60, borderRadius: 999, backgroundColor: C.bg.brand, overflow: 'hidden' }}>
      <Animated.Text style={[{ position: 'absolute', left: 0, right: 0, paddingLeft: 37, textAlign: 'center', top: 20, fontFamily: 'PlusJakartaSans_600SemiBold', fontSize: 16, lineHeight: 20, color: C.text.onBrand }, { opacity: labelOpacity }]}>{label}</Animated.Text>
      <Animated.View {...pan.panHandlers} style={{ position: 'absolute', left: 4, top: 4, width: KNOB, height: KNOB, borderRadius: 26, backgroundColor: C.bg.primary, alignItems: 'center', justifyContent: 'center', transform: [{ translateX: x }] }}>
        <Icon name="arrow-right" size={22} color={C.icon.brand} />
      </Animated.View>
    </Pressable>
  );
}

const st = StyleSheet.create({
  sheet: { marginTop: -30, paddingTop: 32, paddingHorizontal: 24, paddingBottom: 38, gap: 24, alignItems: 'center', backgroundColor: C.bg.primary, borderTopLeftRadius: 28, borderTopRightRadius: 28 },
  auction: { alignSelf: 'stretch', paddingVertical: 18, paddingHorizontal: 20, gap: 14, borderRadius: 20, borderWidth: 1, borderColor: C.border.default },
  rule: { alignSelf: 'stretch', height: 1, backgroundColor: C.border.subtle },
  bidSheet: { position: 'absolute', left: 0, right: 0, bottom: 0, backgroundColor: C.bg.primary, borderTopLeftRadius: 32, borderTopRightRadius: 32 },
});
