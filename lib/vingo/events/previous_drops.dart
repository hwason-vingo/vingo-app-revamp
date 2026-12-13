import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../bid/bid_models.dart' show inr;
import '../widgets/primitives.dart';
import 'events_data.dart';
import 'previous_drop_page.dart';

/// "Previous drops" 2 × 2 grid (Figma 1553:30237): 175 × 220 photos (radius 22, bg-secondary),
/// 12 px between columns, 20 px between rows; title Body/Small Strong, price Body/Medium Strong +
/// "sold · 71 bids" Caption. Tapping a tile opens its previous-drop page.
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

class PreviousDropTile extends StatelessWidget {
  const PreviousDropTile({super.key, required this.drop});
  final PreviousDrop drop;

  @override
  Widget build(BuildContext context) => Pressable(
    scale: 0.97,
    onTap: () => pushPage(context, PreviousDropPage(drop: drop)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 175 / 220,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: ColoredBox(
              color: VC.bg2,
              child: Hero(
                tag: 'prev-drop-${drop.id}',
                child: Image.asset(drop.image, fit: BoxFit.cover, width: double.infinity, height: double.infinity),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(drop.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: VFont.bodySmallStrong),
        const SizedBox(height: 6),
        Row(
          children: [
            Text(inr(drop.price), style: VFont.bodyMediumStrong),
            const SizedBox(width: 6),
            Flexible(
              child: Text('sold · ${drop.bids} bids', maxLines: 1, overflow: TextOverflow.ellipsis, style: VFont.caption),
            ),
          ],
        ),
      ],
    ),
  );
}
