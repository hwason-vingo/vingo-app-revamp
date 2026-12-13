import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../widgets/gloss.dart';
import '../widgets/primitives.dart';
import 'auction.dart';
import 'bid_models.dart';
import 'bid_tokens.dart';
import 'leaderboard.dart' show standingColor;

/// PDP bottom area (Figma "Fade" + "Nav" + "Clock", and the three "Nav state" components
/// 1553:34309 / 34346 / 34383): white fade, 60 clock bubble, 36 status row, and the bar with the
/// glossy "Custom" button and the yellow slide-to-bid.
class BidBottomBar extends StatefulWidget {
  const BidBottomBar({
    super.key,
    required this.auction,
    required this.celebrate,
    required this.onCustom,
    required this.onSlide,
    required this.onInfo,
  });

  final Auction auction;

  /// Bumped each time the user takes #1 → status row pops.
  final int celebrate;
  final VoidCallback onCustom, onInfo;
  final Future<void> Function() onSlide;

  /// Height of the fade (Figma 225) — the scroll content keeps clear of it.
  static const fadeHeight = 225.0;

  /// Distance from the screen bottom to the bar's bottom edge (Figma 19 on an iPhone 16 Pro: the
  /// 34 pt home-indicator inset less 15).
  static double barBottom(BuildContext context) {
    final b = MediaQuery.paddingOf(context).bottom;
    return b > 0 ? math.max(b - 15, 8) : 16;
  }

  @override
  State<BidBottomBar> createState() => _BidBottomBarState();
}

class _BidBottomBarState extends State<BidBottomBar> with SingleTickerProviderStateMixin {
  late final AnimationController _pop = AnimationController.unbounded(vsync: this, value: 1);
  int? _prevRank;
  int? _lastRank;

  @override
  void initState() {
    super.initState();
    _lastRank = widget.auction.myRank;
  }

  @override
  void didUpdateWidget(BidBottomBar old) {
    super.didUpdateWidget(old);
    final r = widget.auction.myRank;
    if (r != _lastRank) {
      _prevRank = _lastRank ?? widget.auction.ranked.length;
      _lastRank = r;
    }
    if (widget.celebrate != old.celebrate) {
      // Pop: dip to 0.9 then spring back with a bouncy overshoot.
      _pop.value = 0.9;
      _pop.animateWith(SpringSimulation(const SpringDescription(mass: 1, stiffness: 380, damping: 14), 0.9, 1, 1.5));
    }
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.auction;
    final s = a.standing;
    final bottom = BidBottomBar.barBottom(context);
    return SizedBox(
      height: math.max(BidBottomBar.fadeHeight, bottom + 176),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // White fade behind the bar (Figma gradient, 225 tall to the screen edge).
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: BidBottomBar.fadeHeight,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x00FFFFFF),
                      Color(0x59FFFFFF),
                      Color(0xB3FFFFFF),
                      Color(0xEBFFFFFF),
                      VC.white,
                      VC.white,
                    ],
                    stops: [0, 0.15, 0.30, 0.42, 0.55, 1],
                  ),
                ),
              ),
            ),
          ),
          // Clock bubble: right 16, 10 above the status row.
          Positioned(
            right: 16,
            bottom: bottom + 60 + 10 + 36 + 10,
            child: ClockBubble(endsAt: a.endsAt, color: s == BidStanding.none ? VC.green500 : standingColor(s)),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: bottom + 60 + 10,
            height: 36,
            child: AnimatedBuilder(
              animation: _pop,
              builder: (_, child) => Transform.scale(scale: _pop.value, child: child),
              child: Pressable(
                onTap: widget.onInfo,
                scale: 0.98,
                child: _StatusPill(auction: a, fromRank: _prevRank),
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: bottom,
            height: 60,
            child: Row(
              children: [
                Pressable(
                  onTap: widget.onCustom,
                  child: Gloss(
                    color: VC.white,
                    radius: 30,
                    height: 60,
                    shadows: const [BoxShadow(color: Color(0x14000000), offset: Offset(0, 2), blurRadius: 8)],
                    padding: const EdgeInsets.only(left: 14, right: 16),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const VSvg(BidAssets.sliders, size: 20),
                        const SizedBox(width: 8),
                        Text('Custom', style: BidText.button),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SlideToConfirm(label: 'Slide to bid ${inr(a.nextBid)}', onConfirmed: widget.onSlide),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The 36-tall status row. Before bidding: white, 3D gavel, "Bid ₹836 to take #1". After:
/// green "#1 You’re winning · hold on", yellow "#2 ₹20 behind · bid ₹876", red "#7 ₹120 behind…".
class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.auction, this.fromRank});
  final Auction auction;
  final int? fromRank;

  static const Curve _ease = Cubic(0.22, 1, 0.36, 1);

  @override
  Widget build(BuildContext context) {
    final a = auction;
    final s = a.standing;
    final mine = a.mine;
    final text = switch (s) {
      BidStanding.none => 'Bid ${inr(a.nextBid)} to take #1',
      BidStanding.winning => 'You’re winning · hold on',
      _ => '${inr(a.topBid - (mine?.amount ?? 0))} behind · bid ${inr(a.nextBid)}',
    };
    final target = s == BidStanding.none ? VC.white : standingColor(s);
    // The fill blends green → yellow → red in place (no swap), the rank chip counts, and the copy
    // cross-fades with a small rise.
    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(end: target),
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeInOut,
      builder: (_, c, child) => Gloss(
        color: c ?? target,
        radius: 18,
        height: 36,
        shadows: s == BidStanding.none
            ? const [BoxShadow(color: Color(0x14000000), offset: Offset(0, 2), blurRadius: 4)]
            : const [],
        padding: const EdgeInsets.only(left: 4, right: 14),
        child: child,
      ),
      child: Row(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 320),
            child: s == BidStanding.none
                ? const Icon3d(BidAssets.i3dGavel, key: ValueKey('gavel'), size: 28)
                : Container(
                    key: const ValueKey('rank'),
                    width: 28,
                    height: 28,
                    decoration: const BoxDecoration(color: VC.white, shape: BoxShape.circle),
                    alignment: Alignment.center,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: (fromRank ?? a.myRank!).toDouble(), end: a.myRank!.toDouble()),
                      duration: const Duration(milliseconds: 650),
                      curve: _ease,
                      builder: (_, v, _) => Text('#${v.round()}', style: VFont.manrope(11, FontWeight.w700, VC.ink)),
                    ),
                  ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRect(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 380),
                switchInCurve: _ease,
                switchOutCurve: const Cubic(0.4, 0, 1, 1),
                layoutBuilder: (current, previous) =>
                    Stack(alignment: Alignment.centerLeft, children: [...previous, ?current]),
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween(begin: const Offset(0, 0.6), end: Offset.zero).animate(anim),
                    child: child,
                  ),
                ),
                child: Text(
                  text,
                  key: ValueKey(text),
                  style: BidText.bodySmallStrong,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 60 glossy bubble with a live countdown ("1:27 HRS" / "9:59 MIN") and a progress ring:
/// track 2.5 white @ 30 %, arc white @ 95 % from 12 o'clock clockwise, sweep = time left / 2 h
/// (≥ 1 h) or / 1 h (under an hour) — matching the three Figma states.
class ClockBubble extends StatefulWidget {
  const ClockBubble({super.key, required this.endsAt, required this.color});
  final DateTime endsAt;
  final Color color;

  @override
  State<ClockBubble> createState() => _ClockBubbleState();
}

class _ClockBubbleState extends State<ClockBubble> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var left = widget.endsAt.difference(DateTime.now());
    if (left.isNegative) left = Duration.zero;
    final hrs = left.inHours >= 1;
    final big = hrs
        ? '${left.inHours}:${(left.inMinutes % 60).toString().padLeft(2, '0')}'
        : '${left.inMinutes}:${(left.inSeconds % 60).toString().padLeft(2, '0')}';
    final frac = hrs
        ? left.inMilliseconds / const Duration(hours: 2).inMilliseconds
        : left.inMilliseconds / const Duration(hours: 1).inMilliseconds;
    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(end: widget.color),
      duration: const Duration(milliseconds: 420),
      builder: (_, c, _) => Gloss(
        color: c ?? widget.color,
        radius: 30,
        width: 60,
        height: 60,
        sheen: 0.38,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: frac.clamp(0.0, 1.0)),
                duration: const Duration(milliseconds: 600),
                curve: const Cubic(0.22, 1, 0.36, 1),
                builder: (_, f, _) => CustomPaint(painter: _RingPainter(f)),
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Transform.translate(
                  offset: const Offset(0, 1),
                  child: Text(big, style: VFont.manrope(14, FontWeight.w700, VC.ink)),
                ),
                Opacity(
                  opacity: 0.7,
                  child: Text(hrs ? 'HRS' : 'MIN', style: VFont.manrope(9, FontWeight.w700, VC.ink)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.frac);
  final double frac;

  @override
  void paint(Canvas canvas, Size size) {
    // Ring: 50 outer diameter, 2.5 thick → centre radius 23.75.
    final c = size.center(Offset.zero);
    final rect = Rect.fromCircle(center: c, radius: 23.75);
    canvas.drawCircle(
      c,
      23.75,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = const Color(0x4DFFFFFF),
    );
    if (frac <= 0) return;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * frac,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = const Color(0xF2FFFFFF),
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.frac != frac;
}
