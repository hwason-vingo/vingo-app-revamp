import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../widgets/gloss.dart';
import '../widgets/primitives.dart';
import '../widgets/slab.dart';
import 'auction.dart';
import 'bid_models.dart';
import 'bid_tokens.dart';
import 'dark_paint.dart';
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
    this.onClockLongPress,
  });

  final Auction auction;

  /// QA: long-press the clock to end the drop now.
  final VoidCallback? onClockLongPress;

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

class _BidBottomBarState extends State<BidBottomBar> with TickerProviderStateMixin {
  late final AnimationController _pop = AnimationController.unbounded(vsync: this, value: 1);

  /// Colour change = the status pill flips over like a card (old colour turns away, new colour
  /// flips in and overshoots), the clock bubble spins like a coin, and a heavy haptic lands at
  /// the turn. Starts a beat after the leaderboard begins moving.
  late final AnimationController _flip = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 950),
    value: 1,
  )..addListener(_flipTick);
  bool _flipHalf = true;
  Timer? _flipDelay;
  _PillData? _oldFace;
  late _PillData _face = _PillData.of(widget.auction);
  int? _prevRank;
  int? _lastRank;

  @override
  void initState() {
    super.initState();
    _lastRank = widget.auction.myRank;
  }

  void _flipTick() {
    if (!_flipHalf && _flip.value >= 0.5) {
      _flipHalf = true;
      HapticFeedback.heavyImpact();
    }
  }

  @override
  void didUpdateWidget(BidBottomBar old) {
    super.didUpdateWidget(old);
    final r = widget.auction.myRank;
    if (r != _lastRank) {
      _prevRank = _lastRank ?? widget.auction.ranked.length;
      _lastRank = r;
    }
    final next = _PillData.of(widget.auction);
    if (next.standing != _face.standing) {
      _oldFace = _face;
      _flipHalf = false;
      _flip.value = 0;
      _flipDelay?.cancel();
      _flipDelay = Timer(const Duration(milliseconds: 220), () {
        if (mounted) _flip.forward(from: 0);
      });
    }
    _face = next;
    if (widget.celebrate != old.celebrate) {
      // Pop: dip to 0.9 then spring back with a bouncy overshoot.
      _pop.value = 0.9;
      _pop.animateWith(SpringSimulation(const SpringDescription(mass: 1, stiffness: 380, damping: 14), 0.9, 1, 1.5));
    }
  }

  @override
  void dispose() {
    _flipDelay?.cancel();
    _flip.dispose();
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
          Positioned(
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
                      VC.white.withAlpha(0x00),
                      VC.white.withAlpha(0x59),
                      VC.white.withAlpha(0xB3),
                      VC.white.withAlpha(0xEB),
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
            child: AnimatedBuilder(
              animation: _flip,
              builder: (_, child) {
                final t = _flip.value;
                if (t >= 1) return child!;
                // A coin: full turn about the vertical axis with an 8 pt rim and a little lift.
                final spin = Curves.easeInOutCubic.transform(t) * 2 * math.pi;
                final lift = 1 + 0.18 * math.sin(math.pi * t);
                final rim = _rimOf(s == BidStanding.none ? VC.green500 : standingColor(s));
                return Transform.scale(
                  scale: lift,
                  child: Slab(
                    size: const Size(60, 60),
                    radius: 30,
                    angle: spin,
                    axis: SlabAxis.y,
                    thickness: 9,
                    edge: rim,
                    front: child!,
                    back: child,
                  ),
                );
              },
              child: GestureDetector(
                onLongPress: widget.onClockLongPress,
                child: ClockBubble(endsAt: a.endsAt, color: s == BidStanding.none ? VC.green500 : standingColor(s)),
              ),
            ),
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
                child: AnimatedBuilder(
                  animation: _flip,
                  builder: (_, _) {
                    final t = _flip.value;
                    final old = _oldFace;
                    if (old == null || t >= 1) return _StatusPill(data: _face, fromRank: _prevRank);
                    // One solid plate: old face on the front, new face on the back, a 10 pt rim
                    // between. It winds back a touch, flips over and overshoots before settling.
                    final angle = math.pi * Curves.easeInOutBack.transform(t);
                    final bump = math.sin(math.pi * t.clamp(0.0, 1.0));
                    final glow = standingColor(_face.standing);
                    // Rim takes the colour of whichever face is turned toward you.
                    final turned = math.cos(angle) >= 0 ? old.standing : _face.standing;
                    final rim = VTheme.dark ? _hueOf(turned).deep700 : _rimOf(_pillColor(turned));
                    return LayoutBuilder(
                      builder: (context, c) => Stack(
                        clipBehavior: Clip.none,
                        children: [
                          // Glow of the new colour blooming behind the turn.
                          Positioned.fill(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: [
                                  BoxShadow(
                                    color: glow.withValues(alpha: 0.65 * bump * t),
                                    blurRadius: 30,
                                    spreadRadius: 3 * bump,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Transform.scale(
                            scale: 1 + 0.1 * bump,
                            child: Slab(
                              size: c.biggest,
                              radius: 18,
                              angle: angle,
                              thickness: 12,
                              edge: rim,
                              front: _StatusPill(key: const ValueKey('old'), data: old, fromRank: old.rank),
                              back: _StatusPill(key: const ValueKey('new'), data: _face, fromRank: _prevRank),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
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
                  // Dark: night/200 with a white 10 % sheen and inner shadows only (Events dark mode 04).
                  child: Gloss(
                    color: VTheme.pick(VC.white, DarkInk.night200),
                    radius: 30,
                    height: 60,
                    sheen: VTheme.pick(0.32, 0.10),
                    insetShadows: VTheme.dark ? _customDarkInsets : null,
                    shadows: VTheme.dark
                        ? const []
                        : const [BoxShadow(color: Color(0x14000000), offset: Offset(0, 2), blurRadius: 8)],
                    padding: const EdgeInsets.only(left: 14, right: 16),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        VSvg(VTheme.pick(BidAssets.sliders, 'assets/vingo/bid/ic_sliders_dark.svg'), size: 20),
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
/// Plate rim: same hue, deeper and richer (golden for yellow, not olive).
Color _rimOf(Color c) {
  final h = HSLColor.fromColor(c);
  return h
      .withLightness((h.lightness * 0.8).clamp(0.0, 1.0))
      .withSaturation((h.saturation * 1.1).clamp(0.0, 1.0))
      .toColor();
}

Color _pillColor(BidStanding s) => s == BidStanding.none ? VC.white : standingColor(s);

/// Dark: the status pill and timer use the hue recipe — grey before bidding, green winning,
/// yellow outbid, red behind (2711:5624 / 2711:5645).
DarkHue _hueOf(BidStanding s) => switch (s) {
  BidStanding.winning => DarkHue.green,
  BidStanding.outbid => DarkHue.yellow,
  BidStanding.behind => DarkHue.red,
  BidStanding.none => DarkHue.grey,
};

/// Lerps the dark hue sweeps so colour changes keep their light-mode timing.
class _GradientTween extends Tween<LinearGradient?> {
  _GradientTween({super.end});
  @override
  LinearGradient? lerp(double t) => LinearGradient.lerp(begin, end, t);
}

/// Dark pill/timer drop shadows + rim, shared by [_StatusPill] and [ClockBubble].
Widget _darkHueGloss({
  required DarkHue hue,
  required LinearGradient gradient,
  required double radius,
  double? width,
  required double height,
  EdgeInsetsGeometry? padding,
  required Widget child,
}) => Gloss(
  color: hue.deep900,
  gradient: gradient,
  rim: hue.edge,
  sheen: 0,
  insetShadows: Gloss.darkLip,
  shadows: DarkInk.pillDrop,
  radius: radius,
  width: width,
  height: height,
  padding: padding,
  child: child,
);

/// What the status pill shows; snapshotted so the old face can flip away after the auction moved on.
class _PillData {
  const _PillData(this.standing, this.text, this.rank);
  final BidStanding standing;
  final String text;
  final int? rank;

  factory _PillData.of(Auction a) {
    final s = a.standing;
    final text = switch (s) {
      BidStanding.none => 'Bid ${inr(a.nextBid)} to take #1',
      BidStanding.winning => 'You’re winning · hold on',
      _ => '${inr(a.topBid - (a.mine?.amount ?? 0))} behind · bid ${inr(a.nextBid)}',
    };
    return _PillData(s, text, a.myRank);
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({super.key, required this.data, this.fromRank});
  final _PillData data;
  final int? fromRank;

  static const Curve _ease = Cubic(0.22, 1, 0.36, 1);

  @override
  Widget build(BuildContext context) {
    final s = data.standing;
    final target = s == BidStanding.none ? VC.white : standingColor(s);
    if (VTheme.dark) {
      final hue = _hueOf(s);
      return TweenAnimationBuilder<LinearGradient?>(
        tween: _GradientTween(end: hue.pill(162)),
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeInOut,
        builder: (_, g, child) => _darkHueGloss(
          hue: hue,
          gradient: g ?? hue.pill(162),
          radius: 18,
          height: 36,
          padding: const EdgeInsets.only(left: 4, right: 14),
          child: child!,
        ),
        child: _row(s, hue.soft),
      );
    }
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
      child: _row(s, null),
    );
  }

  Widget _row(BidStanding s, Color? ink) {
    final text = data.text;
    return Row(
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 320),
          child: s == BidStanding.none
              ? const Icon3d(BidAssets.i3dGavel, key: ValueKey('gavel'), size: 28)
              : Container(
                  key: const ValueKey('rank'),
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(color: VC.white, shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: (fromRank ?? data.rank!).toDouble(), end: data.rank!.toDouble()),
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
                style: ink == null ? BidText.bodySmallStrong : BidText.bodySmallStrong.copyWith(color: ink),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      ],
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
    if (VTheme.dark) {
      final hue = _clockHue(widget.color);
      return TweenAnimationBuilder<LinearGradient?>(
        tween: _GradientTween(end: hue.disc()),
        duration: const Duration(milliseconds: 420),
        builder: (_, g, _) => _darkHueGloss(
          hue: hue,
          gradient: g ?? hue.disc(),
          radius: 30,
          width: 60,
          height: 60,
          child: _face(frac, big, hrs, hue.soft),
        ),
      );
    }
    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(end: widget.color),
      duration: const Duration(milliseconds: 420),
      builder: (_, c, _) => Gloss(
        color: c ?? widget.color,
        radius: 30,
        width: 60,
        height: 60,
        sheen: 0.38,
        child: _face(frac, big, hrs, VC.ink),
      ),
    );
  }

  static DarkHue _clockHue(Color c) {
    if (c == VC.yellow500) return DarkHue.yellow;
    if (c == BidC.red500) return DarkHue.red;
    return DarkHue.green;
  }

  Widget _face(double frac, String big, bool hrs, Color ink) => Stack(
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
            child: Text(big, style: VFont.manrope(14, FontWeight.w700, ink)),
          ),
          Opacity(opacity: 0.7, child: Text(hrs ? 'HRS' : 'MIN', style: VFont.manrope(9, FontWeight.w700, ink))),
        ],
      ),
    ],
  );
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

/// Dark Custom button inner shadows: 0 -4 8 black 40 %, 0 2 2 white 16 %.
const _customDarkInsets = [
  InsetShadow(Color(0x66000000), Offset(0, -4), 8),
  InsetShadow(Color(0x29FFFFFF), Offset(0, 2), 2),
];
