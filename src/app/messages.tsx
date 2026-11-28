// Messages tab (buying) — empty state (no Figma frame; built from the design system).
import React from 'react';
import { Image, View } from 'react-native';
import { router } from 'expo-router';
import { Screen } from '../components/Screen';
import { Button, T } from '../components/ui';
import { C } from '../theme/tokens';
import { IMG } from '../data/images';

export default function Messages() {
  return (
    <Screen tab="messages">
      <View style={{ paddingTop: 16, paddingHorizontal: 24, gap: 8 }}>
        <T v="titleXL">Messages</T>
      </View>
      <View style={{ paddingTop: 72, paddingHorizontal: 40, alignItems: 'center', gap: 12 }}>
        <View style={{ width: 112, height: 112, borderRadius: 20, backgroundColor: C.surface.sky, overflow: 'hidden' }}>
          <Image source={IMG['3d-phone']} style={{ position: 'absolute', left: 8, top: 4, width: 96, height: 108 }} resizeMode="contain" />
        </View>
        <T v="titleMedium" style={{ textAlign: 'center', paddingTop: 8 }}>No conversations yet</T>
        <T v="bodyMedium" c={C.text.secondary} style={{ textAlign: 'center' }}>Ask a seller about condition, pick-up or a bundle deal. Their replies show up here.</T>
        <View style={{ paddingTop: 12 }}>
          <Button label="Browse your bids" variant="dark" size="medium" onPress={() => router.replace('/bids')} />
        </View>
      </View>
    </Screen>
  );
}
