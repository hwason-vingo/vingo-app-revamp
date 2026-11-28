import React from 'react';
import { ScrollView, StyleProp, View, ViewStyle } from 'react-native';
import { StatusBar } from 'expo-status-bar';
import { C } from '../theme/tokens';
import { PhoneStatusBar, TabBar, useTopInset } from './chrome';

/** Standard Vingo screen: status bar inset, scroll body, optional tab bar & footer. */
export function Screen({ children, tab, statusStyle = 'dark', scroll = true, padTop = true, footer, bg = C.bg.primary, contentStyle, overlay }: {
  children: React.ReactNode; tab?: string; statusStyle?: 'dark' | 'light'; scroll?: boolean; padTop?: boolean; footer?: React.ReactNode; bg?: string; contentStyle?: StyleProp<ViewStyle>; overlay?: React.ReactNode;
}) {
  const top = useTopInset();
  const bottomPad = tab ? 83 + 24 : footer ? 0 : 34;
  return (
    <View style={{ flex: 1, backgroundColor: bg }}>
      <StatusBar style={statusStyle === 'light' ? 'light' : 'dark'} />
      {scroll ? (
        <ScrollView style={{ flex: 1 }} contentContainerStyle={[{ paddingTop: padTop ? top : 0, paddingBottom: bottomPad }, contentStyle]} showsVerticalScrollIndicator={false}>
          {children}
        </ScrollView>
      ) : (
        <View style={[{ flex: 1, paddingTop: padTop ? top : 0 }, contentStyle]}>{children}</View>
      )}
      {footer}
      {tab ? <TabBar active={tab} /> : null}
      <PhoneStatusBar style={statusStyle} />
      {overlay}
    </View>
  );
}
