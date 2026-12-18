import React from 'react';
import { Image, type ImageSourcePropType, Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { BlurView } from 'expo-blur';
import { homeImages } from './assets';
import { HomeIcon, Section, SectionHeader } from './primitives';
import { F, H, t } from './tokens';

const P = homeImages.photo;
const C3 = homeImages.category3d;

type Condition = 'Like new' | 'Good' | 'Fair';

/* ───────────────────────── Picked for you (930:984) ───────────────────────── */

// Figma Home/Product card (930:983). No rating or distance — we don't have that data.
// Footer = Save amount + % off pill; condition is a glass chip on the photo.
const PICKED: { title: string; price: string; was: string; save: string; off: string; condition: Condition; image: ImageSourcePropType }[] = [
  { title: 'Avant 906i speakers', price: '₹22,000', was: '₹29,500', save: '₹7,500', off: '25% off', condition: 'Like new', image: P.speakers },
  { title: 'Apple Watch Series 9', price: '₹30,000', was: '₹51,900', save: '₹21,900', off: '42% off', condition: 'Like new', image: P.appleWatch },
  { title: 'Galaxy Watch 6 Classic', price: '₹7,500', was: '₹20,300', save: '₹12,800', off: '63% off', condition: 'Good', image: P.galaxyWatch },
  { title: 'Casio Edifice chrono', price: '₹4,199', was: '₹8,100', save: '₹3,901', off: '48% off', condition: 'Fair', image: P.casio },
];

function ProductCard({ item }: { item: (typeof PICKED)[number] }) {
  const c = H.card;
  return (
    // Figma card is 177 wide (2-up on 402); flex so it adapts to any phone width.
    <Pressable style={{ flex: 1, gap: c.gap }}>
      <View style={styles.cardPhoto}>
        <Image source={item.image} style={styles.fillImage} resizeMode="cover" />
        <BlurView intensity={20} tint="light" style={styles.wishlist}>
          <HomeIcon name="heart" size={18} />
        </BlurView>
        <View style={{ position: 'absolute', left: 10, bottom: 10 }}>
          <ConditionChip condition={item.condition} />
        </View>
      </View>
      <View style={{ gap: c.textGap }}>
        <Text numberOfLines={1} style={t(F.pjs.semibold, 14, c.title, { lineHeight: 18 })}>{item.title}</Text>
        <View style={{ flexDirection: 'row', alignItems: 'baseline', gap: c.rowGap }}>
          <Text style={t(F.pjs.extrabold, 17, c.price)}>{item.price}</Text>
          <Text style={[t(F.pjs.medium, 12, c.was), { textDecorationLine: 'line-through' }]}>{item.was}</Text>
        </View>
        <View style={{ flexDirection: 'row', alignItems: 'center', gap: 8 }}>
          <Text style={t(F.pjs.bold, 12, c.saveFg)}>{`Save ${item.save}`}</Text>
          <View style={styles.save}>
            <Text style={t(F.pjs.bold, 10, c.saveFg)}>{item.off}</Text>
          </View>
        </View>
      </View>
    </Pressable>
  );
}

export function PickedForYou() {
  const rows = [PICKED.slice(0, 2), PICKED.slice(2, 4)];
  return (
    <Section gap={H.section.gap}>
      <SectionHeader title="Picked for you" subtitle="Because you looked at speakers & watches" />
      <View style={{ paddingHorizontal: H.section.paddingX, gap: H.card.grid.rowGap }}>
        {rows.map((r, i) => (
          <View key={i} style={{ flexDirection: 'row', gap: H.card.grid.columnGap }}>
            {r.map((item) => <ProductCard key={item.title} item={item} />)}
          </View>
        ))}
      </View>
    </Section>
  );
}

/* ───────────────────────── Browse categories (932:1032) ───────────────────────── */

const CATEGORIES = [
  ['Phones', C3.phones], ['Watches', C3.watches], ['Gaming', C3.gaming], ['Audio', C3.audio],
  ['Cameras', C3.cameras], ['Laptops', C3.laptops], ['Sneakers', C3.sneakers], ['Music', C3.music],
] as const;

const COLLECTIONS = [
  { title: 'Retro gaming', more: '+14 more' },
  { title: 'Desk setup', more: '+9 more' },
  { title: 'Film cameras', more: '+6 more' },
  { title: 'Watch rotation', more: '+21 more' },
];

export function BrowseCategories() {
  const k = H.category;
  const col = H.collection;
  return (
    <Section gap={H.section.gap}>
      <SectionHeader title="Browse categories" />
      <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={{ paddingHorizontal: H.section.paddingX, gap: k.rowGap }}>
        {CATEGORIES.map(([label, img]) => (
          <Pressable key={label} style={{ width: k.itemWidth, alignItems: 'center', gap: k.gap }}>
            <View style={[styles.catCircle, { backgroundColor: k.tint[label] }]}>
              <Image source={img} style={{ width: k.image, height: k.image }} resizeMode="contain" />
            </View>
            <Text style={t(F.pjs.semibold, 12, k.label)}>{label}</Text>
          </Pressable>
        ))}
      </ScrollView>
      <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={{ paddingHorizontal: H.section.paddingX, gap: col.rowGap }}>
        {COLLECTIONS.map((c) => (
          <Pressable key={c.title} style={styles.collection}>
            <View style={{ flexDirection: 'row', gap: col.thumbGap }}>
              <Image source={P.collectionThumb} style={styles.collectionThumb} />
              <Image source={P.casio} style={styles.collectionThumb} />
            </View>
            <Text style={t(F.manrope.medium, 12, col.more, { lineHeight: 17 })}>{c.more}</Text>
            <Text style={t(F.manrope.bold, 12, col.title, { lineHeight: 17, textAlign: 'center' })}>{c.title}</Text>
          </Pressable>
        ))}
      </ScrollView>
    </Section>
  );
}

/* ───────────────────────── Recently viewed (981:2050) ───────────────────────── */

const RECENT: { name: string; price: string; discount: string; save: string; condition: Condition; image: ImageSourcePropType }[] = [
  { name: 'Apple Watch Series 9', price: '₹30,000', discount: '42% off', save: '₹21,900', condition: 'Like new', image: P.appleWatch },
  { name: 'Avant 906i speakers', price: '₹22,000', discount: '25% off', save: '₹7,500', condition: 'Like new', image: P.speakers },
  { name: 'Nintendo Switch with dock', price: '₹24,000', discount: '14% off', save: '₹3,900', condition: 'Good', image: P.switch },
  { name: 'Casio Edifice chrono', price: '₹4,199', discount: '48% off', save: '₹3,800', condition: 'Fair', image: P.casio },
];

/** Condition chip on photos — glass: ink 32% + background blur + white rim, white label, condition-coloured dot. */
function ConditionChip({ condition }: { condition: Condition }) {
  const c = H.condition;
  return (
    <BlurView intensity={18} tint="dark" style={styles.chip}>
      <View style={{ width: c.dot, height: c.dot, borderRadius: 999, backgroundColor: c[condition].dot }} />
      <Text style={t(F.pjs.bold, 10, c.fg)}>{condition}</Text>
    </BlurView>
  );
}

export function RecentlyViewed({ layout = 'cards' }: { layout?: 'cards' | 'compact' }) {
  const r = H.recent;
  return (
    <Section>
      <SectionHeader title="Recently viewed" action="link" />
      <ScrollView
        horizontal
        showsHorizontalScrollIndicator={false}
        contentContainerStyle={{ paddingHorizontal: H.section.paddingX, gap: layout === 'cards' ? r.railGap : r.compact.railGap }}
      >
        {layout === 'cards'
          ? RECENT.map((it) => (
              <Pressable key={it.name} style={{ width: r.card.width, gap: r.card.gap }}>
                <View style={styles.recentPhoto}>
                  <Image source={it.image} style={styles.fillImage} resizeMode="cover" />
                  <ConditionChip condition={it.condition} />
                </View>
                <Text numberOfLines={1} style={t(F.pjs.semibold, 12, r.name)}>{it.name}</Text>
                <View style={{ flexDirection: 'row', alignItems: 'baseline', gap: r.card.priceGap }}>
                  <Text style={t(F.pjs.extrabold, 14, r.price)}>{it.price}</Text>
                  <Text style={t(F.pjs.bold, 11, r.discount)}>{it.discount}</Text>
                </View>
              </Pressable>
            ))
          : RECENT.map((it) => (
              <Pressable key={it.name} style={styles.compact}>
                <Image source={it.image} style={styles.compactPhoto} />
                <View style={{ gap: r.compact.textGap }}>
                  <Text numberOfLines={1} style={[t(F.pjs.bold, 12, r.name), { width: r.compact.textWidth }]}>{it.name}</Text>
                  <Text style={t(F.pjs.semibold, 11, H.condition[it.condition].text)}>{`${it.condition} · Save ${it.save}`}</Text>
                </View>
              </Pressable>
            ))}
      </ScrollView>
    </Section>
  );
}

/* ───────────────────────── Sell banner (993:2339) ───────────────────────── */

export function SellBanner() {
  const s = H.sellBanner;
  return (
    <View style={{ paddingHorizontal: s.marginX }}>
      <LinearGradient colors={[s.start, s.end]} start={{ x: 0, y: 0 }} end={{ x: 1, y: 0 }} style={styles.sellBanner}>
        <View style={styles.sellText}>
          <View style={{ gap: s.titleGap }}>
            <Text numberOfLines={1} style={t(F.pjs.extrabold, 18, s.title, { letterSpacing: -0.18 })}>Got gadgets lying around?</Text>
            <Text style={t(F.pjs.medium, 13, s.subtitle)}>Instant price. Free pickup.</Text>
          </View>
          <Pressable accessibilityRole="button" style={styles.pillButton}>
            <Text style={t(F.pjs.bold, 13, s.button.fg)}>Get a price</Text>
          </Pressable>
        </View>
        <Image source={C3.cameras} style={{ width: s.image, height: s.image }} resizeMode="contain" />
      </LinearGradient>
    </View>
  );
}

/* ───────────────────────── Collector boxes (984:2044) ───────────────────────── */

const COLLECTOR = [
  { image: P.appleWatch, tint: 'blue', initial: 'A' },
  { image: P.ps5, tint: 'green', initial: 'R' },
  { image: P.car, tint: 'pink', initial: 'M' },
  { image: P.speakers, tint: 'yellow', initial: 'K' },
] as const;

export function CollectorBoxes() {
  const c = H.collector;
  return (
    <View style={{ paddingHorizontal: c.marginX }}>
      <View style={styles.collectorCard}>
        <View style={{ flexDirection: 'row', justifyContent: 'space-between' }}>
          {COLLECTOR.map((it) => (
            <Pressable key={it.initial} style={{ alignItems: 'center' }}>
              <View style={styles.tileShadow}>
                <LinearGradient colors={c.tints[it.tint]} style={styles.tile}>
                  <Image source={it.image} style={styles.tilePhoto} />
                  <View pointerEvents="none" style={styles.tileHighlight} />
                </LinearGradient>
              </View>
              <View style={styles.avatar}>
                <Text style={t(F.onest.semibold, 11, c.avatar.fg, { lineHeight: 13 })}>{it.initial}</Text>
              </View>
            </Pressable>
          ))}
        </View>
        <View style={{ flexDirection: 'row', alignItems: 'center', gap: c.footerGap }}>
          <View style={{ flex: 1 }}>
            <Text style={t(F.manrope.bold, 13, c.title, { lineHeight: 18 })}>Collector boxes</Text>
            <Text style={t(F.manrope.medium, 12, c.subtitle, { lineHeight: 17 })}>From 4 sellers you follow</Text>
          </View>
          <Pressable accessibilityLabel="More options" style={styles.more}>
            <Text style={t(F.manrope.bold, 12, c.more.fg, { lineHeight: 17 })}>•••</Text>
          </Pressable>
          <Pressable style={styles.seeAll}>
            <Text style={t(F.manrope.bold, 12, c.seeAll.fg, { lineHeight: 17 })}>See all</Text>
          </Pressable>
        </View>
      </View>
    </View>
  );
}

/* ───────────────────────── Sold near you (983:2005) ───────────────────────── */

const SOLD = [
  { name: 'Speakers', price: '₹8,400', image: P.speakers },
  { name: 'PS4 Slim', price: '₹14,500', image: P.ps4 },
  { name: 'Watch S9', price: '₹21,000', image: P.appleWatch },
  { name: 'Guitar', price: '₹5,200', image: P.guitar },
];

export function SoldNearYou() {
  const s = H.sold;
  return (
    <Section>
      <SectionHeader title="Sold near you this week" subtitle="What your stuff could fetch" action="none" />
      <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={{ paddingHorizontal: H.section.paddingX, gap: s.rowGap }}>
        {SOLD.map((it) => (
          <View key={it.name} style={{ width: s.itemWidth, alignItems: 'center', gap: s.itemGap }}>
            <View style={{ alignItems: 'center' }}>
              <Image source={it.image} style={styles.soldPhoto} />
              <View style={styles.soldPill}>
                <Text style={t(F.pjs.extrabold, 10, s.pillFg)}>SOLD</Text>
              </View>
            </View>
            <Text style={t(F.pjs.semibold, 12, s.name)}>{it.name}</Text>
            <Text style={t(F.pjs.extrabold, 15, s.price)}>{it.price}</Text>
          </View>
        ))}
      </ScrollView>
      <View style={{ paddingHorizontal: H.section.paddingX }}>
        <Pressable accessibilityRole="button" style={styles.outline}>
          <Text style={t(F.pjs.bold, 15, s.cta.fg)}>Sell yours too</Text>
        </Pressable>
      </View>
    </Section>
  );
}

/* ───────────────────────── Sell categories (994:2361) ───────────────────────── */

const SELL_CATS = [
  ['Phone', C3.phones], ['Watch', C3.watches], ['Laptop', C3.laptops],
  ['Console', C3.gaming], ['Audio', C3.audio], ['Camera', C3.cameras],
] as const;

export function SellCategories() {
  const s = H.sellCat;
  return (
    <Section>
      <SectionHeader
        title="What do you want to sell?"
        subtitle="Tap one, we’ll guide you"
        action="none"
        subtitleGap={s.titleGap}
        titleStyle={t(F.pjs.extrabold, 22, s.title, { letterSpacing: -0.22 })}
      />
      <View style={styles.sellGrid}>
        {[SELL_CATS.slice(0, 3), SELL_CATS.slice(3)].map((row, i) => (
          <View key={i} style={{ flexDirection: 'row', gap: s.gridGap }}>
            {row.map(([label, img]) => (
              <Pressable key={label} style={[styles.sellTile, { backgroundColor: s.tint[label] }]}>
                <Image source={img} style={{ width: s.tile.image, height: s.tile.image }} resizeMode="contain" />
                <Text style={t(F.pjs.bold, 13, s.tile.label)}>{label}</Text>
              </Pressable>
            ))}
          </View>
        ))}
      </View>
      <View style={{ paddingHorizontal: H.section.paddingX, flexDirection: 'row' }}>
        <Pressable accessibilityRole="link" style={{ flexDirection: 'row', alignItems: 'center', gap: s.linkGap }}>
          <Text style={t(F.pjs.bold, 13, s.link)}>Something else</Text>
          <HomeIcon name="arrowRightLink" size={14} />
        </Pressable>
      </View>
    </Section>
  );
}

const c = H.card;
const col = H.collection;
const rc = H.recent;
const cb = H.collector;
const sd = H.sold;
const sb = H.sellBanner;
const sc = H.sellCat;

const styles = StyleSheet.create({
  // Explicit 100% size: absoluteFill alone lets react-native-web render the photo at its natural size.
  fillImage: { position: 'absolute', top: 0, left: 0, width: '100%', height: '100%' },
  // Product card
  cardPhoto: { height: c.photoHeight, borderRadius: c.photoRadius, overflow: 'hidden', backgroundColor: '#EEE' },
  wishlist: {
    position: 'absolute', top: 10, right: 10, width: c.wishlistSize, height: c.wishlistSize, borderRadius: 999,
    overflow: 'hidden', backgroundColor: c.wishlistBg, alignItems: 'center', justifyContent: 'center',
  },
  verified: {
    position: 'absolute', left: 10, bottom: 10, height: 24, paddingLeft: 6, paddingRight: 9, gap: 4, borderRadius: 999,
    overflow: 'hidden', backgroundColor: c.verifiedBg, flexDirection: 'row', alignItems: 'center',
  },
  save: { backgroundColor: c.saveBg, paddingHorizontal: 6, paddingVertical: 2, borderRadius: 6 },
  // Categories / collections
  catCircle: { width: H.category.circle, height: H.category.circle, borderRadius: 999, alignItems: 'center', justifyContent: 'center', overflow: 'hidden' },
  collection: {
    width: col.width, backgroundColor: col.bg, borderRadius: col.radius, paddingTop: col.padding, paddingHorizontal: col.padding,
    paddingBottom: col.paddingBottom, gap: col.gap, alignItems: 'center',
  },
  collectionThumb: { width: col.thumb, height: col.thumb, borderRadius: col.thumbRadius },
  // Recently viewed
  recentPhoto: { height: rc.card.photoHeight, borderRadius: rc.card.photoRadius, overflow: 'hidden', padding: H.condition.inset, justifyContent: 'flex-end', alignItems: 'flex-start' },
  chip: {
    overflow: 'hidden', backgroundColor: H.condition.bg, borderWidth: 1, borderColor: H.condition.rim,
    flexDirection: 'row', alignItems: 'center', gap: H.condition.gap, borderRadius: H.condition.radius,
    paddingLeft: H.condition.paddingLeft, paddingRight: H.condition.paddingRight, paddingVertical: H.condition.paddingY,
  },
  compact: {
    flexDirection: 'row', alignItems: 'center', gap: rc.compact.gap, backgroundColor: rc.compact.bg, borderRadius: rc.compact.radius,
    paddingLeft: rc.compact.paddingLeft, paddingRight: rc.compact.paddingRight, paddingVertical: rc.compact.paddingY,
  },
  compactPhoto: { width: rc.compact.photo, height: rc.compact.photo, borderRadius: rc.compact.photoRadius },
  // Sell banner
  sellBanner: {
    height: sb.height, borderRadius: sb.radius, overflow: 'hidden', flexDirection: 'row', alignItems: 'flex-end',
    paddingLeft: sb.paddingLeft, paddingRight: sb.paddingRight, paddingBottom: sb.paddingBottom,
  },
  sellText: { flex: 1, marginRight: -sb.imageOverlap, paddingTop: sb.textPaddingTop, paddingBottom: sb.textPaddingBottom, gap: sb.textGap, alignItems: 'flex-start', zIndex: 1 },
  pillButton: { height: sb.button.height, paddingHorizontal: sb.button.paddingX, borderRadius: sb.button.radius, backgroundColor: sb.button.bg, justifyContent: 'center' },
  // Collector boxes
  collectorCard: {
    backgroundColor: cb.bg, borderWidth: 1, borderColor: cb.border, borderRadius: cb.radius, gap: cb.gap,
    paddingTop: cb.paddingTop, paddingHorizontal: cb.paddingX, paddingBottom: cb.paddingBottom, overflow: 'hidden',
  },
  tileShadow: { width: cb.tile, height: cb.tile, borderRadius: cb.tileRadius, boxShadow: cb.tileShadow, marginBottom: -cb.avatar.overlap },
  tile: { width: cb.tile, height: cb.tile, borderRadius: cb.tileRadius, overflow: 'hidden', alignItems: 'center', paddingTop: cb.photoInsetTop },
  tilePhoto: { width: cb.photo, height: cb.photo, borderRadius: cb.photoRadius },
  tileHighlight: { ...StyleSheet.absoluteFill, borderRadius: cb.tileRadius, boxShadow: cb.tileHighlight },
  avatar: {
    width: cb.avatar.size, height: cb.avatar.size, borderRadius: cb.avatar.size / 2, backgroundColor: cb.avatar.bg,
    borderWidth: 2, borderColor: cb.avatar.border, alignItems: 'center', justifyContent: 'center',
  },
  more: { backgroundColor: cb.more.bg, paddingHorizontal: cb.more.paddingX, paddingVertical: cb.more.paddingY, borderRadius: cb.more.radius },
  seeAll: {
    height: cb.seeAll.height, paddingHorizontal: cb.seeAll.paddingX, borderRadius: cb.seeAll.radius, backgroundColor: cb.seeAll.bg,
    borderWidth: 1, borderColor: cb.seeAll.border, justifyContent: 'center',
  },
  // Sold near you
  soldPhoto: { width: sd.photo, height: sd.photo, borderRadius: sd.photo / 2, borderWidth: sd.ringWidth, borderColor: sd.ring, marginBottom: -sd.overlap },
  soldPill: {
    backgroundColor: sd.pillBg, borderWidth: 2, borderColor: sd.pillBorder, borderRadius: sd.pillRadius,
    paddingHorizontal: sd.pillPaddingX, paddingVertical: sd.pillPaddingY,
  },
  outline: { height: sd.cta.height, borderRadius: sd.cta.radius, borderWidth: sd.cta.borderWidth, borderColor: sd.cta.border, alignItems: 'center', justifyContent: 'center' },
  // Sell categories
  sellGrid: { gap: sc.gridGap, paddingHorizontal: H.section.paddingX },
  sellTile: {
    // Figma tile is 115 wide (3-up on 402); flex keeps 3 per row on any width.
    flex: 1, height: sc.tile.height, borderRadius: sc.tile.radius, paddingTop: sc.tile.paddingTop,
    paddingBottom: sc.tile.paddingBottom, gap: sc.tile.gap, alignItems: 'center',
  },
});
