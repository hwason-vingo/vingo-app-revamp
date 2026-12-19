import React from 'react';
import { Pressable, StyleSheet, Text, View, type ViewStyle } from 'react-native';
import { SvgXml } from 'react-native-svg';
import { homeIcons, type HomeIconName } from './icons';
import { F, H, t } from './tokens';

export function HomeIcon({ name, size, width, height }: { name: HomeIconName; size?: number; width?: number; height?: number }) {
  return <SvgXml xml={homeIcons[name]} width={width ?? size} height={height ?? size} />;
}

/** Home/Section header — title (+ optional subtitle) and either a round arrow action or a "See all" link. */
export function SectionHeader({
  title,
  subtitle,
  action = 'arrow',
  titleStyle,
  subtitleGap = H.section.titleGap,
}: {
  title: string;
  subtitle?: string;
  action?: 'arrow' | 'link' | 'none';
  titleStyle?: object;
  subtitleGap?: number;
}) {
  return (
    <View style={styles.head}>
      <View style={{ gap: subtitleGap, flexShrink: 1 }}>
        <Text style={[styles.title, titleStyle]} numberOfLines={1}>{title}</Text>
        {subtitle ? <Text style={styles.subtitle} numberOfLines={1}>{subtitle}</Text> : null}
      </View>
      {action === 'arrow' && (
        <Pressable accessibilityRole="button" accessibilityLabel={`Open ${title}`} style={styles.action}>
          <HomeIcon name="arrowRight18" size={18} />
        </Pressable>
      )}
      {action === 'link' && (
        <Pressable accessibilityRole="link" hitSlop={10}>
          <Text style={styles.link}>See all</Text>
        </Pressable>
      )}
    </View>
  );
}

export function Section({ children, gap = H.section.stackGap, style }: { children: React.ReactNode; gap?: number; style?: ViewStyle }) {
  return <View style={[{ gap, backgroundColor: H.section.bg }, style]}>{children}</View>;
}

const styles = StyleSheet.create({
  head: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', paddingHorizontal: H.section.paddingX },
  title: t(F.pjs.bold, 20, H.section.title),
  subtitle: t(F.pjs.medium, 13, H.section.subtitle),
  link: t(F.pjs.bold, 13, H.section.link),
  action: { width: 34, height: 34, borderRadius: 999, backgroundColor: H.section.actionBg, alignItems: 'center', justifyContent: 'center' },
});
