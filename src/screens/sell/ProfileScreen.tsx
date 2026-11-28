/** Figma: "Profile · buying, with switch" (18:2). Shared by both modes; the pill flips the mode. */
import React from 'react';
import { Image, Pressable, ScrollView, StyleSheet, View } from 'react-native';
import { objects3d } from '../../assets/images';
import { useChrome } from '../../app/chrome';
import { useNav } from '../../app/nav';
import { Icon } from '../../icons/Icon';
import { ListRow, ModeSwitch, SellerCard, Text } from '../../components';
import { radius, shadow, useTheme } from '../../theme';
import { PROFILE } from './data';

function Tile({ label, object }: { label: string; object: keyof typeof objects3d }) {
  const { colors } = useTheme();
  return (
    <View style={[styles.tile, shadow('card'), { backgroundColor: colors.bgPrimary }]}>
      <Image source={objects3d[object]} style={styles.tileImg} resizeMode="contain" />
      <Text variant="bodyMediumStrong" style={styles.tileLabel}>{label}</Text>
    </View>
  );
}

export function ProfileScreen() {
  const { colors } = useTheme();
  const chrome = useChrome();
  const nav = useNav();
  const selling = nav.state.mode === 'selling';
  return (
    <View style={styles.fill}>
      <ScrollView
        showsVerticalScrollIndicator={false}
        contentContainerStyle={{ paddingTop: chrome.top + 12, paddingBottom: chrome.tabBar + 96, paddingHorizontal: 24 }}
      >
        <View style={styles.col}>
          <View style={styles.head}>
            <Text variant="titleXL">Profile</Text>
            <View style={[styles.bell, { borderColor: colors.borderDefault }]}>
              <Icon name="bell" size={20} color={colors.iconPrimary} />
            </View>
          </View>
          <SellerCard name={PROFILE.name} tagline={PROFILE.tagline} avatar="arjun" stats={PROFILE.stats} />
          <View style={styles.tiles}>
            <Tile label="Past purchases" object="laptop" />
            <Tile label="Saved searches" object="phone" />
          </View>
          <View style={[styles.promo, { backgroundColor: colors.surfacePeach }]}>
            <Text variant="bodyLargeStrong" style={styles.promoTitle}>{PROFILE.promo.title}</Text>
            <Text variant="bodySmall" color="textSecondary" style={styles.promoBody}>{PROFILE.promo.body}</Text>
            <Image source={objects3d.camera} style={styles.promoImg} resizeMode="contain" />
          </View>
          <View>
            {PROFILE.rows.map((r) => (
              <ListRow key={r.label} label={r.label} iconName={r.icon} />
            ))}
          </View>
        </View>
      </ScrollView>
      <View pointerEvents="box-none" style={[styles.pill, { bottom: chrome.tabBar + 20 }]}>
        <ModeSwitch
          label={selling ? 'Switch to buying' : 'Switch to selling'}
          onPress={() => nav.switchMode(selling ? 'buying' : 'selling')}
        />
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  fill: { flex: 1 },
  col: { gap: 20, width: 354 },
  head: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
  bell: { width: 40, height: 40, borderRadius: radius.full, borderWidth: 1, alignItems: 'center', justifyContent: 'center' },
  tiles: { flexDirection: 'row', gap: 12 },
  tile: { width: 171, height: 140, borderRadius: radius.xl, overflow: 'hidden', alignItems: 'center' },
  tileImg: { width: 84, height: 94.5, marginTop: 4, mixBlendMode: 'multiply' },
  tileLabel: { position: 'absolute', top: 106 },
  promo: { width: 354, height: 112, borderRadius: radius.xl, overflow: 'hidden' },
  promoTitle: { position: 'absolute', left: 20, top: 20, width: 220 },
  promoBody: { position: 'absolute', left: 20, top: 46, width: 220 },
  promoImg: { position: 'absolute', left: 246, top: 4, width: 100, height: 112.5, mixBlendMode: 'multiply' },
  pill: { position: 'absolute', left: 0, right: 0, alignItems: 'center' },
});
