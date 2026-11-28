// Figma: "Product · auction (full scroll)" 17:2 — 402x2280, pinned Top Bar + Action Footer.
import React, { useEffect, useState } from 'react';
import { Image, Pressable, ScrollView, StyleSheet, View } from 'react-native';
import { photos } from '../../assets/images';
import { useChrome, ScreenFrame } from '../../app/chrome';
import { useNav } from '../../app/nav';
import {
  ActionFooter, Badge, Button, formatCountdown, HighlightRow, ListingCard, RatingTrio, SellerCard, SellerRow, Text, TopBar,
} from '../../components';
import { Icon } from '../../icons/Icon';
import { radius, useTheme } from '../../theme';
import { AUCTION, rupees } from './data';

function useEndsIn(ms: number) {
  const [endsAt] = useState(() => Date.now() + ms);
  const [now, setNow] = useState(() => Date.now());
  useEffect(() => {
    const id = setInterval(() => setNow(Date.now()), 1000);
    return () => clearInterval(id);
  }, []);
  return formatCountdown(endsAt - now);
}

function Rule() {
  const { colors } = useTheme();
  return <View style={{ height: 1, alignSelf: 'stretch', backgroundColor: colors.borderSubtle }} />;
}

export function ProductScreen() {
  const nav = useNav();
  const chrome = useChrome();
  const { colors } = useTheme();
  const [saved, setSaved] = useState(false);
  // Status bar is light over the photo; flip to dark once the white sheet scrolls under it.
  const [pastGallery, setPastGallery] = useState(false);
  const left = useEndsIn(AUCTION.endsInMs);
  const open = () => nav.go('bid-sheet');

  return (
    <ScreenFrame statusBar={pastGallery ? 'Dark' : 'Light'} homeIndicator style={styles.top}>
      <ScrollView
        showsVerticalScrollIndicator={false}
        scrollEventThrottle={32}
        onScroll={(e) => setPastGallery(e.nativeEvent.contentOffset.y > 340)}
      >
        <View style={styles.gallery}>
          <Image source={photos.watch} style={styles.galleryImg} resizeMode="cover" />
          <View style={styles.counter}>
            <Text variant="captionStrong" color="textOnBrand">1 / 12</Text>
          </View>
        </View>

        <View style={[styles.sheet, { backgroundColor: colors.bgPrimary }]}>
          <View style={styles.head}>
            <Text variant="titleXL" style={styles.center}>{AUCTION.title}</Text>
            <Text variant="bodyMedium" style={styles.center}>{AUCTION.meta}</Text>
            <Text variant="bodyMedium" color="textSecondary" style={styles.center}>{AUCTION.condition}</Text>
          </View>

          <RatingTrio rating="4.9" count="14" style={styles.full} />

          <View style={[styles.auction, { borderColor: colors.borderDefault }]}>
            <View style={styles.between}>
              <View style={{ gap: 2 }}>
                <Text variant="captionRegular" color="textSecondary">Current bid</Text>
                <Text variant="titleLarge">{rupees(AUCTION.currentBid)}</Text>
              </View>
              <Badge type="Live" label={`Ends in ${left}`} />
            </View>
            <View style={{ gap: 8, alignSelf: 'stretch' }}>
              {AUCTION.bidders.map((b) => (
                <View key={b.name} style={styles.between}>
                  <Text variant="bodySmall">{b.name}</Text>
                  <Text variant="bodySmall" color="textSecondary">{rupees(b.amount)} · {b.when}</Text>
                </View>
              ))}
            </View>
            <View style={[styles.between, styles.buyNow, { borderTopColor: colors.borderSubtle }]}>
              <Text variant="bodyMediumStrong">Or buy it now for {rupees(AUCTION.buyNow)}</Text>
              <Pressable accessibilityRole="button">
                <Text variant="bodyMediumStrong" style={styles.underline}>Buy now</Text>
              </Pressable>
            </View>
          </View>

          <Rule />
          <View style={{ gap: 24, alignSelf: 'stretch' }}>
            <HighlightRow
              style={styles.full}
              icon={<Icon name="verified" size={28} color={colors.iconPrimary} />}
              title="Re-verified by Vingo"
              description="Our hub checks movement, case and papers before it ships. Not as described? Full refund."
            />
            <HighlightRow
              style={styles.full}
              icon={<Icon name="truck" size={28} color={colors.iconPrimary} />}
              title="Delivered tomorrow by 7 PM"
              description="We pick it up from Arjun and bring it to your door. Free."
            />
            <HighlightRow
              style={styles.full}
              icon={<Icon name="returns" size={28} color={colors.iconPrimary} />}
              title="3-day returns"
              description="Change your mind after delivery? Send it back within 3 days."
            />
          </View>
          <Rule />
          <SellerRow style={styles.full} />
          <Rule />
          <View style={{ gap: 12, alignSelf: 'stretch' }}>
            <Text variant="titleMedium">About this item</Text>
            <Text variant="bodyLarge">{AUCTION.about}</Text>
            <Button label="Show more" variant="Tertiary" size="Medium" fullWidth />
          </View>
          <Rule />
          <View style={{ gap: 16, alignSelf: 'stretch' }}>
            <Text variant="titleMedium">Meet the seller</Text>
            <SellerCard style={styles.full} />
            <Button label="Message Arjun" variant="Secondary" size="Medium" style={{ alignSelf: 'flex-start' }} />
          </View>
          <Rule />
          <View style={{ gap: 16, alignSelf: 'stretch' }}>
            <Text variant="titleMedium">More like this</Text>
            <View style={styles.between}>
              <ListingCard
                size="Rail" type="Auction" title="Steel diver, black dial" meta="Good · Jayanagar"
                price="₹39,000" priceNote="6 bids" image="watch" badgeLabel="LIVE · 5h"
              />
              <ListingCard
                size="Rail" type="Buy now" title="Field watch, 38 mm" meta="Like new · HSR"
                price="₹22,500" priceNote="★ 4.8" image="watch"
              />
            </View>
          </View>
        </View>
      </ScrollView>

      {pastGallery && !nav.state.layer ? (
        <View pointerEvents="none" style={[styles.statusBackdrop, { height: chrome.top, backgroundColor: colors.bgPrimary }]} />
      ) : null}
      {/* Figma's bid-sheet frame shows the bare gallery behind the scrim (no top bar). */}
      {nav.state.layer ? null : (
        <View style={[styles.topBar, { top: chrome.top - 4 }]}>
          <TopBar type="Overlay" onBack={nav.back} favorited={saved} onFavorite={() => setSaved((s) => !s)} />
        </View>
      )}
      <View style={styles.footer}>
        <ActionFooter
          type="Auction" price={rupees(AUCTION.currentBid)} note={`Current bid · ${AUCTION.bids} bids`}
          urgency={`Ends in ${left}`} onActionPress={open}
        />
      </View>
    </ScreenFrame>
  );
}

const styles = StyleSheet.create({
  gallery: { height: 430, width: '100%', overflow: 'hidden' },
  top: { zIndex: 10 },
  galleryImg: { width: '100%', height: 430 },
  counter: {
    position: 'absolute', right: 18, top: 370,
    paddingHorizontal: 10, paddingVertical: 4, borderRadius: radius.sm, backgroundColor: 'rgba(0,0,0,0.55)',
  },
  sheet: {
    marginTop: -30, borderTopLeftRadius: radius['2xl'], borderTopRightRadius: radius['2xl'],
    paddingTop: 32, paddingHorizontal: 24, paddingBottom: 150, gap: 24, alignItems: 'center',
  },
  head: { gap: 8, alignSelf: 'stretch' },
  center: { textAlign: 'center' },
  full: { width: '100%' },
  between: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', alignSelf: 'stretch' },
  auction: { alignSelf: 'stretch', borderWidth: 1, borderRadius: radius.xl, paddingHorizontal: 20, paddingVertical: 18, gap: 14 },
  buyNow: { borderTopWidth: 1, paddingTop: 12 },
  underline: { textDecorationLine: 'underline' },
  statusBackdrop: { position: 'absolute', top: 0, left: 0, right: 0, zIndex: 15 },
  topBar: { position: 'absolute', left: 0, right: 0, zIndex: 20 },
  footer: { position: 'absolute', left: 0, right: 0, bottom: 0, zIndex: 20 },
});
