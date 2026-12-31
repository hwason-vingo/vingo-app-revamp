import 'package:flutter/widgets.dart';

import '../shell/bottom_nav.dart';
import '../theme.dart';
import '../widgets/primitives.dart';
import 'category_data.dart';
import 'category_style.dart';
import 'filter_card.dart' show kCatLabel, kCatMeta;
import 'live_pets.dart' show SearchPage;
import 'quick_chips.dart';
import 'sub_tile.dart';

/// §05 "Category · Gaming › Consoles" (2070:2628): the sub-category results page, pushed from a
/// filter card. Category/Results header (2209:680 — tint → white gradient, status bar, title bar,
/// sibling sub-tile row) → chip track (sort + quick filters) → 12 → "Comes with" quick chips
/// (Quick chips · 03 Categories 2685:2089 / 04 Explore 2685:3836) → 16 → Chips/Results meta →
/// 2-col result cards with fact tags → nav clearance (104), with the floating bottom nav over it.
/// Once the sub-tile row has scrolled away, the title bar, both chip rows and the meta stay
/// pinned (Header · pinned 2738:53490).
class CategoryResultsPage extends StatefulWidget {
  const CategoryResultsPage({
    super.key,
    required this.category,
    required this.sub,
    this.nav = NavTab.home,
    this.chips,
    this.scroll = 0,
    this.openSheet = false,
  });
  final CategoryDef category;
  final int sub;

  /// Active bottom-nav tab (Explore when opened from Explore).
  final NavTab nav;

  /// Start state (debug deep links).
  final ChipFilter? chips;
  final double scroll;
  final bool openSheet;

  @override
  State<CategoryResultsPage> createState() => _CategoryResultsPageState();
}

class _CategoryResultsPageState extends State<CategoryResultsPage> {
  late int _sub = widget.sub;
  final Set<String> _quick = {};
  late ChipFilter _f = widget.chips?.copy() ?? ChipFilter();
  late final _scroll = ScrollController(initialScrollOffset: widget.scroll);
  final _trackKey = GlobalKey();
  double _lastOff = 0;
  bool _pinned = false;

  CategoryDef get _c => widget.category;
  CatSub get _s => _c.subs[_sub];
  bool get _isConsoles => _c.name == 'Gaming' && _s.label == 'Consoles';
  bool get _isAnalog => _c.name == 'Watches' && _s.label == 'Analog';

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _onScroll();
      if (widget.openSheet) _openSheet();
    });
  }

  // Same nav behaviour as the home feed: tuck away on scroll down, back on scroll up.
  void _onScroll() {
    if (!_scroll.hasClients) return;
    final off = _scroll.offset, d = off - _lastOff;
    if (off < 80) {
      BottomNav.collapsed.value = false;
      _lastOff = off;
    } else if (d.abs() > 8) {
      BottomNav.collapsed.value = d > 0;
      _lastOff = off;
    }
    // Pin once the chip track reaches its pinned place under the title bar.
    final box = _trackKey.currentContext?.findRenderObject() as RenderBox?;
    if (box != null && box.attached) {
      final y = box.localToGlobal(Offset.zero, ancestor: context.findRenderObject()).dy;
      final pinned = y <= _pinnedTrackTop(MediaQuery.paddingOf(context).top);
      if (pinned != _pinned) setState(() => _pinned = pinned);
    }
  }

  /// Header · pinned: status bar → 8 → title bar (4 + 38 + 12 … 54) → 14 → chip track.
  static double _pinnedTrackTop(double top) => top + 8 + 54 + 14;

  @override
  void dispose() {
    _scroll.dispose();
    BottomNav.collapsed.value = false;
    super.dispose();
  }

  void _select(int i) {
    if (i == _sub) return;
    setState(() {
      _sub = i;
      _quick.clear();
      _f = ChipFilter();
    });
  }

  List<CatItem> get _results {
    if (_isConsoles) return kConsoleChipResults;
    if (_isAnalog) return kWatchesAnalogResults;
    final all = _c.listings;
    // Demo data: each sub-category shows the category's listings, rotated so siblings differ.
    final k = all.isEmpty ? 0 : _sub % all.length;
    return [...all.sublist(k), ...all.sublist(0, k)];
  }

  List<Fact> get _facts => factChips(_c, _s);

  void _toggle(Fact f) {
    setState(() => _f.facts.contains(f) ? _f.facts.remove(f) : _f.facts.add(f));
    chipTrack('quick_filter_tapped', {'fact': f.name, 'on': _f.facts.contains(f), 'screen': 'category_results'});
  }

  void _clear() => setState(() {
    _f.clear();
    _quick.clear();
  });

  Future<void> _openSheet() async {
    final r = await showChipFilterSheet(context, filter: _f, facts: _facts, items: _results);
    if (r != null && mounted) setState(() => _f = r);
  }

  String get _noun {
    if (_c.name == 'Watches') return 'watches';
    if (_isConsoles) return 'consoles';
    return 'listings';
  }

  Widget _chipTrack({Key? key}) {
    final chips = quickChips(_c, _s);
    return SizedBox(
      key: key,
      height: 34,
      child: ListView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          const CatChip(label: 'Newest', selected: true, sort: true),
          for (final q in chips) ...[
            const SizedBox(width: 8),
            CatChip(
              label: q,
              selected: _quick.contains(q),
              onTap: () => setState(() => _quick.contains(q) ? _quick.remove(q) : _quick.add(q)),
            ),
          ],
        ],
      ),
    );
  }

  /// Chip track → 12 → Comes with → 16 → results meta (shared by the page and the pinned header).
  Widget _filters(List<CatItem> all, int shown, {Key? trackKey}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _chipTrack(key: trackKey),
        const SizedBox(height: 12),
        ComesWithRow(child: QuickChipRow(facts: _facts, filter: _f, items: all, onToggle: _toggle)),
        const SizedBox(height: 16),
        ResultsMeta(
          summary: '$shown ${shown == 1 && _noun != 'watches' ? _noun.substring(0, _noun.length - 1) : _noun}',
          filters: _quick.length + _f.count,
          onClear: _clear,
          onFilters: _openSheet,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final all = _results;
    final shown = _f.apply(all);
    return ColoredBox(
      color: VC.white,
      child: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              controller: _scroll,
              physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Header(category: _c, selected: _sub, topInset: pad.top, onSelect: _select),
                  _filters(all, shown.length, trackKey: _trackKey),
                  AnimatedSwitcher(
                    duration: VMotion.base,
                    switchInCurve: VMotion.out,
                    child: shown.isEmpty
                        ? ChipsEmptyState(key: const ValueKey('empty'), art: _c.noResultsArt, onClear: _clear)
                        : ResultGrid(key: ValueKey(_sub), items: shown, match: _f.facts, trending: const {0, 1}),
                  ),
                  SizedBox(height: 104 + pad.bottom),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: IgnorePointer(
              ignoring: !_pinned,
              child: AnimatedOpacity(
                opacity: _pinned ? 1 : 0,
                duration: VMotion.fast,
                child: _PinnedHeader(category: _c, title: _s.label, topInset: pad.top, child: _filters(all, shown.length)),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: BottomNav(
              active: widget.nav,
              onChange: (_) => Navigator.of(context).popUntil((r) => r.isFirst),
              bottomInset: (pad.bottom - BottomNav.bottomGap).clamp(0, 100),
            ),
          ),
        ],
      ),
    );
  }
}

/// Header · pinned (2738:53490): the results header without the sibling row — status bar → 8 →
/// title bar with a 38 search button on the right → 14 → [child] (chip rows + meta). Light:
/// tint → white with Elevation/1; dark: the category glow with the bg/primary fade, veil/white-10
/// bottom border and a 0 8 20 black 45 % shadow.
class _PinnedHeader extends StatelessWidget {
  const _PinnedHeader({required this.category, required this.title, required this.topInset, required this.child});
  final CategoryDef category;
  final String title;
  final double topInset;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = category;
    final dark = VTheme.dark;
    Widget circle(Widget icon, VoidCallback onTap) => Pressable(
      scale: 0.92,
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: VTheme.pick(VC.white, CatC.field),
          shape: BoxShape.circle,
          border: dark ? Border.all(color: VEdge.photo) : null,
        ),
        child: icon,
      ),
    );
    return Container(
      decoration: BoxDecoration(
        color: VC.white,
        boxShadow: ChipC.pinned,
        border: Border(bottom: BorderSide(color: ChipC.pinnedEdge)),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: dark
              ? catGlow(c.colors.scrim, c.colors.tint, c.colors.theme, mid: 0.5, angle: 103.93)
              : LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [c.colors.tint, VC.white]),
        ),
        child: DecoratedBox(
          decoration: dark
              ? BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      VC.white.withValues(alpha: 0),
                      VC.white.withValues(alpha: 0.3),
                      VC.white.withValues(alpha: 0.58),
                      VC.white.withValues(alpha: 0.88),
                      VC.white,
                    ],
                    stops: const [0, 0.42, 0.65, 0.82, 0.96],
                  ),
                )
              : const BoxDecoration(),
          child: Padding(
            padding: EdgeInsets.only(top: topInset + 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 16, right: 16, top: 4),
                  child: Row(
                    children: [
                      circle(
                        RotatedBox(quarterTurns: 2, child: VSvg('assets/vingo/category/ic_arrow_18.svg', size: 18, color: VTheme.pick(null, kCatLabel))),
                        () => Navigator.of(context).maybePop(),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(c.title, style: VFont.geist(13, FontWeight.w500, kCatMeta, height: 17 / 13)),
                            const SizedBox(height: 2),
                            Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: VFont.pjs(24, FontWeight.w600, kCatLabel, height: 30 / 24)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      circle(VSvg('assets/vingo/header/search.svg', size: 20, color: kCatLabel), () => pushPage(context, const SearchPage())),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Category/Results header (2209:680): gradient `tint/<category>` → white; gap 14, bottom 16.
/// Dark (2713:6280): the category glow at 106° (scrim → tint 50 % → theme) under a bg/primary
/// fade 0 → 30 → 58 → 88 → 100 % (0 · 42 · 65 · 82 · 96 %).
class _Header extends StatefulWidget {
  const _Header({required this.category, required this.selected, required this.topInset, required this.onSelect});
  final CategoryDef category;
  final int selected;
  final double topInset;
  final ValueChanged<int> onSelect;

  @override
  State<_Header> createState() => _HeaderState();
}

class _HeaderState extends State<_Header> {
  late final _row = ScrollController(initialScrollOffset: _offsetFor(widget.selected));

  List<CatSub> get _subs => widget.category.subs;

  double _x(int i) {
    var x = 16.0;
    for (var j = 0; j < i; j++) {
      x += SubTile.widthFor(_subs[j]) + 8;
    }
    return x;
  }

  double get _content => _x(_subs.length) - 8 + 16;

  /// The tapped sub-category is scrolled into view (centred where the row allows).
  double _offsetFor(int i) {
    const view = VFrame.width;
    final max = (_content - view).clamp(0.0, double.infinity);
    return (_x(i) + SubTile.widthFor(_subs[i]) / 2 - view / 2).clamp(0.0, max);
  }

  @override
  void didUpdateWidget(_Header old) {
    super.didUpdateWidget(old);
    if (old.selected != widget.selected && _row.hasClients) {
      final view = _row.position.viewportDimension;
      final target = (_x(widget.selected) + SubTile.widthFor(_subs[widget.selected]) / 2 - view / 2).clamp(0.0, _row.position.maxScrollExtent);
      _row.animateTo(target, duration: VMotion.slow, curve: VMotion.out);
    }
  }

  @override
  void dispose() {
    _row.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.category;
    final dark = VTheme.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: dark
            ? catGlow(c.colors.scrim, c.colors.tint, c.colors.theme, mid: 0.5, angle: 106.02)
            : LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [c.colors.tint, VC.white]),
      ),
      child: DecoratedBox(
        decoration: dark
            ? BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    VC.white.withValues(alpha: 0),
                    VC.white.withValues(alpha: 0.3),
                    VC.white.withValues(alpha: 0.58),
                    VC.white.withValues(alpha: 0.88),
                    VC.white,
                  ],
                  stops: const [0, 0.42, 0.65, 0.82, 0.96],
                ),
              )
            : const BoxDecoration(),
        child: Padding(
          padding: EdgeInsets.only(top: widget.topInset + 14, bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Category/Title bar: back button + eyebrow (category) + title (sub-category).
              Padding(
                padding: const EdgeInsets.only(left: 16, right: 16, top: 4),
                child: Row(
                  children: [
                    Pressable(
                      scale: 0.92,
                      onTap: () => Navigator.of(context).maybePop(),
                      child: Container(
                        width: 38,
                        height: 38,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: VTheme.pick(VC.white, CatC.field),
                          shape: BoxShape.circle,
                          border: dark ? Border.all(color: VEdge.photo) : null,
                        ),
                        child: RotatedBox(
                          quarterTurns: 2,
                          child: VSvg('assets/vingo/category/ic_arrow_18.svg', size: 18, color: VTheme.pick(null, kCatLabel)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.title, style: VFont.geist(13, FontWeight.w500, kCatMeta, height: 17 / 13)),
                          const SizedBox(height: 2),
                          Text(
                            c.subs[widget.selected].label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: VFont.pjs(24, FontWeight.w600, kCatLabel, height: 30 / 24),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              // Sibling row (scrolls): every sub-category, in grid order.
              SizedBox(
                height: 64 + 6 + 32,
                child: ListView.separated(
                  controller: _row,
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _subs.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, i) => Align(
                    alignment: Alignment.topCenter,
                    child: SubTile(sub: _subs[i], colors: c.colors, selected: i == widget.selected, onTap: () => widget.onSelect(i)),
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

/// Category/Chip (2208:267): h34, padding 14, pill, Geist 14/18. Selected = #171B24 / white,
/// default = #F2F2F4 / #171B24. The sort chip carries a 12 px down chevron (4 gap).
class CatChip extends StatelessWidget {
  const CatChip({super.key, required this.label, required this.selected, this.sort = false, this.onTap});
  final String label;
  final bool selected, sort;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? VC.white : kCatLabel;
    return Pressable(
      scale: 0.95,
      onTap: onTap ?? () {},
      child: AnimatedContainer(
        duration: VMotion.fast,
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(color: selected ? kCatLabel : CatC.chip, borderRadius: BorderRadius.circular(999)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: VFont.geist(14, FontWeight.w500, fg, height: 18 / 14)),
            if (sort) ...[
              const SizedBox(width: 4),
              RotatedBox(quarterTurns: 1, child: VSvg('assets/vingo/category/ic_chevron_12.svg', size: 12, color: fg)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Filters pill (count badge) — used by the failure-state demo pages.
class CatFiltersButton extends StatelessWidget {
  const CatFiltersButton({super.key, required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    final on = count > 0;
    return Pressable(
      scale: 0.95,
      onTap: () {},
      child: AnimatedContainer(
        duration: VMotion.fast,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(color: on ? kCatLabel : CatC.chip, borderRadius: BorderRadius.circular(999)),
        child: Text(
          on ? 'Filters · $count' : 'Filters',
          style: VFont.geist(13, FontWeight.w600, on ? VC.white : kCatLabel, height: 17 / 13),
        ),
      ),
    );
  }
}
