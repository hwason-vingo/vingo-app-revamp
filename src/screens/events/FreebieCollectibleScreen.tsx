// Figma: Freebie · Collectible (229:719) · collection (229:1118) · product (233:1035).
import React, { useEffect, useMemo, useRef, useState } from 'react';
import { Animated, Easing, Image, PanResponder, Platform, Pressable, StyleSheet, View } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { Button, Text } from '../../components';
import { Icon } from '../../icons/Icon';
import { avatars, photos } from '../../assets/images';
import { shadow, useTheme } from '../../theme';
import { useChrome } from '../../app/chrome';
import { EventsHeader } from './EventsHeader';
import { CollectibleCard, FollowPill, Glass, ON_PHOTO, SCRIM_BOTTOM, SCRIM_TOP, SellerRow } from './CollectibleCard';
import { DROPS, INCOMING, INITIAL_BIDS, formatClock, formatRupees, type Bid } from './data';

const ND = Platform.OS !== 'web';
const SCREEN_W = 402;
const CARD_W = 330;
const CARD_H = 450;
const GAP = 14;
const STEP = CARD_W + GAP;
const SIDE = 36;
const MINI_W = 171;
const MINI_H = 240;
/** Header (below status bar) + toolbar, from Figma: 50 + 76 + 96 + 10 + 28 + 12. */
const ABOVE_CARD = 272;
const HERO_H = 404;

export function FreebieCollectibleScreen() {
  const { colors } = useTheme();
  const chrome = useChrome();
  const cardTop = chrome.top + ABOVE_CARD;

  // ---------- live drop state (countdown + incoming bids) ----------
  const [secondsLeft, setSecondsLeft] = useState(DROPS[0].secondsLeft);
  const [price, setPrice] = useState(DROPS[0].price);
  const [bids, setBids] = useState<Bid[]>(INITIAL_BIDS);
  const bidCount = 14 + (price - DROPS[0].price) / 5;
  const pricePop = useRef(new Animated.Value(1)).current;
  useEffect(() => {
    const clock = setInterval(() => setSecondsLeft((s) => Math.max(0, s - 1)), 1000);
    let n = 0;
    const bidder = setInterval(() => {
      const who = INCOMING[n++ % INCOMING.length];
      setPrice((p) => {
        const next = p + 5;
        setBids((b) => [{ avatar: who.avatar, name: who.name, time: 'just now', amount: next }, ...b].slice(0, 4));
        return next;
      });
      pricePop.setValue(1);
      Animated.sequence([
        Animated.timing(pricePop, { toValue: 1.18, duration: 140, easing: Easing.out(Easing.quad), useNativeDriver: ND }),
        Animated.spring(pricePop, { toValue: 1, friction: 4, tension: 160, useNativeDriver: ND }),
      ]).start();
    }, 6000);
    return () => { clearInterval(clock); clearInterval(bidder); };
  }, [pricePop]);

  // ---------- soft sheen across the photo ----------
  const sheen = useRef(new Animated.Value(0)).current;
  useEffect(() => {
    const loop = Animated.loop(Animated.sequence([
      Animated.timing(sheen, { toValue: 1, duration: 1600, easing: Easing.inOut(Easing.cubic), useNativeDriver: ND }),
      Animated.delay(1600),
      Animated.timing(sheen, { toValue: 0, duration: 0, useNativeDriver: ND }),
    ]));
    loop.start();
    return () => loop.stop();
  }, [sheen]);

  // ---------- carousel (drag with 3D tilt) ----------
  const [index, setIndex] = useState(0);
  const indexRef = useRef(0);
  const pos = useRef(new Animated.Value(0)).current;
  const start = useRef(0);
  const dragEndedAt = useRef(0);
  const goTo = (i: number) => {
    const next = Math.max(0, Math.min(DROPS.length - 1, i));
    indexRef.current = next;
    setIndex(next);
    Animated.spring(pos, { toValue: -next * STEP, friction: 8, tension: 60, useNativeDriver: ND }).start();
  };
  const pan = useMemo(() => PanResponder.create({
    onMoveShouldSetPanResponder: (_, g) => Math.abs(g.dx) > 8 && Math.abs(g.dx) > Math.abs(g.dy) * 1.2,
    onPanResponderGrant: () => { pos.stopAnimation((v) => { start.current = v; }); },
    onPanResponderMove: (_, g) => { pos.setValue(start.current + g.dx); },
    onPanResponderRelease: (_, g) => {
      dragEndedAt.current = Date.now();
      const dir = g.dx < -STEP / 4 || g.vx < -0.4 ? 1 : g.dx > STEP / 4 || g.vx > 0.4 ? -1 : 0;
      goTo(indexRef.current + dir);
    },
    onPanResponderTerminate: () => { dragEndedAt.current = Date.now(); goTo(indexRef.current); },
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }), [pos]);

  // ---------- card ⇄ collection grid ----------
  const [mode, setMode] = useState<'card' | 'grid'>('card');
  const gridT = useRef(new Animated.Value(0)).current;
  const switchedAt = useRef(0);
  const setView = (m: 'card' | 'grid', focus?: number) => {
    switchedAt.current = Date.now();
    if (focus != null) { indexRef.current = focus; setIndex(focus); pos.setValue(-focus * STEP); }
    setMode(m);
    Animated.timing(gridT, { toValue: m === 'grid' ? 1 : 0, duration: 520, easing: Easing.bezier(0.2, 0.8, 0.2, 1), useNativeDriver: ND }).start();
  };
  const cardViewOpacity = gridT.interpolate({ inputRange: [0, 0.5], outputRange: [1, 0], extrapolate: 'clamp' });
  const cardViewScale = gridT.interpolate({ inputRange: [0, 1], outputRange: [1, 0.55] });

  // ---------- tap card → expands into the product page ----------
  const [open, setOpen] = useState<number | null>(null);
  const expand = useRef(new Animated.Value(0)).current; // layout-driven, JS animated
  const openProduct = (i: number) => {
    if (Date.now() - switchedAt.current < 450 || Date.now() - dragEndedAt.current < 400) return;
    setOpen(i);
    expand.setValue(0);
    Animated.spring(expand, { toValue: 1, friction: 9, tension: 48, useNativeDriver: false }).start();
  };
  const closeProduct = () => {
    Animated.spring(expand, { toValue: 0, friction: 10, tension: 60, useNativeDriver: false, restDisplacementThreshold: 0.01 }).start(() => setOpen(null));
  };
  const L = (a: number, b: number) => expand.interpolate({ inputRange: [0, 1], outputRange: [a, b] });
  const fadeIn = (a: number, b: number) => expand.interpolate({ inputRange: [a, b], outputRange: [0, 1], extrapolate: 'clamp' });
  const heroW = L(CARD_W, SCREEN_W);
  const heroH = L(CARD_H, HERO_H);
  const openDrop = open != null ? DROPS[open] : null;
  const openLive = openDrop?.live ?? false;

  return (
    <View style={[styles.fill, { backgroundColor: colors.bgPrimary }]}>
      <EventsHeader />

      {/* toolbar: label + card/grid switch */}
      <View style={styles.toolbar}>
        <Text variant="captionStrong" color="textSecondary" style={{ letterSpacing: 1, textTransform: 'uppercase' }}>Today’s drops · {DROPS.length}</Text>
        <View style={[styles.switch, { backgroundColor: colors.bgSecondary }]}>
          {(['card', 'grid'] as const).map((m) => (
            <Pressable key={m} testID={`view-${m}`} onPress={() => setView(m)} style={[styles.switchBtn, mode === m && [{ backgroundColor: colors.bgPrimary }, shadow('card')]]}>
              <Icon name={m === 'card' ? 'listings' : 'grid'} size={14} color={mode === m ? colors.iconPrimary : colors.iconTertiary} />
            </Pressable>
          ))}
        </View>
      </View>

      <View style={{ height: Math.max(CARD_H + 20, 2 * MINI_H + 12) }}>
        {/* card view */}
        <Animated.View
          {...pan.panHandlers}
          pointerEvents={mode === 'card' ? 'auto' : 'none'}
          style={[StyleSheet.absoluteFill, { opacity: cardViewOpacity, transform: [{ scale: cardViewScale }] }]}
        >
          {DROPS.map((d, i) => {
            const offset = Animated.add(pos, i * STEP);
            const scale = offset.interpolate({ inputRange: [-STEP, 0, STEP], outputRange: [0.93, 1, 0.93], extrapolate: 'clamp' });
            const rotateY = offset.interpolate({ inputRange: [-STEP, 0, STEP], outputRange: ['14deg', '0deg', '-14deg'], extrapolate: 'clamp' });
            const ty = offset.interpolate({ inputRange: [-STEP, 0, STEP], outputRange: [16, 0, 16], extrapolate: 'clamp' });
            const op = offset.interpolate({ inputRange: [-STEP, 0, STEP], outputRange: [0.75, 1, 0.75], extrapolate: 'clamp' });
            return (
              <Animated.View
                key={d.id}
                testID={`card-${i}`}
                style={[styles.cardSlot, shadow('floating'), { left: SIDE, zIndex: i === index ? 2 : 1, opacity: open === i ? 0 : op, transform: [{ translateX: offset }, { translateY: ty }, { perspective: 1000 }, { rotateY }, { scale }] }]}
              >
                <CollectibleCard
                  drop={d} width={CARD_W} height={CARD_H}
                  price={d.live ? price : d.price} bids={d.live ? bidCount : d.bids} secondsLeft={secondsLeft}
                  sheen={sheen} pricePop={d.live ? pricePop : undefined}
                  onPress={() => { if (Date.now() - dragEndedAt.current < 400) return; if (i === index) openProduct(i); else goTo(i); }}
                />
              </Animated.View>
            );
          })}
        </Animated.View>

        {/* collection grid */}
        <View pointerEvents={mode === 'grid' ? 'auto' : 'none'} style={StyleSheet.absoluteFill}>
          {DROPS.map((d, i) => {
            const a = 0.15 + i * 0.12;
            const op = gridT.interpolate({ inputRange: [a, a + 0.45], outputRange: [0, 1], extrapolate: 'clamp' });
            const sc = gridT.interpolate({ inputRange: [a, a + 0.45], outputRange: [0.82, 1], extrapolate: 'clamp' });
            const ty = gridT.interpolate({ inputRange: [a, a + 0.45], outputRange: [28, 0], extrapolate: 'clamp' });
            return (
              <Animated.View key={d.id} style={[styles.mini, shadow('card'), { left: 24 + (i % 2) * (MINI_W + 12), top: Math.floor(i / 2) * (MINI_H + 12), opacity: op, transform: [{ translateY: ty }, { scale: sc }] }]}>
                <CollectibleCard
                  mini drop={d} width={MINI_W} height={MINI_H}
                  price={d.live ? price : d.price} bids={d.bids} secondsLeft={secondsLeft} sheen={sheen}
                  onPress={() => setView('card', i)}
                />
              </Animated.View>
            );
          })}
        </View>
      </View>

      {/* ---------- product page: the tapped card expands into it ---------- */}
      {openDrop && (
        <View style={StyleSheet.absoluteFill} testID="product-page">
          <Animated.View style={[StyleSheet.absoluteFill, { backgroundColor: colors.bgPrimary, opacity: fadeIn(0, 0.35) }]} />

          <Animated.View
            style={[styles.hero, {
              left: L(SIDE, 0), top: L(cardTop, 0), width: heroW, height: heroH,
              borderTopLeftRadius: L(26, 0), borderTopRightRadius: L(26, 0), borderBottomLeftRadius: L(26, 28), borderBottomRightRadius: L(26, 28),
              backgroundColor: colors.bgSecondary,
            }]}
          >
            <Animated.Image source={photos[openDrop.photo]} resizeMode="cover" style={{ position: 'absolute', left: 0, top: 0, width: heroW, height: heroH }} />
            <LinearGradient colors={SCRIM_TOP} style={[styles.scrim, { top: 0, height: 240 }]} />
            <LinearGradient colors={SCRIM_BOTTOM} style={[styles.scrim, { bottom: 0, height: 190 }]} />

            <Animated.View style={[styles.heroSeller, { top: L(14, chrome.top + 8), left: L(14, 16), right: L(14, 16) }]}>
              <View style={styles.row10}>
                <Animated.View style={{ width: L(0, 36), opacity: fadeIn(0.5, 1), overflow: 'hidden' }}>
                  <Pressable testID="product-back" onPress={closeProduct}>
                    <Glass icon="arrow-left" size={36} />
                  </Pressable>
                </Animated.View>
                <SellerRow drop={openDrop} />
              </View>
              <FollowPill />
            </Animated.View>

            <Animated.View style={[styles.heroTitle, { top: L(76, chrome.top + 70) }]}>
              <Text variant="titleXL" style={{ color: ON_PHOTO, textAlign: 'center' }}>{openDrop.title}</Text>
              <Text variant="captionStrong" style={{ color: ON_PHOTO, opacity: 0.85 }}>
                {openLive ? `Ends in ${formatClock(secondsLeft)}` : `Starts ${openDrop.startsAt}`}
              </Text>
            </Animated.View>

            <View style={styles.heroBottom}>
              <Text variant="captionRegular" style={{ color: ON_PHOTO, opacity: 0.8 }}>{openLive ? `Current bid · ${bidCount} bids` : 'Starting bid'}</Text>
              <Animated.View style={{ transform: [{ scale: pricePop }] }}>
                <Text variant="titleLarge" style={{ color: ON_PHOTO }}>{formatRupees(openLive ? price : openDrop.price)}</Text>
              </Animated.View>
              <Animated.View style={[styles.controls, { opacity: expand.interpolate({ inputRange: [0, 0.35], outputRange: [1, 0], extrapolate: 'clamp' }), height: L(60, 0), marginTop: L(14, 0) }]}>
                <Glass icon="heart" size={40} />
                <View style={[styles.bidBtn, { backgroundColor: colors.bgPrimary }]}><Icon name="gavel" size={24} color={colors.iconPrimary} /></View>
                <Glass icon="share" size={40} />
              </Animated.View>
            </View>
          </Animated.View>

          <Animated.View style={[styles.details, { top: HERO_H + 18, opacity: fadeIn(0.45, 1), transform: [{ translateY: L(70, 0) }] }]}>
            <View style={{ gap: 2 }}>
              <Text variant="titleSmall">{openDrop.fullTitle}</Text>
              <Text variant="bodySmall" color="textSecondary">{openDrop.condition} · new {openDrop.retail}</Text>
            </View>
            <View style={styles.metaRow}>
              <View style={styles.row4}><Icon name="clock" size={14} color={colors.iconLive} /><Text variant="captionStrong" color="textLive">{openLive ? `${formatClock(secondsLeft)} left` : `Starts ${openDrop.startsAt}`}</Text></View>
              <View style={styles.row4}><Icon name="gavel" size={14} color={colors.iconSecondary} /><Text variant="captionStrong" color="textSecondary">{openLive ? bidCount : 0} bids</Text></View>
              <View style={styles.row4}><Icon name="eye" size={14} color={colors.iconSecondary} /><Text variant="captionStrong" color="textSecondary">{openDrop.watching} watching</Text></View>
            </View>
            <View style={styles.bidsHead}>
              <Text variant="headingCard">Bids</Text>
              <Text variant="captionRegular" color="textTertiary">Started at ₹1</Text>
            </View>
            {(openLive ? bids.slice(0, 3) : []).map((b, i) => (
              <View key={`${b.name}-${b.amount}`} style={styles.bidRow}>
                <Image source={avatars[b.avatar]} style={styles.bidAvatar} />
                <View style={{ flex: 1 }}>
                  <Text variant="bodySmallStrong">{b.name}</Text>
                  <Text variant="captionRegular" color="textTertiary">{b.time}</Text>
                </View>
                {i === 0 && <View style={[styles.leading, { backgroundColor: colors.bgLiveSubtle }]}><Text variant="captionStrong" color="textLive">Leading</Text></View>}
                <Text variant="priceMedium">{formatRupees(b.amount)}</Text>
              </View>
            ))}
            {!openLive && <Text variant="bodySmall" color="textSecondary">Bidding opens at {openDrop.startsAt}. Be the first in at ₹1.</Text>}
          </Animated.View>

          <Animated.View style={[styles.bar, { bottom: chrome.tabBar, backgroundColor: colors.bgPrimary, borderTopColor: colors.borderSubtle, opacity: fadeIn(0.5, 1), transform: [{ translateY: L(30, 0) }] }]}>
            <View>
              <Text variant="captionRegular" color="textSecondary">{openLive ? 'Current bid' : 'Starting bid'}</Text>
              <Animated.View style={{ transform: [{ scale: pricePop }] }}>
                <Text variant="priceLarge">{formatRupees(openLive ? price : openDrop.price)}</Text>
              </Animated.View>
            </View>
            <Button label={openLive ? `Bid ${formatRupees(price + 5)}` : 'Remind me'} variant="Dark" size="Medium" style={{ width: 180 }} />
          </Animated.View>
        </View>
      )}
    </View>
  );
}

const styles = StyleSheet.create({
  fill: { flex: 1 },
  toolbar: { marginTop: 10, marginBottom: 12, marginHorizontal: 24, height: 28, flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
  switch: { flexDirection: 'row', gap: 2, padding: 2, borderRadius: 999 },
  switchBtn: { width: 30, height: 24, borderRadius: 999, alignItems: 'center', justifyContent: 'center' },
  cardSlot: { position: 'absolute', top: 0, width: CARD_W, height: CARD_H, borderRadius: 26 },
  mini: { position: 'absolute', width: MINI_W, height: MINI_H, borderRadius: 18 },
  hero: { position: 'absolute', overflow: 'hidden' },
  scrim: { position: 'absolute', left: 0, right: 0 },
  heroSeller: { position: 'absolute', flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
  heroTitle: { position: 'absolute', left: 20, right: 20, alignItems: 'center', gap: 6 },
  heroBottom: { position: 'absolute', left: 14, right: 14, bottom: 18, alignItems: 'center' },
  row10: { flexDirection: 'row', alignItems: 'center', gap: 10 },
  row4: { flexDirection: 'row', alignItems: 'center', gap: 4 },
  controls: { flexDirection: 'row', alignItems: 'center', gap: 28, overflow: 'hidden' },
  bidBtn: { width: 60, height: 60, borderRadius: 30, alignItems: 'center', justifyContent: 'center' },
  details: { position: 'absolute', left: 24, right: 24, gap: 16 },
  metaRow: { flexDirection: 'row', gap: 14 },
  bidsHead: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'baseline' },
  bidRow: { flexDirection: 'row', alignItems: 'center', gap: 10 },
  bidAvatar: { width: 32, height: 32, borderRadius: 16 },
  leading: { paddingHorizontal: 8, paddingVertical: 3, borderRadius: 999 },
  bar: { position: 'absolute', left: 0, right: 0, height: 64, paddingHorizontal: 24, borderTopWidth: 1, flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
});
