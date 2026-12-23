import 'dart:ui' show ImageFilter, FontFeature;

import 'package:flutter/widgets.dart';

import '../bid/dark_paint.dart';
import '../theme.dart';
import '../widgets/cue.dart';
import '../widgets/primitives.dart';
import 'events_data.dart';
import 'events_ui.dart';
import '../widgets/gloss.dart' show Gloss;

/// "Drops of this week" card at its full (centre) size, Figma "Card" 1553:30159 (upcoming) /
/// 1558:30212 (live): 260 × 367.467, radius 29.467, ink, photo with a progressive blur, tone and
/// top fade. Neighbours are the same card scaled by 211 / 260 (the carousel does that).
///
/// [parallax] (−1…1, the card's distance from the centre) slides and slightly zooms the photo.
class DropCard extends StatelessWidget {
  const DropCard({
    super.key,
    required this.drop,
    required this.clock,
    required this.reminded,
    required this.onBell,
    required this.onBid,
    this.parallax = 0,
  });

  final Drop drop;
  final EventsClock clock;
  final bool reminded;
  final VoidCallback onBell, onBid;
  final double parallax;

  static const w = 260.0, h = 367.4666748046875, radius = 29.467;

  @override
  Widget build(BuildContext context) {
    final p = parallax.clamp(-1.0, 1.0);
    return Container(
      width: w,
      height: h,
      // Pinned to light in dark mode (events/drop-card/bg = grey/900 in both).
      decoration: BoxDecoration(color: VC.onLightColour, borderRadius: BorderRadius.circular(radius), boxShadow: VShadow.card()),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Product photo: card-sized, nudged up 2 %.
            Positioned.fill(
              child: DropArt(image: drop.image, parallax: p),
            ),
            // Status chip + share.
            Positioned(
              left: 12.133,
              top: 12.133,
              width: 235.733,
              height: 31.775,
              child: ListenableBuilder(
                listenable: clock,
                builder: (_, _) => Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _StatusChip(drop: drop, clock: clock),
                    Pressable(
                      onTap: () {},
                      scale: 0.9,
                      child: const InkGlass(size: 31.775, child: VSvg('assets/vingo/common/ic_share_white.svg', size: 14.753)),
                    ),
                  ],
                ),
              ),
            ),
            // Event, title, seller line, CTA. (Figma pins it at y 192.92; bottom-anchored here so a
            // one-line title still sits on the CTA.)
            Positioned(
              left: 17.333,
              width: 225.333,
              bottom: h - 192.918 - 153.333,
              child: ListenableBuilder(
                listenable: clock,
                builder: (_, _) => _Content(drop: drop, clock: clock, reminded: reminded, onBell: onBell, onBid: onBid),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Seconds left before an upcoming drop opens (≤ 0 → live).
Duration opensLeft(Drop d, EventsClock c) => d.opensIn - c.elapsed;
bool isLive(Drop d, EventsClock c) => opensLeft(d, c) <= Duration.zero;

/// Time left on a live drop: its own window minus the time since it opened (or since load).
Duration endsLeft(Drop d, EventsClock c) => d.endsIn - (c.elapsed - d.opensIn);

/// The drop card's picture layers, sized by its parent: product photo (nudged up 2 %), a
/// progressive blur (a 15.6 px blurred copy oversized by 5 % on every side, masked in from 42 %
/// to 68 % of the height), "Tone" (ink 0 → 0 at 38 % → 75 % at 72 % → 92 %) and "Top fade"
/// (ink 100 % → 0 at 16 %). [parallax] slides and slightly zooms the photo.
class DropArt extends StatelessWidget {
  const DropArt({super.key, required this.image, this.parallax = 0, this.blur = 7.8});
  final String image;
  final double parallax, blur;

  @override
  Widget build(BuildContext context) {
    final p = parallax.clamp(-1.0, 1.0);
    final photo = _Photo(image: image, dx: -p * 10, zoom: 1 + 0.085 * p.abs());
    return LayoutBuilder(
      builder: (_, c) {
        final w = c.maxWidth, h = c.maxHeight;
        return Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            photo,
            ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (r) => const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x00000000), Color(0x00000000), Color(0xFF000000)],
                stops: [0, .42, .68],
              ).createShader(r),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: -w * 0.05,
                    top: -h * 0.05,
                    width: w * 1.1,
                    height: h * 1.1,
                    child: ImageFiltered(
                      imageFilter: ImageFilter.blur(sigmaX: blur, sigmaY: blur, tileMode: TileMode.decal),
                      child: photo,
                    ),
                  ),
                ],
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x001A1A1A), Color(0x001A1A1A), Color(0xBF1A1A1A), Color(0xEB1A1A1A)],
                  stops: [0, .38, .72, 1],
                ),
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF1A1A1A), Color(0x001A1A1A)],
                  stops: [0, .16],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo({required this.image, required this.dx, required this.zoom});
  final String image;
  final double dx, zoom;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, c) => Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..translateByDouble(dx, -0.02 * c.maxHeight, 0, 1)
        ..scaleByDouble(zoom, zoom, 1, 1),
      child: Image.asset(image, width: c.maxWidth, height: c.maxHeight, fit: BoxFit.cover, gaplessPlayback: true),
    ),
  );
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.drop, required this.clock});
  final Drop drop;
  final EventsClock clock;

  @override
  Widget build(BuildContext context) {
    final live = isLive(drop, clock);
    final label = live ? 'Live · ${endsInLabel(endsLeft(drop, clock))}' : drop.opensAt;
    return InkGlass(
      padding: const EdgeInsets.fromLTRB(8.667, 5.2, 10.4, 5.2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 11.267,
            height: 11.267,
            child: Center(child: live ? const _LiveDot() : const VSvg('assets/vingo/common/ic_clock_white.svg', size: 11.267)),
          ),
          const SizedBox(width: 5.2),
          Text(label, style: VFont.manrope(10.4, FontWeight.w700, VC.onColour)),
        ],
      ),
    );
  }
}

/// Red live dot (7.948) with a soft breathing halo.
class _LiveDot extends StatefulWidget {
  const _LiveDot();

  @override
  State<_LiveDot> createState() => _LiveDotState();
}

class _LiveDotState extends State<_LiveDot> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (_, child) {
      final t = Curves.easeOut.transform(_c.value);
      return Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Opacity(
            opacity: (1 - t) * 0.5,
            child: Container(
              width: 7.948 * (1 + 0.9 * t),
              height: 7.948 * (1 + 0.9 * t),
              // events/drop-card/live-dot: brand red → accent/red in dark.
              decoration: BoxDecoration(color: VTheme.pick(const Color(0xFFFF4C36), DarkInk.accentRed), shape: BoxShape.circle),
            ),
          ),
          child!,
        ],
      );
    },
    child: VSvg('assets/vingo/common/live_dot.svg', size: 7.948, color: darkTint(DarkInk.accentRed)),
  );
}

class _Content extends StatelessWidget {
  const _Content({required this.drop, required this.clock, required this.reminded, required this.onBell, required this.onBid});
  final Drop drop;
  final EventsClock clock;
  final bool reminded;
  final VoidCallback onBell, onBid;

  @override
  Widget build(BuildContext context) {
    final live = isLive(drop, clock);
    final meta = VFont.manrope(13.618, FontWeight.w500, VC.onColour.withValues(alpha: .75));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            const VSvg('assets/vingo/common/ic_sparkle_white.svg', size: 11.267),
            const SizedBox(width: 4.333),
            Text(drop.event, style: VFont.manrope(10.4, FontWeight.w700, VC.onColour.withValues(alpha: .8))),
          ],
        ),
        const SizedBox(height: 5.2),
        Text(
          drop.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: VFont.pjs(20.8, FontWeight.w600, VC.onColour, height: 1.2, ls: -0.416),
        ),
        const SizedBox(height: 5.2),
        Row(
          children: [
            Text('by', style: meta),
            const SizedBox(width: 4.539),
            Flexible(
              child: Text(
                drop.seller,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: VFont.manrope(13.618, FontWeight.w700, VC.onColour),
              ),
            ),
            const SizedBox(width: 4.539),
            const VSvg('assets/vingo/common/ic_verified_white.svg', size: 12.483),
            const SizedBox(width: 4.539),
            Text(live ? '· ${drop.bids} bids' : '· ${count(drop.waiting)} waiting', style: meta),
          ],
        ),
        const SizedBox(height: 13.867),
        // The CTA cross-fades when the countdown runs out and the drop goes live.
        AnimatedSwitcher(
          duration: VMotion.base,
          switchInCurve: VMotion.out,
          transitionBuilder: (c, a) => FadeTransition(
            opacity: a,
            child: ScaleTransition(scale: Tween(begin: .96, end: 1.0).animate(a), child: c),
          ),
          child: live
              ? _BidCta(key: const ValueKey('bid'), drop: drop, onTap: onBid)
              : _OpensCta(key: const ValueKey('opens'), left: opensLeft(drop, clock), reminded: reminded, onBell: onBell),
        ),
      ],
    );
  }
}

const _tnum = [FontFeature.tabularFigures()];

class _BidCta extends StatelessWidget {
  const _BidCta({super.key, required this.drop, required this.onTap});
  final Drop drop;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    child: _gold(Container(
      height: 45.067,
      // events/drop-card/cta-live/bg: yellow; dark: accent/yellow → soft/yellow + Dark/Elevation 3.
      // Dark: the yellow gloss (as in light CTAs) is painted behind.
      decoration: VTheme.dark ? null : BoxDecoration(color: VC.yellow500, borderRadius: BorderRadius.circular(999)),
      child: InsetHairline(
        radius: 999,
        color: VTheme.pick(const Color(0x00FFFFFF), DarkInk.veilWhite10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const VSvg('assets/vingo/common/ic_gavel.svg', size: 16),
            const SizedBox(width: 5.2),
            Text('Bid now · ${inrOf(drop.topBid)}', style: VFont.onest(13.867, FontWeight.w600, VC.onLightColour)),
          ],
        ),
      ),
    )),
  );
}

String inrOf(int v) => '₹${count(v)}';

class _OpensCta extends StatelessWidget {
  const _OpensCta({super.key, required this.left, required this.reminded, required this.onBell});
  final Duration left;
  final bool reminded;
  final VoidCallback onBell;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Container(
          height: 45.067,
          decoration: BoxDecoration(color: VC.onColour, borderRadius: BorderRadius.circular(999)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const VSvg('assets/vingo/common/ic_clock.svg', size: 15.6),
              const SizedBox(width: 5.2),
              Text('Opens in ${opensInLabel(left)}', style: VFont.onest(13.867, FontWeight.w600, VC.onLightColour).copyWith(fontFeatures: _tnum)),
            ],
          ),
        ),
      ),
      const SizedBox(width: 6.933),
      BellButton(size: 45.067, icon: 17.333, on: reminded, onTap: onBell),
    ],
  );
}

/// Bell circle: ink glass when off; flips to white with an ink bell when a reminder is set,
/// with a wobble on the bell and a pop on the circle. Pinned to light (it sits on the drop card).
class BellButton extends StatelessWidget {
  const BellButton({super.key, required this.size, required this.icon, required this.on, required this.onTap});
  final double size, icon;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    scale: 0.9,
    child: Cue(
      kind: CueKind.pop,
      active: on,
      child: AnimatedContainer(
        duration: VMotion.fast,
        curve: Curves.easeOut,
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: on ? VC.onColour : VC.onLightColour,
          shape: BoxShape.circle,
          border: Border.all(color: VC.onColour, width: 0.867),
          boxShadow: VShadow.chip,
        ),
        child: Cue(
          kind: CueKind.wobble,
          active: on,
          duration: const Duration(milliseconds: 720),
          child: VSvg('assets/vingo/common/ic_bell_white.svg', size: icon, color: on ? VC.onLightColour : null),
        ),
      ),
    ),
  );
}

Widget _gold(Widget child) => VTheme.dark ? Gloss.behind(child) : child;
