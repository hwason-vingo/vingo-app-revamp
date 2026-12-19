import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../widgets/primitives.dart';
import 'category_banner.dart';
import 'category_data.dart';
import 'category_rail.dart';
import 'filter_card.dart' show kCatLabel, kCatMeta;
import 'filter_sections.dart';
import 'results_page.dart';

/// The feed under the home header when a category tab (not "For You") is selected — §06 mocks:
/// banner carousel → 28 → filter section (ends on the sell tile) → 36 → rails (36 apart).
///
/// The category mocks crop the header right under the tab bar (337 in the frame) and start the
/// banner there, while the live header keeps its 394 px canvas (the white fade). The body is
/// pulled up by the difference so the banner lands exactly where Figma puts it.
class CategoryBody extends StatelessWidget {
  const CategoryBody({super.key, required this.name});

  /// Tab label from `kCategories`.
  final String name;

  /// 394 (Home/Header) − 337 (header crop in the category mocks).
  static const pullUp = 57.0;

  @override
  Widget build(BuildContext context) {
    final c = categoryNamed(name);
    return PullUp(
      by: pullUp,
      child: c == null ? const MoreFindsBody() : _CategoryFeed(category: c),
    );
  }
}

class _CategoryFeed extends StatelessWidget {
  const _CategoryFeed({required this.category});
  final CategoryDef category;

  @override
  Widget build(BuildContext context) {
    final c = category;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CategoryBanner(category: c),
        const SizedBox(height: 28),
        FilterSection(
          category: c,
          onSub: (i) => pushPage(context, CategoryResultsPage(category: c, sub: i)),
        ),
        for (final r in c.rails) ...[const SizedBox(height: 36), CategoryRail(rail: r)],
      ],
    );
  }
}

/// "More Finds": no sub-categories, so no banner or filter section — straight to listings.
class MoreFindsBody extends StatelessWidget {
  const MoreFindsBody({super.key});

  @override
  Widget build(BuildContext context) {
    final items = kMoreFindsListings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          child: Text('More Finds', style: VFont.pjs(20, FontWeight.w600, kCatLabel, height: 1.1, ls: -0.4)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Text(
            '${items.length} listings across every category',
            style: VFont.geist(13, FontWeight.w500, kCatMeta, height: 18 / 13),
          ),
        ),
        ListingGrid(items: items),
      ],
    );
  }
}

/// Results grid · 2 col: rail cards, column gap 12, row gap 20, 16 side padding.
class ListingGrid extends StatelessWidget {
  const ListingGrid({super.key, required this.items, this.trending = const {}});
  final List<CatItem> items;
  final Set<int> trending;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          for (var r = 0; r < items.length; r += 2) ...[
            if (r > 0) const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: railCard(items[r], trending: trending.contains(r), fill: true)),
                const SizedBox(width: 12),
                Expanded(
                  child: r + 1 < items.length
                      ? railCard(items[r + 1], trending: trending.contains(r + 1), fill: true)
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Lays its child out normally, then shifts it up by [by] and reports a height [by] shorter.
class PullUp extends SingleChildRenderObjectWidget {
  const PullUp({super.key, required this.by, required super.child});
  final double by;

  @override
  RenderObject createRenderObject(BuildContext context) => RenderPullUp(by);

  @override
  void updateRenderObject(BuildContext context, RenderPullUp renderObject) => renderObject.by = by;
}

class RenderPullUp extends RenderShiftedBox {
  RenderPullUp(this._by) : super(null);
  double _by;
  set by(double v) {
    if (v == _by) return;
    _by = v;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final child = this.child!;
    child.layout(constraints.loosen().copyWith(minWidth: constraints.minWidth), parentUsesSize: true);
    (child.parentData! as BoxParentData).offset = Offset(0, -_by);
    size = constraints.constrain(Size(child.size.width, (child.size.height - _by).clamp(0, double.infinity)));
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    // The shifted child extends above our top edge; let it receive taps there too.
    return hitTestChildren(result, position: position);
  }
}
