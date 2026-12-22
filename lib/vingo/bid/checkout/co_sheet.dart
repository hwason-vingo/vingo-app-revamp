import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

import '../../theme.dart';
import '../dark_paint.dart';
import 'checkout_data.dart';

/// Shows [child] as a bottom sheet over the current page: slides up on a spring over a dimmed
/// scrim; dismissed by dragging it down, tapping the scrim, or `Navigator.pop`.
Future<T?> showCoSheet<T>(BuildContext context, {required Widget child, double radius = 32}) =>
    Navigator.of(context).push<T>(_CoSheetRoute<T>(child: child, radius: radius));

/// Spring used for the sheet entrance (soft settle, tiny overshoot).
const _sheetSpring = SpringDescription(mass: 1, stiffness: 300, damping: 30);
const _enter = Duration(milliseconds: 520);

/// Maps linear time 0…1 (over [_enter]) onto the spring's position 0…1.
class _SpringCurve extends Curve {
  const _SpringCurve();
  @override
  double transformInternal(double t) {
    final sim = SpringSimulation(_sheetSpring, 0, 1, 0);
    return sim.x(t * _enter.inMicroseconds / 1e6);
  }
}

class _CoSheetRoute<T> extends PopupRoute<T> {
  _CoSheetRoute({required this.child, required this.radius});
  final Widget child;
  final double radius;

  @override
  Color? get barrierColor => null; // scrim is drawn by the sheet so it can follow the drag
  @override
  bool get barrierDismissible => false;
  @override
  String? get barrierLabel => null;
  @override
  Duration get transitionDuration => _enter;
  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 260);

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) =>
      _SheetHost(route: this, animation: animation, radius: radius, child: child);
}

class _SheetHost extends StatefulWidget {
  const _SheetHost({required this.route, required this.animation, required this.radius, required this.child});
  final ModalRoute<dynamic> route;
  final Animation<double> animation;
  final double radius;
  final Widget child;

  @override
  State<_SheetHost> createState() => _SheetHostState();
}

class _SheetHostState extends State<_SheetHost> with SingleTickerProviderStateMixin {
  // Drag offset in px (0 = resting). Springs back when the drag is released short of dismissal.
  late final AnimationController _drag = AnimationController.unbounded(vsync: this, value: 0);
  late final Animation<double> _pos = CurvedAnimation(
    parent: widget.animation,
    curve: const _SpringCurve(),
    reverseCurve: const Cubic(0.4, 0, 1, 1).flipped,
  );
  final _sheetKey = GlobalKey();
  bool _closing = false;

  double get _height => (_sheetKey.currentContext?.size?.height ?? 360);

  void _close() {
    if (_closing) return;
    _closing = true;
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _drag.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_pos, _drag]),
      builder: (context, _) {
        final h = _height;
        final drag = _drag.value.clamp(0.0, double.infinity);
        final t = _pos.value;
        final dy = (1 - t) * (h + 40) + drag;
        final scrim = (widget.animation.value * (1 - drag / h)).clamp(0.0, 1.0);
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _close,
                child: Opacity(opacity: scrim, child: ColoredBox(color: CoC.scrim)),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Transform.translate(
                offset: Offset(0, dy),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onVerticalDragStart: (_) => _drag.stop(),
                  onVerticalDragUpdate: (d) {
                    final v = _drag.value + d.delta.dy;
                    // Rubber-band when pulled up past rest.
                    _drag.value = v < 0 ? v * 0.5 : v;
                  },
                  onVerticalDragEnd: (d) {
                    final vy = d.velocity.pixelsPerSecond.dy;
                    if (_drag.value > h * 0.3 || vy > 700) {
                      _close();
                    } else {
                      _drag.animateWith(SpringSimulation(_sheetSpring, _drag.value, 0, vy));
                    }
                  },
                  child: Container(
                    key: _sheetKey,
                    decoration: BoxDecoration(
                      color: _bg, // sheet/bg
                      borderRadius: BorderRadius.vertical(top: Radius.circular(widget.radius)),
                      boxShadow: VTheme.pick(coFloating, DarkInk.elevation4),
                    ),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned(
                          left: 0,
                          right: 0,
                          top: 0,
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Container(
                                width: 40,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: VTheme.pick(const Color(0xFF1A1A1A), DarkInk.night500), // border-strong → sheet/grabber
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                            ),
                          ),
                        ),
                        // Extra white below the sheet so the spring overshoot never shows a gap.
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: -60,
                          height: 60,
                          child: ColoredBox(color: _bg),
                        ),
                        widget.child,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

Color get _bg => VTheme.pick(const Color(0xFFFFFFFF), DarkInk.night100);
