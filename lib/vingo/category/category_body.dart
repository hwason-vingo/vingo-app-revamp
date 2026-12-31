import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../home/rail_card.dart' show RailCard;
import '../widgets/primitives.dart';
import 'category_banner.dart';
import 'category_data.dart';
import 'category_rail.dart';
import 'filter_sections.dart';
import 'live_pets.dart';
import 'quick_chips.dart';
import 'results_page.dart';
import 'sell_tile.dart';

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
        // Pets · Live pets card slot (2471:646): 36 under the filters, 36 above the rails.
        if (c.name == 'Pets') ...[
          const SizedBox(height: 36),
          const Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: LivePetsCard()),
        ],
        for (final r in c.rails) ...[const SizedBox(height: 36), CategoryRail(rail: r)],
      ],
    );
  }
}

/// Category · More Finds · full screen (2486:19628) + spec (2488:212): no sub-categories, so no
/// banner, filter section or rails. Body padding 16 / 24 → chip track (sort chip + quick filters,
/// gap 8) → 16 → Category/Results meta → Results grid · 2 col with the Wide sell tile after the
/// second row. No Trending badge on this page.
class MoreFindsBody extends StatefulWidget {
  const MoreFindsBody({super.key});

  static const quick = ['Near me', 'Under ₹1,000', 'Like new', 'Verified sellers', 'Free pickup'];

  @override
  State<MoreFindsBody> createState() => _MoreFindsBodyState();
}

class _MoreFindsBodyState extends State<MoreFindsBody> {
  final _quick = <String>{};
  var _f = ChipFilter();

  /// The mock's summary is "1,248 listings"; chip counts scale the demo feed to that total.
  static const _total = 1248;

  int _scaled(int n, int of) => of == 0 ? 0 : (n * _total / of).round();

  void _toggle(Fact f) {
    setState(() => _f.facts.contains(f) ? _f.facts.remove(f) : _f.facts.add(f));
    chipTrack('quick_filter_tapped', {'fact': f.name, 'on': _f.facts.contains(f), 'screen': 'more_finds'});
  }

  Future<void> _openSheet(List<CatItem> items) async {
    final r = await showChipFilterSheet(context, filter: _f, facts: kSearchFacts, items: items);
    if (r != null && mounted) setState(() => _f = r);
  }

  @override
  Widget build(BuildContext context) {
    final all = kMoreFindsListings;
    final items = _f.apply(all);
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 34,
            child: ListView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                const CatChip(label: 'Newest', selected: true, sort: true),
                for (final q in MoreFindsBody.quick) ...[
                  const SizedBox(width: 8),
                  CatChip(
                    label: q,
                    selected: _quick.contains(q),
                    onTap: () => setState(() => _quick.contains(q) ? _quick.remove(q) : _quick.add(q)),
                  ),
                ],
              ],
            ),
          ),
          // Quick chips · More Finds (2738:53516): "Comes with" row under the sort chips.
          const SizedBox(height: 12),
          ComesWithRow(
            child: SizedBox(
              height: 34,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: kSearchFacts.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final f = kSearchFacts[i];
                  return QuickChip(
                    fact: f,
                    selected: _f.facts.contains(f),
                    count: _scaled(_f.countWith(all, f), all.length),
                    onTap: () => _toggle(f),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Chips/Results meta: "<count> listings · <sort>" + Clear + Filters button.
          ResultsMeta(
            summary: _f.isEmpty ? '1,248 listings · newest first' : '${_scaled(items.length, all.length)} listings · newest first',
            filters: _quick.length + _f.count,
            onClear: () => setState(() {
              _f.clear();
              _quick.clear();
            }),
            onFilters: () => _openSheet(all),
          ),
          if (items.isEmpty)
            ChipsEmptyState(art: '$kCatStateArt/more_finds_no_results.png', onClear: () => setState(_f.clear))
          else
            ResultGrid(
              items: items,
              match: _f.facts,
              photoSize: RailCard.photo,
              insertAfterRow: 2,
              insert: const SellTile.wide(colors: kMoreFindsColors, height: 140, title: 'Got something else to sell?'),
            ),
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
