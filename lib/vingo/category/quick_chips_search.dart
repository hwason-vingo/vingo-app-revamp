import 'package:flutter/widgets.dart';

import '../shell/bottom_nav.dart';
import '../theme.dart';
import '../widgets/primitives.dart';
import 'category_data.dart';
import 'category_style.dart';
import 'quick_chips.dart';

/// Quick chips · 02 Search (light 2684:411, dark 2738:53601–53724): the results of a search that
/// is not a pet term. Search header (status bar · search field row 12/16/16 · quick chips · meta
/// pt 16) stays pinned while the 2-col result grid scrolls under it; once scrolled the header
/// takes the pinned elevation. First visit: the one-time hint under the chips. Nothing left:
/// the empty state.
class ChipsSearchBody extends StatefulWidget {
  const ChipsSearchBody({
    super.key,
    required this.query,
    required this.field,
    this.initial,
    this.hint,
    this.initialScroll = 0,
    this.openSheet = false,
  });

  final String query;

  /// The page's search field (back · query · clear).
  final Widget field;
  final ChipFilter? initial;

  /// Force the first-visit hint on / off (debug); null = show it until it has been seen.
  final bool? hint;
  final double initialScroll;
  final bool openSheet;

  /// Results for a query: the "Sony" mock, else every listing whose name matches.
  static List<CatItem> resultsFor(String q) {
    final t = q.trim().toLowerCase();
    if (t == 'sony' || t == 'playstation') return kSonySearchResults;
    final seen = <String>{};
    final all = [
      for (final d in kCategoryDefs)
        for (final i in d.listings)
          if (seen.add(i.image)) i,
    ];
    final words = t.split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    final hit = all.where((i) => words.any((w) => i.name.toLowerCase().contains(w))).toList();
    return (hit.isEmpty ? all.take(8) : hit.take(24)).toList();
  }

  @override
  State<ChipsSearchBody> createState() => _ChipsSearchBodyState();
}

class _ChipsSearchBodyState extends State<ChipsSearchBody> {
  late ChipFilter _f = widget.initial?.copy() ?? ChipFilter();
  late final _scroll = ScrollController(initialScrollOffset: widget.initialScroll);
  late bool _hint = widget.hint ?? !FirstTimeHint.seen;
  bool _pinned = false;
  double _lastOff = 0;

  List<CatItem> get _items => ChipsSearchBody.resultsFor(widget.query);

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _pinned = widget.initialScroll > 0;
    if (widget.openSheet) WidgetsBinding.instance.addPostFrameCallback((_) => _openSheet());
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    final off = _scroll.offset;
    final pinned = off > 0.5;
    if (pinned != _pinned) setState(() => _pinned = pinned);
    final d = off - _lastOff;
    if (off < 80) {
      BottomNav.collapsed.value = false;
      _lastOff = off;
    } else if (d.abs() > 8) {
      BottomNav.collapsed.value = d > 0;
      _lastOff = off;
    }
  }

  void _dismissHint() {
    FirstTimeHint.seen = true;
    if (_hint) setState(() => _hint = false);
  }

  void _toggle(Fact f) {
    _dismissHint();
    setState(() => _f.facts.contains(f) ? _f.facts.remove(f) : _f.facts.add(f));
    chipTrack('quick_filter_tapped', {'fact': f.name, 'on': _f.facts.contains(f), 'screen': 'search'});
  }

  void _clear() => setState(_f.clear);

  Future<void> _openSheet() async {
    _dismissHint();
    final r = await showChipFilterSheet(context, filter: _f, facts: kSearchFacts, items: _items);
    if (r != null && mounted) setState(() => _f = r);
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final items = _items;
    final shown = _f.apply(items);
    final q = widget.query.trim();
    final top = pad.top;
    // Status bar (top inset) + field row 80 + chips 34 + meta 57 = 218 in the 47 px status frame.
    final headerH = top + 80 + 34 + 57;
    final dark = VTheme.dark;

    final header = AnimatedContainer(
      duration: VMotion.fast,
      decoration: BoxDecoration(
        color: VC.white,
        boxShadow: _pinned ? ChipC.pinned : const [],
        border: Border(bottom: BorderSide(color: _pinned ? ChipC.pinnedEdge : ChipC.pinnedEdge.withValues(alpha: 0))),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: dark
              ? catGlow(ChipC.forYouScrimDark, ChipC.forYouTint, ChipC.forYouThemeDark, mid: 0.5, angle: 108.03)
              : LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [ChipC.forYouTint, VC.white]),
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
            padding: EdgeInsets.only(top: top),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 16), child: widget.field),
                QuickChipRow(facts: kSearchFacts, filter: _f, items: items, onToggle: _toggle),
                const SizedBox(height: 16),
                ResultsMeta(
                  summary: 'Results for “$q” · ${shown.length} item${shown.length == 1 ? '' : 's'}',
                  filters: _f.count,
                  onClear: _clear,
                  onFilters: _openSheet,
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return Stack(
      children: [
        Positioned.fill(
          child: SingleChildScrollView(
            controller: _scroll,
            physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
            padding: EdgeInsets.only(top: headerH, bottom: 104 + pad.bottom),
            child: AnimatedSwitcher(
              duration: VMotion.base,
              switchInCurve: VMotion.out,
              child: shown.isEmpty
                  ? ChipsEmptyState(key: const ValueKey('empty'), onClear: _clear)
                  : ResultGrid(
                      key: const ValueKey('grid'),
                      items: shown,
                      match: _f.facts,
                      trending: {
                        for (var k = 0; k < shown.length; k++)
                          if (k < 2 && shown[k] == items[k]) k,
                      },
                      photoSize: kSearchPhoto,
                    ),
            ),
          ),
        ),
        Positioned(left: 0, right: 0, top: 0, child: header),
        if (_hint)
          Positioned(
            left: 16,
            right: 16,
            top: top + 128,
            child: Entrance(dy: 8, child: FirstTimeHint(onDismiss: _dismissHint)),
          ),
      ],
    );
  }
}
