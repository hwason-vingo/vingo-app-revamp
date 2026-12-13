// Figma "02 Log in" 13:60 and "C · 02 Log in" 41:178 (variant C: 28/32 headline, subtle rules, tertiary "or").
// No OTP frame exists in Figma, so every "Continue" goes straight to the next step.
import 'package:flutter/widgets.dart';

import '../../app/chrome.dart';
import '../../app/nav.dart';
import '../../app/types.dart';
import '../../components/components.dart';
import '../../theme/theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.variantC = false});
  final bool variantC;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String _phone = '98450 12345';

  @override
  Widget build(BuildContext context) {
    final nav = Nav.of(context);
    final c = context.colors;
    final ch = Chrome.of(context);
    final isC = widget.variantC;
    void next() => nav.go(isC ? S.interestsC : S.intent);
    void close() => nav.go(isC ? S.welcomeC : S.welcome);
    final rule = isC ? c.borderSubtle : c.borderDefault;

    return ScreenFrame(
      child: Stack(children: [
        // header: close + "Log in or sign up"
        Positioned(
          left: 0,
          right: 0,
          top: ch.y(62),
          height: 56,
          child: DecoratedBox(
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.borderSubtle))),
            child: Stack(children: [
              Positioned(
                left: 0,
                right: 0,
                top: 16,
                child: const Center(child: VText('Log in or sign up', variant: T.bodyLargeStrong)),
              ),
              Positioned(
                left: 24,
                top: 18,
                child: Tap(
                  onPress: close,
                  semanticLabel: 'Close',
                  hitSlop: 12,
                  child: VIcon('close', size: 20, color: c.iconPrimary),
                ),
              ),
            ]),
          ),
        ),
        Positioned(
          left: 24,
          top: ch.y(isC ? 144 : 142),
          child: VText('Welcome to Vingo', variant: isC ? T.titleXL : T.titleLarge),
        ),
        Positioned(
          left: 24,
          right: 24,
          top: ch.y(isC ? 192 : 190),
          child: PhoneInput(
            state: PhoneInputState.focused,
            value: _phone,
            onChangeText: (v) => setState(() => _phone = v),
          ),
        ),
        Positioned(
          left: 24,
          right: 24,
          top: ch.y(isC ? 359 : 361),
          child: VButton(label: 'Continue', fullWidth: true, onPress: next),
        ),
        // "or" divider
        Positioned(
          left: 24,
          right: 24,
          top: ch.y(isC ? 431 : 437),
          child: Row(children: [
            Expanded(child: Container(height: 1, color: rule)),
            SizedBox(width: isC ? 12 : 16),
            VText('or', variant: T.captionRegular, color: isC ? c.textTertiary : c.textSecondary),
            SizedBox(width: isC ? 12 : 16),
            Expanded(child: Container(height: 1, color: rule)),
          ]),
        ),
        Positioned(
          left: 24,
          right: 24,
          top: ch.y(isC ? 463 : 473),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: gapped(isC ? 8 : 20, [
              VButton(label: 'Continue with Apple', variant: ButtonVariant.secondary, fullWidth: true, onPress: next),
              VButton(label: 'Continue with Google', variant: ButtonVariant.secondary, fullWidth: true, onPress: next),
              VButton(label: 'Continue with email', variant: ButtonVariant.secondary, fullWidth: true, onPress: next),
            ]),
          ),
        ),
        Positioned(
          left: 24,
          right: 24,
          top: isC ? ch.y(671) : null,
          bottom: isC ? null : ch.b(812),
          child: VText(
            "By continuing, you agree to Vingo's Terms of Service and Buyer & Seller Policy, and acknowledge the Privacy Policy.",
            variant: T.captionRegular,
            color: c.textSecondary,
          ),
        ),
      ]),
    );
  }
}
