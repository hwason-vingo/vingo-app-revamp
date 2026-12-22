import '../home/rail_card.dart';

import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../widgets/primitives.dart';
import 'category_data.dart';
import 'filter_card.dart' show kCatLabel, kCatMeta;

/// A rail on a category screen: Home/Rail header (title 20, optional subtitle, "View more →")
/// then a 16 px gap and a horizontal track of rail cards (148 wide, gap 12, 16 lead-in).
class CategoryRail extends StatelessWidget {
  const CategoryRail({super.key, required this.rail});
  final CatRailSpec rail;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(rail.title, style: VFont.pjs(20, FontWeight.w600, kCatLabel, height: 1.1, ls: -0.4)),
                    if (rail.subtitle != null) ...[
                      const SizedBox(height: 4),
                      Text(rail.subtitle!, style: VFont.geist(13, FontWeight.w500, kCatMeta, height: 18 / 13)),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Pressable(
                scale: 0.95,
                onTap: () {},
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('View more', style: VFont.geist(15, FontWeight.w600, kCatMeta, height: 22 / 15)),
                    const SizedBox(width: 4),
                    VSvg('$kCatAssets/ic_view_more.svg', size: 16, color: VTheme.pick(null, kCatMeta)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: RailCard.height,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: rail.items.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (_, i) => railCard(rail.items[i], trending: rail.trending.contains(i)),
          ),
        ),
      ],
    );
  }
}

/// The single swap point for the shared rail card.
/// Category rails use the shared Home/Rail card (Figma 2056:3708).
Widget railCard(CatItem item, {bool trending = false, bool fill = false, double? photoSize}) => RailCard(
  fill: fill,
  photoSize: photoSize,
  item: RailItem(
    name: item.name,
    photo: item.asset,
    seller: item.seller,
    condition: item.condition,
    price: item.price,
    was: item.was,
    likes: item.likes,
    trending: trending,
  ),
);
