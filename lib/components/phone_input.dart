// Figma: Input / Phone (11:152) — Default 11:113 / Focused 11:126 / Error 11:139. 354 wide.
// Country row stacked over a real phone text field in one bordered box, helper line below.
import 'package:flutter/material.dart' show TextSelectionTheme, TextSelectionThemeData;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../icons/icon.dart';
import '../theme/theme.dart';
import '../ui/primitives.dart';

enum PhoneInputState { normal, focused, error }

class PhoneInput extends StatefulWidget {
  const PhoneInput({
    super.key,
    this.value,
    this.onChangeText,
    this.state,
    this.error,
    this.helper = "We'll text you a code to confirm it's you.",
    this.countryLabel = 'Country / region',
    this.country = 'India (+91)',
    this.onPressCountry,
  });
  final String? value;
  final ValueChanged<String>? onChangeText;

  /// Force a visual state (for showcases); otherwise derived from focus + `error`.
  final PhoneInputState? state;

  /// Error message; when set the field renders the Error state.
  final String? error;
  final String helper, countryLabel, country;
  final VoidCallback? onPressCountry;

  @override
  State<PhoneInput> createState() => _PhoneInputState();
}

class _PhoneInputState extends State<PhoneInput> {
  late final TextEditingController _ctrl = TextEditingController(text: widget.value ?? '');
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(PhoneInput old) {
    super.didUpdateWidget(old);
    if (widget.value != null && widget.value != _ctrl.text) _ctrl.text = widget.value!;
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final current = widget.state ??
        (widget.error != null
            ? PhoneInputState.error
            : _focus.hasFocus
                ? PhoneInputState.focused
                : PhoneInputState.normal);
    final isError = current == PhoneInputState.error;
    final message = isError ? (widget.error ?? 'That number looks short. Check and try again.') : widget.helper;

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      // no clip: in Figma the Focused 2px frame keeps square corners over the rounded 1px field border
      Container(
        decoration: BoxDecoration(
          color: c.bgPrimary,
          borderRadius: BorderRadius.circular(Radii.md),
          border: Border.all(color: isError ? c.borderError : c.borderDefault),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
          Tap(
            onPress: widget.onPressCountry,
            button: widget.onPressCountry != null,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  VText(widget.countryLabel, variant: T.captionRegular, color: c.textSecondary),
                  VText(widget.country, variant: T.bodyLarge),
                ]),
                VIcon('chevron-down', size: 20, color: c.iconPrimary),
              ]),
            ),
          ),
          Container(height: 1, color: c.borderDefault),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            // Figma Focused: 2px border sits inside the field, in addition to the 10px padding (frame is 64 tall)
            decoration: current == PhoneInputState.focused
                ? BoxDecoration(border: Border.all(color: c.borderStrong, width: 2))
                : null,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
              VText('Phone number', variant: T.captionRegular, color: c.textSecondary),
              SizedBox(
                height: 24,
                child: TextSelectionTheme(
                  data: TextSelectionThemeData(
                    cursorColor: c.borderBrand,
                    selectionColor: c.borderBrand.withValues(alpha: 0.3),
                    selectionHandleColor: c.borderBrand,
                  ),
                  child: EditableText(
                    controller: _ctrl,
                    focusNode: _focus,
                    style: T.bodyLarge.style(c.textPrimary),
                    cursorColor: c.borderBrand,
                    backgroundCursorColor: c.borderDefault,
                    selectionColor: c.borderBrand.withValues(alpha: 0.3),
                    keyboardType: TextInputType.phone,
                    autofillHints: const [AutofillHints.telephoneNumber],
                    onChanged: widget.onChangeText,
                    inputFormatters: const <TextInputFormatter>[],
                  ),
                ),
              ),
            ]),
          ),
        ]),
      ),
      const SizedBox(height: 8),
      VText(message, variant: T.captionRegular, color: isError ? c.textError : c.textSecondary),
    ]);
  }
}

/// A bare single-line text field in Body/Large (used by the pincode field).
class BareTextField extends StatefulWidget {
  const BareTextField({super.key, required this.value, required this.onChanged, this.semanticLabel});
  final String value;
  final ValueChanged<String> onChanged;
  final String? semanticLabel;

  @override
  State<BareTextField> createState() => _BareTextFieldState();
}

class _BareTextFieldState extends State<BareTextField> {
  late final TextEditingController _ctrl = TextEditingController(text: widget.value);
  final FocusNode _focus = FocusNode();

  @override
  void didUpdateWidget(BareTextField old) {
    super.didUpdateWidget(old);
    if (widget.value != _ctrl.text) _ctrl.text = widget.value;
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: widget.semanticLabel,
      textField: true,
      child: SizedBox(
        height: 24,
        child: EditableText(
          controller: _ctrl,
          focusNode: _focus,
          style: T.bodyLarge.style(c.textPrimary),
          cursorColor: c.borderBrand,
          backgroundCursorColor: c.borderDefault,
          selectionColor: c.borderBrand.withValues(alpha: 0.3),
          onChanged: widget.onChanged,
        ),
      ),
    );
  }
}
