import React, { useMemo } from 'react';
import { Linking, Pressable, ScrollView, Switch, View } from 'react-native';
import { Button, Text } from '../components';
import { Icon } from '../icons/Icon';
import { radius, useTheme } from '../theme';
import { useChrome } from './chrome';
import { SCREENS } from './registry';
import type { ScreenId } from './ids';

export const FIGMA_FILE = '5O9okqX3nC2RU5GPTQ0YRO';
export const figmaUrl = (nodeId: string) => `https://www.figma.com/design/${FIGMA_FILE}/Vingo?node-id=${nodeId.replace(':', '-')}`;

/**
 * Designer review index: every Figma frame, its node id, and a one-tap jump to it.
 * Open on launch; reopen from the web side panel or the dev menu ("Screen gallery").
 */
export function Gallery({ onOpen, onRun }: { onOpen: (id: ScreenId) => void; onRun: () => void }) {
  const { colors, isDark, setScheme } = useTheme();
  const { top } = useChrome();
  const groups = useMemo(() => {
    const m = new Map<string, typeof SCREENS>();
    SCREENS.forEach((s) => m.set(s.group, [...(m.get(s.group) ?? []), s]));
    return [...m.entries()];
  }, []);

  return (
    <ScrollView style={{ flex: 1, backgroundColor: colors.bgSecondary }} contentContainerStyle={{ paddingTop: top + 12, paddingBottom: 48, paddingHorizontal: 24, gap: 24 }}>
      <View style={{ gap: 4 }}>
        <Text variant="titleXL">Vingo</Text>
        <Text variant="bodySmall" color="textSecondary">Design review build · {SCREENS.length} screens mapped to Figma file {FIGMA_FILE.slice(0, 6)}…</Text>
      </View>

      <Button label="Run the app from the start" variant="Primary" size="Large" fullWidth onPress={onRun} />

      <View style={{ flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', backgroundColor: colors.bgPrimary, borderRadius: radius.lg, padding: 16 }}>
        <Text variant="bodyMediumStrong">Dark mode</Text>
        <Switch value={isDark} onValueChange={(v) => setScheme(v ? 'dark' : 'light')} trackColor={{ true: colors.bgBrand }} />
      </View>

      {groups.map(([group, items]) => (
        <View key={group} style={{ gap: 8 }}>
          <Text variant="captionBadge" color="textSecondary" style={{ textTransform: 'uppercase', letterSpacing: 0.6 }}>{group}</Text>
          <View style={{ backgroundColor: colors.bgPrimary, borderRadius: radius.lg, overflow: 'hidden' }}>
            {items.map((s, i) => (
              <Pressable key={s.id} onPress={() => onOpen(s.id)}
                style={{ padding: 16, flexDirection: 'row', alignItems: 'center', gap: 12, borderTopWidth: i ? 1 : 0, borderTopColor: colors.borderSubtle }}>
                <View style={{ flex: 1, gap: 2 }}>
                  <Text variant="bodyMediumStrong">{s.title}</Text>
                  <Text variant="captionRegular" color="textSecondary">{s.figmaFrame} · {s.figmaNodeId} · {s.kind}</Text>
                </View>
                <Pressable hitSlop={10} onPress={() => Linking.openURL(figmaUrl(s.figmaNodeId))}>
                  <Text variant="captionStrong" color="textBrand">Figma ↗</Text>
                </Pressable>
                <Icon name="chevron-right" size={18} color={colors.iconTertiary} />
              </Pressable>
            ))}
          </View>
        </View>
      ))}
    </ScrollView>
  );
}
