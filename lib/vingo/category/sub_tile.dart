import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../widgets/primitives.dart';
import 'category_data.dart';
import 'category_style.dart';
import 'filter_card.dart' show kCatLabel, kCatMeta;

/// Category/Sub-tile (Figma 2154:8607): 80 wide · 64 × 64 art tile (r14, `tint/<category>`) ·
/// 6 gap · Geist 12/16 label, centred, max 2 lines. Selected = 2.5 px inside stroke #171B24 and a
/// SemiBold label. "Smartwatches" is the one word wider than 80, so that tile grows to 84.
/// Dark (2713:6074): the category glow at 135° under the transparent cut-out art; stroke and
/// labels follow the dark sub-tile tokens.
class SubTile extends StatelessWidget {
  const SubTile({super.key, required this.sub, required this.colors, required this.selected, this.onTap});
  final CatSub sub;
  final CatColors colors;
  final bool selected;
  final VoidCallback? onTap;

  static double widthFor(CatSub s) => s.label.startsWith('Smartwatches') ? 84 : 80;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return Pressable(
      scale: 0.94,
      onTap: onTap,
      child: SizedBox(
        width: widthFor(sub),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: 64,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: VTheme.dark
                          ? DecoratedBox(decoration: BoxDecoration(gradient: catGlow(colors.scrim, colors.tint, colors.theme, angle: 135)))
                          : ColoredBox(color: colors.tint),
                    ),
                    // Figma crop: left −19.44 %, top −33.33 %, 138.89 % of the tile.
                    Positioned(
                      left: -64 * 0.1944,
                      top: -64 * 0.3333,
                      width: 64 * 1.3889,
                      height: 64 * 1.3889,
                      child: Image.asset(sub.artAsset, fit: BoxFit.cover, cacheWidth: (89 * dpr).round(), filterQuality: FilterQuality.medium),
                    ),
                    if (selected)
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: kCatLabel, width: 2.5),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              sub.label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: VFont.geist(12, selected ? FontWeight.w600 : FontWeight.w500, selected ? kCatLabel : kCatMeta, height: 16 / 12),
            ),
          ],
        ),
      ),
    );
  }
}
