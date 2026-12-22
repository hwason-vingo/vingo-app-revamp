import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../widgets/primitives.dart';
import 'bid_tokens.dart';
import 'dark_paint.dart';

const kReactionEmojis = ['🔥', '😍', '😮', '👏', '💸'];

TextStyle _emoji(double size) => VFont.pjs(size, FontWeight.w600, VC.ink, height: 1.2, ls: -size * 0.02);

/// The round 48 reaction button on the photo's bottom edge (Figma "Reactions" 338,376):
/// white, 1 px #D1D1D1 border, Elevation/3, 🔥 at 22.
class ReactionButton extends StatelessWidget {
  const ReactionButton({super.key, required this.onTap, this.onLongPress, this.open = 0});
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  /// 0 = 🔥, 1 = × (the button turns into the picker's close button).
  final double open;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: onLongPress == null
          ? null
          : () {
              HapticFeedback.mediumImpact();
              onLongPress!();
            },
      child: Pressable(
        onTap: onTap,
        scale: 0.9,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: VTheme.pick(VC.white, DarkInk.night200), // reaction/bg
            shape: BoxShape.circle,
            border: Border.all(color: BidC.border),
            boxShadow: BidShadow.floating,
          ),
          alignment: Alignment.center,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Opacity(
                opacity: (1 - open * 2).clamp(0.0, 1.0),
                child: Transform.scale(
                  scale: 1 - 0.4 * open.clamp(0.0, 1.0),
                  child: Text('🔥', style: _emoji(22)),
                ),
              ),
              Opacity(
                opacity: (open * 2 - 1).clamp(0.0, 1.0),
                child: Transform.rotate(
                  angle: -math.pi / 4 * open,
                  child: VSvg(BidAssets.plus, size: 18, color: darkTint(DarkInk.night900)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Emoji picker over a white 62 % scrim (Figma 05, 1553:30914): a 242 × 50 pill 8 pt left of
/// the reaction button, which becomes the close (×) button. Springs out of the button.
class ReactionPicker extends StatefulWidget {
  const ReactionPicker({super.key, required this.anchor, required this.onPick, required this.onClose});

  /// Reaction button rect in the overlay's coordinates.
  final Rect anchor;
  final ValueChanged<String> onPick;
  final VoidCallback onClose;

  @override
  State<ReactionPicker> createState() => ReactionPickerState();
}

class ReactionPickerState extends State<ReactionPicker> with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController.unbounded(vsync: this, value: 0);
  bool _closing = false;
  Timer? _idle;

  void _arm() {
    _idle?.cancel();
    _idle = Timer(ReactionMotion.pickerIdle, close);
  }

  void _tapped(String e) {
    widget.onPick(e);
    _arm();
  }

  @override
  void initState() {
    super.initState();
    _arm();
    _t.animateWith(SpringSimulation(const SpringDescription(mass: 1, stiffness: 320, damping: 24), 0, 1, 0));
  }

  @override
  void dispose() {
    _idle?.cancel();
    _t.dispose();
    super.dispose();
  }

  Future<void> close([String? picked]) async {
    if (_closing) return;
    _closing = true;
    if (picked != null) widget.onPick(picked);
    await _t.animateTo(0, duration: const Duration(milliseconds: 180), curve: const Cubic(0.32, 0, 0.67, 0));
    widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.anchor;
    return AnimatedBuilder(
      animation: _t,
      builder: (context, _) {
        final v = _t.value;
        final o = v.clamp(0.0, 1.0);
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => close(),
                child: ColoredBox(color: VC.white.withValues(alpha: BidC.reactScrim * o)),
              ),
            ),
            Positioned(
              left: a.left - 8 - 242,
              top: a.center.dy - 25,
              width: 242,
              height: 50,
              child: Opacity(
                opacity: o,
                child: Transform.scale(
                  scale: 0.4 + 0.6 * v,
                  alignment: Alignment.centerRight,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: VTheme.pick(VC.white, DarkInk.night200), // reaction/bg
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: BidC.border),
                      boxShadow: BidShadow.floating,
                    ),
                    child: Row(
                      children: [
                        for (final (i, e) in kReactionEmojis.indexed) ...[
                          if (i > 0) const SizedBox(width: 2),
                          _PickerEmoji(emoji: e, index: i, onTap: () => _tapped(e)),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned.fromRect(
              rect: a,
              child: ReactionButton(open: o, onTap: () => close()),
            ),
          ],
        );
      },
    );
  }
}

/// One 44 × 44 emoji cell: pops in staggered (right to left, nearest the button first) and
/// lifts on press.
class _PickerEmoji extends StatefulWidget {
  const _PickerEmoji({required this.emoji, required this.index, required this.onTap});
  final String emoji;
  final int index;
  final VoidCallback onTap;

  @override
  State<_PickerEmoji> createState() => _PickerEmojiState();
}

class _PickerEmojiState extends State<_PickerEmoji> with SingleTickerProviderStateMixin {
  late final AnimationController _s = AnimationController.unbounded(vsync: this, value: 0.3);

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: 30 * (4 - widget.index) + 40), () {
      if (mounted) {
        _s.animateWith(SpringSimulation(const SpringDescription(mass: 1, stiffness: 420, damping: 16), _s.value, 1, 0));
      }
    });
  }

  @override
  void dispose() {
    _s.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: widget.onTap,
      scale: 1.25,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Center(
          child: AnimatedBuilder(
            animation: _s,
            builder: (_, child) => Transform.scale(scale: _s.value, child: child),
            child: Text(widget.emoji, style: _emoji(26)),
          ),
        ),
      ),
    );
  }
}

/// Freebie Friday reactions: the subtle float (motion handoff `reaction_float.dart`).
/// Each tap sends one small (24), 85 %-opaque emoji 260 up from the button in 1.4 s, with a little sway
/// and tilt, then it fades. Other people's reactions drift up the same way at 20 / 75 %. Nothing covers the page.
abstract final class ReactionMotion {
  static const duration = Duration(milliseconds: 1800);
  static const double durationMs = 1800, rise = 360, size = 46, ambientSize = 24, ambientOpacity = 0.7;
  static const double peak = 1.0, spawnAbove = 6, jitterX = 6;
  static const int maxAlive = 24;
  static const ambientEveryMs = (350, 1200);
  static const pickerIdle = Duration(milliseconds: 4000);
  static const _tau = math.pi * 2;

  static double _easeOutBack(double x, [double s = 1.4]) => 1 + (s + 1) * math.pow(x - 1, 3) + s * math.pow(x - 1, 2);
  static double _easeInOut(double x) => x < 0.5 ? 2 * x * x : 1 - math.pow(-2 * x + 2, 2) / 2;

  static double x(double t, FloatPath p) =>
      p.drift * math.pow(t, 1.2) + p.wobble * (math.sin(_tau * 1.1 * t + p.phase) - math.sin(p.phase));
  static double y(double t) => -rise * (0.6 * t + 0.4 * (1 - (1 - t) * (1 - t)));

  static double scale(double t) {
    final ms = t * durationMs;
    // Pops in big at the button, then shrinks steadily to ~half as it climbs.
    if (ms < 160) return 0.6 + 0.4 * _easeOutBack(ms / 160);
    return 1 - 0.5 * _easeInOut(((ms - 160) / (durationMs - 160)).clamp(0.0, 1.0));
  }

  static double opacity(double t, [double top = peak]) {
    final ms = t * durationMs;
    if (ms < 100) {
      final k = ms / 100;
      return top * (1 - (1 - k) * (1 - k));
    }
    if (t < 0.6) return top;
    final k = ((t - 0.6) / 0.4).clamp(0.0, 1.0);
    return top * (1 - k * k);
  }

  static double rotationDeg(double t, FloatPath p) => p.r0 + 6 * math.sin(_tau * 0.9 * t + p.phase2);
}

class FloatPath {
  const FloatPath({required this.drift, required this.wobble, required this.phase, required this.r0, required this.phase2, this.jitter = 0});
  final double drift, wobble, phase, r0, phase2, jitter;

  static FloatPath random(math.Random r) => FloatPath(
        drift: -26 + r.nextDouble() * 18,
        wobble: 4 + r.nextDouble() * 3,
        phase: r.nextDouble() * math.pi * 2,
        r0: -10 + r.nextDouble() * 20,
        phase2: r.nextDouble() * math.pi * 2,
        jitter: (r.nextDouble() * 2 - 1) * ReactionMotion.jitterX,
      );
}

class ReactionLayerController {
  _ReactionLayerState? _state;

  /// Your own tap: 24, full peak, selection haptic.
  void spawn(String emoji) {
    HapticFeedback.selectionClick();
    _state?._add(emoji, mine: true);
  }

  /// Someone else's reaction: 20, 75 % of the peak.
  void spawnAmbient(String emoji) => _state?._add(emoji, mine: false);
}

/// Full-screen, touch-through layer. [origin] is the reaction button's top-centre in this layer.
class ReactionLayer extends StatefulWidget {
  const ReactionLayer({super.key, required this.controller, required this.origin, this.ambient = false});
  final ReactionLayerController controller;
  final Offset origin;
  final bool ambient;

  @override
  State<ReactionLayer> createState() => _ReactionLayerState();
}

class _Float {
  _Float(this.emoji, this.path, this.size, this.peak, this.born);
  final String emoji;
  final FloatPath path;
  final double size, peak;
  final Duration born;
}

class _ReactionLayerState extends State<ReactionLayer> with SingleTickerProviderStateMixin {
  final _rng = math.Random();
  final _floats = <_Float>[];
  Duration _now = Duration.zero;
  Duration _nextAmbient = const Duration(milliseconds: 600);
  late final Ticker _ticker = createTicker((now) {
    _now = now;
    _floats.removeWhere((f) => now - f.born >= ReactionMotion.duration);
    if (widget.ambient && now >= _nextAmbient) {
      _add(_rng.nextDouble() < 0.55 ? '🔥' : kReactionEmojis[1 + _rng.nextInt(kReactionEmojis.length - 1)], mine: false);
      final (lo, hi) = ReactionMotion.ambientEveryMs;
      _nextAmbient = now + Duration(milliseconds: lo + _rng.nextInt(hi - lo));
    }
    if (_floats.isEmpty && !widget.ambient) _ticker.stop();
    setState(() {});
  });

  @override
  void initState() {
    super.initState();
    widget.controller._state = this;
    if (widget.ambient) _ticker.start();
  }

  @override
  void didUpdateWidget(ReactionLayer old) {
    super.didUpdateWidget(old);
    if (old.controller._state == this) old.controller._state = null;
    widget.controller._state = this;
    if (widget.ambient && !_ticker.isActive) _ticker.start();
  }

  @override
  void dispose() {
    // The layer remounts when the picker opens above it; only let go of the controller if a newer layer hasn't taken it.
    if (widget.controller._state == this) widget.controller._state = null;
    _ticker.dispose();
    super.dispose();
  }

  void _add(String e, {required bool mine}) {
    if (!_ticker.isActive) {
      _ticker.start();
      _now = Duration.zero;
      _nextAmbient = const Duration(milliseconds: 600);
      _floats.clear();
    }
    _floats.add(_Float(e, FloatPath.random(_rng), mine ? ReactionMotion.size : ReactionMotion.ambientSize,
        mine ? ReactionMotion.peak : ReactionMotion.peak * ReactionMotion.ambientOpacity, _now));
    if (_floats.length > ReactionMotion.maxAlive) _floats.removeAt(0);
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.origin.translate(0, -ReactionMotion.spawnAbove);
    return IgnorePointer(
      child: Stack(clipBehavior: Clip.none, children: [for (final f in _floats) _float(f, o)]),
    );
  }

  Widget _float(_Float f, Offset o) {
    final t = ((_now - f.born).inMicroseconds / 1000 / ReactionMotion.durationMs).clamp(0.0, 1.0);
    final s = f.size;
    return Positioned(
      left: o.dx - s / 2 + f.path.jitter + ReactionMotion.x(t, f.path),
      top: o.dy - s + ReactionMotion.y(t),
      width: s,
      height: s,
      child: Opacity(
        opacity: ReactionMotion.opacity(t, f.peak),
        child: Transform.rotate(
          angle: ReactionMotion.rotationDeg(t, f.path) * math.pi / 180,
          child: Transform.scale(
            scale: ReactionMotion.scale(t),
            child: Center(
              child: Text(f.emoji, textAlign: TextAlign.center, style: TextStyle(fontSize: s * 0.92, height: 1.0, shadows: const [
                Shadow(color: Color(0x40000000), blurRadius: 8, offset: Offset(0, 3)),
              ])),
            ),
          ),
        ),
      ),
    );
  }
}
