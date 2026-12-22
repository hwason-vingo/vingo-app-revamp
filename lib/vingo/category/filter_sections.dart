import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../widgets/primitives.dart';
import 'category_data.dart';
import 'category_style.dart';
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

  CatColors get _colors => category.colors;
  List<CatSub> get _s => category.subs;

  Widget _card(int i, FilterSize size, {double? width, required double height, double radius = 16, double padRight = 0}) => FilterCard(
    sub: _s[i],
    colors: _colors,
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

  Widget _c(int i, FilterSize size, {double? width, required double height, double radius = 16}) =>
      _card(i, size, width: width, height: height, radius: radius, padRight: _s[i].padRight);

  @override
  Widget build(BuildContext context) => switch (category.layout) {
    CatLayout.a => _gridA(),
    CatLayout.b => _compactB(),
    CatLayout.c => _bentoC(),
    CatLayout.d => _scrollerD(),
  };

  // A · 3-col (S, 140, gap 10). Full rows end on a wide sell 140; one left over goes 180 wide
  // beside the sell tile; two left over share the row with it.
  Widget _gridA() {
    final n = _s.length, full = n - n % 3;
    return _pad(
      _col([
        for (var i = 0; i < full; i += 3)
          _row([for (var j = i; j < i + 3; j++) _c(j, FilterSize.s, height: 140)], 10),
        switch (n % 3) {
          0 => SellTile.wide(colors: _colors, height: 140, title: category.sellTitle ?? 'Got one to sell?'),
          1 => Row(children: [
            SizedBox(width: 180, child: _c(full, FilterSize.s, height: 140)),
            const SizedBox(width: 10),
            Expanded(child: SellTile.tile(colors: _colors, height: 140)),
          ]),
          _ => _row([
            _c(full, FilterSize.s, height: 140),
            _c(full + 1, FilterSize.s, height: 140),
            SellTile.tile(colors: _colors, height: 140),
          ], 10),
        },
      ], 10),
    );
  }

  // B · up to three subs: compact row (XS, 86.5 × 118, r14); more: row-scroll 96 × 128.
  // Both end on the compact sell tile, then the budget chips.
  Widget _compactB() => _col([
    if (_s.length <= 3)
      _pad(
        _row([
          for (var i = 0; i < _s.length; i++) _c(i, FilterSize.xs, height: 118, radius: 14),
          SellTile.compact(colors: _colors, height: 118),
        ], 8),
      )
    else
      _scroller([
        for (var i = 0; i < _s.length; i++) _c(i, FilterSize.xs, width: 96, height: 128, radius: 14),
        SellTile.compact(colors: _colors, width: 96, height: 128),
      ], 8, 128),
    const BudgetChips(),
  ], 16);

  // C · bento: hero (L, 179 × 252) + (wide 179 × 120 / two XXS), rows of three XS 120; the tail
  // ends on a wide sell 120, or a 179 card + compact sell, or two cards + compact sell.
  Widget _bentoC() {
    final n = _s.length;
    final rows = <Widget>[
      _row([
        _c(0, FilterSize.l, height: 252),
        _col([
          _c(1, FilterSize.m, height: 120),
          _row([_c(2, FilterSize.xxs, height: 120), _c(3, FilterSize.xxs, height: 120)], 12),
        ], 12),
      ], 12),
    ];
    var i = 4;
    for (; i + 3 <= n; i += 3) {
      rows.add(_row([for (var j = i; j < i + 3; j++) _c(j, FilterSize.xs, height: 120)], 12));
    }
    rows.add(switch (n - i) {
      0 => SellTile.wide(colors: _colors, height: 120, title: category.sellTitle ?? 'Got one to sell?'),
      1 => _row([_c(i, FilterSize.xs, height: 120), SellTile.compact(colors: _colors, height: 120)], 12),
      _ => _row([
        _c(i, FilterSize.xs, height: 120),
        _c(i + 1, FilterSize.xs, height: 120),
        SellTile.compact(colors: _colors, height: 120),
      ], 12),
    });
    return _pad(_col(rows, 12));
  }

  // D · scroller of 132 × 176 (M + meta), ends on the sell tile.
  Widget _scrollerD() => _scroller([
    for (var i = 0; i < _s.length; i++) _c(i, FilterSize.m, width: 132, height: 176),
    SellTile.tile(colors: _colors, width: 132, height: 176),
  ], 10, 176);
}

/// Budget chips under layout B: #F2F2F4 pills (dark: bg/tertiary #242428), padding 14 × 9, Geist Medium 14, gap 8 — scrolls.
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
          decoration: BoxDecoration(color: CatC.chip, borderRadius: BorderRadius.circular(999)),
          child: Text(kBudgetChips[i], style: VFont.geist(14, FontWeight.w500, kCatLabel, height: 18 / 14)),
        ),
      ),
    ),
  );
}
