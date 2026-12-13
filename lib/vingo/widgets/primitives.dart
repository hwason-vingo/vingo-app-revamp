import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageRoute;
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// SVG asset at its Figma size. `color` tints single-colour icons (SrcIn).
class VSvg extends StatelessWidget {
  const VSvg(this.asset, {super.key, this.size, this.width, this.height, this.color});
  final String asset;
  final double? size, width, height;
  final Color? color;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    asset,
    width: width ?? size,
    height: height ?? size,
    colorFilter: color == null ? null : ColorFilter.mode(color!, BlendMode.srcIn),
  );
}

/// Tap target with the app-wide press feel: springs down to [scale] on touch, overshoots
/// slightly on release, and gives a light haptic tick on tap.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.96,
    this.haptic = true,
    this.behavior = HitTestBehavior.opaque,
  });
  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  final bool haptic;
  final HitTestBehavior behavior;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController.unbounded(vsync: this, value: 1);

  void _to(double v, {bool bouncy = false}) {
    final spring = bouncy
        ? const SpringDescription(mass: 1, stiffness: 420, damping: 18) // release: small overshoot
        : const SpringDescription(mass: 1, stiffness: 900, damping: 60); // press: quick, no overshoot
    _c.animateWith(SpringSimulation(spring, _c.value, v, _c.velocity));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return GestureDetector(
      behavior: widget.behavior,
      onTapDown: enabled ? (_) => _to(widget.scale) : null,
      onTapUp: enabled ? (_) => _to(1, bouncy: true) : null,
      onTapCancel: enabled ? () => _to(1, bouncy: true) : null,
      onTap: enabled
          ? () {
              if (widget.haptic) HapticFeedback.selectionClick();
              widget.onTap!();
            }
          : null,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, child) => Transform.scale(scale: _c.value, child: child),
        child: widget.child,
      ),
    );
  }
}

/// A value that moves with spring physics toward a target (used for gliding selection tiles,
/// the nav bubble, etc). Call [to] whenever the target changes.
class SpringValue {
  SpringValue(TickerProvider vsync, double initial, {this.spring = defaultSpring})
    : controller = AnimationController.unbounded(vsync: vsync, value: initial);

  /// ≈ RN Animated.spring(speed 14, bounciness 6): settles in ~450 ms with a soft overshoot.
  static const defaultSpring = SpringDescription(mass: 1, stiffness: 260, damping: 24);

  final AnimationController controller;
  final SpringDescription spring;
  double get value => controller.value;

  void to(double target) => controller.animateWith(SpringSimulation(spring, controller.value, target, controller.velocity));
  void jump(double v) => controller.value = v;
  void dispose() => controller.dispose();
}

/// iOS-style push (edge swipe back) for every inner page.
Future<T?> pushPage<T>(BuildContext context, Widget page, {bool fullscreenDialog = false}) =>
    Navigator.of(context).push<T>(CupertinoPageRoute<T>(builder: (_) => page, fullscreenDialog: fullscreenDialog));

/// Fade-through push (no horizontal slide) for screens that should feel like a state change.
Future<T?> fadePage<T>(BuildContext context, Widget page) => Navigator.of(context).push<T>(
  PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 360),
    reverseTransitionDuration: const Duration(milliseconds: 260),
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (_, a, __, child) {
      final c = CurvedAnimation(parent: a, curve: const Cubic(0.22, 1, 0.36, 1));
      return FadeTransition(
        opacity: c,
        child: ScaleTransition(scale: Tween(begin: 0.98, end: 1.0).animate(c), child: child),
      );
    },
  ),
);

/// Staggered entrance: fades + rises a child in after [delay]. Plays once when first built.
class Entrance extends StatefulWidget {
  const Entrance({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.dy = 12,
    this.duration = const Duration(milliseconds: 420),
  });
  final Widget child;
  final Duration delay, duration;
  final double dy;

  @override
  State<Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<Entrance> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.duration);

  @override
  void initState() {
    super.initState();
    Future.delayed(widget.delay, () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = CurvedAnimation(parent: _c, curve: const Cubic(0.22, 1, 0.36, 1));
    return AnimatedBuilder(
      animation: a,
      builder: (_, child) => Opacity(
        opacity: a.value,
        child: Transform.translate(offset: Offset(0, widget.dy * (1 - a.value)), child: child),
      ),
      child: widget.child,
    );
  }
}
