/// Figma: "Selling · New listing, photos" (18:492).
library;

import 'package:flutter/widgets.dart';

import '../../app/chrome.dart';
import '../../assets/images.dart';
import '../../app/nav.dart';
import '../../components/components.dart';
import '../../theme/theme.dart';
import 'data.dart';

/// 1.5px dashed rounded border (RN `borderStyle: 'dashed'`).
class _DashedBorder extends CustomPainter {
  const _DashedBorder(this.color);
  final Color color;
  static const _w = 1.5, _dash = 3 * _w, _gap = 3 * _w;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius((Offset.zero & size).deflate(_w / 2), const Radius.circular(Radii.lg - _w / 2));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _w;
    for (final metric in (Path()..addRRect(rrect)).computeMetrics()) {
      // Spread dashes evenly so the pattern closes cleanly.
      final n = (metric.length / (_dash + _gap)).floor();
      final step = metric.length / n;
      for (var i = 0; i < n; i++) {
        canvas.drawPath(metric.extractPath(i * step, i * step + step * _dash / (_dash + _gap)), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color;
}

class NewListingScreen extends StatefulWidget {
  const NewListingScreen({super.key});
  @override
  State<NewListingScreen> createState() => _NewListingScreenState();
}

class _NewListingScreenState extends State<NewListingScreen> {
  // slot 0 = cover, 1 = small photo, 2 = camera slot, 3..5 = plus slots
  final List<bool> _filled = [true, true, false, false, false, false];

  void _add(int i) => setState(() => _filled[i] = true);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final chrome = Chrome.of(context);
    final nav = Nav.of(context);
    final count = _filled.where((f) => f).length;

    Widget empty(double size, String icon, VoidCallback onPress, {String? label}) => Tap(
          button: false,
          semanticLabel: label,
          onPress: onPress,
          child: CustomPaint(
            painter: _DashedBorder(c.borderDefault),
            child: SizedBox(width: size, height: size, child: Center(child: VIcon(icon, size: 24, color: c.iconSecondary))),
          ),
        );
    Widget small(int i, String icon) => _filled[i]
        ? Img(NewListing.photo.asset, width: 110, height: 110, radius: Radii.lg)
        : empty(110, icon, () => _add(i), label: 'Add photo');

    return ScreenFrame(
      statusBar: StatusBarStyle.dark,
      homeIndicator: true,
      child: Stack(fit: StackFit.expand, children: [
        Padding(
          padding: EdgeInsets.only(top: chrome.top + 12, left: 24, right: 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SizedBox(
              height: 22,
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Tap(semanticLabel: 'Close', onPress: nav.back, child: VIcon('close', size: 22, color: c.iconPrimary)),
                VText(NewListing.step, variant: T.bodySmallStrong, color: c.textSecondary),
                Tap(onPress: nav.back, child: const VText('Save & exit', variant: T.bodySmallStrong, underline: true)),
              ]),
            ),
            const SizedBox(height: 16),
            Container(
              height: 4,
              alignment: Alignment.centerLeft,
              decoration: BoxDecoration(color: c.bgTertiary, borderRadius: BorderRadius.circular(2)),
              child: Container(width: 88, height: 4, decoration: BoxDecoration(color: c.bgInverse, borderRadius: BorderRadius.circular(2))),
            ),
            const SizedBox(height: 24),
            const VText(NewListing.title, variant: T.titleXL),
            const SizedBox(height: 8),
            VText(NewListing.body, variant: T.bodyMedium, color: c.textSecondary),
            const SizedBox(height: 28),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _filled[0]
                  ? SizedBox(
                      width: 228,
                      height: 228,
                      child: Stack(children: [
                        Img(NewListing.photo.asset, width: 228, height: 228, radius: Radii.lg),
                        const Positioned(left: 10, top: 10, child: VBadge(type: BadgeType.verified, label: 'Cover')),
                      ]),
                    )
                  : empty(228, 'camera', () => _add(0)),
              const SizedBox(width: 12),
              Column(children: [small(1, 'camera'), const SizedBox(height: 8), small(2, 'camera')]),
            ]),
            const SizedBox(height: 12),
            Row(children: [small(3, 'plus'), const SizedBox(width: 12), small(4, 'plus'), const SizedBox(width: 12), small(5, 'plus')]),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(color: c.bgBrandSubtle, borderRadius: BorderRadius.circular(Radii.lg)),
              child: Row(children: [
                VIcon('sparkle', size: 18, color: c.iconBrand),
                const SizedBox(width: 10),
                const SizedBox(width: 290, child: VText(NewListing.tip, variant: T.bodySmall)),
              ]),
            ),
          ]),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 78 + chrome.bottom,
          child: Container(
            padding: const EdgeInsets.only(left: 24, right: 24, top: 13),
            decoration: BoxDecoration(color: c.bgPrimary, border: Border(top: BorderSide(color: c.borderSubtle))),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: VText('$count of ${NewListing.required} added', variant: T.bodyMediumStrong),
                ),
                const VButton(label: 'Next: details', variant: ButtonVariant.dark, size: ButtonSize.large),
              ],
            ),
          ),
        ),
      ]),
    );
  }
}
