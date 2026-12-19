import React from 'react';
import { Animated, Easing, Platform, ScrollView, View } from 'react-native';
import { StatusBar } from 'expo-status-bar';
import { useFonts } from 'expo-font';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { PlusJakartaSans_400Regular, PlusJakartaSans_500Medium, PlusJakartaSans_600SemiBold, PlusJakartaSans_700Bold, PlusJakartaSans_800ExtraBold } from '@expo-google-fonts/plus-jakarta-sans';
import { Manrope_500Medium, Manrope_700Bold } from '@expo-google-fonts/manrope';
import { Onest_600SemiBold } from '@expo-google-fonts/onest';
import { HomeIndicator, PhoneStatusBar } from '../../components/chrome';
import { BannerCarousel } from './BannerCarousel';
import { CATCH_UP_BAR_CLEARANCE, CatchUpBar, CatchUpSection, type CatchUpState } from './CatchUp';
import { BottomNav, type HomeNavTab } from './BottomNav';
import { Header } from './Header';
import { BecauseYouViewed, RAIL_SPEAKERS, RAIL_WATCHES } from './RailSection';
import { BrowseCategories, CollectorBoxes, RecentlyViewed, SellBanner, SellCategories, SoldNearYou } from './Sections';
import { H, type CategoryTab } from './tokens';

const WEB = Platform.OS === 'web';
const NATIVE = !WEB;

/**
 * Final homepage — Figma "07 · Mock — Homepage" (936:1181) built from the
 * "Dev handoff · Final homepage" components (page 714:15).
 *
 * Order: Header → Banner carousel → Picked for you → Browse categories → Recently viewed →
 * Sell banner → Collector boxes → Sold near you → Sell categories, with the floating bottom nav on top.
 */
/** Catch-up nudge iteration: A = section first in the feed, B = floating bar above the nav. */
export type CatchUpVariant = 'section' | 'bar';

export function FinalHomeScreen({ initialCategory = 'For You', catchUp }: { initialCategory?: CategoryTab; catchUp?: { variant: CatchUpVariant; state: CatchUpState } }) {
  const [fonts] = useFonts({
    PlusJakartaSans_Regular: PlusJakartaSans_400Regular,
    PlusJakartaSans_Medium: PlusJakartaSans_500Medium,
    PlusJakartaSans_SemiBold: PlusJakartaSans_600SemiBold,
    PlusJakartaSans_Bold: PlusJakartaSans_700Bold,
    PlusJakartaSans_ExtraBold: PlusJakartaSans_800ExtraBold,
    Manrope_Medium: Manrope_500Medium,
    Manrope_Bold: Manrope_700Bold,
    Onest_SemiBold: Onest_600SemiBold,
  });
  const insets = useSafeAreaInsets();
  const [category, setCategory] = React.useState<CategoryTab>(initialCategory);
  const [tab, setTab] = React.useState<HomeNavTab>('Home');
  // Figma's header has a 47px status bar; on device use the real safe-area top instead.
  const top = WEB ? H.header.statusBar : Math.max(insets.top, 20);
  const navInset = WEB ? 0 : insets.bottom;

  // First Club-style hand-off: the feed dips and rises back when the category changes.
  const feed = React.useRef(new Animated.Value(1)).current;
  const pick = (c: CategoryTab) => {
    if (c === category) return;
    setCategory(c);
    feed.setValue(0);
    Animated.timing(feed, { toValue: 1, duration: 320, easing: Easing.out(Easing.cubic), useNativeDriver: NATIVE }).start();
  };

  if (!fonts) return <View style={{ flex: 1, backgroundColor: '#FFFFFF' }} />;
  return (
    <View style={{ flex: 1, backgroundColor: '#FFFFFF' }}>
      <StatusBar style="dark" />
      <ScrollView showsVerticalScrollIndicator={false} contentContainerStyle={{ paddingBottom: H.nav.clearance + navInset + (catchUp?.variant === 'bar' ? CATCH_UP_BAR_CLEARANCE : 0) }}>
        <Header top={top} category={category} onCategory={pick} />
        <Animated.View style={{ opacity: feed.interpolate({ inputRange: [0, 1], outputRange: [0.35, 1] }), transform: [{ translateY: feed.interpolate({ inputRange: [0, 1], outputRange: [10, 0] }) }] }}>
          <BannerCarousel />
          <View style={{ paddingTop: H.page.bodyPaddingTop, paddingBottom: H.page.paddingBottom, gap: H.page.sectionGap, backgroundColor: '#FFFFFF' }}>
            {catchUp?.variant === 'section' ? <CatchUpSection state={catchUp.state} /> : null}
            {/* App product card rails (Figma 04b) replace the Picked for you grid; PickedForYou stays in Sections.tsx as the alternative. */}
            <BecauseYouViewed title="Because you viewed Apple Watch Series 9" items={RAIL_WATCHES} />
            <BecauseYouViewed title="Because you viewed Avant 906i speakers" items={RAIL_SPEAKERS} />
            <BrowseCategories />
            <RecentlyViewed layout="cards" />
            <SellBanner />
            <CollectorBoxes />
            <SoldNearYou />
            <SellCategories />
          </View>
        </Animated.View>
      </ScrollView>
      {catchUp?.variant === 'bar' ? (
        // docked 8px above the nav pill (pill top = nav margin + inset + nav height)
        <CatchUpBar state={catchUp.state} bottom={H.nav.margin + navInset + H.nav.height + 8} />
      ) : null}
      <BottomNav active={tab} onChange={setTab} bottomInset={navInset} />
      <PhoneStatusBar style="dark" />
      <HomeIndicator />
    </View>
  );
}
