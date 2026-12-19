import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../widgets/primitives.dart';
import 'category_data.dart';
import 'filter_card.dart';
import 'sell_tile.dart';

/// The filter section of a category screen, in the layout §06 recommends for it. Every section
/// ends with the sell tile. Section padding-x 16; grids 2-col (gap 12, h 150) / 3-col (gap 10,
/// h 140); compact row (gap 8, 118); row-scroll 96 × 128; bento hero 179 × 252, tiles 120;
/// scroller 132 × 176 (gap 10).
class FilterSection extends StatelessWidget {
  const FilterSection({super.key, required this.category, required this.onSub});
  final CategoryDef category;
  final ValueChanged<int> onSub;

  CatColors get _c => category.colors;
  List<CatSub> get _s => category.subs;

  Widget _card(int i, FilterSize size, {double? width, required double height, double radius = 16, double padRight = 0}) => FilterCard(
    sub: _s[i],
    tint: _c.tint,
    size: size,
    width: width,
    height: height,
    radius: radius,
    padRight: padRight,
    onTap: () => onSub(i),
  );

  static Widget _row(List<Widget> children, double gap) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (var i = 0; i < children.length; i++) ...[
        if (i > 0) SizedBox(width: gap),
        Expanded(child: children[i]),
      ],
    ],
  );

  static Widget _col(List<Widget> children, double gap) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var i = 0; i < children.length; i++) ...[if (i > 0) SizedBox(height: gap), children[i]],
    ],
  );

  static Widget _pad(Widget child) => Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: child);

  /// Horizontal scroller that bleeds to the screen edges (16 px lead-in).
  static Widget _scroller(List<Widget> children, double gap, double height) => SizedBox(
    height: height,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: children.length,
      separatorBuilder: (_, _) => SizedBox(width: gap),
      itemBuilder: (_, i) => children[i],
    ),
  );

  @override
  Widget build(BuildContext context) => switch (category.name) {
    'Gaming' => _gaming(),
    'Watches' => _watches(),
    'Electronics' => _electronics(),
    'Collectibles' || 'Art & Handmade' => _scrollerD(),
    'Photography' => _photography(),
    'Music' => _music(),
    'Kids & Baby' => _kids(),
    'Pets' => _pets(),
    'Gardening' => _garden(),
    _ => const SizedBox.shrink(),
  };

  // A · 2 × 2 grid (M, 150) + wide sell 150.
  Widget _gaming() => _pad(
    _col([
      _row([_card(0, FilterSize.m, height: 150), _card(1, FilterSize.m, height: 150)], 12),
      _row([_card(2, FilterSize.m, height: 150), _card(3, FilterSize.m, height: 150)], 12),
      SellTile.wide(colors: _c, height: 150, title: category.sellTitle!),
    ], 12),
  );

  // C · bento pair (L, 179 × 252) + wide sell 120.
  Widget _watches() => _pad(
    _col([
      _row([_card(0, FilterSize.l, height: 252), _card(1, FilterSize.l, height: 252)], 12),
      SellTile.wide(colors: _c, height: 120, title: category.sellTitle!),
    ], 12),
  );

  // A · 3-col (S, 140) ×2, then RAM & Storage 180 wide + sell tile.
  Widget _electronics() => _pad(
    _col([
      _row([_card(0, FilterSize.s, height: 140), _card(1, FilterSize.s, height: 140), _card(2, FilterSize.s, height: 140)], 10),
      _row([_card(3, FilterSize.s, height: 140), _card(4, FilterSize.s, height: 140), _card(5, FilterSize.s, height: 140)], 10),
      _row([_card(6, FilterSize.s, height: 140, padRight: 92), SellTile.tile(colors: _c, height: 140)], 10),
    ], 10),
  );

  // A · 3-col (S, 140), the sell tile takes the last cell.
  Widget _grid3(List<int> subs, Widget trailing) {
    final cells = [for (final i in subs) _card(i, FilterSize.s, height: 140), trailing];
    final rows = <Widget>[];
    for (var i = 0; i < cells.length; i += 3) {
      final r = cells.sublist(i, (i + 3).clamp(0, cells.length));
      while (r.length < 3) {
        r.add(const SizedBox.shrink());
      }
      rows.add(_row(r, 10));
    }
    return _pad(_col(rows, 10));
  }

  Widget _kids() => _grid3(List.generate(_s.length, (i) => i), SellTile.tile(colors: _c, height: 140));

  Widget _garden() => _pad(
    _col([
      _grid3Rows(List.generate(_s.length, (i) => i)),
      SellTile.wide(colors: _c, height: 140, title: category.sellTitle!),
    ], 10),
  );

  Widget _grid3Rows(List<int> subs) => _col([
    for (var i = 0; i < subs.length; i += 3)
      _row([for (final j in subs.sublist(i, i + 3)) _card(j, FilterSize.s, height: 140)], 10),
  ], 10);

  // D · scroller of 132 × 176 (M + meta), ends on the sell tile.
  Widget _scrollerD() => _scroller([
    for (var i = 0; i < _s.length; i++) _card(i, FilterSize.m, width: 132, height: 176),
    SellTile.tile(colors: _c, width: 132, height: 176),
  ], 10, 176);

  // B · compact row (XS, 86.5 × 118, r14) + compact sell, then budget chips.
  Widget _photography() => _col([
    _pad(
      _row([
        for (var i = 0; i < _s.length; i++) _card(i, FilterSize.xs, height: 118, radius: 14),
        SellTile.compact(colors: _c, height: 118),
      ], 8),
    ),
    const BudgetChips(),
  ], 16);

  // B · row-scroll (XS, 96 × 128, r14) + compact sell, then budget chips.
  Widget _pets() => _col([
    _scroller([
      for (var i = 0; i < _s.length; i++) _card(i, FilterSize.xs, width: 96, height: 128, radius: 14),
      SellTile.compact(colors: _c, width: 96, height: 128),
    ], 8, 128),
    const BudgetChips(),
  ], 16);

  // C · bento: Guitar hero + (Keyboard wide / Drums · Studio), a row of three, wide sell 120.
  Widget _music() => _pad(
    _col([
      _row([
        _card(0, FilterSize.l, height: 252),
        _col([
          _card(1, FilterSize.s, height: 120, padRight: 92),
          _row([_card(2, FilterSize.xxs, height: 120), _card(3, FilterSize.xxs, height: 120)], 12),
        ], 12),
      ], 12),
      _row([_card(4, FilterSize.xs, height: 120), _card(5, FilterSize.xs, height: 120), _card(6, FilterSize.xs, height: 120)], 12),
      SellTile.wide(colors: _c, height: 120, title: category.sellTitle!),
    ], 12),
  );
}

/// Budget chips under layout B: #F2F2F4 pills, padding 14 × 9, Geist Medium 14, gap 8 — scrolls.
class BudgetChips extends StatelessWidget {
  const BudgetChips({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 36,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: kBudgetChips.length,
      separatorBuilder: (_, _) => const SizedBox(width: 8),
      itemBuilder: (_, i) => Pressable(
        scale: 0.95,
        onTap: () {},
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(color: const Color(0xFFF2F2F4), borderRadius: BorderRadius.circular(999)),
          child: Text(kBudgetChips[i], style: VFont.geist(14, FontWeight.w500, kCatLabel, height: 18 / 14)),
        ),
      ),
    ),
  );
}
