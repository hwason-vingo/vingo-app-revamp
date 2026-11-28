// Watchlist tab — empty state (no Figma frame; built from the design system).
import React from 'react';
import { Image, View } from 'react-native';
import { router } from 'expo-router';
import { Screen } from '../components/Screen';
import { Button, T } from '../components/ui';
import { C } from '../theme/tokens';
import { IMG } from '../data/images';

export default function Watchlist() {
  return (
    <Screen tab="watchlist">
      <View style={{ paddingTop: 16, paddingHorizontal: 24, gap: 8 }}>
        <T v="titleXL">Watchlist</T>
      </View>
      <View style={{ paddingTop: 72, paddingHorizontal: 40, alignItems: 'center', gap: 12 }}>
        <View style={{ width: 112, height: 112, borderRadius: 20, backgroundColor: C.surface.rose, overflow: 'hidden' }}>
          <Image source={IMG['3d-watch']} style={{ position: 'absolute', left: 8, top: 4, width: 96, height: 108 }} resizeMode="contain" />
        </View>
        <T v="titleMedium" style={{ textAlign: 'center', paddingTop: 8 }}>Nothing saved yet</T>
        <T v="bodyMedium" c={C.text.secondary} style={{ textAlign: 'center' }}>Tap the heart on any listing to keep an eye on its price and get a nudge before the auction ends.</T>
        <View style={{ paddingTop: 12 }}>
          <Button label="Start exploring" variant="dark" size="medium" onPress={() => router.replace('/home')} />
        </View>
      </View>
    </Screen>
  );
}
