import 'dart:async';
import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../widgets/edge.dart';
import '../widgets/primitives.dart';
import 'home_data.dart';
import 'home_style.dart';

/// Home/Banner carousel (Figma 929:912): 324 × 270 cards (r24, 1.2 : 1), 16 px inset, 12 px gap so
/// ~50 px of the next card peeks in, snapping one card at a time, then Home/Carousel dots 12 px below. Auto-advances every 5 s and pauses
/// while a finger is down (spec 935:1178). The active dot's width follows the scroll position.
class BannerCarousel extends StatefulWidget {
  const BannerCarousel({super.key, this.banners = kBanners});
  final List<BannerData> banners;

  static const double cardWidth = 324, cardHeight = 270, gap = 12, inset = 16;

  @override
  State<BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<BannerCarousel> {
  final _scroll = ScrollController();
  Timer? _auto;
  double _stride = BannerCarousel.cardWidth + BannerCarousel.gap;
  bool _visible = true;

  @override
  void initState() {
    super.initState();
    _startAuto();
  }

  @override
  void dispose() {
    _auto?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  void _startAuto() {
    _auto?.cancel();
    _auto = Timer.periodic(const Duration(seconds: 5), (_) => _advance());
  }

  void _advance() {
    if (!mounted || !_visible || !_scroll.hasClients) return;
    final pos = _scroll.position;
    if (pos.isScrollingNotifier.value) return;
    final n = widget.banners.length;
    final page = (pos.pixels / _stride).round();
    final next = page + 1 >= n ? 0 : page + 1;
    _scroll.animateTo(
      (next * _stride).clamp(pos.minScrollExtent, pos.maxScrollExtent),
      duration: Duration(milliseconds: next == 0 ? 900 : 620),
      curve: VMotion.inOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    _visible = TickerMode.valuesOf(context).enabled;
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth;
        // banner/width 324 (narrower screens keep the 16 px inset on both sides).
        final cardW = BannerCarousel.cardWidth.clamp(0.0, w - 2 * BannerCarousel.inset);
        _stride = cardW + BannerCarousel.gap;
        final n = widget.banners.length;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: BannerCarousel.cardHeight,
              child: Listener(
                onPointerDown: (_) => _auto?.cancel(),
                onPointerUp: (_) => _startAuto(),
                onPointerCancel: (_) => _startAuto(),
                child: SingleChildScrollView(
                  controller: _scroll,
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  physics: _SnapPhysics(extent: _stride, parent: const BouncingScrollPhysics()),
                  // Trailing space lets the last card snap to the same 16 px inset as the others.
                  padding: EdgeInsets.only(left: BannerCarousel.inset, right: w - BannerCarousel.inset - cardW),
                  child: Row(
                    children: [
                      for (var i = 0; i < n; i++) ...[
                        if (i > 0) const SizedBox(width: BannerCarousel.gap),
                        SizedBox(width: cardW, height: BannerCarousel.cardHeight, child: _BannerCard(widget.banners[i])),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12), // dots/padding-top
            AnimatedBuilder(
              animation: _scroll,
              builder: (_, _) {
                final page = _scroll.hasClients && _scroll.position.hasContentDimensions ? _scroll.offset / _stride : 0.0;
                return _Dots(count: n, page: page);
              },
            ),
          ],
        );
      },
    );
  }
}

/// Snaps to multiples of [extent] (one banner + gap), like PageScrollPhysics but with a custom
/// page size so the 16 px inset / 12 px gap geometry is kept exactly.
class _SnapPhysics extends ScrollPhysics {
  const _SnapPhysics({required this.extent, super.parent});
  final double extent;

  @override
  _SnapPhysics applyTo(ScrollPhysics? ancestor) => _SnapPhysics(extent: extent, parent: buildParent(ancestor));

  double _target(ScrollMetrics p, Tolerance t, double v) {
    var page = p.pixels / extent;
    if (v < -t.velocity) {
      page -= 0.5;
    } else if (v > t.velocity) {
      page += 0.5;
    }
    return (page.roundToDouble() * extent).clamp(p.minScrollExtent, p.maxScrollExtent);
  }

  @override
  Simulation? createBallisticSimulation(ScrollMetrics position, double velocity) {
    if ((velocity <= 0 && position.pixels <= position.minScrollExtent) ||
        (velocity >= 0 && position.pixels >= position.maxScrollExtent)) {
      return super.createBallisticSimulation(position, velocity);
    }
    final t = toleranceFor(position);
    final target = _target(position, t, velocity);
    if ((target - position.pixels).abs() > t.distance) {
      return ScrollSpringSimulation(spring, position.pixels, target, velocity, tolerance: t);
    }
    return null;
  }

  @override
  bool get allowImplicitScrolling => false;
}

/// Home/Carousel dots (929:911): active 18 × 6 #1A1A1A, inactive 6 × 6 #D1D1D1, gap 5.
/// Width and colour interpolate with the scroll position, so the pill stretches between dots.
class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.page});
  final int count;
  final double page;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++) ...[
          if (i > 0) const SizedBox(width: 5),
          Builder(
            builder: (_) {
              final t = Curves.easeOut.transform((1 - (page - i).abs()).clamp(0.0, 1.0));
              return Container(
                width: lerpDouble(6, 18, t),
                height: 6,
                decoration: BoxDecoration(color: Color.lerp(HC.grey150, VC.ink, t), borderRadius: BorderRadius.circular(999)),
              );
            },
          ),
        ],
      ],
    );
  }
}

/// Home/Banner card (929:880, 324 × 270): photo (cover) on #222 fallback, bottom-up scrim, content pinned
/// 20 px from left / bottom: eyebrow → title (≤ 2 lines, max 300) → optional body → white CTA pill.
/// Dark (03 Banner): the photo, scrim, white title and white CTA stay; the fallback is night/200 and a
/// 1 px veil/white-10 hairline runs inside the edge.
class _BannerCard extends StatelessWidget {
  const _BannerCard(this.b);
  final BannerData b;

  @override
  Widget build(BuildContext context) {
    // One palette for every banner: scrim/for-you + eyebrow/for-you.
    final scrim = HC.forYouScrim;
    final eyebrow = HC.forYouEyebrow;
    return Pressable(
      scale: 0.98,
      onTap: () {},
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: ColoredBox(
          color: HC.bannerFallback,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(b.photo, fit: BoxFit.cover),
              if (b.kind != BannerKind.imageOnly) ...[
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        scrim.withValues(alpha: 0.96),
                        scrim.withValues(alpha: 0.78),
                        scrim.withValues(alpha: 0.18),
                        scrim.withValues(alpha: 0),
                      ],
                      stops: const [0, 0.38, 0.72, 1],
                    ),
                  ),
                ),
                Positioned(
                  left: 20,
                  right: 20,
                  bottom: 20,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        b.eyebrow.toUpperCase(),
                        maxLines: 1,
                        style: VFont.onest(11, FontWeight.w600, eyebrow, height: null, ls: 0.099),
                      ),
                      const SizedBox(height: 6),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 300),
                        child: Text(
                          b.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: VFont.pjs(24, FontWeight.w600, VC.onColour, height: 28 / 24, ls: -0.048),
                        ),
                      ),
                      if (b.body != null) ...[
                        const SizedBox(height: 6),
                        Opacity(
                          opacity: 0.85,
                          child: Text(b.body!, maxLines: 1, style: VFont.manrope(13, FontWeight.w500, VC.onColour, height: 18 / 13)),
                        ),
                      ],
                      const SizedBox(height: 6 + 8), // content gap + CTA wrap padding-top
                      Container(
                        height: 38,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(color: VC.onColour, borderRadius: BorderRadius.circular(999)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(b.cta, style: VFont.onest(14, FontWeight.w600, VC.onLightColour, height: null)),
                            const SizedBox(width: 6),
                            const VSvg(HA.arrow14, size: 14),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (VTheme.dark) const PhotoEdge(radius: 24),
            ],
          ),
        ),
      ),
    );
  }
}
