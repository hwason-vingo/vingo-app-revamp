/** Figma: "Quick switch · long-press Profile" (18:182). Explore (Shell base) is dimmed by the scrim. */
import React from 'react';
import { Pressable, StyleSheet, View } from 'react-native';
import { useChrome } from '../../app/chrome';
import { useNav } from '../../app/nav';
import { Icon } from '../../icons/Icon';
import { TabBar, Text } from '../../components';
import { radius, shadow, useTheme } from '../../theme';
import { QUICK_SWITCH } from './data';

function Row({ icon, title, sub, subColor, selected, onPress }: {
  icon: 'search' | 'tag'; title: string; sub: string; subColor: 'textSecondary' | 'textLive'; selected: boolean; onPress: () => void;
}) {
  const { colors } = useTheme();
  return (
    <Pressable onPress={onPress} style={styles.row}>
      <View style={[styles.iconBox, { backgroundColor: selected ? colors.bgBrandSubtle : colors.bgSecondary }]}>
        <Icon name={icon} size={20} color={selected ? colors.iconBrand : colors.iconPrimary} />
      </View>
      <View style={styles.rowText}>
        <Text variant="bodyMediumStrong">{title}</Text>
        <Text variant="captionRegular" color={subColor} style={styles.nowrap}>{sub}</Text>
      </View>
      {selected ? <Icon name="check" size={20} color={colors.iconBrand} /> : null}
    </Pressable>
  );
}

export function QuickSwitchOverlay() {
  const { colors } = useTheme();
  const chrome = useChrome();
  const nav = useNav();
  const mode = nav.state.mode;
  return (
    <View style={StyleSheet.absoluteFill} pointerEvents="box-none">
      <Pressable
        accessibilityLabel="Close"
        onPress={() => nav.closeLayer()}
        style={[styles.scrim, { backgroundColor: colors.bgScrim, bottom: chrome.tabBar }]}
      />
      <View style={[styles.menuWrap, { bottom: chrome.tabBar + 12 }]} pointerEvents="box-none">
        <View style={[styles.hint, { backgroundColor: colors.bgInverse }]}>
          <Text variant="captionStrong" color="textInverse">{QUICK_SWITCH.hint}</Text>
        </View>
        <View style={[styles.menu, shadow('floating'), { backgroundColor: colors.bgPrimary }]}>
          <Text variant="captionStrong" color="textSecondary" style={styles.menuTitle}>{QUICK_SWITCH.title}</Text>
          <Row icon="search" title={QUICK_SWITCH.buying.label} sub={QUICK_SWITCH.buying.sub} subColor="textSecondary"
            selected={mode === 'buying'} onPress={() => nav.switchMode('buying')} />
          <Row icon="tag" title={QUICK_SWITCH.selling.label} sub={QUICK_SWITCH.selling.sub} subColor="textLive"
            selected={mode === 'selling'} onPress={() => nav.switchMode('selling')} />
        </View>
      </View>
      <View style={styles.tabBar}>
        <TabBar
          mode={mode === 'buying' ? 'Buying' : 'Selling'}
          active="profile"
          badges={{ bids: mode === 'buying', offers: mode === 'selling' }}
          showHomeIndicator={chrome.fake}
          onTabPress={(id) => nav.goTab(id)}
        />
      </View>
      <View pointerEvents="none" style={[styles.ring, { bottom: chrome.tabBar - 54, backgroundColor: colors.bgBrand }]} />
    </View>
  );
}

const styles = StyleSheet.create({
  scrim: { position: 'absolute', top: 0, left: 0, right: 0 },
  menuWrap: { position: 'absolute', left: 114, width: 272 },
  hint: { position: 'absolute', left: 106, top: -38, paddingHorizontal: 12, paddingVertical: 6, borderRadius: radius.full },
  menu: { paddingVertical: 8, borderRadius: radius.xl },
  menuTitle: { paddingLeft: 20, paddingTop: 8, paddingBottom: 4 },
  row: { flexDirection: 'row', alignItems: 'center', gap: 14, paddingHorizontal: 20, paddingVertical: 12 },
  iconBox: { width: 40, height: 40, borderRadius: radius.md, alignItems: 'center', justifyContent: 'center' },
  nowrap: { whiteSpace: 'nowrap' } as object,
  rowText: { flex: 1, minWidth: 1 },
  tabBar: { position: 'absolute', left: 0, right: 0, bottom: 0 },
  ring: { position: 'absolute', right: 20, width: 56, height: 56, borderRadius: 28, opacity: 0.14 },
});
