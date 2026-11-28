// Figma: "Won · on its way" 17:445 — stack page: item header, 5-step delivery timeline, payment row.
import React from 'react';
import { Image, Pressable, ScrollView, StyleSheet, View } from 'react-native';
import { photos } from '../../assets/images';
import { ScreenFrame, useChrome } from '../../app/chrome';
import { useNav } from '../../app/nav';
import { Badge, Button, Text } from '../../components';
import { Icon } from '../../icons/Icon';
import { radius, useTheme } from '../../theme';
import { WON } from './data';

type StepState = 'done' | 'current' | 'pending';

function Marker({ state }: { state: StepState }) {
  const { colors } = useTheme();
  if (state === 'done') {
    return (
      <View style={[styles.dot, { backgroundColor: colors.bgBrand, alignItems: 'center', justifyContent: 'center' }]}>
        <Icon name="check" size={14} color={colors.iconInverse} />
      </View>
    );
  }
  if (state === 'current') {
    return (
      <View style={[styles.dot, { borderWidth: 2, borderColor: colors.bgBrand, backgroundColor: colors.bgPrimary, alignItems: 'center', justifyContent: 'center' }]}>
        <View style={{ width: 10, height: 10, borderRadius: 5, backgroundColor: colors.bgBrand }} />
      </View>
    );
  }
  return <View style={[styles.dot, { borderWidth: 2, borderColor: colors.borderDefault, backgroundColor: colors.bgPrimary }]} />;
}

export function WonTrackingScreen() {
  const nav = useNav();
  const chrome = useChrome();
  const { colors } = useTheme();
  return (
    <ScreenFrame statusBar="Dark" homeIndicator style={styles.top}>
      <ScrollView
        showsVerticalScrollIndicator={false}
        contentContainerStyle={{ paddingTop: chrome.top + 12, paddingHorizontal: 24, paddingBottom: chrome.bottom + 56 + 16 + 24, gap: 20 }}
      >
        <Pressable accessibilityRole="button" accessibilityLabel="Back" onPress={nav.back} hitSlop={12} style={{ alignSelf: 'flex-start' }}>
          <Icon name="arrow-left" size={22} color={colors.iconPrimary} />
        </Pressable>
        <View style={styles.header}>
          <Image source={photos.camera} style={styles.photo} />
          <View style={{ flex: 1, minWidth: 1, gap: 4 }}>
            <Badge type="Deal" label={WON.badge} />
            <Text variant="titleSmall">{WON.title}</Text>
            <Text variant="bodySmall" color="textSecondary">{WON.eta}</Text>
          </View>
        </View>
        <View style={{ paddingTop: 8 }}>
          {WON.steps.map((s, i) => {
            const last = i === WON.steps.length - 1;
            const pending = s.state === 'pending';
            const next = WON.steps[i + 1];
            return (
              <View key={s.title} style={styles.step}>
                <View style={{ alignItems: 'center' }}>
                  <Marker state={s.state} />
                  {!last ? (
                    <View style={{ width: 2, height: 44, backgroundColor: next && next.state !== 'pending' ? colors.bgBrand : colors.bgTertiary }} />
                  ) : null}
                </View>
                <View style={{ paddingTop: 2, gap: 2 }}>
                  <Text variant={pending ? 'bodyMedium' : 'bodyMediumStrong'} color={pending ? 'textSecondary' : 'textPrimary'}>{s.title}</Text>
                  <Text variant="bodySmall" color="textSecondary">{s.sub}</Text>
                </View>
              </View>
            );
          })}
        </View>
        <View style={[styles.paid, { borderColor: colors.borderDefault }]}>
          <View style={{ gap: 2 }}>
            <Text variant="bodyMediumStrong">{WON.paid}</Text>
            <Text variant="captionRegular" color="textSecondary">{WON.paidNote}</Text>
          </View>
          <Pressable accessibilityRole="button">
            <Text variant="bodySmallStrong" style={{ textDecorationLine: 'underline' }}>Receipt</Text>
          </Pressable>
        </View>
      </ScrollView>
      <View style={[styles.bottom, { bottom: chrome.bottom + 16 }]}>
        <Button label="Message Priya" variant="Secondary" size="Large" fullWidth />
      </View>
    </ScreenFrame>
  );
}

const styles = StyleSheet.create({
  top: { zIndex: 10 },
  header: { flexDirection: 'row', alignItems: 'center', gap: 16 },
  photo: { width: 96, height: 96, borderRadius: radius.lg },
  step: { flexDirection: 'row', alignItems: 'flex-start', gap: 16 },
  dot: { width: 24, height: 24, borderRadius: 12 },
  paid: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', paddingHorizontal: 20, paddingVertical: 16, borderWidth: 1, borderRadius: radius.lg },
  bottom: { position: 'absolute', left: 24, right: 24 },
});
