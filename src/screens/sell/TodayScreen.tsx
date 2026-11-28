/** Figma: "Selling · Today" (18:266). */
import React, { useState } from 'react';
import { Image, Pressable, ScrollView, StyleSheet, View } from 'react-native';
import Svg, { Defs, RadialGradient, Rect, Stop } from 'react-native-svg';
import { photos } from '../../assets/images';
import { useChrome } from '../../app/chrome';
import { useNav } from '../../app/nav';
import { Icon } from '../../icons/Icon';
import { Button, Chip, Text } from '../../components';
import { radius, useTheme } from '../../theme';
import { TODAY } from './data';

function Glow() {
  const { colors } = useTheme();
  // Figma: 200px ellipse, #5A2EF5 @60%, 30px blur (frame is 320 incl. blur margin).
  return (
    <Svg width={320} height={320} viewBox="0 0 320 320" style={styles.glow} pointerEvents="none">
      <Defs>
        <RadialGradient id="g" cx="160" cy="160" r="160" gradientUnits="userSpaceOnUse">
          <Stop offset="0" stopColor={colors.bgBrand} stopOpacity={0.58} />
          <Stop offset="0.4" stopColor={colors.bgBrand} stopOpacity={0.55} />
          <Stop offset="0.625" stopColor={colors.bgBrand} stopOpacity={0.3} />
          <Stop offset="0.8" stopColor={colors.bgBrand} stopOpacity={0.1} />
          <Stop offset="1" stopColor={colors.bgBrand} stopOpacity={0} />
        </RadialGradient>
      </Defs>
      <Rect x="0" y="0" width="320" height="320" fill="url(#g)" />
    </Svg>
  );
}

function Card({ kind, photo, title, body, onPress, children }: {
  kind: string; photo: keyof typeof photos; title: string; body: string; onPress?: () => void; children?: React.ReactNode;
}) {
  const { colors } = useTheme();
  return (
    <Pressable onPress={onPress} style={[styles.card, { borderColor: colors.borderDefault }]}>
      <View style={styles.cardTop}>
        <Image source={photos[photo]} style={styles.thumb} resizeMode="cover" />
        <View style={styles.cardText}>
          <Text variant="captionStrong" color="textBrand">{kind}</Text>
          <Text variant="bodyMediumStrong">{title}</Text>
          <Text variant="bodySmall" color="textSecondary">{body}</Text>
        </View>
      </View>
      {children}
    </Pressable>
  );
}

export function TodayScreen() {
  const { colors } = useTheme();
  const chrome = useChrome();
  const nav = useNav();
  const [chip, setChip] = useState(0);
  const p = TODAY.payout;
  return (
    <ScrollView
      showsVerticalScrollIndicator={false}
      contentContainerStyle={{ paddingTop: chrome.top + 12, paddingBottom: chrome.tabBar + 24, paddingHorizontal: 24 }}
    >
      <View style={styles.col}>
        <View style={styles.head}>
          <View>
            <Text variant="titleXL">{TODAY.greeting[0]}</Text>
            <Text variant="titleXL">{TODAY.greeting[1]}</Text>
          </View>
          <Pressable
            accessibilityRole="button"
            accessibilityLabel="New listing"
            onPress={() => nav.go('new-listing')}
            style={[styles.plus, { borderColor: colors.borderDefault }]}
          >
            <Icon name="plus" size={20} color={colors.iconPrimary} />
          </Pressable>
        </View>

        <View style={[styles.payout, { backgroundColor: colors.bgInverse }]}>
          <Glow />
          <Text variant="captionRegular" color="textTertiary" style={styles.pCaption}>{p.caption}</Text>
          <Text variant="titleXL" color="textInverse" style={styles.pAmount}>{p.amount}</Text>
          <Text variant="bodySmall" color="textInverse" style={styles.pFoot}>{p.foot}</Text>
          {TODAY.bars.map((h, i) => (
            <View
              key={i}
              style={[
                styles.bar,
                { left: 236 + i * 16, height: h, top: 100 - h, backgroundColor: colors.textInverse },
                i !== 5 && { opacity: 0.35 },
              ]}
            />
          ))}
        </View>

        <View style={styles.chips}>
          {TODAY.chips.map((c, i) => (
            <Chip key={c} label={c} state={chip === i ? 'Selected' : 'Default'} onPress={() => setChip(i)} />
          ))}
        </View>

        <Card kind="OFFERS" {...TODAY.offers} onPress={() => nav.goTab('offers')}>
          <View style={styles.btns}>
            <Button label="Review offers" variant="Dark" size="Small" onPress={() => nav.goTab('offers')} />
            <Button label="Counter ₹60,000" variant="Secondary" size="Small" onPress={() => nav.goTab('offers')} />
          </View>
        </Card>
        <Card kind="PICKUP" {...TODAY.pickup} />
        <Card kind="DRAFT" {...TODAY.draft} onPress={() => nav.go('new-listing')}>
          <View style={styles.btns}>
            <Button label="Continue" variant="Secondary" size="Small" onPress={() => nav.go('new-listing')} />
          </View>
        </Card>
      </View>
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  col: { gap: 20, width: 354 },
  head: { flexDirection: 'row', alignItems: 'flex-start', justifyContent: 'space-between' },
  plus: { width: 40, height: 40, borderRadius: radius.full, borderWidth: 1, alignItems: 'center', justifyContent: 'center' },
  payout: { width: 354, height: 124, borderRadius: radius.xl, overflow: 'hidden' },
  glow: { position: 'absolute', left: 160, top: -110 },
  pCaption: { position: 'absolute', left: 20, top: 20 },
  pAmount: { position: 'absolute', left: 20, top: 38 },
  pFoot: { position: 'absolute', left: 20, top: 84 },
  bar: { position: 'absolute', width: 10, borderRadius: 3 },
  chips: { flexDirection: 'row', gap: 8 },
  card: { borderWidth: 1, borderRadius: radius.xl, padding: 16, gap: 14, width: 354 },
  cardTop: { flexDirection: 'row', alignItems: 'center', gap: 14 },
  thumb: { width: 56, height: 56, borderRadius: 12 },
  cardText: { flex: 1, minWidth: 1, gap: 2 },
  btns: { flexDirection: 'row', gap: 8 },
});
