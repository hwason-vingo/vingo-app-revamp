import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../bid/bid_models.dart';
import '../../bid/dark_paint.dart';
import '../../theme.dart';
import '../../widgets/primitives.dart';
import '../events_ui.dart' show showEventsToast;
import 'eob_data.dart';
import 'eob_motion.dart';
import 'eob_parts.dart';

const _ev = 'assets/vingo/events';

/// "End of bid · Final · won · Bagged it" (1690:1363), shown after the winner has paid.
///
/// Motion ("You bagged it · motion spec" 1780:2121): a face-down gold card charges up on white
/// (rays pulled in, shake), turns edge-on and flips over in a burst that floods the screen gold
/// (rings, flying sparkles), the result pill rolls from "Highest bid" to "Won at", then the
/// headline, copy and paid chip land and the buttons fade in. One clock (ms 0 → 7900) drives it;
/// tap before it's ready to skip, tap the card afterwards to replay.
class BaggedItPage extends StatefulWidget {
  const BaggedItPage({super.key, this.price = 836, this.outbid = 92, this.item = kEobItem});
  final int price, outbid;
  final EobItem item;

  @override
  State<BaggedItPage> createState() => _BaggedItPageState();
}

class _BaggedItPageState extends State<BaggedItPage> with SingleTickerProviderStateMixin, EobClock {
  static const _ready = 5270.0, _end = 7900.0, _idleFrom = 5670.0;
  static const _drop = 96.0;
  bool _hapticDone = false;
  bool _reduced = false;

  // ── tracks ──
  static const _slideUp = Track([(3400, _drop), (4070, 0)]);
  static final _wash = Track(const [(1030, 0), (1130, 1)], Ease.linear);
  static const _cardTy = Track([(0, -70), (530, 0), (1130, 0), (1260, -26), (1900, -32), (2110, -8), (2200, 10), (2300, -3), (2400, 0)]);
  static final _shake = Track([for (var i = 0; i < 13; i++) (560.0 + i * 40, i == 0 || i == 12 ? 0.0 : (i.isOdd ? 4.0 : -4.0))], Ease.linear);
  static const _rot = Track([(0, 12), (180, -10), (360, 5), (530, 0), (1130, 0), (1260, -5), (1900, -2), (2110, 0)]);
  static const _rotY = Track([(1130, 0), (1230, 90), (1231, -90), (1360, 14), (1480, 0)]);
  static const _sx = Track([(0, .66), (530, .56), (1000, .52), (1130, .66), (1300, 1.24), (1420, 1.16), (2110, 1.1), (2200, 1.22), (2300, 1.11), (2400, 1.14), (3400, 1.14), (4070, 1)]);
  static const _sy = Track([(0, .7), (530, .56), (1000, .5), (1130, .68), (1300, 1.18), (1420, 1.16), (2110, 1.2), (2200, 1.03), (2300, 1.17), (2400, 1.14), (3400, 1.14), (4070, 1)]);
  static const _sweep = Track([(1400, 0), (2000, 1)]);
  static final _highTy = Track(const [(2430, 0), (2560, 33)], Ease.quad);
  static final _highOp = Track(const [(2430, 1), (2560, 0)], Ease.linear);
  static final _wonTy = Track(const [(2500, -33), (2650, 3), (2760, 0)], Ease.outQuad);
  static const _headline = Track([(3200, 0), (3540, 1)]);
  static const _details = Track([(4200, 0), (4470, 1)]);
  static const _buttons = Track([(_ready, 0), (5570, 1)]);
  static const _shieldTy = Track([(4500, 0), (4760, -22), (4900, -20), (5080, 0), (5230, -4), (5560, 0)]);
  static const _shieldS = Track([(4500, 1), (4700, 1.6), (4900, 1.5), (5080, 1), (5120, .85), (5230, 1)]);
  static const _shieldRx = Track([(4500, 0), (5060, 720)]);

  bool get _isReady => ms >= _ready;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = MediaQuery.disableAnimationsOf(context);
    if (ms == 0 && !_hapticDone) {
      _reduced = reduced;
      startClock(reduced ? _end : 0);
    }
  }

  @override
  void onClock(double ms) {
    if (!_hapticDone && ms >= 1231) {
      _hapticDone = true;
      if (ms < 2000) HapticFeedback.mediumImpact();
    }
  }

  void _skip() {
    if (_isReady) return;
    _hapticDone = true;
    startClock(_end);
  }

  void _replay() {
    _hapticDone = false;
    startClock(0);
  }

  void _share() {
    Clipboard.setData(ClipboardData(text: 'I won the ${widget.item.title} for ${inr(widget.price)} on Vingo’s Freebie Friday!'));
    showEventsToast(context, 'Copied · paste it anywhere to share', icon: 'assets/vingo/events/ic_share_white_18.svg');
  }

  @override
  Widget build(BuildContext context) {
    final t = ms;
    final pad = MediaQuery.paddingOf(context);
    final dy = pad.top - 62; // Figma frames include a 62 pt status bar
    final w = MediaQuery.sizeOf(context).width;
    final cx = w / 2;
    final cy = 262 + dy; // hero centre
    final slide = _slideUp.at(t);
    final price = inr(widget.price);

    // Card transform.
    final m = Matrix4.identity()
      ..setEntry(3, 2, -1 / 900)
      ..translateByDouble(_shake.at(t), _cardTy.at(t), 0, 1)
      ..rotateZ(_rot.at(t) * math.pi / 180)
      ..rotateY(_rotY.at(t) * math.pi / 180)
      ..scaleByDouble(_sx.at(t), _sy.at(t), 1, 1);
    final faceDown = t < 1231;

    // Idle sheen: wait 3.2 s, sweep 1.1 s.
    double? sweep = t >= 1400 && t <= 2000 ? _sweep.at(t) : null;
    if (t >= _idleFrom && !_reduced) {
      final p = (t - _idleFrom) % 4300;
      if (p > 3200) sweep = Ease.inOutQuad((p - 3200) / 1100);
    }
    final twinkle = _reduced ? 0.5 : (t >= _idleFrom ? loop(t - _idleFrom, 1300) : 0.0);

    final pill = EobPill(
      outcome: EobOutcome.won,
      label: '',
      child: Stack(
        fit: StackFit.expand,
        children: [
          Opacity(
            opacity: _highOp.at(t),
            child: Transform.translate(
              offset: Offset(0, _highTy.at(t)),
              child: Center(child: Text('Highest bid $price', style: EobPill.textOf(EobOutcome.won))),
            ),
          ),
          Transform.translate(
            offset: Offset(0, _wonTy.at(t)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                VSvg(EobPill.iconOf(EobOutcome.won), size: 11),
                const SizedBox(width: 3.8),
                Text('Won at $price', style: EobPill.textOf(EobOutcome.won)),
              ],
            ),
          ),
        ],
      ),
    );

    Widget ringsAndSparkles() {
      List<double> op = [], sc = [];
      for (final at in const [1160.0, 1230.0, 1300.0]) {
        op.add(Track([(at, 0), (at + 160, 1)], Ease.linear).at(t));
        sc.add(Track([(at, .35), (at + 420, 1.06), (at + 620, 1)], Ease.outQuad).at(t));
      }
      op[2] *= 0.8;
      return EobHalo(
        outcome: EobOutcome.won,
        glowOpacity: _wash.at(t),
        ringOpacity: op,
        ringScale: sc,
      );
    }

    return ColoredBox(
      color: VC.white,
      child: Stack(
        children: [
          Positioned.fill(
            child: Opacity(opacity: _wash.at(t), child: const EobWash(outcome: EobOutcome.won)),
          ),
          // Dark: Figma "Celebration" (light rays, 16 confetti, 5 gold coins) behind the halo,
          // bursting in as the card flips.
          if (VTheme.dark && t > 1160)
            Positioned(
              left: cx - 329.5,
              top: cy - 329.5 + slide,
              width: 659,
              height: 659,
              child: IgnorePointer(
                child: Opacity(
                  opacity: Track([(1160, 0), (1460, 1)], Ease.linear).at(t),
                  child: Transform.scale(
                    scale: Track([(1160, 0.6), (1700, 1)], Ease.outQuad).at(t),
                    child: const VSvg('$_ev/won_celebration_dark.svg', size: 659),
                  ),
                ),
              ),
            ),
          // Rays pulled into the card while it charges.
          if (t > 370 && t < 1200)
            Positioned.fill(
              child: IgnorePointer(child: CustomPaint(painter: _RaysPainter(t, Offset(cx, cy + _drop)))),
            ),
          // Halo, sparkles and card move as one.
          Positioned(
            left: cx - EobHalo.size / 2,
            top: cy - EobHalo.size / 2 + slide,
            child: ringsAndSparkles(),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _SparklesPainter(t, Offset(cx, cy + slide), twinkle)),
            ),
          ),
          Positioned(
            left: cx - EobHeroCard.w / 2,
            top: cy - EobHeroCard.h / 2 + slide,
            child: Transform(
              transform: m,
              alignment: Alignment.center,
              child: GestureDetector(
                onTap: _isReady ? _replay : null,
                child: faceDown
                    ? const _CardBack()
                    : EobHeroCard(outcome: EobOutcome.won, item: widget.item, pill: pill, sweep: sweep, onShare: _isReady ? _share : null),
              ),
            ),
          ),

          // Eyebrow + headline (slide up with the card).
          Positioned(
            left: 20,
            right: 20,
            top: 452 + dy,
            child: Opacity(
              opacity: _headline.at(t),
              child: Transform.translate(
                offset: Offset(0, slide),
                child: Column(
                  children: [
                    const EobEyebrow(outcome: EobOutcome.won, text: 'You won'),
                    const SizedBox(height: 6.8),
                    Text(
                      'You bagged it!',
                      textAlign: TextAlign.center,
                      style: VFont.pjs(34, FontWeight.w700, VC.ink, height: 1.2, ls: -0.68),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 41,
            right: 41,
            top: 534 + dy,
            child: Opacity(
              opacity: _details.at(t),
              child: Column(
                children: [
                  EobBody('You outbid **${widget.outbid} collectors** for the ${widget.item.title}.'),
                  const SizedBox(height: 20),
                  EobInfoChip(
                    icon: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned(left: 8, top: 8, child: CustomPaint(painter: _ChipsPainter(t))),
                        Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, -1 / 300)
                            ..translateByDouble(0, _shieldTy.at(t), 0, 1)
                            ..scaleByDouble(_shieldS.at(t), _shieldS.at(t), 1, 1)
                            ..rotateX(_shieldRx.at(t) * math.pi / 180),
                          child: VSvg('$_ev/eob_ic_shield_check.svg', size: 16, color: darkTint(DarkInk.accentYellow)),
                        ),
                      ],
                    ),
                    text: '$price paid · arriving tomorrow',
                  ),
                ],
              ),
            ),
          ),

          // Skip.
          if (!_isReady) Positioned.fill(child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: _skip)),

          // Buttons.
          Positioned(
            left: 20,
            right: 20,
            bottom: math.max(pad.bottom, 8) + 6,
            child: IgnorePointer(
              ignoring: !_isReady,
              child: Opacity(
                opacity: _buttons.at(t),
                child: Column(
                  children: [
                    EobCta(label: 'Share your victory', icon: '$_ev/eob_ic_share.svg', onTap: _share),
                    const SizedBox(height: 14),
                    EobLink(label: 'View order', onTap: () => Navigator.of(context).maybePop()),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Face-down card: gold foil, inset rim and the Vingo wordmark.
class _CardBack extends StatelessWidget {
  const _CardBack();

  @override
  Widget build(BuildContext context) => Container(
    width: EobHeroCard.w,
    height: EobHeroCard.h,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(26),
      gradient: CssGradient(
        135,
        // Dark: metals · gold.
        colors: VTheme.pick(
          const [Color(0xFFFDF3C6), Color(0xFFF2D778), Color(0xFFD0A040), Color(0xFFF5DF92), Color(0xFFBE9138)],
          const [Color(0xFFFFF6D0), Color(0xFFFFE27A), Color(0xFFFFC226), Color(0xFFFFF0B8), Color(0xFFFFA51A)],
        ),
        stops: const [0, 0.22, 0.5, 0.75, 1],
      ),
      boxShadow: const [BoxShadow(color: Color(0x47966914), offset: Offset(0, 12), blurRadius: 28)],
    ),
    padding: const EdgeInsets.all(10),
    child: Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0x737A5518), width: 1.5),
      ),
      alignment: Alignment.center,
      child: const VSvg('$_ev/won_wordmark.svg', width: 96, height: 96 * 73 / 247),
    ),
  );
}

/// Ten gold bars pulled into the card centre, 200 ms each, staggered 62 ms from 380 ms.
class _RaysPainter extends CustomPainter {
  _RaysPainter(this.t, this.c);
  final double t;
  final Offset c;
  static const _deg = [-38.0, 205.0, 20.0, 150.0, -80.0, 250.0, 98.0, -20.0, 185.0, 60.0];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = VTheme.pick(const Color(0xFFE9C25A), DarkInk.accentYellow);
    for (final (i, d) in _deg.indexed) {
      final at = 380.0 + i * 62;
      if (t < at || t >= at + 200) continue;
      final tx = Track([(at, 135), (at + 200, 40)], Ease.quad).at(t);
      final sx = Track([(at, .25), (at + 110, 1.1), (at + 200, .5)]).at(t);
      canvas
        ..save()
        ..translate(c.dx, c.dy)
        ..rotate(d * math.pi / 180)
        ..translate(tx, 0)
        ..scale(sx, 1);
      canvas.drawRRect(RRect.fromLTRBR(0, -4, 34, 4, const Radius.circular(4)), paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_RaysPainter old) => old.t != t || old.c != c;
}

/// Stars and dots thrown out of the flip to their places around the card; stars twinkle at rest.
class _SparklesPainter extends CustomPainter {
  _SparklesPainter(this.t, this.c, this.twinkle);
  final double t, twinkle;
  final Offset c;

  static const _stars = [[-9, -188, 9], [-71, -157, 9], [134, -166, 11], [180, -154, 8], [57, -164, 6], [117, -120, 5], [163, -49, 7], [116, -68, 8], [-116, -68, 8], [-138, -62, 6], [-186, 70, 9], [172, 125, 8], [178, 160, 8], [21, 161, 7]];
  static const _gold = [[-158, -186, 3], [-59, -184, 4], [-94, -166, 2.5], [-13, -168, 5], [170, -162, 4.5], [-131, -122, 4], [-171, -99, 2.5], [-181, -36, 4.5], [-112, -32, 4], [-183, 0, 5], [187, -44, 3.5], [189, 20, 3.5], [-150, 89, 3], [-121, 88, 2.5], [-120, 129, 4.5], [-102, 156, 2.5], [158, 7, 3]];
  static const _white = [[27, -199, 4.5], [-98, -184, 4.5], [18, -182, 3.5], [-161, -152, 3.5], [144, -144, 3.5], [168, -95, 4], [-163, -14, 4.5], [-160, 27, 4], [112, 39, 4], [154, 35, 3.5], [147, 51, 3.5], [-190, 72, 4], [133, 72, 2.5], [92, 162, 4.5], [134, -51, 3]];

  ({Offset at, double size})? _fly(List<num> p, int i) {
    if (t < 1135) return null;
    final land = 1750.0 + (i % 5) * 80;
    final x = Track([(1135, p[0] * .25), (land, p[0].toDouble())], Ease.outCubic).at(t);
    final y = Track([(1135, p[1] * .25), (land, p[1].toDouble())], Ease.outCubic).at(t);
    final s = Track([(1135, .4), (1300, 2.1), (land + 250, 1)]).at(t);
    return (at: c + Offset(x, y), size: p[2] * s);
  }

  static Path _star(Offset o, double s) {
    final k = s / 24;
    Offset q(double x, double y) => o + Offset((x - 12) * k, (y - 12) * k);
    final a = q(12, 0), b = q(24, 12), cc = q(12, 24), d = q(0, 12);
    final c1 = q(13, 8), c2 = q(16, 11), c3 = q(16, 13), c4 = q(13, 16), c5 = q(11, 16), c6 = q(8, 13), c7 = q(8, 11), c8 = q(11, 8);
    return Path()
      ..moveTo(a.dx, a.dy)
      ..cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, b.dx, b.dy)
      ..cubicTo(c3.dx, c3.dy, c4.dx, c4.dy, cc.dx, cc.dy)
      ..cubicTo(c5.dx, c5.dy, c6.dx, c6.dy, d.dx, d.dy)
      ..cubicTo(c7.dx, c7.dy, c8.dx, c8.dy, a.dx, a.dy)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (t < 1135) return;
    for (final (i, p) in _gold.indexed) {
      final f = _fly(p, i)!;
      canvas.drawCircle(f.at, f.size / 2, Paint()..color = _goldDot);
    }
    for (final (i, p) in _white.indexed) {
      final f = _fly(p, i + 2)!;
      canvas.drawCircle(f.at, f.size / 2, Paint()..color = VC.onColour);
    }
    for (final (i, p) in _stars.indexed) {
      final f = _fly(p, i + 1)!;
      final o = i.isOdd ? 1 - 0.65 * twinkle : 0.35 + 0.65 * twinkle;
      canvas.drawPath(_star(f.at, f.size), Paint()..color = VTheme.pick(const Color(0xFFC2933A), DarkInk.softYellow).withValues(alpha: o));
    }
  }

  @override
  bool shouldRepaint(_SparklesPainter old) => old.t != t || old.c != c || old.twinkle != twinkle;
}

/// Seven chips thrown out when the paid shield lands (5090 ms, 520 ms life, reach 30).
class _ChipsPainter extends CustomPainter {
  _ChipsPainter(this.t);
  final double t;
  static const _at = 5090.0, _life = 520.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (t < _at || t > _at + _life) return;
    const n = 7;
    for (var i = 0; i < n; i++) {
      final a = i / n * math.pi * 2 + 0.4;
      final d = 30 * const [1.0, 0.78, 1.12][i % 3];
      final s = 9 * const [1.0, 0.45, 0.7, 0.35][i % 4];
      final k = Ease.outCubic(((t - _at) / _life).clamp(0, 1));
      final r = d * (0.35 + 0.65 * k);
      final op = Track(const [(_at, 1), (_at + _life * 0.6, 1), (_at + _life, 0)], Ease.linear).at(t);
      canvas
        ..save()
        ..translate(math.cos(a) * r, math.sin(a) * r)
        ..rotate((i * 40 + 160 * k) * math.pi / 180);
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: s, height: s * (i.isOdd ? 1 : 0.6)), Radius.circular(s * .25)),
        Paint()..color = (i % 3 == 0 ? VC.onColour : _goldDot).withValues(alpha: op),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ChipsPainter old) => old.t != t;
}

/// Gold dust (#E2BC5C); dark: rim/yellow.
Color get _goldDot => VTheme.pick(const Color(0xFFE2BC5C), const Color(0xFFFFE27A));
