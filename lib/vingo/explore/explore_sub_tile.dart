import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../category/category_data.dart';
import '../theme.dart';
import '../widgets/primitives.dart';
import 'explore_data.dart';

/// Explore/Sub-tile (2311:510): 86 × 86, r24, tint → theme gradient; the category art drawn at
/// 120 × 120, offset −17 / −14 with blend mode Darken (the baked tint disappears); PJS SemiBold 12
/// label 6 below, max 2 lines. Press: scale 0.96.
///
/// Dark (2713:9252): `start/<colour>` (the scrim) → family peak, a 1 px rim at 95 %, and the
/// transparent cut-out art in the same box with a normal blend.
class ExploreSubTile extends StatelessWidget {
  const ExploreSubTile({super.key, required this.sub, required this.colors, this.onTap});
  final CatSub sub;
  final CatColors colors;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: SizedBox(
        width: XD.tile,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(XD.tileRadius),
              child: SizedBox.square(
                dimension: XD.tile,
                child: CustomPaint(
                  painter: VTheme.dark ? _TileBg(colors.scrim, colors.peak) : _TileBg(colors.tint, colors.theme),
                  foregroundPainter: VTheme.dark ? _Rim(XC.rim(colors)) : null,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: XD.artX,
                        top: XD.artY,
                        width: XD.art,
                        height: XD.art,
                        child: VTheme.dark
                            ? Image.asset(sub.assetDark, fit: BoxFit.cover, filterQuality: FilterQuality.medium, gaplessPlayback: true)
                            : _DarkenImage(AssetImage(sub.asset)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              sub.label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: VFont.pjs(12, FontWeight.w600, VC.ink, height: 1.28),
            ),
          ],
        ),
      ),
    );
  }
}

class _TileBg extends CustomPainter {
  _TileBg(this.from, this.to);
  final Color from, to;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    canvas.drawRect(
      r,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [from, to],
        ).createShader(r),
    );
  }

  @override
  bool shouldRepaint(_TileBg o) => o.from != from || o.to != to;
}

/// 1 px inside stroke round the 24-radius tile (dark rim).
class _Rim extends CustomPainter {
  _Rim(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius((Offset.zero & size).deflate(0.5), const Radius.circular(XD.tileRadius - 0.5));
    canvas.drawRRect(
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_Rim o) => o.color != color;
}

/// Paints an image with `BlendMode.darken` over whatever is already painted beneath it.
class _DarkenImage extends StatefulWidget {
  const _DarkenImage(this.provider);
  final ImageProvider provider;

  @override
  State<_DarkenImage> createState() => _DarkenImageState();
}

class _DarkenImageState extends State<_DarkenImage> {
  ImageStream? _stream;
  ImageInfo? _info;
  late final _listener = ImageStreamListener((info, _) {
    if (mounted) setState(() => _info = info);
  });

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final s = widget.provider.resolve(createLocalImageConfiguration(context));
    if (s.key != _stream?.key) {
      _stream?.removeListener(_listener);
      _stream = s..addListener(_listener);
    }
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(painter: _DarkenPainter(_info?.image));
}

class _DarkenPainter extends CustomPainter {
  _DarkenPainter(this.image);
  final ui.Image? image;

  @override
  void paint(Canvas canvas, Size size) {
    final img = image;
    if (img == null) return;
    // object-fit: cover, centred.
    final iw = img.width.toDouble(), ih = img.height.toDouble();
    final k = (iw / ih) > (size.width / size.height) ? ih / size.height : iw / size.width;
    final sw = size.width * k, sh = size.height * k;
    final src = Rect.fromLTWH((iw - sw) / 2, (ih - sh) / 2, sw, sh);
    canvas.drawImageRect(
      img,
      src,
      Offset.zero & size,
      Paint()
        ..blendMode = BlendMode.darken
        ..filterQuality = FilterQuality.medium,
    );
  }

  @override
  bool shouldRepaint(_DarkenPainter o) => o.image != image;
}
