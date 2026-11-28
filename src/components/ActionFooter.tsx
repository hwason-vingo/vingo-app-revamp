// Figma: Action Footer (12:164) — Auction 12:143, Buy now 12:150, Offer 12:157. 402x112.
import React from 'react';
import { Pressable, StyleSheet, View } from 'react-native';
import { layout, useTheme } from '../theme';
import { Button } from './Button';
import { Text } from './Text';

export type ActionFooterType = 'Auction' | 'Buy now' | 'Offer';

export interface ActionFooterProps {
  type?: ActionFooterType;
  price: string;
  note: string;
  urgency?: string;
  /** Override CTA label (defaults: Place bid / Buy now / Make offer). */
  actionLabel?: string;
  onActionPress?: () => void;
  /** When provided the price is underlined and tappable (price breakdown). */
  onPricePress?: () => void;
  disabled?: boolean;
  width?: number;
}

const LABEL: Record<ActionFooterType, string> = {
  Auction: 'Place bid', 'Buy now': 'Buy now', Offer: 'Make offer',
};

export function ActionFooter({
  type = 'Auction', price, note, urgency, actionLabel, onActionPress, onPricePress, disabled,
  width = layout.frameWidth,
}: ActionFooterProps) {
  const { colors } = useTheme();
  return (
    <View style={[styles.root, { width, backgroundColor: colors.bgPrimary, borderTopColor: colors.borderSubtle }]}>
      <View style={styles.texts}>
        <Pressable disabled={!onPricePress} onPress={onPricePress}>
          <Text variant="priceLarge" style={onPricePress ? styles.underline : undefined}>{price}</Text>
        </Pressable>
        <Text variant="bodySmall">{note}</Text>
        {urgency ? (
          <Text variant="captionStrong" color={type === 'Auction' ? 'textLive' : 'textSecondary'}>{urgency}</Text>
        ) : null}
      </View>
      <Button
        label={actionLabel ?? LABEL[type]}
        variant={type === 'Offer' ? 'Dark' : 'Primary'}
        size="Large"
        disabled={disabled}
        onPress={onActionPress}
        style={styles.cta}
      />
    </View>
  );
}

const styles = StyleSheet.create({
  root: {
    height: 112, borderTopWidth: 1, paddingTop: 14, paddingBottom: layout.homeIndicatorHeight, paddingHorizontal: 24,
    flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between',
  },
  texts: { gap: 2 },
  underline: { textDecorationLine: 'underline' },
  cta: { minWidth: 148, alignSelf: 'center' },
});
