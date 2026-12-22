/// Loading twins of the real sections — Figma "06 · Skeletons" (light 2687:4167, dark 2738:49283).
/// Same outer size as the thing each one stands in for, so nothing moves when content lands.
///
/// Shimmer: one light band sweeps left → right across the whole screen (not per block): 1400 ms
/// linear, then a 200 ms pause, looping. Each block paints the band in [StShimmer]'s coordinates,
/// so the Figma gradient (base → shine at 50 % → base) is one frozen frame of it.
/// Reduce Motion: no shimmer, solid states/skeleton/base. Screen readers hear "Loading" once and the
/// blocks are hidden from them.
///
/// Header, search, tabs and the bottom nav are never skeletons.
library;

import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show PipelineOwner;
import 'package:flutter/widgets.dart';

import 'states_tokens.dart';

// ── Shimmer ──────────────────────────────────────────────────────────────
/// Drives the band for every [StBone] below it. Put one at the root of a loading screen.
class StShimmer extends StatefulWidget {
  const StShimmer({super.key, required this.child});
  final Widget child;

  @override
  State<StShimmer> createState() => _StShimmerState();
}

class _StShimmerState extends State<StShimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: StMotion.sweep + StMotion.sweepPause);
  bool _still = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (_still) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Loading',
    container: true,
    child: ExcludeSemantics(
      child: _ShimmerScope(
        state: this,
        child: widget.child,
      ),
    ),
  );

  RenderBox? get root => context.findRenderObject() as RenderBox?;

  /// Band position 0 → 1 during the sweep, null during the pause (or when still).
  double? get phase {
    if (_still) return null;
    final ms = _c.value * (StMotion.sweep + StMotion.sweepPause).inMilliseconds;
    final p = ms / StMotion.sweep.inMilliseconds;
    return p <= 1 ? p : null;
  }
}

class _ShimmerScope extends InheritedWidget {
  const _ShimmerScope({required this.state, required super.child});
  final _StShimmerState state;

  static _StShimmerState? of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_ShimmerScope>()?.state;

  @override
  bool updateShouldNotify(_ShimmerScope old) => old.state != state;
}

/// One skeleton block: fills its box with states/skeleton/base and the shared shimmer band.
/// [onColour] blocks (on a tinted header) use states/skeleton/on-colour.
class StBone extends LeafRenderObjectWidget {
  const StBone({super.key, this.radius = StSize.lineRadius, this.onColour = false});
  final double radius;
  final bool onColour;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderBone(_ShimmerScope.of(context), radius, _colors());

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) => (renderObject as _RenderBone)
    ..scope = _ShimmerScope.of(context)
    ..radius = radius
    ..colors = _colors();

  (Color, Color) _colors() {
    if (!onColour) return (StC.skeletonBase, StC.skeletonShine);
    final b = StC.skeletonOnColour;
    return (b, b.withValues(alpha: (b.a + 0.12).clamp(0.0, 1.0)));
  }
}

class _RenderBone extends RenderBox {
  _RenderBone(this._scope, this._radius, this._colors);

  _StShimmerState? _scope;
  set scope(_StShimmerState? v) {
    if (v == _scope) return;
    if (attached) _scope?._c.removeListener(markNeedsPaint);
    _scope = v;
    if (attached) _scope?._c.addListener(markNeedsPaint);
    markNeedsPaint();
  }

  double _radius;
  set radius(double v) {
    if (v == _radius) return;
    _radius = v;
    markNeedsPaint();
  }

  (Color, Color) _colors;
  set colors((Color, Color) v) {
    if (v == _colors) return;
    _colors = v;
    markNeedsPaint();
  }

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _scope?._c.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _scope?._c.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  bool get isRepaintBoundary => false;

  @override
  void paint(PaintingContext context, Offset offset) {
    final rect = offset & size;
    final r = Radius.circular(_radius.clamp(0, size.shortestSide / 2));
    final rrect = RRect.fromRectAndRadius(rect, r);
    final (base, shine) = _colors;
    final paint = Paint()..color = base;
    final s = _scope;
    final phase = s?.phase;
    final root = s?.root;
    if (phase != null && root != null && root.attached && root.hasSize) {
      final w = root.size.width;
      final band = w * 0.8;
      final x = localToGlobal(Offset.zero, ancestor: root).dx;
      final centre = -band / 2 + phase * (w + band);
      final from = offset.dx + centre - band / 2 - x;
      paint.shader = ui.Gradient.linear(Offset(from, 0), Offset(from + band, 0), [base, shine, base], const [0, 0.5, 1]);
    }
    context.canvas.drawRRect(rrect, paint);
  }
}

/// A [StBone] at an absolute spot inside a skeleton's Figma box.
Widget _b(double left, double top, double w, double h, [double r = StSize.lineRadius]) =>
    Positioned(left: left, top: top, width: w, height: h, child: StBone(radius: r));

/// A fixed-size Figma box (402 wide unless given) that clips what runs past its edges.
Widget _box(double w, double h, List<Widget> children) => SizedBox(
  width: w,
  height: h,
  child: ClipRect(child: Stack(clipBehavior: Clip.hardEdge, children: children)),
);

// ── Cards ────────────────────────────────────────────────────────────────
/// Skeleton/Rail card (2684:2500): 148 × 240 — twin of Home/Rail card.
class SkelRailCard extends StatelessWidget {
  const SkelRailCard({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 148,
    height: 240,
    child: Stack(
      children: [
        _b(0, 0, 148, 148, StSize.cardRadius),
        _b(0, 161, 128, 12),
        _b(0, 183, 92, 10),
        _b(0, 204, 56, 10),
        _b(0, 224, 84, 14),
      ],
    ),
  );
}

/// Skeleton/Grid card (2684:2506): 177 × 270 — twin of the product / results cards.
class SkelGridCard extends StatelessWidget {
  const SkelGridCard({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 177,
    height: 270,
    child: Stack(
      children: [
        _b(0, 0, 177, 196, StSize.photoRadius),
        _b(0, 210, 146, 12),
        _b(0, 230, 96, 14),
        _b(0, 254, 72, 10),
      ],
    ),
  );
}

// ── Sections ─────────────────────────────────────────────────────────────
/// Skeleton/Section · Rail (2684:2511): 402 × 300 — Because you viewed / Recently viewed.
class SkelSectionRail extends StatelessWidget {
  const SkelSectionRail({super.key});

  @override
  Widget build(BuildContext context) => _box(402, 300, [
    _b(16, 5, 196, 16),
    _b(324, 7, 62, 12),
    for (final x in const [16.0, 176.0, 336.0]) Positioned(left: x, top: 60, child: const SkelRailCard()),
  ]);
}

/// Skeleton/Section · Categories (2684:2536): 402 × 262 — Browse categories.
class SkelSectionCategories extends StatelessWidget {
  const SkelSectionCategories({super.key});

  @override
  Widget build(BuildContext context) => _box(402, 262, [
    _b(20, 9, 172, 16),
    _b(348, 0, 34, 34),
    for (final x in const [20.0, 98.0, 176.0, 254.0, 332.0]) ...[_b(x, 48, 64, 64), _b(x + 9, 119, 46, 10)],
    for (final x in const [20.0, 143.0, 266.0, 389.0]) _b(x, 147, 111, 115, StSize.cardRadius),
  ]);
}

/// Skeleton/Banner carousel (2684:2532): 402 × 288 — two 324 × 270 banners (r24) + pager.
class SkelBannerCarousel extends StatelessWidget {
  const SkelBannerCarousel({super.key});

  @override
  Widget build(BuildContext context) => _box(402, 288, [
    _b(16, 0, 324, 270, StSize.bannerRadius),
    _b(352, 0, 324, 270, StSize.bannerRadius),
    _b(170, 282, 62, 6),
  ]);
}

/// Skeleton/Filter grid (2684:2553): 402 × 590 — Category filter cards, layout A (3 × 116 × 140).
class SkelFilterGrid extends StatelessWidget {
  const SkelFilterGrid({super.key});

  @override
  Widget build(BuildContext context) => _box(402, 590, [
    for (final y in const [0.0, 150.0, 300.0, 450.0])
      for (final x in const [16.0, 143.0, 270.0]) _b(x, y, 116, 140, StSize.cardRadius),
  ]);
}

/// Skeleton/Results grid (2684:2566): 402 × 682 — results meta row + 2-column grid.
class SkelResultsGrid extends StatelessWidget {
  const SkelResultsGrid({super.key, this.height = 682});
  final double height;

  @override
  Widget build(BuildContext context) => _box(402, height, [
    _b(16, 13, 168, 14),
    _b(307, 5, 79, 30),
    for (final y in const [56.0, 346.0])
      for (final x in const [16.0, 209.0]) Positioned(left: x, top: y, child: const SkelGridCard()),
    _b(16, 636, 177, 196, StSize.photoRadius),
    _b(209, 636, 177, 196, StSize.photoRadius),
  ]);
}

/// Skeleton/Drops (2684:2591): 402 × 520 — Drops hub title row, coverflow (centre 260 × 367 r28,
/// sides 211 × 298 r24) and the Previous drops header.
class SkelDrops extends StatelessWidget {
  const SkelDrops({super.key});

  @override
  Widget build(BuildContext context) => _box(402, 520, [
    _b(20, 10, 196, 20),
    _b(344, 0, 38, 38),
    _b(-154, 89, 211, 298, 24),
    _b(345, 89, 211, 298, 24),
    _b(71, 54, 260, 367, 28),
    _b(20, 467, 150, 18),
    _b(322, 470, 60, 12),
  ]);
}

/// Skeleton/Explore (2684:2621): 402 × 599 — posters (306 × 420 r28) and the Jump into row.
class SkelExplore extends StatelessWidget {
  const SkelExplore({super.key});

  @override
  Widget build(BuildContext context) => _box(402, 599, [
    _b(16, 0, 306, 420, 28),
    _b(332, 0, 306, 420, 28),
    _b(16, 444, 190, 18),
    for (final x in const [16.0, 110.0, 204.0, 298.0, 392.0]) ...[_b(x, 477, 86, 86, 20), _b(x, 570, 58, 10)],
  ]);
}

/// Skeleton/PDP (2684:2599): 402 × 874 — live drop PDP: photo, chips, title, bids, leader rows.
/// The bottom bar stays hidden until the live price is known.
class SkelPdp extends StatelessWidget {
  const SkelPdp({super.key});

  @override
  Widget build(BuildContext context) => _box(402, 874, [
    _b(0, 0, 402, 400, 0),
    _b(20, 430, 48, 27),
    _b(76, 430, 60, 27),
    _b(20, 475, 150, 12),
    _b(20, 496, 272, 22),
    _b(20, 542, 138, 18),
    _b(20, 568, 168, 12),
    _b(323, 545, 59, 27),
    _b(20, 596, 56, 56),
    _b(90, 608, 86, 14),
    _b(90, 630, 140, 12),
    _b(318, 606, 64, 22),
    for (final y in const [684.0, 734.0, 784.0]) ...[_b(50, y, 34, 34), _b(96, y + 11, 120, 12), _b(344, y + 11, 38, 12)],
  ]);
}

// ── Skeleton → content ───────────────────────────────────────────────────
/// Swaps a skeleton for content with the spec's timing: the skeleton appears only if content has
/// not arrived after 200 ms, stays at least 400 ms once shown, and content replaces it with a
/// 180 ms cross-fade (rails and grids swap as a whole).
class StSkeletonSwitch extends StatefulWidget {
  const StSkeletonSwitch({super.key, required this.loaded, required this.skeleton, required this.child});
  final bool loaded;
  final Widget skeleton, child;

  @override
  State<StSkeletonSwitch> createState() => _StSkeletonSwitchState();
}

class _StSkeletonSwitchState extends State<StSkeletonSwitch> {
  bool _showSkeleton = false, _showContent = false;
  DateTime? _shownAt;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(StSkeletonSwitch old) {
    super.didUpdateWidget(old);
    if (old.loaded != widget.loaded) _sync();
  }

  void _sync() {
    _t?.cancel();
    if (!widget.loaded) {
      _showContent = false;
      _showSkeleton = false;
      _t = Timer(StMotion.skeletonDelay, () {
        if (!mounted) return;
        setState(() {
          _showSkeleton = true;
          _shownAt = DateTime.now();
        });
      });
      return;
    }
    if (!_showSkeleton) {
      _showContent = true;
      return;
    }
    final left = StMotion.skeletonMin - DateTime.now().difference(_shownAt!);
    _t = Timer(left.isNegative ? Duration.zero : left, () {
      if (mounted) setState(() => _showContent = true);
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: StMotion.contentIn,
    child: _showContent
        ? KeyedSubtree(key: const ValueKey('content'), child: widget.child)
        : _showSkeleton
        ? KeyedSubtree(key: const ValueKey('skeleton'), child: widget.skeleton)
        : const SizedBox.shrink(key: ValueKey('wait')),
  );
}
