import 'dart:async';
import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../widgets/primitives.dart';
import 'category_data.dart';
import 'category_style.dart';

/// Category/Banner carousel: 324 × 270 cards (r24, gap 12, 16 side inset) that snap one at a
/// time, the category scrim rising from the bottom, eyebrow / title / body / white CTA pill;
/// carousel dots 12 px below. Auto-advances every 5 s; touching it pauses the timer.
class CategoryBanner extends StatefulWidget {
  const CategoryBanner({super.key, required this.category});
  final CategoryDef category;

  static const cardW = 324.0, cardH = 270.0, gap = 12.0, inset = 16.0;

  @override
  State<CategoryBanner> createState() => _CategoryBannerState();
}

class _CategoryBannerState extends State<CategoryBanner> {
  final _scroll = ScrollController();
  final _page = ValueNotifier<double>(0);
  Timer? _auto;
  static const _extent = CategoryBanner.cardW + CategoryBanner.gap;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() => _page.value = _scroll.offset / _extent);
    _arm();
  }

  void _arm() {
    _auto?.cancel();
    _auto = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!_scroll.hasClients) return;
      final n = widget.category.banners.length;
      final next = (_page.value.round() + 1) % n;
      _scroll.animateTo(next * _extent, duration: VMotion.slow, curve: VMotion.inOut);
    });
  }

  @override
  void dispose() {
    _auto?.cancel();
    _scroll.dispose();
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.category;
    return Column(
      children: [
        Listener(
          onPointerDown: (_) => _auto?.cancel(),
          onPointerUp: (_) => _arm(),
          child: SizedBox(
            height: CategoryBanner.cardH,
            child: ListView.separated(
              controller: _scroll,
              scrollDirection: Axis.horizontal,
              physics: const _SnapPhysics(extent: _extent, parent: BouncingScrollPhysics()),
              padding: const EdgeInsets.symmetric(horizontal: CategoryBanner.inset),
              itemCount: c.banners.length,
              separatorBuilder: (_, _) => const SizedBox(width: CategoryBanner.gap),
              itemBuilder: (_, i) => _BannerCard(banner: c.banners[i], colors: c.colors),
            ),
          ),
        ),
        const SizedBox(height: 12),
        ValueListenableBuilder<double>(
          valueListenable: _page,
          builder: (_, p, _) => _Dots(count: c.banners.length, page: p),
        ),
      ],
    );
  }
}

class _BannerCard extends StatelessWidget {
  const _BannerCard({required this.banner, required this.colors});
  final CatBanner banner;
  final CatColors colors;

  @override
  Widget build(BuildContext context) {
    // Dark: every card (Bid smarter too) takes the category scrim and eyebrow.
    final plum = banner.plum && !VTheme.dark;
    final s = plum ? const Color(0xFF1E1046) : colors.scrim;
    final eyebrow = plum ? const Color(0xFFDACDFB) : colors.eyebrow;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final glow = VTheme.dark && banner.isArt;
    return Pressable(
      scale: 0.98,
      onTap: () {},
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: SizedBox(
          width: CategoryBanner.cardW,
          height: CategoryBanner.cardH,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Dark art banner: the category glow (scrim → tint 55 % → theme) under the cut-out.
              if (glow)
                DecoratedBox(decoration: BoxDecoration(gradient: catGlow(colors.scrim, colors.tint, colors.theme, mid: 0.55)))
              else
                ColoredBox(color: CatC.bannerFallback),
              Image.asset(
                banner.image,
                fit: BoxFit.cover,
                cacheWidth: (CategoryBanner.cardW * 1.25 * dpr).round(),
                filterQuality: FilterQuality.medium,
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [s.withValues(alpha: 0.96), s.withValues(alpha: 0.78), s.withValues(alpha: 0.18), s.withValues(alpha: 0)],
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
                      banner.eyebrow.toUpperCase(),
                      style: VFont.onest(11, FontWeight.w600, eyebrow, height: 1.2, ls: 11 * 0.009),
                    ),
                    const SizedBox(height: 6),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 300),
                      child: Text(banner.title, style: VFont.pjs(24, FontWeight.w600, VC.onColour, height: 28 / 24, ls: -0.048)),
                    ),
                    if (banner.body != null) ...[
                      const SizedBox(height: 6),
                      Text(banner.body!, style: VFont.manrope(13, FontWeight.w500, VC.onColour.withValues(alpha: 0.85), height: 18 / 13)),
                    ],
                    const SizedBox(height: 6 + 8),
                    Container(
                      height: 38,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(color: VC.onColour, borderRadius: BorderRadius.circular(999)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(banner.cta, style: VFont.onest(14, FontWeight.w600, VC.onLightColour, height: 1.2)),
                          const SizedBox(width: 6),
                          const VSvg('$kCatAssets/ic_banner_arrow.svg', size: 14),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Dark: photos are never dimmed and get a veil white-10 hairline edge.
              if (VTheme.dark)
                IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: VEdge.photo),
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Home/Carousel dots: active 18 × 6 #1A1A1A, inactive 6 × 6 #D1D1D1, gap 5 — interpolated with
/// the scroll so the pill stretches between dots.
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
              final k = (1 - (page - i).abs()).clamp(0.0, 1.0);
              return Container(
                width: lerpDouble(6, 18, k),
                height: 6,
                decoration: BoxDecoration(
                  color: Color.lerp(CatC.dotIdle, CatC.dotOn, k),
                  borderRadius: BorderRadius.circular(3),
                ),
              );
            },
          ),
        ],
      ],
    );
  }
}

/// One card per fling, settling on a spring.
class _SnapPhysics extends ScrollPhysics {
  const _SnapPhysics({required this.extent, super.parent});
  final double extent;

  @override
  _SnapPhysics applyTo(ScrollPhysics? ancestor) => _SnapPhysics(extent: extent, parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(ScrollMetrics position, double velocity) {
    if ((velocity <= 0 && position.pixels <= position.minScrollExtent) ||
        (velocity >= 0 && position.pixels >= position.maxScrollExtent)) {
      return super.createBallisticSimulation(position, velocity);
    }
    final t = toleranceFor(position);
    var page = position.pixels / extent;
    if (velocity < -t.velocity) {
      page -= 0.5;
    } else if (velocity > t.velocity) {
      page += 0.5;
    }
    final target = (page.roundToDouble() * extent).clamp(position.minScrollExtent, position.maxScrollExtent);
    if ((target - position.pixels).abs() > t.distance) {
      return ScrollSpringSimulation(spring, position.pixels, target, velocity, tolerance: t);
    }
    return null;
  }

  @override
  bool get allowImplicitScrolling => false;
}
