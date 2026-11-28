// Selling · Messages — placeholder (no Figma frame yet), on-brand with the selling tab bar.
import React from 'react';
import { View } from 'react-native';
import { router } from 'expo-router';
import { Screen } from '../../components/Screen';
import { Button, T } from '../../components/ui';
import { C } from '../../theme/tokens';
import { useSellingMode } from '../../components/sellParts';

export default function SellingMessages() {
  useSellingMode();
  return (
    <Screen tab="messages">
      <View style={{ paddingHorizontal: 24, paddingTop: 12, gap: 8 }}>
        <View style={{ height: 32, justifyContent: 'center' }}><T v="titleXL">Messages</T></View>
        <T v="bodyMedium" c={C.text.secondary}>Chats with buyers about your listings, pickups and offers show up here.</T>
        <View style={{ paddingTop: 16, alignSelf: 'flex-start' }}>
          <Button label="Review offers" variant="dark" size="medium" onPress={() => router.replace('/selling/offers')} />
        </View>
      </View>
    </Screen>
  );
}
