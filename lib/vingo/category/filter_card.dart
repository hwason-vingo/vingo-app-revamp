import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../widgets/primitives.dart';
import 'category_data.dart';
import 'category_style.dart';

/// Category/Filter card label and meta colours (read-me "Text styles"; dark: filter-card/label · meta).
Color get kCatLabel => CatC.label;
Color get kCatMeta => CatC.meta;

/// Filter-card sizes: label size (Onest SemiBold, 1.2) and inner padding.
/// L 17 / 14 · M 15 / 12 · S 14 / 12 · XS 13 / 10 · 2XS 12 / 9.
enum FilterSize {
  l(17, 14),
  m(15, 12),
  s(14, 12),
  xs(13, 10),
  xxs(12, 9);

  const FilterSize(this.label, this.padding);
  final double label, padding;
}

/// Category/Filter card: tint fill, clipped, the sub-category art placed by its percentage rect,
/// label (+ optional meta, 2 px under it) top-left. Taps open the sub-category results.
///
/// Dark: the category glow (scrim → tint 60 % → theme, to bottom right) inside a 1 px `tint` stroke,
/// and the transparent cut-out art in the same rect.
class FilterCard extends StatelessWidget {
  const FilterCard({
    super.key,
    required this.sub,
    required this.colors,
    required this.size,
    this.width,
    required this.height,
    this.radius = 16,
    this.padRight = 0,
    this.onTap,
  });

  final CatSub sub;
  final CatColors colors;
  final FilterSize size;

  /// Null = take the width the parent gives (flex grids).
  final double? width;
  final double height, radius;

  /// Right padding that keeps the label off the art on wide cards (92 in Figma); 0 = [size] padding.
  final double padRight;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return Pressable(
      scale: 0.97,
      onTap: onTap,
      child: SizedBox(
        width: width,
        height: height,
        child: LayoutBuilder(
          builder: (context, box) {
            final w = box.maxWidth, h = height;
            final artW = w * sub.w, artH = h * sub.h;
            final dark = VTheme.dark;
            return ClipRRect(
              borderRadius: BorderRadius.circular(radius),
              child: DecoratedBox(
                decoration: dark
                    ? BoxDecoration(
                        gradient: catGlow(colors.scrim, colors.tint, colors.theme),
                        border: Border.all(color: colors.tint),
                        borderRadius: BorderRadius.circular(radius),
                      )
                    : BoxDecoration(color: colors.tint),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: w * sub.l,
                      top: h * sub.t,
                      width: artW,
                      height: artH,
                      child: Image.asset(
                        sub.artAsset,
                        fit: BoxFit.fill,
                        cacheWidth: (artW * dpr).round(),
                        filterQuality: FilterQuality.medium,
                        gaplessPlayback: true,
                      ),
                    ),
                    Positioned(
                      left: size.padding,
                      top: size.padding,
                      right: padRight > 0 ? padRight : size.padding,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(sub.label, style: VFont.onest(sub.labelSize ?? size.label, FontWeight.w600, kCatLabel, height: 1.2)),
                          if (sub.meta != null) ...[
                            const SizedBox(height: 2),
                            Text(sub.meta!, style: VFont.geist(12, FontWeight.w500, kCatMeta, height: 16 / 12)),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
