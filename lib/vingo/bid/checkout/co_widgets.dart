import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../theme.dart';
import '../../widgets/primitives.dart';
import '../dark_paint.dart';
import 'checkout_data.dart';
import '../../widgets/gloss.dart' show Gold3D;

/// Figma y (frames 10–13 assume a 62 pt status bar) → screen y on this device.
double coY(BuildContext context, double figmaY) => figmaY - 62 + MediaQuery.paddingOf(context).top;

/// Frames 11 / 12 app bar: 40 grey circle with arrow-left + Title/Medium, at y 54.
class CoAppBar extends StatelessWidget {
  const CoAppBar({super.key, required this.title, this.onBack});
  final String title;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 16, top: coY(context, 54)),
      child: Row(
        children: [
          CoRoundButton(onTap: onBack ?? () => Navigator.of(context).maybePop()),
          const SizedBox(width: 12),
          Text(title, style: VFont.pjs(20, FontWeight.w600, VC.ink, height: 1.2, ls: -0.4)),
        ],
      ),
    );
  }
}

/// Circle icon button (arrow-left by default). Grey fill, or white + floating shadow on the map.
class CoRoundButton extends StatelessWidget {
  const CoRoundButton({
    super.key,
    required this.onTap,
    this.size = 40,
    this.floating = false,
    this.child,
    this.darkFill = DarkInk.night200,
  });
  final VoidCallback onTap;
  final double size;
  final bool floating;
  final Widget? child;

  /// Fill in dark mode (header back: night/200; sheet close: night/300).
  final Color darkFill;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: 0.9,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: VTheme.dark ? (floating ? DarkInk.night200 : darkFill) : (floating ? VC.white : VC.bg2),
          shape: BoxShape.circle,
          boxShadow: floating ? coFloating : null,
        ),
        child: child ?? VSvg(CoAsset.arrowLeft, size: 18, color: darkTint(DarkInk.night900)),
      ),
    );
  }
}

/// "Icon 3D/*" — a tile from the Figma 3D icon sheet, clipped to a circle.
class Co3D extends StatelessWidget {
  const Co3D(this.asset, {super.key, this.size = 32});
  final String asset;
  final double size;

  @override
  Widget build(BuildContext context) => ClipOval(
    // Dark: the transparent "Events 3D" exports (the light tiles have white baked in).
    child: Image.asset(icon3dFor(asset), width: size, height: size, fit: BoxFit.cover, filterQuality: FilterQuality.medium),
  );
}

/// Full-width pill button (56 tall, Label/Button). Yellow fill or 1.5 ink outline.
class CoButton extends StatelessWidget {
  const CoButton({super.key, required this.label, required this.onTap, this.outline = false, this.enabled = true});
  final String label;
  final VoidCallback onTap;
  final bool outline, enabled;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: enabled ? onTap : null,
      scale: 0.97,
      child: AnimatedOpacity(
        duration: VMotion.fast,
        opacity: enabled ? 1 : 0.45,
        child: _goldIn(!outline, Container(
          height: 56,
          alignment: Alignment.center,
          // Dark: primary = accent/yellow → soft/yellow + Dark/Elevation 3 (label cta/primary/fg);
          // outline = cta/outline stroke night/600, label night/900.
          // Dark primary: the 3D gold button (Gold3D) is painted behind.
          decoration: VTheme.dark && !outline
              ? null
              : BoxDecoration(
                  color: outline ? VC.white : VC.yellow500,
                  borderRadius: BorderRadius.circular(999),
                  border: outline ? Border.all(color: VTheme.pick(VC.ink, DarkInk.night600), width: 1.5) : null,
                ),
          child: Text(label, style: VFont.onest(16, FontWeight.w600, outline ? VC.ink : VC.onLightColour)),
        )),
      ),
    );
  }
}

class CoDivider extends StatelessWidget {
  const CoDivider({super.key});
  @override
  Widget build(BuildContext context) => SizedBox(height: 1, width: double.infinity, child: ColoredBox(color: CoC.border));
}

/// Icon + two-line text (+ optional grey chevron) row used across the frames.
class CoInfoRow extends StatelessWidget {
  const CoInfoRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.chevron = false,
    this.onTap,
  });
  final Widget icon;
  final String title;
  final String? subtitle;
  final bool chevron;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final row = Row(
      crossAxisAlignment: subtitle == null ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        icon,
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: VFont.manrope(13, FontWeight.w700, VC.ink)),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(subtitle!, style: VFont.manrope(12, FontWeight.w500, VC.text2)),
              ],
            ],
          ),
        ),
        if (chevron) VSvg(CoAsset.chevron, size: 16, color: CoC.icon3),
      ],
    );
    if (onTap == null) return row;
    return Pressable(onTap: onTap, scale: 0.98, child: row);
  }
}

/// Bottom bar of frames 11 / 12: 32 px white fade, then white bar behind [child].
/// [above] = white bar height above the child (Figma: 18 for 11, 10 for 12); [below] = gap
/// between the child and the home indicator safe area.
class CoBottomBar extends StatelessWidget {
  const CoBottomBar({super.key, required this.child, this.above = 10, this.below = 0, this.side = 16});
  final Widget child;
  final double above, below, side;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final kb = mq.viewInsets.bottom;
    final bottom = kb > 0 ? kb + 12 : mq.padding.bottom + below;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IgnorePointer(
          child: SizedBox(
            height: 32,
            width: double.infinity,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [VC.white.withAlpha(0x00), VC.white],
                ),
              ),
            ),
          ),
        ),
        ColoredBox(
          color: VC.white,
          child: Padding(
            padding: EdgeInsets.fromLTRB(side, above, side, bottom),
            child: child,
          ),
        ),
      ],
    );
  }
}

// ── Map ──────────────────────────────────────────────────────────────────

/// One building block of the stylised map (rounded rect, border-default @ 60 %).
class _Block {
  const _Block(this.x, this.y, this.w, this.h);
  final double x, y, w, h;
}

/// A road: a white band of [width] through ([cx], [cy]) at [angle] degrees.
class _Road {
  const _Road(this.cx, this.cy, this.angle, this.width);
  final double cx, cy, angle, width;
}

/// Frame 10 map (1553:33088), 402 × 874, transcribed rectangle by rectangle.
const _mapBlocks = [
  _Block(26.42, 183.72, 70.329, 59.404), _Block(11.58, 687.82, 67.025, 56.357),
  _Block(94.34, 610.32, 77.259, 51.006), _Block(180.42, 176.65, 82.021, 32.289),
  _Block(205.28, 376.88, 83.038, 36.847), _Block(357.53, 760.09, 48.334, 30.804),
  _Block(364.19, 140.18, 44.454, 52.877), _Block(250.09, 212.98, 65.347, 58.818),
  _Block(159.15, 174.68, 47.927, 83.195), _Block(41.74, 603.63, 74.294, 46.502),
  _Block(12.01, 725.44, 60.619, 47.603), _Block(169.22, 177.41, 52.705, 77.511),
  _Block(285.07, 508.34, 78.208, 50.497), _Block(161.05, 61.61, 45.521, 40.537),
  _Block(253.74, 503.63, 39.336, 51.087), _Block(156.18, 383.65, 102.862, 46.196),
  _Block(161.19, 338.81, 66.719, 74.952), _Block(278.7, 94.67, 54.484, 41.255),
  _Block(325.07, 758.88, 54.925, 70.933), _Block(280.45, 498.39, 100.88, 76.182),
  _Block(110.1, 273.85, 74.818, 29.349), _Block(255.73, 575.37, 51.061, 50.039),
  _Block(-17.18, 275.67, 54.67, 81.56), _Block(15.95, 776.51, 77.004, 52.703),
  _Block(216.17, 362.45, 67.938, 76.849), _Block(340.29, 199.99, 44.757, 72.42),
  _Block(264.24, 543.99, 37.708, 36.649), _Block(72.39, 649.46, 82.223, 76.697),
  _Block(12.88, 6.67, 47.807, 30.094), _Block(318.98, 105.61, 73.597, 74.521),
  _Block(92.39, 377.73, 70.581, 30.915), _Block(72.58, 225.07, 40.487, 47.917),
  _Block(46.16, -9.28, 91.339, 35.652), _Block(142.16, 76.59, 79.68, 32.836),
  _Block(-16.61, 590.49, 69.462, 51.221), _Block(115.79, 728.64, 67.598, 69.376),
  _Block(87.71, 275.37, 86.187, 63.794), _Block(13.32, 44.29, 41.401, 77.34),
  _Block(-8.14, 466.71, 49.043, 45.026), _Block(197.04, 709.42, 66.768, 49.123),
  _Block(28.35, 703.79, 72.97, 51.607), _Block(344.37, 528.26, 82.34, 55.935),
];

const _mapRoads = [
  _Road(201, 183.68, 0, 18), _Road(201, 439.76, 0, 22), _Road(201, 642.2, 0, 14),
  _Road(104.48, 437, 90, 16), _Road(291.4, 437, 90, 20),
  _Road(210.55, 438.92, 24, 14), _Road(209.85, 3.41, -18, 10),
  // Beyond the Figma frame (visible while panning).
  _Road(201, -150, 0, 16), _Road(201, 1010, 0, 18), _Road(-140, 437, 90, 18), _Road(560, 437, 90, 16),
];

/// Frame 11 mini map (1553:33188), 362 × 124.
const _miniBlocks = [
  _Block(325.34, 37.6, 59.165, 40.16), _Block(336.05, 43.36, 82.075, 42.184),
  _Block(331.52, 79.22, 62.351, 55.038), _Block(238.69, -7.9, 61.351, 63.514),
  _Block(299.64, 10.1, 98.952, 68.994), _Block(290.54, 67.4, 52.438, 45.898),
];
const _miniRoads = [
  _Road(185, 36.28, 0, 18), _Road(185, 77.96, 0, 22), _Road(185, 106.2, 0, 14),
  _Road(96.8, 62, 90, 16), _Road(269, 62, 90, 20),
  _Road(193.57, 173.91, 24, 14), _Road(193.27, -57.17, -18, 10),
];

/// Stylised street map. [offset] pans the content (frame 10); outside the Figma frame the
/// blocks are filled in procedurally so panning never shows an empty canvas.
class CoMapPainter extends CustomPainter {
  CoMapPainter({this.offset = Offset.zero, this.mini = false});
  final Offset offset;
  final bool mini;

  static final List<_Block> _extra = _generateExtra();

  static List<_Block> _generateExtra() {
    final r = math.Random(7);
    final out = <_Block>[];
    for (var gy = -9; gy < 18; gy++) {
      for (var gx = -6; gx < 10; gx++) {
        final x0 = gx * 70.0, y0 = gy * 70.0;
        // Only outside the designed frame.
        if (x0 >= -40 && x0 < 400 && y0 >= -40 && y0 < 860) continue;
        if (r.nextDouble() < 0.35) continue;
        out.add(_Block(x0 + r.nextDouble() * 20, y0 + r.nextDouble() * 20, 38 + r.nextDouble() * 50, 30 + r.nextDouble() * 50));
      }
    }
    return out;
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = VC.bg2);
    canvas.save();
    canvas.translate(offset.dx, offset.dy);
    final block = Paint()..color = CoC.border.withValues(alpha: 0.6);
    for (final b in mini ? _miniBlocks : [..._mapBlocks, ..._extra]) {
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(b.x, b.y, b.w, b.h), const Radius.circular(6)), block);
    }
    final road = Paint()..color = VC.white;
    for (final rd in mini ? _miniRoads : _mapRoads) {
      canvas.save();
      canvas.translate(rd.cx, rd.cy);
      canvas.rotate(rd.angle * math.pi / 180);
      canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: 3000, height: rd.width), road);
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(CoMapPainter old) => old.offset != offset || old.mini != mini;
}

/// The yellow map pin: head (white 3 px ring, floating shadow, ink dot), 4 px stem and a soft
/// ground shadow. [lift] 0…1 raises the head + stem off the ground while the map is dragged.
class CoMapPin extends StatelessWidget {
  const CoMapPin({
    super.key,
    this.headRadius = 22,
    this.stem = 26,
    this.groundBelow = 6,
    this.lift = 0,
    this.liftBy = 14,
  });
  final double headRadius, stem, lift, liftBy;

  /// Distance from the stem tip to the bottom of the ground shadow (Figma: 6 on frame 10, 4 on 11).
  final double groundBelow;

  /// Height of the pin box: head top → ground shadow bottom.
  static double heightFor(double r, double stem, double below) => r * 2 - 4 + stem + below;

  @override
  Widget build(BuildContext context) {
    final r = headRadius;
    final up = lift * liftBy;
    final h = heightFor(r, stem, groundBelow);
    return SizedBox(
      width: r * 2 + 20,
      height: h,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          // Ground shadow (22 × 8, black 18 %) — shrinks and fades as the pin lifts.
          Positioned(
            bottom: 0,
            child: Transform.scale(
              scale: 1 - lift * 0.35,
              child: Opacity(
                opacity: 1 - lift * 0.45,
                child: Container(
                  width: 22,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0x2E000000),
                    borderRadius: BorderRadius.all(Radius.elliptical(11, 4)),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: -up,
            child: SizedBox(
              width: r * 2,
              height: r * 2 + stem - 4,
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  Positioned(
                    top: r * 2 - 4,
                    child: Container(
                      width: 4,
                      height: stem,
                      decoration: BoxDecoration(color: VC.ink, borderRadius: BorderRadius.circular(2)),
                    ),
                  ),
                  Container(
                    width: r * 2,
                    height: r * 2,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: VTheme.pick(VC.yellow500, DarkInk.accentYellow),
                      shape: BoxShape.circle,
                      border: Border.all(color: VC.white, width: 3),
                      boxShadow: coFloating,
                    ),
                    child: SizedBox(
                      width: 12,
                      height: 12,
                      child: DecoratedBox(decoration: BoxDecoration(color: VC.ink, shape: BoxShape.circle)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Product thumbnail (rounded, cover).
class CoThumb extends StatelessWidget {
  const CoThumb(this.asset, {super.key, required this.size, required this.radius});
  final String asset;
  final double size, radius;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: ColoredBox(
      color: VC.bg2,
      child: Image.asset(asset, width: size, height: size, fit: BoxFit.cover),
    ),
  );
}

Widget _goldIn(bool on, Widget child) => on && VTheme.dark ? Gold3D.behind(child) : child;
