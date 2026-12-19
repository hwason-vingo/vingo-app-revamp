import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../bid/bid_models.dart' show inr;
import '../widgets/primitives.dart';
import 'events_data.dart';
import 'previous_drop_page.dart';

/// "Previous drops" 2 × 2 grid: Events/Previous drop tiles, 12 px between columns, 20 px between
/// rows. Tapping a tile opens its previous-drop page.
class PreviousDropsGrid extends StatelessWidget {
  const PreviousDropsGrid({super.key, required this.drops});
  final List<PreviousDrop> drops;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var r = 0; r * 2 < drops.length; r++) {
      if (r > 0) rows.add(const SizedBox(height: 20));
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: PreviousDropTile(drop: drops[r * 2])),
            const SizedBox(width: 12),
            Expanded(child: r * 2 + 1 < drops.length ? PreviousDropTile(drop: drops[r * 2 + 1]) : const SizedBox()),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(children: rows),
    );
  }
}

/// Events/Previous drop tile (Figma 1968:5021) · 175 × 270: photo 175 × 198 r20 (cover) with a
/// 32 px glass wishlist circle (top-right, 10 inset) and the condition chip (bottom-left, 10 inset);
/// 10 px gap; title (PJS SemiBold 14/18), price (ExtraBold 17) + struck retail (Medium 12 #9A9A9A),
/// "Saved ₹X" (Bold 12 #008A05) · "Sold · N bids" (Medium 12 #6A6A6A), 4 px between rows.
class PreviousDropTile extends StatefulWidget {
  const PreviousDropTile({super.key, required this.drop});
  final PreviousDrop drop;

  @override
  State<PreviousDropTile> createState() => _PreviousDropTileState();
}

class _PreviousDropTileState extends State<PreviousDropTile> {
  bool _wish = false;

  static const _conditionBg = {
    'Like new': Color(0xFF0E7A3A),
    'Good': Color(0xFF1D4ED8),
    'Fair': Color(0xFFB45F06),
    'Sealed': Color(0xFF5A2EF5),
  };

  @override
  Widget build(BuildContext context) {
    final drop = widget.drop;
    return Pressable(
      scale: 0.97,
      onTap: () => pushPage(context, PreviousDropPage(drop: drop)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 198,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(
                    color: VC.bg2,
                    child: Hero(tag: 'prev-drop-${drop.id}', child: Image.asset(drop.image, fit: BoxFit.cover)),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Pressable(
                      scale: 0.88,
                      onTap: () => setState(() => _wish = !_wish),
                      child: ClipOval(
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                          child: Container(
                            width: 32,
                            height: 32,
                            alignment: Alignment.center,
                            color: const Color(0xE0FFFFFF),
                            child: AnimatedSwitcher(
                              duration: VMotion.fast,
                              transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                              child: VSvg(
                                'assets/vingo/events/${_wish ? 'ic_tile_heart_filled' : 'ic_tile_heart'}.svg',
                                key: ValueKey(_wish),
                                size: 18,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 10,
                    bottom: 10,
                    child: Container(
                      height: 22,
                      padding: const EdgeInsets.only(left: 8, right: 9),
                      decoration: BoxDecoration(
                        color: _conditionBg[drop.condition] ?? _conditionBg['Like new'],
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(color: VC.white, shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 5),
                          Text(drop.condition, style: VFont.pjs(11, FontWeight.w700, VC.white, height: 1)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            drop.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: VFont.pjs(14, FontWeight.w600, const Color(0xFF222222), height: 18 / 14),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(inr(drop.price), style: VFont.pjs(17, FontWeight.w800, const Color(0xFF222222))),
              if (drop.was > 0) ...[
                const SizedBox(width: 6),
                Text(
                  inr(drop.was),
                  style: VFont.pjs(12, FontWeight.w500, const Color(0xFF9A9A9A)).copyWith(
                    decoration: TextDecoration.lineThrough,
                    decorationColor: const Color(0xFF9A9A9A),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              if (drop.was > drop.price) ...[
                Text('Saved ${inr(drop.was - drop.price)}', style: VFont.pjs(12, FontWeight.w700, const Color(0xFF008A05))),
                const SizedBox(width: 6),
                Text('·', style: VFont.pjs(12, FontWeight.w500, const Color(0xFFB0B0B0))),
                const SizedBox(width: 6),
              ],
              Expanded(
                child: Text(
                  'Sold · ${drop.bids} bids',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: VFont.pjs(12, FontWeight.w500, const Color(0xFF6A6A6A)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
