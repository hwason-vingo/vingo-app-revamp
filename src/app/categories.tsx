// Buy page — "Categories · hub" (Figma 15:399): moments, category tiles by group, collections.
import React from 'react';
import { Pressable, View } from 'react-native';
import { router } from 'expo-router';
import { Screen } from '../components/Screen';
import { Icon } from '../components/Icon';
import { CategoryTile, CollectionTile, MomentCard, MomentName, SearchBar, SectionHeader, T, TINT } from '../components/ui';
import { C } from '../theme/tokens';
import { ImgKey } from '../data/images';

type Tile = { label: string; img: ImgKey; tint: keyof typeof TINT };
const GROUPS: { title: string; tiles: Tile[] }[] = [
  { title: 'Phones & computers', tiles: [
    { label: 'Phones', img: '3d-phone', tint: 'iris' },
    { label: 'Laptops', img: '3d-laptop', tint: 'sky' },
    { label: 'Gaming', img: '3d-controller', tint: 'mint' },
    { label: 'Audio', img: '3d-headphones', tint: 'sun' },
  ] },
  { title: 'Watches & cameras', tiles: [
    { label: 'Watches', img: '3d-watch', tint: 'stone' },
    { label: 'Cameras', img: '3d-camera', tint: 'peach' },
    { label: 'Lenses', img: '3d-camera', tint: 'sky' },
    { label: 'Smartwatch', img: '3d-watch', tint: 'iris' },
  ] },
  { title: 'Style & music', tiles: [
    { label: 'Sneakers', img: '3d-sneaker', tint: 'rose' },
    { label: 'Guitars', img: '3d-guitar', tint: 'sun' },
    { label: 'Headphones', img: '3d-headphones', tint: 'mint' },
    { label: 'Keys', img: '3d-guitar', tint: 'stone' },
  ] },
];
const MOMENTS: MomentName[][] = [['Student budget', 'Creator kit'], ['Game night', 'Gift it']];
type Coll = { label: string; more: string; imgs: [ImgKey, ImgKey]; tint: keyof typeof TINT };
const COLLECTIONS: Coll[][] = [
  [
    { label: 'Phones under ₹30k', more: '+18 more', imgs: ['phone', 'laptop'], tint: 'iris' },
    { label: 'Creator kit', more: '+9 more', imgs: ['camera', 'headphones'], tint: 'peach' },
    { label: 'Home studio', more: '+7 more', imgs: ['guitar', 'headphones'], tint: 'sun' },
  ],
  [
    { label: 'Game night', more: '+11 more', imgs: ['console', 'headphones'], tint: 'mint' },
    { label: 'Weekend watches', more: '+14 more', imgs: ['watch', 'sneakers'], tint: 'stone' },
    { label: 'Work from café', more: '+20 more', imgs: ['laptop', 'phone'], tint: 'sky' },
  ],
];

const search = (q?: string) => router.push(q ? { pathname: '/search', params: { q } } : '/search');

export default function Categories() {
  return (
    <Screen tab="explore">
      {/* Header: back + title, search */}
      <View style={{ paddingTop: 8, paddingHorizontal: 24, paddingBottom: 8, gap: 16 }}>
        <View style={{ flexDirection: 'row', alignItems: 'center', gap: 16 }}>
          <Pressable accessibilityLabel="Back" hitSlop={10} onPress={() => (router.canGoBack() ? router.back() : router.replace('/home'))}>
            <Icon name="arrow-left" size={22} />
          </Pressable>
          <T v="titleLarge">All categories</T>
        </View>
        <SearchBar onPress={() => search()} />
      </View>

      {/* Shop by moment */}
      <View style={{ paddingTop: 24, paddingHorizontal: 24, gap: 14 }}>
        <SectionHeader title="Shop by moment" subtitle="Start from the plan, we'll find the gear" onPress={() => search()} />
        <View style={{ gap: 12 }}>
          {MOMENTS.map((row, i) => (
            <View key={i} style={{ flexDirection: 'row', justifyContent: 'space-between' }}>
              {row.map((m) => <MomentCard key={m} theme={m} width={171} onPress={() => search(m)} />)}
            </View>
          ))}
        </View>
      </View>

      {/* Shop by category */}
      <View style={{ paddingTop: 36, paddingHorizontal: 24, gap: 14 }}>
        <SectionHeader title="Shop by category" subtitle="2,400+ re-verified listings in Bengaluru" onPress={() => search()} />
        {GROUPS.map((g) => (
          <React.Fragment key={g.title}>
            <T v="bodyMediumStrong" c={C.text.secondary}>{g.title}</T>
            <View style={{ flexDirection: 'row', justifyContent: 'space-between' }}>
              {g.tiles.map((t) => <CategoryTile key={t.label} label={t.label} img={t.img} tint={t.tint} onPress={() => search(t.label)} />)}
            </View>
          </React.Fragment>
        ))}
      </View>

      {/* Collections near you */}
      <View style={{ paddingTop: 36, paddingHorizontal: 24, paddingBottom: 33, gap: 14 }}>
        <SectionHeader title="Collections near you" subtitle="Hand-picked bundles of real listings" onPress={() => search()} />
        {COLLECTIONS.map((row, i) => (
          <View key={i} style={{ flexDirection: 'row', justifyContent: 'space-between', alignItems: 'flex-start' }}>
            {row.map((c) => <CollectionTile key={c.label} label={c.label} more={c.more} imgs={c.imgs} tint={c.tint} onPress={() => search(c.label)} />)}
          </View>
        ))}
      </View>
    </Screen>
  );
}
