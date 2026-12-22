import 'dart:ui' show PathMetric;

import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../widgets/primitives.dart';
import 'category_data.dart';
import 'filter_card.dart';

/// Category/Sell tile · Style = Dashed (the style used in the recommended §06 mocks — product had
/// not yet picked Dashed vs Snap). White card, 1.5 px dashed stroke in `scrim/<category>`.
/// Dark: bg/secondary card; stroke, add button, "Start" and the pill take `eyebrow/<category>`,
/// with ink (text/inverse) glyphs on them.
///
/// * [SellTile.tile]    — padding 12, add button 32 on top, "Sell yours here" / "Free listing",
///                        "Start →" at the bottom (space-between).
/// * [SellTile.compact] — padding 10, radius 14, button 28, "Sell yours", "Start →".
/// * [SellTile.wide]    — padding 14, copy + "Sell it here" pill on the left, a 72 dashed ring
///                        holding the 48 add button on the right.
class SellTile extends StatelessWidget {
  const SellTile.tile({super.key, required this.colors, this.width, required this.height})
      : _kind = _Kind.tile,
      title = null;
  const SellTile.compact({super.key, required this.colors, this.width, required this.height})
      : _kind = _Kind.compact,
      title = null;
  const SellTile.wide({super.key, required this.colors, required this.height, required String this.title})
      : _kind = _Kind.wide,
      width = null;

  final _Kind _kind;
  final CatColors colors;
  final double? width;
  final double height;
  final String? title;

  /// Dashes, add button, "Start" and the wide pill: scrim in light, eyebrow in dark.
  Color get _accent => VTheme.pick(colors.scrim, colors.eyebrow);

  /// Glyphs on [_accent] (the white SVGs as drawn in light; text/inverse in dark).
  Color? get _onAccent => VTheme.pick(null, VC.white);

  @override
  Widget build(BuildContext context) {
    final radius = _kind == _Kind.compact ? 14.0 : 16.0;
    return Pressable(
      scale: 0.97,
      onTap: () {},
      child: SizedBox(
        width: width,
        height: height,
        child: CustomPaint(
          foregroundPainter: DashedRRectPainter(color: _accent, radius: radius),
          child: DecoratedBox(
            decoration: BoxDecoration(color: VTheme.pick(VC.white, VC.bg2), borderRadius: BorderRadius.circular(radius)),
            child: switch (_kind) {
              _Kind.tile => _tile(),
              _Kind.compact => _compact(),
              _Kind.wide => _wide(),
            },
          ),
        ),
      ),
    );
  }

  Widget _addButton(double size, double plus, String asset) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(color: _accent, shape: BoxShape.circle),
    child: VSvg(asset, size: plus, color: _onAccent),
  );

  Widget _start() => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text('Start', style: VFont.onest(13, FontWeight.w600, _accent, height: 1.2)),
      const SizedBox(width: 4),
      VSvg('$kCatAssets/ic_arrow_right_white.svg', size: 14, color: _accent),
    ],
  );

  Widget _tile() => Padding(
    padding: const EdgeInsets.all(12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _addButton(32, 18, '$kCatAssets/ic_plus_18.svg'),
            const SizedBox(height: 10),
            Text('Sell yours here', style: VFont.onest(14, FontWeight.w600, kCatLabel, height: 1.2)),
            const SizedBox(height: 2),
            Text('Free listing', style: VFont.geist(12, FontWeight.w500, kCatMeta, height: 16 / 12)),
          ],
        ),
        _start(),
      ],
    ),
  );

  Widget _compact() => Padding(
    padding: const EdgeInsets.all(10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _addButton(28, 16, '$kCatAssets/ic_plus_16.svg'),
            const SizedBox(height: 8),
            Text('Sell yours', style: VFont.onest(13, FontWeight.w600, kCatLabel, height: 1.2)),
          ],
        ),
        _start(),
      ],
    ),
  );

  Widget _wide() => Padding(
    padding: const EdgeInsets.all(14),
    child: Row(
      children: [
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title!, maxLines: 1, overflow: TextOverflow.ellipsis, style: VFont.onest(17, FontWeight.w600, kCatLabel, height: 1.2)),
              const SizedBox(height: 4),
              Text('Free listing · live in 2 minutes', style: VFont.geist(12, FontWeight.w500, kCatMeta, height: 16 / 12)),
              const SizedBox(height: 12),
              Container(
                height: 32,
                padding: const EdgeInsets.only(left: 14, right: 12),
                decoration: BoxDecoration(color: _accent, borderRadius: BorderRadius.circular(999)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Sell it here', style: VFont.onest(13, FontWeight.w600, VC.white, height: 1.2)),
                    const SizedBox(width: 6),
                    VSvg('$kCatAssets/ic_arrow_right_white.svg', size: 14, color: _onAccent),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        CustomPaint(
          foregroundPainter: DashedRRectPainter(color: _accent, radius: 36),
          child: Container(
            width: 72,
            height: 72,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: colors.tint, shape: BoxShape.circle),
            child: _addButton(48, 24, '$kCatAssets/ic_plus_24.svg'),
          ),
        ),
      ],
    ),
  );
}

enum _Kind { tile, compact, wide }

/// 1.5 px dashed stroke (6 on / 5 off) drawn inside a rounded rect.
class DashedRRectPainter extends CustomPainter {
  const DashedRRectPainter({required this.color, required this.radius, this.width = 1.5, this.dash = 6, this.gap = 5});
  final Color color;
  final double radius, width, dash, gap;

  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius((Offset.zero & size).deflate(width / 2), Radius.circular(radius - width / 2));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    for (final PathMetric m in (Path()..addRRect(r)).computeMetrics()) {
      // Spread the remainder so the dash pattern closes evenly round the corner.
      final n = (m.length / (dash + gap)).floor().clamp(1, 1 << 20);
      final step = m.length / n;
      final on = step * dash / (dash + gap);
      for (var d = 0.0; d < m.length - 0.01; d += step) {
        canvas.drawPath(m.extractPath(d, d + on), paint);
      }
    }
  }

  @override
  bool shouldRepaint(DashedRRectPainter old) => old.color != color || old.radius != radius || old.width != width;
}
