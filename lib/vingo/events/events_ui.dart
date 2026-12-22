/// Small building blocks shared by the Events hub, the previous-drop page and Coming soon.
/// Values are from the Figma handoff "Dev handoff - Final Events" (1327:16078).
library;

import 'dart:async';

import 'package:flutter/widgets.dart';

import '../bid/dark_paint.dart';
import '../theme.dart';
import '../widgets/primitives.dart';

/// Area tokens that the shared theme does not name.
abstract final class EvC {
  static Color get border => VTheme.pick(const Color(0xFFD1D1D1), const Color(0xFF3A3A41)); // vg/color/border-default (dividers, chart baseline)

  /// "Glass/Chip" effect (back button, share, "Ended" chip on the previous-drop page). Dark: the
  /// drop-shadow part of Dark/Elevation 2 (header buttons).
  static List<BoxShadow> get glassChip => VTheme.pick(_glassChip, VShadow.darkElevation2);
  static const _glassChip = [
    BoxShadow(color: Color(0x0F000000), offset: Offset(0, 4), blurRadius: 12),
    BoxShadow(color: Color(0x1A000000), offset: Offset(0, 1), blurRadius: 3),
  ];
}

/// Events page background (Figma "Top gradient" white → white 60 % → tint/yellow-50 over the
/// first 798 px of the frame, then "Bottom blend" yellow-50 → white over 260 px). The body
/// starts under the 277 px header, so the gradient is entered at its y = 277.
class EventsBackdrop extends StatelessWidget {
  const EventsBackdrop({super.key, required this.child});
  final Widget child;

  static const _header = 277.0, _top = 798.0, _blend = 260.0;

  /// tint/yellow-50 in light; events/home/bg-bottom (deep/yellow/975 = night/50) in dark, so the
  /// dark page is one flat canvas.
  static Color get _blendTo => VTheme.pick(VC.yellow50, VC.white);

  @override
  Widget build(BuildContext context) {
    const topRun = _top - _header; // 521
    // Clip.none: on a short page (Coming soon) the yellow → white blend runs on past the content
    // and finishes in white, instead of being cut off mid-cream.
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: topRun,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [VC.white, VC.white, _blendTo],
                stops: [0, (_top * .6 - _header) / topRun, 1],
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: topRun,
          height: _blend,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [_blendTo, VC.white]),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

/// Section title row: "Drops of this week" + 38 px ink arrow button (Figma 1553:30227), or
/// "Previous drops" + "See all ›" (1553:30232).
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.trailing});
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Row(
      children: [
        Expanded(
          child: Text(title, style: VFont.titleLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        ?trailing,
      ],
    ),
  );
}

class ArrowButton extends StatelessWidget {
  const ArrowButton({super.key, this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap ?? () {},
    scale: 0.92,
    child: Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(color: VC.ink, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: VSvg('assets/vingo/common/ic_arrow_right_white.svg', size: 18, color: darkTint(DarkInk.night50)),
    ),
  );
}

class SeeAll extends StatelessWidget {
  const SeeAll({super.key, this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap ?? () {},
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('See all', style: VFont.bodySmallStrong),
        const SizedBox(width: 2),
        VSvg('assets/vingo/common/ic_chevron_right.svg', size: 16, color: darkTint(DarkInk.night900)),
      ],
    ),
  );
}

/// Ink chip with a hairline white border (drop-card status chip, share and bell circles):
/// `bg-inverse`, 0.867 white border, shadow `0 3.467 10.4 #0000000F, 0 0.867 2.6 #0000001A`.
/// Pinned to light: it sits on photos (events/drop-card/chip/*, events/ended-chip/* are grey/900 +
/// white in both modes).
class InkGlass extends StatelessWidget {
  const InkGlass({
    super.key,
    required this.child,
    this.size,
    this.padding,
    this.border = 0.867,
    this.shadows = VShadow.chip,
    this.color,
  });
  final Widget child;
  final double? size;
  final EdgeInsetsGeometry? padding;
  final double border;
  final List<BoxShadow> shadows;

  /// Fill; null = ink ([VC.onLightColour]).
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    padding: padding,
    alignment: size == null ? null : Alignment.center,
    decoration: BoxDecoration(
      color: color ?? VC.onLightColour,
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: VC.onColour, width: border),
      boxShadow: shadows,
    ),
    child: child,
  );
}

/// One-second clock shared by every countdown on a page (one timer, not one per card).
class EventsClock extends ChangeNotifier {
  EventsClock() {
    _t = Timer.periodic(const Duration(seconds: 1), (_) {
      _elapsed += const Duration(seconds: 1);
      notifyListeners();
    });
  }
  late final Timer _t;
  Duration _elapsed = Duration.zero;
  Duration get elapsed => _elapsed;

  @override
  void dispose() {
    _t.cancel();
    super.dispose();
  }
}

/// Short confirmation pill that rises from the bottom, holds, and fades (used for reminders).
void showEventsToast(BuildContext context, String text, {String icon = 'assets/vingo/common/ic_bell_white.svg'}) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _Toast(text: text, icon: icon, onDone: () => entry.remove()),
  );
  overlay.insert(entry);
}

class _Toast extends StatefulWidget {
  const _Toast({required this.text, required this.icon, required this.onDone});
  final String text, icon;
  final VoidCallback onDone;

  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))
    ..forward().whenComplete(widget.onDone);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom + 108;
    return Positioned(
      left: 0,
      right: 0,
      bottom: bottom,
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, child) {
            final t = _c.value * 2200; // ms
            final a = t < 320 ? VMotion.out.transform(t / 320) : (t > 1900 ? 1 - Curves.easeIn.transform((t - 1900) / 300) : 1.0);
            return Opacity(
              opacity: a.clamp(0, 1),
              child: Transform.translate(offset: Offset(0, 14 * (1 - a)), child: child),
            );
          },
          child: Center(
            child: InkGlass(
              padding: const EdgeInsets.fromLTRB(12, 9, 16, 9),
              shadows: VShadow.pillSelected,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  VSvg(widget.icon, size: 15),
                  const SizedBox(width: 8),
                  Text(widget.text, style: VFont.manrope(13, FontWeight.w700, VC.onColour)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
