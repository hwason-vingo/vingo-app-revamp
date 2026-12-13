// Figma "01 Welcome" 13:2 — live listing wall (3 auto-scrolling columns) + copy + CTA.
// Figma "C · 01 Welcome" 72:1892 — carousel card variant.
import 'package:flutter/widgets.dart';

import '../../app/chrome.dart';
import '../../app/nav.dart';
import '../../app/types.dart';
import '../../assets/images.dart';
import '../../components/components.dart';
import '../../theme/theme.dart';
import 'data.dart';
import 'parts.dart';

const double _tileW = 118, _tileH = 150;
const double _stride = _tileH + 10; // 160
const double _cycle = _stride * 3; // 3 distinct tiles per column

/// Set false to freeze the wall (used for pixel comparison against the Figma frame).
const bool _animate = true;

/// One column of price-tagged photos drifting vertically in a seamless loop.
class _WallColumnView extends StatefulWidget {
  const _WallColumnView({required this.col, required this.direction, required this.seconds, required this.still});
  final WallColumn col;
  final int direction;
  final int seconds;
  final bool still;

  @override
  State<_WallColumnView> createState() => _WallColumnViewState();
}

class _WallColumnViewState extends State<_WallColumnView> with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(vsync: this, duration: Duration(seconds: widget.seconds));

  @override
  void initState() {
    super.initState();
    if (!widget.still) _t.repeat();
  }

  @override
  void didUpdateWidget(_WallColumnView old) {
    super.didUpdateWidget(old);
    if (widget.still && _t.isAnimating) _t.stop();
    if (!widget.still && !_t.isAnimating) _t.repeat();
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final col = widget.col;
    final tiles = [
      for (final i in const [-3, -2, -1, 0, 1, 2, 3, 4, 5, 6])
        (i, col.tiles[((i % 3) + 3) % 3]),
    ];
    return AnimatedBuilder(
      animation: _t,
      builder: (context, child) => Positioned(
        left: col.x,
        top: col.y0,
        width: _tileW,
        height: 0,
        child: Transform.translate(offset: Offset(0, widget.direction * _cycle * _t.value), child: child),
      ),
      child: Stack(clipBehavior: Clip.none, children: [
        for (final (i, tile) in tiles)
          Positioned(
            left: 0,
            top: i * _stride,
            width: _tileW,
            height: _tileH,
            child: RepaintBoundary(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(Radii.lg),
                child: Stack(fit: StackFit.expand, children: [
                  Img(tile.photo.asset, fit: BoxFit.cover),
                  Positioned(
                    left: 8,
                    bottom: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: tile.live ? c.bgLive : c.bgPrimary,
                        borderRadius: BorderRadius.circular(Radii.full),
                      ),
                      child: VText(tile.price, variant: T.captionBadge, color: tile.live ? c.textOnBrand : c.textPrimary),
                    ),
                  ),
                ]),
              ),
            ),
          ),
      ]),
    );
  }
}

/// Shared copy block of both welcome variants.
Widget _copy(BuildContext context) {
  final c = context.colors;
  return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    VText('vingo', variant: T.wordmark, color: c.textBrand),
    const SizedBox(height: 12),
    const VText('Pre-owned. Re-verified.\nAt your door tomorrow.', variant: T.titleXL),
    const SizedBox(height: 12),
    SizedBox(
      width: 340,
      child: VText(
        'Bid, buy or sell phones, watches, cameras and more with people near you. Vingo checks every item before it ships.',
        variant: T.bodyMedium,
        color: c.textSecondary,
      ),
    ),
  ]);
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final nav = Nav.of(context);
    final c = context.colors;
    final still = !_animate || MediaQuery.disableAnimationsOf(context);
    return ScreenFrame(
      child: Stack(children: [
        // listing wall, clipped to the top 500px (Figma frame is not clipped, the fade hides the rest)
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 500,
          child: IgnorePointer(
            child: ClipRect(
              child: Stack(clipBehavior: Clip.none, children: [
                _WallColumnView(col: wallColumns[0], direction: 1, seconds: 32, still: still),
                _WallColumnView(col: wallColumns[1], direction: -1, seconds: 40, still: still),
                _WallColumnView(col: wallColumns[2], direction: 1, seconds: 36, still: still),
              ]),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 250,
          height: 250,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [c.bgPrimary.withValues(alpha: 0), c.bgPrimary, c.bgPrimary],
                  stops: const [0, 0.75, 1],
                ),
              ),
            ),
          ),
        ),
        bottomBlock(
          context,
          bottomEdge: 810,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            _copy(context),
            const SizedBox(height: 24),
            VButton(label: 'Continue with phone', variant: ButtonVariant.dark, fullWidth: true, onPress: () => nav.go(S.login)),
            const SizedBox(height: 22),
            Align(child: TextLink(label: 'Browse first', onPress: () => nav.go(S.explore))),
          ]),
        ),
      ]),
    );
  }
}

// Figma "C · 01 Welcome" 72:1892 (434 × 906 frame with a carousel card). The older copy 41:176 is the
// masonry wall (same as 01 Welcome) — ignored; 72:1892 is the current one.
class _CardSpec {
  const _CardSpec(this.left, this.top, this.w, this.h, this.r, this.pillFont, this.pillPadX, this.pillPadY, this.pillInset);
  final double left, top, w, h, r, pillFont, pillPadX, pillPadY, pillInset;
}

const _cards = [
  _CardSpec(51.2, 81, 299.72, 381, 40.64, 27.94, 20.32, 10.16, 20.32),
  _CardSpec(375.58, 121.1, 252.4, 320.84, 34.22, 23.53, 17.11, 8.56, 17.11),
  _CardSpec(-226, 121.1, 252.4, 320.84, 34.22, 23.53, 17.11, 8.56, 17.11),
];

class WelcomeScreenC extends StatelessWidget {
  const WelcomeScreenC({super.key});

  @override
  Widget build(BuildContext context) {
    final nav = Nav.of(context);
    final c = context.colors;
    return ScreenFrame(
      child: Stack(children: [
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [c.bgBrandSubtle, c.bgPrimary],
                ),
              ),
            ),
          ),
        ),
        for (var i = 0; i < _cards.length; i++)
          Positioned(
            left: _cards[i].left,
            top: _cards[i].top,
            width: _cards[i].w,
            height: _cards[i].h,
            child: IgnorePointer(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(_cards[i].r),
                child: Stack(fit: StackFit.expand, children: [
                  Img(Photo.console.asset, fit: BoxFit.cover),
                  if (i > 0) Opacity(opacity: 0.3, child: ColoredBox(color: c.bgBrandSubtle)),
                  Positioned(
                    left: _cards[i].pillInset,
                    bottom: _cards[i].pillInset,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: _cards[i].pillPadX, vertical: _cards[i].pillPadY),
                      decoration: BoxDecoration(color: c.bgPrimary, borderRadius: BorderRadius.circular(999)),
                      child: VText(
                        '₹31,500',
                        variant: T.captionBadge.copyWith(
                          fontSize: _cards[i].pillFont,
                          lineHeight: _cards[i].pillFont * 1.273,
                          letterSpacing: _cards[i].pillFont * 0.0091,
                        ),
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        bottomBlock(
          context,
          bottomEdge: 808,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            _copy(context),
            const SizedBox(height: 24),
            VButton(label: 'Continue with phone', variant: ButtonVariant.dark, fullWidth: true, onPress: () => nav.go(S.loginC)),
            const SizedBox(height: 22),
            Align(
              child: TextLink(variant: T.bodySmallStrong, label: 'Browse first', onPress: () => nav.go(S.explore)),
            ),
          ]),
        ),
      ]),
    );
  }
}
