import 'package:flutter/widgets.dart';

import '../../app/chrome.dart';
import '../../components/components.dart';
import '../../theme/theme.dart';

/// Header of Figma 03–06: back arrow, 4-segment progress, Skip. Returns Stack children.
List<Widget> stepHeader(BuildContext context, {required int step, required VoidCallback onBack, required VoidCallback onSkip}) {
  final c = context.colors;
  final ch = Chrome.of(context);
  return [
    Positioned(
      left: 24,
      top: ch.y(74),
      width: 22,
      height: 22,
      child: Tap(
        onPress: onBack,
        semanticLabel: 'Back',
        hitSlop: 12,
        child: VIcon('arrow-left', size: 22, color: c.iconPrimary),
      ),
    ),
    Positioned(
      left: 72,
      top: ch.y(84),
      child: Row(
        children: gapped(6, [
          for (var i = 1; i <= 4; i++)
            Container(
              width: 60,
              height: 4,
              decoration: BoxDecoration(
                color: i <= step ? c.bgInverse : c.bgTertiary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
        ], horizontal: true),
      ),
    ),
    Positioned(
      right: 24,
      top: ch.y(74),
      child: Tap(
        onPress: onSkip,
        hitSlop: 12,
        child: VText('Skip', variant: T.bodyMediumStrong, color: c.textSecondary, underline: true),
      ),
    ),
  ];
}

/// Variant C header: 24px back arrow, 2-segment progress (258 wide), 13px Skip.
List<Widget> stepHeaderC(BuildContext context, {required int filled, required VoidCallback onBack, required VoidCallback onSkip}) {
  final c = context.colors;
  final ch = Chrome.of(context);
  return [
    Positioned(
      left: 24,
      top: ch.y(74),
      child: Tap(onPress: onBack, semanticLabel: 'Back', hitSlop: 12, child: VIcon('arrow-left', size: 24, color: c.iconPrimary)),
    ),
    Positioned(
      left: 72,
      top: ch.y(84),
      width: 258,
      child: Row(children: [
        Expanded(
          child: Container(
            height: 4,
            decoration: BoxDecoration(color: c.textPrimary, borderRadius: BorderRadius.circular(2)),
          ),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Container(
            height: 4,
            decoration: BoxDecoration(
              color: filled >= 2 ? c.textPrimary : c.borderDefault,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ]),
    ),
    Positioned(
      right: 24,
      top: ch.y(73),
      child: Tap(onPress: onSkip, hitSlop: 12, child: const VText('Skip', variant: T.bodySmallStrong, underline: true)),
    ),
  ];
}

/// Title (28/32) + subtitle (14/20) block at Figma y 120, 354 wide.
Widget heading(BuildContext context, {required String title, required String subtitle, double gap = 8, double figmaTop = 120}) {
  final c = context.colors;
  return Positioned(
    left: 24,
    right: 24,
    top: Chrome.of(context).y(figmaTop),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      VText(title, variant: T.titleXL),
      SizedBox(height: gap),
      VText(subtitle, variant: T.bodyMedium, color: c.textSecondary),
    ]),
  );
}

/// Bottom-anchors a full-width (24px margins) block. `bottomEdge` = Figma bottom edge.
Widget bottomBlock(BuildContext context, {required double bottomEdge, required Widget child}) =>
    Positioned(left: 24, right: 24, bottom: Chrome.of(context).b(bottomEdge), child: child);

/// Underlined 14 semibold text link.
class TextLink extends StatelessWidget {
  const TextLink({super.key, required this.label, required this.onPress, this.variant = T.bodyMediumStrong});
  final String label;
  final VoidCallback onPress;
  final VType variant;

  @override
  Widget build(BuildContext context) =>
      Tap(onPress: onPress, hitSlop: 10, child: VText(label, variant: variant, underline: true));
}
