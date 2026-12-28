import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../bid/bid_models.dart';
import '../../bid/dark_paint.dart';
import '../../theme.dart';
import '../../widgets/primitives.dart';
import 'eob_motion.dart';
import 'eob_parts.dart' show EobCta;
import 'gold_fx.dart';

/// "Events/Won overlay" (1777:1776) with "Events/Won sheet" (1787:1903): the moment the drop
/// ends and you hold #1, the PDP frosts over and a full-width light sheet springs up with a big
/// 3D trophy, light rays, coins and confetti, the live 24-hour pay-by countdown, a short Later
/// and a wide Pay ₹{bid} now. Later, tap outside or swipe the sheet down to dismiss.
///
/// Motion (one clock, ms from mount): frost 0 → 1 in 240 ms while the sheet springs up
/// (stiffness 220, damping 20). Trophy pops 0.6 → 1 with a −8° tilt (spring 280 / 15, +140 ms)
/// and then floats ±3 pt; rays fade in and turn slowly (24 s a turn); glow breathes ±4 %
/// (2.4 s); the halo rings scale in and one ripple runs out. Coins, confetti and glints burst
/// out of the trophy (700 ms ease-out, 14 ms stagger) and then bob; glints twinkle. Title,
/// body and buttons fade up 10 pt (300 / 360 / 420 ms); one gloss sweep crosses Pay at
/// 900 ms. Success haptic at 420 ms.
class WonPayOverlay extends StatefulWidget {
  const WonPayOverlay({
    super.key,
    required this.amount,
    required this.onPay,
    required this.onClose,
    this.payWithin = const Duration(hours: 23, minutes: 59, seconds: 41),
  });
  final int amount;
  final Duration payWithin;
  final VoidCallback onPay, onClose;

  @override
  State<WonPayOverlay> createState() => _WonPayOverlayState();
}

class _WonPayOverlayState extends State<WonPayOverlay> with TickerProviderStateMixin, EobClock<WonPayOverlay> {
  static const _travel = 560.0, _overscan = 80.0;
  late final AnimationController _y = AnimationController.unbounded(vsync: this, value: _travel);
  late final AnimationController _out = AnimationController(vsync: this, duration: const Duration(milliseconds: 200));
  late final DateTime _deadline = DateTime.now().add(widget.payWithin);
  bool _closing = false, _buzzed = false;

  @override
  void initState() {
    super.initState();
    startClock();
    _y.animateWith(SpringSimulation(RnSpring.payIn, _travel, 0, 0));
  }

  @override
  void onClock(double ms) {
    if (!_buzzed && ms >= 420) {
      _buzzed = true;
      HapticFeedback.mediumImpact();
    }
    if (_left == Duration.zero) _close();
  }

  @override
  void dispose() {
    _y.dispose();
    _out.dispose();
    super.dispose();
  }

  Duration get _left {
    final d = _deadline.difference(DateTime.now());
    return d.isNegative ? Duration.zero : d;
  }

  Future<void> _close() async {
    if (_closing) return;
    _closing = true;
    unawaited(_out.forward());
    await _y.animateTo(_travel, duration: const Duration(milliseconds: 220), curve: Curves.easeInCubic);
    widget.onClose();
  }

  void _drag(DragUpdateDetails d) {
    if (_closing) return;
    _y.value = math.max(0, _y.value + d.delta.dy);
  }

  void _release(DragEndDetails d) {
    if (_closing) return;
    if (_y.value > 110 || d.velocity.pixelsPerSecond.dy > 1000) {
      _close();
    } else {
      _y.animateWith(SpringSimulation(RnSpring.payBack, _y.value, 0, d.velocity.pixelsPerSecond.dy));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final l = _left;
    String two(int v) => v.toString().padLeft(2, '0');
    final clock = '${two(l.inHours)}:${two(l.inMinutes % 60)}:${two(l.inSeconds % 60)}';
    final price = inr(widget.amount);
    final frost = timeline(ms, 0, 240, Ease.outQuad) * (1 - _out.value);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: VTheme.pick(SystemUiOverlayStyle.dark, SystemUiOverlayStyle.light),
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(onTap: _close, child: FrostBackdrop(t: frost)),
          ),
          // The sheet runs [_overscan] pt past the bottom edge so its spring overshoot never shows
          // a gap underneath.
          Positioned(
            left: 0,
            right: 0,
            bottom: -_overscan,
            child: Transform.translate(
              offset: Offset(0, _y.value),
              child: GestureDetector(
                onVerticalDragUpdate: _drag,
                onVerticalDragEnd: _release,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: VTheme.pick(VC.white, DarkInk.night100), // sheet/bg
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                    // Elevation/4 Sheet (dark: Dark/Elevation 4 Sheet)
                    boxShadow: VTheme.pick(
                      const [BoxShadow(color: Color(0x1F000000), offset: Offset(0, -4), blurRadius: 24)],
                      DarkInk.elevation4,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                    child: Stack(
                      children: [
                        Positioned.fill(child: CustomPaint(painter: _StagePainter(ms))),
                        Positioned.fill(child: _Trophy(ms: ms)),
                        Column(
                          children: [
                            const SizedBox(height: 218),
                            FadeUp(
                              t: timeline(ms, 300, 380),
                              child: Text('You won the bid!', style: VFont.titleLarge),
                            ),
                            const SizedBox(height: 9),
                            FadeUp(
                              t: timeline(ms, 360, 380),
                              child: SizedBox(
                                width: 300,
                                child: Text.rich(
                                  TextSpan(
                                    text: 'Pay within ',
                                    children: [
                                      TextSpan(
                                        text: clock,
                                        style: VFont.manrope(14, FontWeight.w700, VC.ink, height: 1.4)
                                            .copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
                                      ),
                                      const TextSpan(text: ' to make it yours. After that, it goes to the next in line.'),
                                    ],
                                  ),
                                  textAlign: TextAlign.center,
                                  style: VFont.manrope(14, FontWeight.w500, VC.text2, height: 1.4),
                                ),
                              ),
                            ),
                            const SizedBox(height: 40),
                            FadeUp(
                              t: timeline(ms, 420, 380),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 22),
                                child: Row(
                                  children: [
                                    _LaterButton(onTap: _close),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Stack(
                                        children: [
                                          EobCta(label: 'Pay $price now', onTap: widget.onPay),
                                          Positioned.fill(
                                            child: IgnorePointer(
                                              child: CustomPaint(
                                                painter: SweepPainter(timeline(ms, 900, 750, Ease.inOutQuad)),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: math.max(bottom, 12) + 26 + _overscan),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Quiet 100 × 56 outline: text/primary at 12 %, label Onest SemiBold 16 text/secondary.
class _LaterButton extends StatelessWidget {
  const _LaterButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    scale: 0.97,
    child: Container(
      width: 100,
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: VC.ink.withValues(alpha: 0.12)),
      ),
      child: Text('Later', style: VFont.onest(16, FontWeight.w600, VC.text2)),
    ),
  );
}

// ── Trophy (Events 3D/trophy, 158 at 122, 36) ──────────────────────────────

const _trophySpring = SpringDescription(mass: 1, stiffness: 280, damping: 15);

/// Trophy pop progress (0 → ~1.05 → 1) and its idle float (pt, negative = up).
double _pop(double ms) => springAt(_trophySpring, ms - 140, 0, 1);
double _float(double ms) => -3 * math.sin(ms / 3000 * 2 * math.pi) * timeline(ms, 1100, 700, Ease.inOutSine);

class _Trophy extends StatelessWidget {
  const _Trophy({required this.ms});
  final double ms;

  @override
  Widget build(BuildContext context) {
    final s = _pop(ms);
    return LayoutBuilder(
      builder: (_, c) => Stack(
        children: [
          Positioned(
            left: (c.maxWidth - 402) / 2 + 122,
            top: 36,
            width: 158,
            height: 158,
            child: Opacity(
              opacity: timeline(ms, 140, 180),
              child: Transform.translate(
                offset: Offset(0, 28 * (1 - s) + _float(ms)),
                child: Transform.rotate(
                  angle: -8 * math.pi / 180 * (1 - s),
                  child: Transform.scale(
                    scale: 0.6 + 0.4 * s,
                    child: Image.asset(VTheme.art3d('assets/vingo/events/won_trophy.png'), fit: BoxFit.contain),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Everything behind the trophy ──────────────────────────────────────────

enum _Kind { coin, confetti, glint }

class _Piece {
  _Piece(this.kind, this.x, this.y, this.size, this.rot, [Color? color, this.opacity = 1]) : color = color ?? Gold.g400;
  final _Kind kind;

  /// Figma top-left and size in the 402-wide sheet.
  final double x, y, size, rot;
  final Color color;
  final double opacity;
}

/// Wash, light rays, streaks, grabber, glow, halo rings, floor shadow, coins, confetti, glints
/// and gold dust, all in the sheet's 402 grid (centred on wider screens).
class _StagePainter extends CustomPainter {
  _StagePainter(this.ms);
  final double ms;

  static const _centre = Offset(201, 126); // rays + rings
  static const _burst = Offset(201, 115); // trophy centre

  static List<_Piece> get _pieces => <_Piece>[
    _Piece(_Kind.coin, 62, 110, 30, 18),
    _Piece(_Kind.coin, 312, 76, 24, -22),
    _Piece(_Kind.coin, 92, 54, 16, -10),
    _Piece(_Kind.coin, 300, 156, 18, 26),
    _Piece(_Kind.confetti, 54, 72, 13, 35, Gold.g400),
    _Piece(_Kind.confetti, 118, 164, 13, -20, VC.yellow500),
    _Piece(_Kind.confetti, 338, 118, 13, 60, Gold.g400),
    _Piece(_Kind.confetti, 268, 44, 13, -35, VC.purple500),
    _Piece(_Kind.confetti, 140, 40, 13, 20, Gold.pink500),
    _Piece(_Kind.confetti, 350, 184, 13, 15, VC.yellow500),
    _Piece(_Kind.confetti, 40, 154, 13, -50, VC.purple200),
    _Piece(_Kind.glint, 120, 96, 20, 0),
    _Piece(_Kind.glint, 272, 112, 16, 0),
    _Piece(_Kind.glint, 250, 54, 10, 0, Gold.g400, 0.8),
    _Piece(_Kind.glint, 150, 60, 8, 0, Gold.g400, 0.8),
    _Piece(_Kind.glint, 286, 178, 9, 0, Gold.rim),
  ];

  // (x, y, size, opacity) of the 26 gold dust dots.
  static const _dust = <(double, double, double, double)>[
    (301.0, 45.4, 2.0, .50), (50.5, 75.5, 1.9, .61), (314.4, 98.6, 2.6, .87), (364.4, 124.7, 2.0, .68),
    (170.8, 56.7, 2.0, .86), (12.0, 102.2, 1.6, .61), (169.8, 59.6, 2.6, .78), (298.0, 86.8, 3.0, .47),
    (54.6, 122.6, 3.1, .49), (341.5, 82.6, 3.0, .64), (352.3, 73.0, 2.6, .79), (75.0, 54.1, 2.9, .86),
    (268.1, 69.6, 2.8, .59), (70.8, 90.9, 1.9, .64), (206.2, 35.7, 2.2, .54), (306.1, 60.9, 3.2, .47),
    (274.6, 94.3, 2.1, .86), (153.0, 95.3, 2.3, .87), (224.3, 92.9, 1.6, .60), (360.5, 129.3, 2.7, .79),
    (191.5, 87.6, 2.6, .68), (305.6, 134.8, 3.0, .84), (242.6, 92.4, 3.0, .76), (237.9, 52.6, 2.3, .80),
    (249.3, 60.1, 3.2, .49), (126.2, 58.3, 2.5, .59),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    // Top wash: gold/200 60 % → gold/50 @50 → bg/primary, 250 tall, full width.
    final wash = Rect.fromLTWH(0, 0, size.width, 250);
    canvas.drawRect(
      wash,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          // Dark (revised page): violet 7A3FF2 → 4A20A8 → night/100, never olive.
          colors: VTheme.pick(
            [const Color(0x99F8D467), Gold.g50, VC.white],
            const [Color(0xFF7A3FF2), Color(0xFF4A20A8), DarkInk.night100],
          ),
          stops: const [0, 0.5, 1],
        ).createShader(wash),
    );

    canvas
      ..save()
      ..translate((size.width - 402) / 2, 0);
    if (VTheme.dark) {
      // Dark: the rays fade out above the title so they never run behind the text and buttons,
      // and there are no hard white streaks.
      canvas.saveLayer(const Rect.fromLTWH(-200, -200, 802, 640), Paint());
      _rays(canvas);
      canvas
        ..drawRect(
          const Rect.fromLTWH(-200, -200, 802, 640),
          Paint()
            ..blendMode = BlendMode.dstIn
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFFFFFF), Color(0xFFFFFFFF), Color(0x00FFFFFF)],
              stops: [0, 0.5, 1],
            ).createShader(const Rect.fromLTWH(0, 0, 402, 210)),
        )
        ..restore();
    } else {
      _rays(canvas);
      _streaks(canvas);
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(177, 12, 48, 4), const Radius.circular(2)),
      Paint()..color = VTheme.pick(VC.white, DarkInk.veilWhite24), // sheet/grabber
    );
    _glowAndRings(canvas);
    _floorShadow(canvas);
    _dustDots(canvas);
    for (final (i, p) in _pieces.indexed) {
      _piece(canvas, i, p);
    }
    canvas.restore();
  }

  void _rays(Canvas canvas) {
    final a = timeline(ms, 120, 500);
    if (a <= 0) return;
    const r = 230.0, n = 22, w = 0.06;
    final path = Path();
    for (var i = 0; i < n; i++) {
      final t = i / n * 2 * math.pi;
      path
        ..moveTo(0, 0)
        ..lineTo(math.cos(t - w) * r, math.sin(t - w) * r)
        ..lineTo(math.cos(t + w) * r, math.sin(t + w) * r)
        ..close();
    }
    canvas
      ..save()
      ..translate(_centre.dx, _centre.dy)
      ..rotate(ms / 24000 * 2 * math.pi)
      ..scale(0.9 + 0.1 * a)
      ..drawPath(
        path,
        Paint()
          ..shader = RadialGradient(
            colors: [
              VC.onColour.withValues(alpha: 0.75 * a),
              VC.onColour.withValues(alpha: 0.25 * a),
              VC.onColour.withValues(alpha: 0),
            ],
            stops: const [0, 0.55, 1],
          ).createShader(Rect.fromCircle(center: Offset.zero, radius: r)),
      )
      ..restore();
  }

  void _streaks(Canvas canvas) {
    final a = timeline(ms, 200, 600);
    if (a <= 0) return;
    final paint = Paint()..color = VC.onColour.withValues(alpha: 0.38 * a);
    for (final (x, w) in const [(-70.0, 40.0), (-24.0, 14.0), (300.0, 40.0), (354.0, 14.0)]) {
      canvas
        ..save()
        ..translate(x - 24 * (1 - a), -30)
        ..rotate(38 * math.pi / 180)
        ..drawRect(Rect.fromLTWH(0, 0, w, 280), paint)
        ..restore();
    }
  }

  void _glowAndRings(Canvas canvas) {
    final g = timeline(ms, 120, 420);
    if (g > 0) {
      final breathe = 1 + 0.04 * math.sin(ms / 2400 * 2 * math.pi) * timeline(ms, 900, 600, Ease.inOutSine);
      final s = (0.8 + 0.2 * g) * breathe;
      paintOvalGlow(
        canvas,
        Rect.fromCenter(center: _centre, width: 300 * s, height: 220 * s),
        [Gold.g200.withValues(alpha: 0.9 * g), Gold.g200.withValues(alpha: 0)],
      );
    }
    final r = timeline(ms, 220, 500);
    if (r > 0) {
      final ring = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Gold.g400.withValues(alpha: 0.25 * r);
      for (final d in const [196.0, 150.0]) {
        canvas.drawCircle(_centre, d / 2 * (0.85 + 0.15 * r), ring);
      }
    }
    final rp = timeline(ms, 380, 1000);
    if (rp > 0 && rp < 1) {
      canvas.drawCircle(
        _centre,
        (150 + 200 * rp) / 2,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = Gold.g400.withValues(alpha: 0.35 * (1 - rp)),
      );
    }
  }

  void _floorShadow(Canvas canvas) {
    final s = _pop(ms).clamp(0.0, 1.2);
    if (s <= 0) return;
    final lift = -_float(ms) / 3; // 0 … 1 when the trophy is up
    final k = (0.5 + 0.5 * s) * (1 - 0.06 * lift);
    paintOvalGlow(
      canvas,
      Rect.fromCenter(center: const Offset(201, 194), width: 124 * k, height: 20 * k),
      [Gold.g700.withValues(alpha: 0.35 * s.clamp(0.0, 1.0)), Gold.g700.withValues(alpha: 0)],
    );
  }

  void _dustDots(Canvas canvas) {
    for (final (i, (x, y, d, o)) in _dust.indexed) {
      final a = timeline(ms, 450 + i * 20.0, 400);
      if (a <= 0) continue;
      final tw = 0.75 + 0.25 * math.sin(ms / 1300 * 2 * math.pi + i * 1.7);
      canvas.drawCircle(Offset(x + d / 2, y + d / 2), d / 2, Paint()..color = Gold.g400.withValues(alpha: o * a * tw));
    }
  }

  void _piece(Canvas canvas, int i, _Piece p) {
    final start = 260 + i * 14.0;
    final b = timeline(ms, start, 700, Ease.outCubic);
    if (b <= 0) return;
    final w = p.kind == _Kind.confetti ? 5.0 : p.size;
    final h = switch (p.kind) {
      _Kind.coin => p.size * 0.82,
      _Kind.confetti => 13.0,
      _Kind.glint => p.size,
    };
    final target = Offset(p.x + w / 2, p.y + h / 2);
    final idle = timeline(ms, start + 700, 600, Ease.inOutSine);
    final bob = 3 * math.sin(ms / 2600 * 2 * math.pi + i * 0.9) * idle;
    final at = Offset.lerp(_burst, target, b)! + Offset(0, bob);
    final spin = (1 - b) * (i.isEven ? 240 : -240);
    final alpha = timeline(ms, start, 120) * p.opacity;

    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate((-p.rot + spin) * math.pi / 180);
    switch (p.kind) {
      case _Kind.coin:
        _coin(canvas, p.size, alpha);
      case _Kind.confetti:
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: 5, height: 13), const Radius.circular(2.5)),
          Paint()..color = p.color.withValues(alpha: alpha),
        );
      case _Kind.glint:
        final tw = 0.6 + 0.4 * (0.5 + 0.5 * math.sin(ms / 1600 * 2 * math.pi + i * 1.3)) * idle + 0.4 * (1 - idle);
        canvas
          ..scale((0.3 + 0.7 * b) * tw)
          ..drawPath(starPath(Offset.zero, p.size), Paint()..color = p.color.withValues(alpha: alpha));
    }
    canvas.restore();
  }

  /// Gold coin seen at an angle: gold/700 edge, gold/50 → gold/200 → gold/400 face with a
  /// gold/rim ring and a gold/700 inner ring at 50 %.
  void _coin(Canvas canvas, double w, double alpha) {
    final fh = w * 0.76;
    canvas.translate(-w / 2, -w * 0.41);
    final face = Rect.fromLTWH(0, 0, w, fh);
    canvas
      ..drawOval(Rect.fromLTWH(0, w * 0.06, w, fh), Paint()..color = Gold.g700.withValues(alpha: alpha))
      ..drawOval(
        face,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [Gold.g50, Gold.g200, Gold.g400].map((c) => c.withValues(alpha: alpha)).toList(),
            stops: const [0, 0.35, 1],
          ).createShader(face),
      )
      ..drawOval(
        face.deflate(0.5),
        Paint()
          ..style = PaintingStyle.stroke
          ..color = Gold.rim.withValues(alpha: alpha),
      )
      ..drawOval(
        Rect.fromLTWH(w * 0.18, w * 0.13, w * 0.64, w * 0.5),
        Paint()
          ..style = PaintingStyle.stroke
          ..color = Gold.g700.withValues(alpha: 0.5 * alpha),
      );
  }

  @override
  bool shouldRepaint(_StagePainter old) => old.ms != ms;
}
