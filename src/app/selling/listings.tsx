// Selling · Listings — placeholder (no Figma frame yet), on-brand with the selling tab bar.
import React from 'react';
import { View } from 'react-native';
import { router } from 'expo-router';
import { Screen } from '../../components/Screen';
import { Button, T } from '../../components/ui';
import { C } from '../../theme/tokens';
import { useSellingMode } from '../../components/sellParts';

export default function SellingListings() {
  useSellingMode();
  return (
    <Screen tab="listings">
      <View style={{ paddingHorizontal: 24, paddingTop: 12, gap: 8 }}>
        <View style={{ height: 32, justifyContent: 'center' }}><T v="titleXL">Listings</T></View>
        <T v="bodyMedium" c={C.text.secondary}>5 live, 1 draft. Everything you’re selling, with views, watchers and offers in one place.</T>
        <View style={{ paddingTop: 16, alignSelf: 'flex-start' }}>
          <Button label="List an item" variant="dark" size="medium" onPress={() => router.push('/selling/new-listing')} />
        </View>
      </View>
    </Screen>
  );
}
