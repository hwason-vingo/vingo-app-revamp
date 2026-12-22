import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';

import '../category/category_data.dart';
import '../category/category_style.dart';
import '../theme.dart';
import '../widgets/primitives.dart';
import 'explore_data.dart';

TextStyle get _tagStyle => VFont.geist(12, FontWeight.w500, VC.ink, height: 16 / 12);
TextStyle get _titleStyle => VFont.pjs(34, FontWeight.w700, VC.ink, height: 1.2, ls: -0.68);

double _textW(String s, TextStyle st) {
  final tp = TextPainter(
    text: TextSpan(text: s, style: st),
    textDirection: TextDirection.ltr,
    maxLines: 1,
  )..layout();
  return tp.width;
}

/// Tag row rule: sub-categories in taxonomy order while they fit on ONE line (266), then "+N".
List<String> posterTags(CategoryDef c) {
  double w(String s) =>
      _textW(s, _tagStyle).ceilToDouble() + XD.glassPadX * 2 + 2; // + 1 px stroke each side, as Figma lays it out
  final labels = [for (final s in c.subs) s.label];
  for (var n = labels.length; n >= 1; n--) {
    final rest = labels.length - n;
    final row = [...labels.take(n), if (rest > 0) '+$rest'];
    final total = row.fold<double>(0, (a, s) => a + w(s)) + XD.tagGap * (row.length - 1);
    // Strictly less: Figma's text boxes round ~1 px wider than ours, so an exact fit wraps there.
    if (total < XD.tagRow) return row;
  }
  return ['+${labels.length}'];
}

/// Explore/Poster (2311:469): 306 × 420, r28. Tint placeholder · photo (cover, focal x) · tint wash
/// behind the text only · content anchored 20 from bottom/left/right. Press: scale 0.98.
///
/// Dark (2713:8719): the wash is `start/<colour>` (the category scrim) with the family peak glowing
/// up from the bottom (100 → 0 % at 0.9 f), a 1 px rim at 95 %, the eyebrow in the category eyebrow
/// and solid bg/primary glass tags.
class ExplorePosterCard extends StatelessWidget {
  const ExplorePosterCard({super.key, required this.category, this.onOpen, this.onSub});
  final CategoryDef category;
  final VoidCallback? onOpen;
  final ValueChanged<int>? onSub;

  @override
  Widget build(BuildContext context) {
    final c = category;
    final dark = VTheme.dark;
    final tint = c.colors.tint;
    final wash = VTheme.pick(tint, c.colors.scrim);
    final tags = posterTags(c);
    // Wash: f = (content height + 20 + 16) ÷ 420; content grows by one title line when it wraps.
    final titleLines = (TextPainter(
      text: TextSpan(text: c.title, style: _titleStyle),
      textDirection: TextDirection.ltr,
      maxLines: 2,
    )..layout(maxWidth: XD.posterW - XD.posterPad * 2)).computeLineMetrics().length;
    final f = ((141.0 + 40.8 * (titleLines - 1)) + 36) / XD.posterH;
    return Pressable(
      scale: 0.98,
      haptic: false,
      onTap: onOpen,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(XD.posterRadius),
        child: SizedBox(
          width: XD.posterW,
          height: XD.posterH,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: tint),
              Image.asset(
                c.posterAsset,
                fit: BoxFit.cover,
                alignment: Alignment(c.posterFocalX * 2 - 1, 0),
                gaplessPlayback: true,
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      wash.withValues(alpha: 0.97),
                      wash.withValues(alpha: 0.93),
                      wash.withValues(alpha: 0.45),
                      wash.withValues(alpha: 0),
                    ],
                    stops: [0, f, (f + 0.16).clamp(0, 1), (f + 0.30).clamp(0, 1)],
                  ),
                ),
              ),
              if (dark)
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [c.colors.peak, c.colors.peak.withValues(alpha: 0)],
                      stops: [0, 0.9 * f],
                    ),
                  ),
                ),
              Positioned(
                left: XD.posterPad,
                right: XD.posterPad,
                bottom: XD.posterPad,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${c.subs.length} SUB-CATEGORIES',
                      style: VFont.onest(11, FontWeight.w600, VTheme.pick(VC.text2, c.colors.eyebrow), height: null, ls: 0.9),
                    ),
                    const SizedBox(height: 4),
                    Text(c.title, maxLines: 2, style: _titleStyle),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        for (var i = 0; i < tags.length; i++) ...[
                          if (i > 0) const SizedBox(width: XD.tagGap),
                          GlassTag(label: tags[i], onTap: tags[i].startsWith('+') ? onOpen : () => onSub?.call(i)),
                        ],
                      ],
                    ),
                    const SizedBox(height: 10),
                    GlassTag(label: 'Explore ${c.explore}', cta: true, onTap: onOpen),
                  ],
                ),
              ),
              if (dark)
                IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: XC.rim(c.colors)),
                      borderRadius: BorderRadius.circular(XD.posterRadius),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Explore/Glass tag (2309:213): white 32 % + 1 px white 60 % inside, background blur 8,
/// Geist Medium 12/16, padding 12 · 6. CTA adds a 14 px arrow, gap 4. Dark: fill and stroke are
/// solid bg/primary (`Explore/color/glass-fill`), label and arrow text/primary.
class GlassTag extends StatelessWidget {
  const GlassTag({super.key, required this.label, this.cta = false, this.onTap});
  final String label;
  final bool cta;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
          child: Container(
            // 12 · 6 padding inside a 1 px stroke (Figma lays the tag out 30 tall).
            padding: const EdgeInsets.symmetric(horizontal: XD.glassPadX + 1, vertical: XD.glassPadY + 1),
            decoration: BoxDecoration(
              color: CatC.glassFill(0.32),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: CatC.glassFill(0.6)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label, maxLines: 1, softWrap: false, style: _tagStyle),
                if (cta) ...[const SizedBox(width: 4), VSvg('$kExploreAssets/ic_arrow_right.svg', size: 14, color: VTheme.pick(null, VC.ink))],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
