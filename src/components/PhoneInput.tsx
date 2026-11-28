/**
 * Figma: Input / Phone (11:152) — Default 11:113 / Focused 11:126 / Error 11:139. 354 wide.
 * Country row stacked over a real phone TextInput in one bordered box, helper line below.
 */
import React, { useState } from 'react';
import { Pressable, StyleSheet, TextInput, View, type StyleProp, type ViewStyle } from 'react-native';
import { Icon } from '../icons/Icon';
import { fontFamily, radius, typography, useTheme } from '../theme';
import { Text } from './Text';

export type PhoneInputState = 'Default' | 'Focused' | 'Error';

export interface PhoneInputProps {
  value?: string;
  onChangeText?: (text: string) => void;
  /** Force a visual state (for showcases); otherwise derived from focus + `error`. */
  state?: PhoneInputState;
  /** Error message; when set the field renders the Error state. */
  error?: string;
  helper?: string;
  countryLabel?: string;
  country?: string;
  onPressCountry?: () => void;
  onFocus?: () => void;
  onBlur?: () => void;
  style?: StyleProp<ViewStyle>;
}

export function PhoneInput({
  value,
  onChangeText,
  state,
  error,
  helper = "We'll text you a code to confirm it's you.",
  countryLabel = 'Country / region',
  country = 'India (+91)',
  onPressCountry,
  onFocus,
  onBlur,
  style,
}: PhoneInputProps) {
  const { colors } = useTheme();
  const [focus, setFocus] = useState(false);
  const current: PhoneInputState = state ?? (error ? 'Error' : focus ? 'Focused' : 'Default');
  const message = current === 'Error' ? (error ?? 'That number looks short. Check and try again.') : helper;
  const t = typography.bodyLarge;

  return (
    <View style={[styles.root, style]}>
      <View
        style={[
          styles.field,
          {
            backgroundColor: colors.bgPrimary,
            borderColor: current === 'Error' ? colors.borderError : colors.borderDefault,
          },
        ]}
      >
        <Pressable onPress={onPressCountry} style={styles.row}>
          <View>
            <Text variant="captionRegular" color="textSecondary">
              {countryLabel}
            </Text>
            <Text variant="bodyLarge">{country}</Text>
          </View>
          <Icon name="chevron-down" size={20} color={colors.iconPrimary} />
        </Pressable>
        <View style={{ height: 1, backgroundColor: colors.borderDefault }} />
        <View
          style={[
            styles.row,
            { alignItems: 'flex-start', flexDirection: 'column' },
            // Figma Focused: 2px border sits inside the field, in addition to the 10px padding (frame is 64 tall)
            current === 'Focused' && { borderWidth: 2, borderColor: colors.borderStrong },
          ]}
        >
          <Text variant="captionRegular" color="textSecondary">
            Phone number
          </Text>
          <TextInput
            value={value}
            onChangeText={onChangeText}
            keyboardType="phone-pad"
            textContentType="telephoneNumber"
            autoComplete="tel"
            selectionColor={colors.borderBrand}
            onFocus={() => {
              setFocus(true);
              onFocus?.();
            }}
            onBlur={() => {
              setFocus(false);
              onBlur?.();
            }}
            style={{
              alignSelf: 'stretch',
              height: 24,
              padding: 0,
              margin: 0,
              color: colors.textPrimary,
              fontFamily: fontFamily[t.weight],
              fontSize: t.fontSize,
              lineHeight: t.lineHeight,
            }}
          />
        </View>
      </View>
      <Text variant="captionRegular" color={current === 'Error' ? 'textError' : 'textSecondary'}>
        {message}
      </Text>
    </View>
  );
}

const styles = StyleSheet.create({
  root: { width: 354, gap: 8 },
  // no overflow clip: in Figma the Focused 2px frame keeps square corners over the rounded 1px field border
  field: { borderWidth: 1, borderRadius: radius.md },
  row: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', paddingHorizontal: 16, paddingVertical: 10 },
});
