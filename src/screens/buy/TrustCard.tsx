// Figma: "Trust card" (15:322) — 354x148 white card, copy + Learn how button + watch illustration + verified icon.
import React from 'react';
import { Image, StyleSheet, View } from 'react-native';
import { objects3d } from '../../assets/images';
import { Button, Text } from '../../components';
import { Icon } from '../../icons/Icon';
import { radius, shadow, useTheme } from '../../theme';

export function TrustCard({ onPress }: { onPress?: () => void }) {
  const { colors } = useTheme();
  return (
    <View style={[styles.card, { backgroundColor: colors.bgPrimary }, shadow('card')]}>
      <Text variant="bodyLargeStrong" style={styles.copy}>Every item is re-verified by Vingo before it ships</Text>
      <Button label="Learn how" variant="Tertiary" size="Small" onPress={onPress} style={styles.button} />
      <Image source={objects3d.watch} resizeMode="contain" style={styles.watch} />
      <View style={styles.verified}>
        <Icon name="verified" size={28} color={colors.iconBrand} />
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  card: { width: 354, height: 148, borderRadius: radius.xl, overflow: 'hidden' },
  copy: { position: 'absolute', left: 24, top: 24, width: 200 },
  button: { position: 'absolute', left: 24, top: 92 },
  watch: { position: 'absolute', left: 228, top: 14, width: 112, height: 126, mixBlendMode: 'multiply' },
  verified: { position: 'absolute', left: 300, top: 96, width: 28, height: 28 },
});
