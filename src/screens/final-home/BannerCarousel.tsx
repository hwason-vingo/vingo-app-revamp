import React from 'react';
import { Image, type ImageSourcePropType, type NativeScrollEvent, type NativeSyntheticEvent, Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { homeImages } from './assets';
import { HomeIcon } from './primitives';
import { F, H, t } from './tokens';

type Card =
  | { kind: 'education'; tone: 'plum' | 'forest'; image: ImageSourcePropType; eyebrow: string; title: string; body?: string; cta: string }
  | { kind: 'image'; image: ImageSourcePropType };

const CARDS: Card[] = [
  { kind: 'education', tone: 'plum', image: homeImages.banner.plum, eyebrow: 'How Vingo works', title: 'Pre-owned tech,\nchecked by Vingo first', cta: 'See how it works' },
  { kind: 'image', image: homeImages.banner.image },
  { kind: 'education', tone: 'forest', image: homeImages.banner.forest, eyebrow: 'Bid smarter', title: 'Set a max. We bid for you.', body: 'Win it for less than retail.', cta: 'How bidding works' },
];
const PAGES = 5; // Figma pager shows 5 dots
const B = H.banner;
const SNAP = B.width + B.gap;

/** Home/Banner carousel (Figma 929:912): scroll-snap track (370×360 near-square cards, 12 gap, 16 inset) + pager dots. */
export function BannerCarousel() {
  const [index, setIndex] = React.useState(0);
  const onScroll = (e: NativeSyntheticEvent<NativeScrollEvent>) => {
    const i = Math.round(e.nativeEvent.contentOffset.x / SNAP);
    if (i !== index) setIndex(Math.max(0, Math.min(CARDS.length - 1, i)));
  };
  return (
    <View style={{ backgroundColor: '#FFFFFF' }}>
      <ScrollView
        horizontal
        showsHorizontalScrollIndicator={false}
        snapToInterval={SNAP}
        decelerationRate="fast"
        onScroll={onScroll}
        scrollEventThrottle={32}
        contentContainerStyle={{ paddingHorizontal: B.paddingX, gap: B.gap }}
      >
        {CARDS.map((c, i) => (
          <View key={i} style={styles.card}>
            <Image source={c.image} style={styles.fillImage} resizeMode="cover" />
            {c.kind === 'education' && (
              <>
                <LinearGradient colors={B.scrim[c.tone]} locations={B.scrim.locations} start={{ x: 0, y: 1 }} end={{ x: 0, y: 0 }} style={StyleSheet.absoluteFill} />
                <View style={styles.content}>
                  <Text style={[styles.eyebrow, { color: B.eyebrow[c.tone] }]}>{c.eyebrow.toUpperCase()}</Text>
                  <Text style={styles.title}>{c.title}</Text>
                  {c.body ? <Text style={styles.body}>{c.body}</Text> : null}
                  <View style={{ paddingTop: 8 }}>
                    <Pressable accessibilityRole="button" style={styles.cta}>
                      <Text style={styles.ctaText}>{c.cta}</Text>
                      <HomeIcon name="arrowRight14" size={14} />
                    </Pressable>
                  </View>
                </View>
              </>
            )}
          </View>
        ))}
      </ScrollView>
      <View style={styles.pager}>
        {Array.from({ length: PAGES }, (_, i) => (
          <View key={i} style={i === index ? styles.dotActive : styles.dot} />
        ))}
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  // Explicit 100% size: absoluteFill alone lets react-native-web render the photo at its natural size.
  fillImage: { position: 'absolute', top: 0, left: 0, width: B.width, height: B.height },
  card: { width: B.width, height: B.height, borderRadius: B.radius, overflow: 'hidden', backgroundColor: B.fallback },
  content: { position: 'absolute', left: B.inset, right: B.inset, bottom: B.inset, gap: B.contentGap, alignItems: 'flex-start' },
  eyebrow: t(F.onest.semibold, 11, B.eyebrow.plum, { letterSpacing: 0.9 }),
  title: t(F.pjs.semibold, 24, B.title, { lineHeight: 28, letterSpacing: -0.2, maxWidth: 300 }),
  body: t(F.manrope.medium, 13, '#FFFFFF', { lineHeight: 18, opacity: 0.85 }),
  cta: { height: B.cta.height, paddingHorizontal: B.cta.paddingX, gap: B.cta.gap, borderRadius: 999, backgroundColor: B.cta.bg, flexDirection: 'row', alignItems: 'center' },
  ctaText: t(F.onest.semibold, 14, B.cta.fg),
  pager: { paddingTop: B.dots.paddingTop, flexDirection: 'row', justifyContent: 'center', alignItems: 'center', gap: B.dots.gap },
  dot: { width: 6, height: 6, borderRadius: 999, backgroundColor: B.dots.inactive },
  dotActive: { width: 18, height: 6, borderRadius: 999, backgroundColor: B.dots.active },
});
