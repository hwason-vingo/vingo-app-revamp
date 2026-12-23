import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../widgets/primitives.dart';
import 'bid_tokens.dart';
import 'dark_paint.dart';
import '../widgets/gloss.dart' show Gloss;

/// Bottom sheet used by the bid flow (Figma 07 Custom bid, 08 How bidding works): white, 32 top
/// radii, Elevation/3 shadow, 40 × 5 grabber, over a 45 % ink scrim.
///
/// Motion: the scrim fades 0 → 45 % while the sheet rises on a spring (slight overshoot); drag the
/// sheet down (or fling) to dismiss, tap the scrim to dismiss, system back dismisses. Close it
/// from inside with `VingoSheet.close(context, result)`.
Future<T?> showVingoSheet<T>(BuildContext context, WidgetBuilder builder) =>
    Navigator.of(context).push<T>(_VingoSheetRoute<T>(builder));

class _VingoSheetRoute<T> extends PopupRoute<T> {
  _VingoSheetRoute(this.builder);
  final WidgetBuilder builder;

  @override
  Color? get barrierColor => null; // the host draws (and animates) its own scrim
  @override
  bool get barrierDismissible => false;
  @override
  String? get barrierLabel => null;
  @override
  Duration get transitionDuration => Duration.zero; // the host animates itself
  @override
  Duration get reverseTransitionDuration => Duration.zero;

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) =>
      _SheetHost<T>(builder: builder);
}

/// Lets sheet content close its sheet with the exit animation.
class VingoSheet extends InheritedWidget {
  const VingoSheet._({required this.onClose, required super.child});
  final void Function([Object? result]) onClose;

  static void close(BuildContext context, [Object? result]) =>
      context.getInheritedWidgetOfExactType<VingoSheet>()?.onClose(result);

  @override
  bool updateShouldNotify(VingoSheet oldWidget) => false;
}

class _SheetHost<T> extends StatefulWidget {
  const _SheetHost({super.key, required this.builder});
  final WidgetBuilder builder;

  @override
  State<_SheetHost<T>> createState() => _SheetHostState<T>();
}

class _SheetHostState<T> extends State<_SheetHost<T>> with SingleTickerProviderStateMixin {
  // 0 = off-screen, 1 = resting. Unbounded so the entrance spring can overshoot a little.
  late final AnimationController _t = AnimationController.unbounded(vsync: this, value: 0);
  final _sheetKey = GlobalKey();
  bool _closing = false;
  bool _popped = false;

  /// Sheet entrance: ≈ RN spring(bounciness 4, speed 14) — fast, ~3 % overshoot.
  static const _spring = SpringDescription(mass: 1, stiffness: 300, damping: 28);

  @override
  void initState() {
    super.initState();
    _t.animateWith(SpringSimulation(_spring, 0, 1, 0));
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  double get _height => (_sheetKey.currentContext?.size?.height ?? 500) - _overscan;

  Future<void> _close([Object? result]) async {
    if (_closing) return;
    _closing = true;
    final from = _t.value.clamp(0.0, 1.0);
    // Exit: ease-in cubic, scaled by the distance left to travel.
    await _t.animateTo(
      0,
      duration: Duration(milliseconds: (240 * from).round().clamp(80, 240)),
      curve: const Cubic(0.32, 0, 0.67, 0),
    );
    if (!mounted || _popped) return;
    _popped = true;
    Navigator.of(context).pop<T>(result as T?);
  }

  void _dragUpdate(DragUpdateDetails d) {
    if (_closing) return;
    _t.stop();
    final next = _t.value - d.delta.dy / _height;
    // Rubber-band when pulled above the resting position.
    _t.value = next > 1 ? 1 + (next - 1) * 0.25 : next;
  }

  void _dragEnd(DragEndDetails d) {
    if (_closing) return;
    final v = d.velocity.pixelsPerSecond.dy;
    if (v > 700 || (_t.value < 0.7 && v > -300)) {
      HapticFeedback.selectionClick();
      _close();
    } else {
      _t.animateWith(SpringSimulation(_spring, _t.value, 1, -v / _height));
    }
  }

  static const _overscan = 40.0; // white below the screen edge, revealed by the overshoot

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return PopScope<T>(
      canPop: _popped,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _close(result);
      },
      child: VingoSheet._(
        onClose: _close,
        child: AnimatedBuilder(
          animation: _t,
          builder: (context, sheet) {
            final v = _t.value;
            return Stack(
              children: [
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _close,
                    child: Opacity(
                      opacity: v.clamp(0.0, 1.0),
                      child: ColoredBox(color: BidC.sheetScrim),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: -_overscan,
                  child: FractionalTranslation(translation: Offset(0, (1 - v) * 1.0), child: sheet),
                ),
              ],
            );
          },
          child: GestureDetector(
            onVerticalDragUpdate: _dragUpdate,
            onVerticalDragEnd: _dragEnd,
            child: Container(
              key: _sheetKey,
              decoration: BoxDecoration(
                color: VTheme.pick(VC.white, DarkInk.night100), // sheet/bg
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                boxShadow: VTheme.pick(BidShadow.floating, DarkInk.elevation4),
              ),
              padding: EdgeInsets.fromLTRB(20, 30, 20, math.max(bottom, 0) + 12 + _overscan),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // Grabber 40 × 5 at y 8 (the content starts at y 30).
                  Positioned(
                    top: -22,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: SizedBox(
                        width: 40,
                        height: 5,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: VTheme.pick(VC.ink, DarkInk.night500), // sheet/grabber
                            borderRadius: const BorderRadius.all(Radius.circular(3)),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Builder(builder: widget.builder),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Sheet title row: Title/Large + caption, and the 36 round close button (plus rotated 45°).
class SheetHeader extends StatelessWidget {
  const SheetHeader({super.key, required this.title, required this.subtitle});
  final String title, subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: BidText.title, maxLines: 1),
              const SizedBox(height: 2),
              Text(subtitle, style: BidText.caption, maxLines: 1),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Pressable(
          onTap: () => VingoSheet.close(context),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: VTheme.pick(VC.bg2, DarkInk.night300), shape: BoxShape.circle), // sheet/close-bg
            alignment: Alignment.center,
            child: Transform.rotate(
              angle: -math.pi / 4,
              child: VSvg(BidAssets.plus, size: 18, color: darkTint(DarkInk.night900)),
            ),
          ),
        ),
      ],
    );
  }
}

/// Full-width yellow pill CTA ("Continue" 56 tall, "Got it" 54 tall).
class SheetButton extends StatelessWidget {
  const SheetButton({super.key, required this.label, required this.onTap, this.height = 56});
  final String label;
  final VoidCallback onTap;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: 0.97,
      child: _goldIn(Container(
        height: height,
        width: double.infinity,
        // cta/primary: yellow; dark: accent/yellow → soft/yellow + Dark/Elevation 3, label cta/primary/fg.
        // Dark: the yellow gloss is painted behind.
        decoration: VTheme.dark ? null : BoxDecoration(color: VC.yellow500, borderRadius: BorderRadius.circular(999)),
        alignment: Alignment.center,
        child: Text(label, style: BidText.button.copyWith(color: VC.onLightColour)),
      )),
    );
  }
}

Widget _goldIn(Widget child) => VTheme.dark ? Gloss.behind(child) : child;
