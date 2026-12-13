import 'package:flutter/widgets.dart';
import 'package:path_drawing/path_drawing.dart';

import '../icons/icon.dart';
import '../theme/theme.dart';
import '../ui/primitives.dart';

// ── Button ─────────────────────────────────────────────────────────────────
// Figma: Button (6:57) — variants 6:27..6:55 (Variant × Size).
enum ButtonVariant { primary, dark, secondary, tertiary, link }

enum ButtonSize { large, medium, small }

class VButton extends StatelessWidget {
  const VButton({
    super.key,
    required this.label,
    this.variant = ButtonVariant.primary,
    this.size = ButtonSize.large,
    this.onPress,
    this.disabled = false,
    this.fullWidth = false,
    this.leadingIcon,
    this.trailingIcon,
    this.minWidth,
    this.semanticLabel,
  });

  final String label;
  final ButtonVariant variant;
  final ButtonSize size;
  final VoidCallback? onPress;
  final bool disabled;
  final bool fullWidth;
  final String? leadingIcon, trailingIcon;
  final double? minWidth;
  final String? semanticLabel;

  static const _height = {ButtonSize.large: 56.0, ButtonSize.medium: 48.0, ButtonSize.small: 36.0};
  static const _padX = {ButtonSize.large: 24.0, ButtonSize.medium: 20.0, ButtonSize.small: 16.0};

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final small = size == ButtonSize.small;
    final link = variant == ButtonVariant.link;

    Color bg(bool pressed) => switch (variant) {
          ButtonVariant.primary => pressed ? c.bgBrandPressed : c.bgBrand,
          ButtonVariant.dark => c.bgInverse,
          ButtonVariant.secondary => pressed ? c.bgSecondary : c.bgPrimary,
          ButtonVariant.tertiary => pressed ? c.borderDefault : c.bgTertiary,
          ButtonVariant.link => const Color(0x00000000),
        };
    final fg = variant == ButtonVariant.primary
        ? c.textOnBrand
        : variant == ButtonVariant.dark
            ? c.textInverse
            : c.textPrimary;
    final iconColor =
        variant == ButtonVariant.primary || variant == ButtonVariant.dark ? c.iconInverse : c.iconPrimary;
    final iconSize = small ? 16.0 : 20.0;
    final rounded = variant == ButtonVariant.secondary || variant == ButtonVariant.tertiary ? Radii.md : Radii.full;

    return Tap(
      onPress: onPress,
      disabled: disabled,
      semanticLabel: semanticLabel ?? label,
      builder: (context, pressed) {
        final opacity = disabled
            ? 0.4
            : variant == ButtonVariant.dark && pressed
                ? 0.85
                : link && pressed
                    ? 0.6
                    : 1.0;
        final row = Row(
          mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: gapped(8, [
            if (leadingIcon != null) VIcon(leadingIcon!, size: iconSize, color: iconColor),
            Flexible(
              child: VText(label,
                  variant: small ? T.labelButtonSmall : T.labelButton, color: fg, maxLines: 1, underline: link),
            ),
            if (trailingIcon != null) VIcon(trailingIcon!, size: iconSize, color: iconColor),
          ], horizontal: true),
        );
        return Opacity(
          opacity: opacity,
          child: Container(
            height: _height[size],
            constraints: minWidth != null ? BoxConstraints(minWidth: minWidth!) : null,
            padding: EdgeInsets.symmetric(horizontal: link ? 0 : _padX[size]!),
            decoration: BoxDecoration(
              color: bg(pressed),
              borderRadius: BorderRadius.circular(rounded),
              border: variant == ButtonVariant.secondary ? Border.all(color: c.borderStrong, width: 1) : null,
            ),
            alignment: fullWidth || minWidth != null ? Alignment.center : null,
            child: row,
          ),
        );
      },
    );
  }
}

// ── Chip ───────────────────────────────────────────────────────────────────
// Figma: Chip (6:62) — Default 6:58 / Selected 6:60.
class VChip extends StatelessWidget {
  const VChip({super.key, required this.label, this.selected = false, this.onPress});
  final String label;
  final bool selected;
  final VoidCallback? onPress;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Tap(
      onPress: onPress,
      builder: (context, pressed) => Opacity(
        opacity: pressed ? 0.85 : 1,
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: selected ? c.bgInverse : c.bgPrimary,
            borderRadius: BorderRadius.circular(Radii.full),
            border: selected ? null : Border.all(color: c.borderDefault, width: 1),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            VText(label, variant: T.labelChip, color: selected ? c.textInverse : c.textPrimary),
          ]),
        ),
      ),
    );
  }
}

// ── Badge ──────────────────────────────────────────────────────────────────
// Figma: Badge (6:85) — Verified 6:70, Live 6:72, Ending 6:76, Deal 6:81, Sold 6:83.
enum BadgeType { verified, live, ending, deal, sold }

class VBadge extends StatelessWidget {
  const VBadge({super.key, this.type = BadgeType.verified, this.label});
  final BadgeType type;

  /// Defaults per type: "Vingo verified", "Live", "Ending soon", "Deal", "Sold".
  final String? label;

  static const _defaultLabel = {
    BadgeType.verified: 'Vingo verified',
    BadgeType.live: 'Live',
    BadgeType.ending: 'Ending soon',
    BadgeType.deal: 'Deal',
    BadgeType.sold: 'Sold',
  };

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bg = switch (type) {
      BadgeType.sold => c.bgInverse,
      BadgeType.deal => c.bgBrandSubtle,
      BadgeType.live => c.bgLive,
      _ => c.bgPrimary,
    };
    final fg = switch (type) {
      BadgeType.verified => c.textPrimary,
      BadgeType.live => c.textOnBrand,
      BadgeType.ending => c.textLive,
      BadgeType.deal => c.textBrand,
      BadgeType.sold => c.textInverse,
    };
    final elevated = type == BadgeType.verified || type == BadgeType.ending;
    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(Radii.full),
        boxShadow: elevated ? shadow(Elevation.card) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: gapped(4, [
          if (type == BadgeType.live) VIcon('live-dot', size: 12, color: c.textOnBrand),
          if (type == BadgeType.ending) VIcon('clock', size: 14, color: c.iconLive),
          VText(label ?? _defaultLabel[type]!, variant: T.captionStrong, color: fg),
        ], horizontal: true),
      ),
    );
  }
}

// ── Toast ──────────────────────────────────────────────────────────────────
// Figma: Toast (6:112) — floating reassurance pill, h48.
class VToast extends StatelessWidget {
  const VToast({super.key, required this.message, this.icon = 'verified'});
  final String message;
  final String icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      height: 48,
      padding: const EdgeInsets.only(left: 16, right: 20),
      decoration: BoxDecoration(
        color: c.bgPrimary,
        borderRadius: BorderRadius.circular(Radii.full),
        boxShadow: shadow(Elevation.floating),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        VIcon(icon, size: 20, color: c.iconBrand),
        const SizedBox(width: 8),
        VText(message, variant: T.bodyMediumStrong),
      ]),
    );
  }
}

// ── Section Header ─────────────────────────────────────────────────────────
// Figma: Section Header (6:104) — 354x40, title + optional subtitle + round arrow.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.showSubtitle = true,
    this.showArrow = true,
    this.onArrowPress,
  });
  final String title;
  final String? subtitle;
  final bool showSubtitle, showArrow;
  final VoidCallback? onArrowPress;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return CenterOverflow(
      height: 40,
      child: Row(children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: gapped(2, [
              VText(title, variant: T.headingSection, maxLines: 1),
              if (showSubtitle && subtitle != null)
                VText(subtitle!, variant: T.bodySmall, color: c.textSecondary, maxLines: 1),
            ]),
          ),
        ),
        if (showArrow)
          Tap(
            onPress: onArrowPress,
            semanticLabel: 'See all $title',
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(color: c.bgTertiary, borderRadius: BorderRadius.circular(Radii.full)),
              alignment: Alignment.center,
              child: VIcon('arrow-right', size: 16, color: c.iconPrimary),
            ),
          ),
      ]),
    );
  }
}

// ── Home Indicator ─────────────────────────────────────────────────────────
// Figma: Home Indicator (6:25) — 402x34, 144x5 bar at top 21. Visual only.
class HomeIndicator extends StatelessWidget {
  const HomeIndicator({super.key, this.width = VLayout.frameWidth});
  final double width;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: SizedBox(
          width: width,
          height: VLayout.homeIndicatorHeight,
          child: Stack(alignment: Alignment.topCenter, children: [
            Positioned(
              top: 21,
              child: Container(
                width: 144,
                height: 5,
                decoration:
                    BoxDecoration(color: context.colors.bgInverse, borderRadius: BorderRadius.circular(3)),
              ),
            ),
          ]),
        ),
      );
}

// ── Status Bar ─────────────────────────────────────────────────────────────
// Figma: Status Bar (6:2 Dark / 6:13 Light) — 402x62 fake iOS status bar, visual only.
enum StatusBarStyle { dark, light }

class FakeStatusBar extends StatelessWidget {
  const FakeStatusBar({super.key, this.style = StatusBarStyle.dark, this.time = '9:41', this.width = VLayout.frameWidth});
  final StatusBarStyle style;
  final String time;
  final double width;

  @override
  Widget build(BuildContext context) {
    final ink = style == StatusBarStyle.light ? Neutral.n0 : context.colors.textPrimary;
    return IgnorePointer(
      child: SizedBox(
        width: width,
        height: VLayout.statusBarHeight,
        child: Stack(children: [
          Positioned(
            left: 52,
            top: 20,
            child: Text(time,
                style: TextStyle(fontFamily: kFontFamily, fontWeight: FontWeight.w600, fontSize: 17, color: ink)),
          ),
          // Indicators 78x14 at right (Figma: left 296, top 24 in a 402 frame → 28px from right)
          Positioned(
            right: 28,
            top: 24,
            child: SizedBox(width: 78, height: 14, child: CustomPaint(painter: _IndicatorsPainter(ink))),
          ),
        ]),
      ),
    );
  }
}

class _IndicatorsPainter extends CustomPainter {
  _IndicatorsPainter(this.ink);
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = ink;
    RRect rr(double x, double y, double w, double h, double r) =>
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r));
    // signal
    canvas.drawRRect(rr(0, 9, 3, 4, 1), fill);
    canvas.drawRRect(rr(5, 6, 3, 7, 1), fill);
    canvas.drawRRect(rr(10, 3, 3, 10, 1), fill);
    canvas.drawRRect(rr(15, 0, 3, 13, 1), fill);
    // wifi
    for (final d in const [
      'M33.5 12.2a1.4 1.4 0 1 0 0-2.8 1.4 1.4 0 0 0 0 2.8Z',
      'M29.6 7.6a5.5 5.5 0 0 1 7.8 0l-1.2 1.3a3.8 3.8 0 0 0-5.4 0l-1.2-1.3Z',
      'M26.6 4.7a9.7 9.7 0 0 1 13.8 0l-1.2 1.3a8 8 0 0 0-11.4 0l-1.2-1.3Z',
    ]) {
      canvas.drawPath(parseSvgPathData(d), fill);
    }
    // battery
    canvas.drawRRect(
      rr(50.5, 0.5, 24, 13, 4),
      Paint()
        ..color = ink.withValues(alpha: ink.a * 0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    canvas.drawRRect(rr(52, 2, 21, 10, 2.7), fill);
    canvas.drawPath(parseSvgPathData('M76 4.8v4.4c.9-.4 1.6-1.3 1.6-2.2S76.9 5.2 76 4.8Z'), Paint()..color = ink.withValues(alpha: ink.a * 0.45));
  }

  @override
  bool shouldRepaint(_IndicatorsPainter old) => old.ink != ink;
}
