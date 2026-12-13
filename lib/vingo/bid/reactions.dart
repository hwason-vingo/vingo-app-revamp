import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../widgets/primitives.dart';
import 'bid_tokens.dart';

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
            color: VC.white,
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
                child: Transform.rotate(angle: -math.pi / 4 * open, child: const VSvg(BidAssets.plus, size: 18)),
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

  @override
  void initState() {
    super.initState();
    _t.animateWith(SpringSimulation(const SpringDescription(mass: 1, stiffness: 320, damping: 24), 0, 1, 0));
  }

  @override
  void dispose() {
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
                      color: VC.white,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: BidC.border),
                      boxShadow: BidShadow.floating,
                    ),
                    child: Row(
                      children: [
                        for (final (i, e) in kReactionEmojis.indexed) ...[
                          if (i > 0) const SizedBox(width: 2),
                          _PickerEmoji(emoji: e, index: i, onTap: () => close(e)),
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

/// Full-screen reaction burst (Figma 06, 1553:31251): white 72 % scrim, one 150 pt emoji popping
/// in the middle and 26 smaller ones flying out of the reaction button to the Figma positions,
/// then drifting up and fading. Plays once (~2.2 s) and calls [onDone].
class ReactionBurst extends StatefulWidget {
  const ReactionBurst({
    super.key,
    required this.emoji,
    required this.origin,
    required this.anchor,
    required this.onDone,
  });
  final String emoji;
  final Offset origin;
  final Rect anchor;
  final VoidCallback onDone;

  @override
  State<ReactionBurst> createState() => _ReactionBurstState();
}

class _ReactionBurstState extends State<ReactionBurst> with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(vsync: this, duration: const Duration(milliseconds: 2300));

  // Figma 06: (left, top, box w, box h, rotation°, font size, opacity) of each 🔥 in a 402 × 874 frame.
  static const _p = [
    (262.31, 455.03, 64.146, 74.814, -1.71, 61.101, .52),
    (341.38, 252.58, 27.224, 30.894, 4.56, 24.276, .62),
    (302.48, 680.09, 33.067, 36.918, -12.01, 26.416, .83),
    (7.03, 297.36, 39.698, 45.123, -5.26, 35.063, .99),
    (22.17, 176.54, 26.312, 31.261, 0.58, 25.909, .51),
    (-1.9, 693.34, 68.535, 78.461, 5.35, 61.015, .88),
    (347.48, 350.52, 50.225, 57.357, -5.92, 44.369, .77),
    (176.97, 347.17, 44.553, 49.536, 14.77, 34.773, .82),
    (332.98, 59.24, 84.151, 90.024, 22.82, 60.067, .64),
    (131.17, 696.01, 56.463, 64.149, -7.85, 48.683, .46),
    (67.28, 114.56, 62.54, 71.241, -7.03, 54.535, .51),
    (195.97, 233.09, 35.043, 38.711, -13.76, 27.24, .69),
    (193.59, 685.47, 66.455, 73.478, -15.22, 51.674, .65),
    (117.28, 265.58, 60.124, 65.705, -18.99, 44.862, .71),
    (301.61, 530.5, 64.052, 72.455, -8.55, 54.199, .55),
    (143.47, 401.26, 76.01, 82.475, 17.8, 57.007, .84),
    (319.93, 154.82, 75.813, 80.716, 24.72, 53.42, .93),
    (351.81, 348.93, 73.3, 80.906, -15.73, 56.612, .81),
    (97.65, 585.35, 30.864, 33.866, -12.95, 24.349, .52),
    (-10.37, 526.91, 53.966, 58.76, 19.93, 39.877, .66),
    (369.17, 473.19, 46.757, 52.358, 10.54, 38.146, .96),
    (-19.22, 562.73, 55.952, 62.173, -11.64, 45.367, .85),
    (296.81, 726.82, 64.17, 71.772, 12.48, 51.898, .5),
    (-28.09, 194.94, 60.681, 66.834, 16.09, 46.467, .49),
    (278.68, 452.79, 47.295, 51.857, 17.56, 35.728, .76),
    (106.82, 134.83, 51.826, 60.539, -1.8, 49.151, .49),
  ];

  @override
  void initState() {
    super.initState();
    HapticFeedback.heavyImpact();
    Future.delayed(const Duration(milliseconds: 160), () {
      if (mounted) HapticFeedback.lightImpact();
    });
    _t.forward().whenComplete(() {
      if (mounted) widget.onDone();
    });
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  static double _seg(double t, double a, double b) => ((t - a) / (b - a)).clamp(0.0, 1.0);
  static double _out(double x) => 1 - math.pow(1 - x, 3).toDouble();

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    // Figma positions are in a 402 × 874 frame; scale x to the screen width, keep y.
    final kx = size.width / 402;
    final ky = size.height / 874;
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _t,
        builder: (context, _) {
          final t = _t.value;
          final scrim = BidC.burstScrim * _seg(t, 0, 0.07) * (1 - _seg(t, 0.78, 1));
          final fadeAll = 1 - _seg(t, 0.62, 0.95);
          final children = <Widget>[
            Positioned.fill(
              child: ColoredBox(color: VC.white.withValues(alpha: scrim)),
            ),
            Positioned.fromRect(
              rect: widget.anchor,
              child: ReactionButton(onTap: () {}),
            ),
          ];
          for (final (i, p) in _p.indexed) {
            final delay = (i * 7 % 11) * 0.012;
            final fly = _out(_seg(t, delay, delay + 0.3));
            final drift = _seg(t, delay + 0.3, 1);
            final target = Offset((p.$1 + p.$3 / 2) * kx, (p.$2 + p.$4 / 2) * ky);
            final pos =
                Offset.lerp(widget.origin, target, fly)! +
                Offset(
                  math.sin((drift * 2 + i) * math.pi) * 6,
                  -90 * Curves.easeIn.transform(drift) * (0.6 + (i % 5) * 0.12),
                );
            final s = p.$6;
            children.add(
              Positioned(
                left: pos.dx - s * 0.6,
                top: pos.dy - s * 0.6,
                width: s * 1.2,
                height: s * 1.2,
                child: Opacity(
                  opacity: (p.$7 * math.min(1.0, fly * 2) * fadeAll).clamp(0.0, 1.0),
                  child: Transform.rotate(
                    angle: p.$5 * math.pi / 180 * fly,
                    child: Transform.scale(
                      scale: 0.3 + 0.7 * fly,
                      child: Center(child: Text(widget.emoji, style: _emoji(s))),
                    ),
                  ),
                ),
              ),
            );
          }
          // The hero emoji: 150 pt at (126, 330), pops with an overshoot then rises and fades.
          final pop = _seg(t, 0.03, 0.3);
          final heroScale = pop < 0.6 ? _out(pop / 0.6) * 1.15 : 1.15 - 0.15 * _out((pop - 0.6) / 0.4);
          final rise = Curves.easeIn.transform(_seg(t, 0.55, 1));
          children.add(
            Positioned(
              left: (126 + 75) * kx - 100,
              top: (330 + 90) * ky - 100 - 60 * rise,
              width: 200,
              height: 200,
              child: Opacity(
                opacity: math.min(1.0, pop * 3) * fadeAll,
                child: Transform.scale(
                  scale: heroScale,
                  child: Center(
                    child: Text(widget.emoji, style: _emoji(150), softWrap: false, overflow: TextOverflow.visible),
                  ),
                ),
              ),
            ),
          );
          return Stack(clipBehavior: Clip.none, children: children);
        },
      ),
    );
  }
}
