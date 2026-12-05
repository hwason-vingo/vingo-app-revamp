import React from 'react';
import { ScrollView, View } from 'react-native';
import { ScreenFrame, useChrome } from '../../app/chrome';
import { BannerCarousel } from './BannerCarousel';
import { BottomNav, type HomeNavTab } from './BottomNav';
import { Header } from './Header';
import { BrowseCategories, CollectorBoxes, PickedForYou, RecentlyViewed, SellBanner, SellCategories, SoldNearYou } from './Sections';
import { H, type CategoryTab } from './tokens';

/**
 * Final homepage — Figma "07 · Mock — Homepage" (936:1181) built from the
 * "Dev handoff · Final homepage" components (page 714:15).
 *
 * Order: Header → Banner carousel → Picked for you → Browse categories → Recently viewed →
 * Sell banner → Collector boxes → Sold near you → Sell categories, with the floating bottom nav on top.
 */
export function FinalHomeScreen({ initialCategory = 'For You' }: { initialCategory?: CategoryTab }) {
  const chrome = useChrome();
  const [category, setCategory] = React.useState<CategoryTab>(initialCategory);
  const [tab, setTab] = React.useState<HomeNavTab>('Home');
  // Figma's header has a 47px status bar; on device use the real safe-area top instead.
  const top = chrome.fake ? H.header.statusBar : chrome.top;
  const navInset = chrome.fake ? 0 : chrome.bottom;

  return (
    <ScreenFrame background="bgPrimary" homeIndicator={false} statusBar="Dark" style={{ backgroundColor: '#FFFFFF' }}>
      <ScrollView showsVerticalScrollIndicator={false} contentContainerStyle={{ paddingBottom: H.nav.clearance + navInset }}>
        <Header top={top} category={category} onCategory={setCategory} />
        <BannerCarousel />
        <View style={{ paddingTop: H.page.bodyPaddingTop, paddingBottom: H.page.paddingBottom, gap: H.page.sectionGap, backgroundColor: '#FFFFFF' }}>
          <PickedForYou />
          <BrowseCategories />
          <RecentlyViewed layout="cards" />
          <SellBanner />
          <CollectorBoxes />
          <SoldNearYou />
          <SellCategories />
        </View>
      </ScrollView>
      <BottomNav active={tab} onChange={setTab} bottomInset={navInset} />
    </ScreenFrame>
  );
}
