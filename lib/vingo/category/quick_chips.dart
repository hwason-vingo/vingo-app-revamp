/// Quick chips — Figma "Quick chips" (light 2682:7957) and "Dev handoff · Quick chip filter (dark
/// mode)" (2738:53163). Filter results by what a listing comes with (Bill, Box, Warranty, Sealed,
/// Original, Certificate):
///
/// * one tap filters, there is no Apply; several chips = the item must have all of them;
/// * the count is how many results you get with that chip on; 0 results → the chip dims but keeps
///   its place; Clear removes everything, price and condition included;
/// * result cards add one line of fact tags: matching tags first and green, overflow → `+N`;
/// * the Filters button counts chips, price and condition together and opens the filter sheet;
/// * chips stay pinned on scroll (Search and the category results page).
///
/// Dark mode only changes colours and elevation (06 · Dark values 2738:63857) and the empty-state
/// art; every getter below is light-first, so light mode reads exactly as the light page.
library;

import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;
import 'package:flutter/widgets.dart';

import '../home/rail_card.dart' show RailCard;
import '../theme.dart';
import '../widgets/primitives.dart';
import 'category_data.dart';
import 'category_rail.dart' show railCard;
import 'category_style.dart';
import 'results_page.dart' show CatChip;

// ───────────────────────────── Tokens ─────────────────────────────

/// Quick chip / fact tag / hint colours that are not shared [CatC] tokens.
abstract final class ChipC {
  /// Quick chip · on: count (#BABFCA · night/500).
  static Color get onCount => VTheme.pick(const Color(0xFFBABFCA), const Color(0xFF5C5C66));

  /// Quick chip · no results: fill (#F7F7F8 · bg/secondary), 1 px border (#EBEBEE · border/subtle),
  /// icon + label + count (text/tertiary #8C8C8C · icon/tertiary #5C5C66).
  static Color get offFill => VTheme.pick(const Color(0xFFF7F7F8), const Color(0xFF1A1A1D));
  static Color get offStroke => VTheme.pick(const Color(0xFFEBEBEE), const Color(0xFF2E2E33));
  static Color get offFg => VTheme.pick(const Color(0xFF8C8C8C), const Color(0xFF5C5C66));

  /// Fact tag: default bg/secondary + sub-tile/label; match card/save/bg + text/trust.
  static Color get tag => VC.bg2;
  static Color get tagMatch => VTheme.pick(const Color(0xFFEAF7EE), const Color(0xFF0F2E1C));
  static Color get tagMatchFg => VTheme.pick(const Color(0xFF00681C), const Color(0xFFA6F2C3));

  /// First-time hint: fill (#171B24 · night/300), body (#D9DCE1 · text/secondary), button.
  static Color get hint => VTheme.pick(const Color(0xFF171B24), const Color(0xFF2E2E33));
  static Color get hintTitle => VTheme.pick(const Color(0xFFFFFFFF), const Color(0xFFF5F5F7));
  static Color get hintBody => VTheme.pick(const Color(0xFFD9DCE1), const Color(0xFFB4B4BD));
  static Color get hintButton => VTheme.pick(const Color(0xFFFFFFFF), const Color(0xFFF5F5F7));
  static Color get hintButtonFg => VTheme.pick(const Color(0xFF171B24), const Color(0xFF0F0F11));

  /// Filter sheet price field: fill (bg/secondary · bg/tertiary), dark 1 px form/field-stroke.
  static Color get field => VTheme.pick(const Color(0xFFF2F2F2), const Color(0xFF242428));
  static Color get fieldStroke => VTheme.pick(const Color(0x00000000), const Color(0xFF3A3A41));

  /// Search header glow (`tint/for-you` → bg/primary; dark scrim → tint → theme for-you).
  static Color get forYouTint => VTheme.pick(const Color(0xFFEEE8FC), const Color(0xFF3D2C63));
  static const forYouScrimDark = Color(0xFF181121);
  static const forYouThemeDark = Color(0xFF6143A3);

  /// Pinned header: light Elevation/1 Card; dark 0 8 20 black 45 % + veil/white-10 bottom border.
  static List<BoxShadow> get pinned => VTheme.pick(
    const [
      BoxShadow(color: Color(0x0F000000), offset: Offset(0, 1), blurRadius: 2),
      BoxShadow(color: Color(0x14000000), offset: Offset(0, 4), blurRadius: 16),
    ],
    const [BoxShadow(color: Color(0x73000000), offset: Offset(0, 8), blurRadius: 20)],
  );
  static Color get pinnedEdge => VTheme.pick(const Color(0x00FFFFFF), const Color(0x1AFFFFFF));

  /// Hint shadow: light Elevation/3 Floating; dark Dark/Elevation 3.
  static List<BoxShadow> get hintShadow => VTheme.pick(const [
    BoxShadow(color: Color(0x29000000), offset: Offset(0, 12), blurRadius: 40),
    BoxShadow(color: Color(0x1A000000), offset: Offset(0, 4), blurRadius: 12),
  ], VShadow.darkElevation3);
}

/// Tracking (Read me · Tracking 2738:54015). Logged in debug builds; the analytics SDK hooks in here.
void chipTrack(String event, Map<String, Object?> props) {
  if (kDebugMode) debugPrint('[track] $event $props');
}

// ───────────────────────────── Filter state ─────────────────────────────

/// Everything that filters a results list: quick-chip facts, price range and condition.
class ChipFilter {
  ChipFilter({Set<Fact>? facts, this.min, this.max, Set<String>? conditions})
    : facts = facts ?? <Fact>{},
      conditions = conditions ?? <String>{};

  final Set<Fact> facts;
  int? min, max;
  final Set<String> conditions;

  static const conditionOptions = ['Brand new', 'Like new', 'Good', 'Fair'];

  ChipFilter copy() => ChipFilter(facts: {...facts}, min: min, max: max, conditions: {...conditions});

  bool get isEmpty => facts.isEmpty && min == null && max == null && conditions.isEmpty;

  /// Filters button count: chips, price and condition together.
  int get count => facts.length + (min != null || max != null ? 1 : 0) + (conditions.isEmpty ? 0 : 1);

  void clear() {
    facts.clear();
    conditions.clear();
    min = max = null;
  }

  static String _cond(String c) => c == 'New' ? 'Brand new' : c;

  bool matches(CatItem i, {Set<Fact>? withFacts}) {
    final f = factsOf(i);
    for (final x in withFacts ?? facts) {
      if (!f.contains(x)) return false;
    }
    final p = priceOf(i);
    if (min != null && p < min!) return false;
    if (max != null && p > max!) return false;
    if (conditions.isNotEmpty && !conditions.contains(_cond(i.condition))) return false;
    return true;
  }

  List<CatItem> apply(List<CatItem> items) => [
    for (final i in items)
      if (matches(i)) i,
  ];

  /// Results with [f] on (on top of everything already applied).
  int countWith(List<CatItem> items, Fact f) => items.where((i) => matches(i, withFacts: {...facts, f})).length;
}

// ───────────────────────────── Chips/Quick chip ─────────────────────────────

/// Chips/Quick chip (2683:246): h34, padding 12 / 14, gap 6, pill. 16 px fact icon, Geist
/// Medium 14/18 label, Geist SemiBold 12/16 count. States: Default, Selected, Disabled (0 results).
class QuickChip extends StatelessWidget {
  const QuickChip({super.key, required this.fact, required this.selected, this.count, this.onTap});
  final Fact fact;
  final bool selected;

  /// Results with this chip on; null hides the count (filter sheet).
  final int? count;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final off = !selected && count == 0;
    final fill = selected ? CatC.chipOn : (off ? ChipC.offFill : CatC.chip);
    final fg = selected ? CatC.chipOnFg : (off ? ChipC.offFg : CatC.label);
    final countFg = selected ? ChipC.onCount : (off ? ChipC.offFg : CatC.meta);
    return Pressable(
      scale: off ? 1 : 0.95,
      haptic: !off,
      onTap: off ? null : onTap,
      child: AnimatedContainer(
        duration: VMotion.fast,
        curve: VMotion.out,
        height: 34,
        padding: const EdgeInsets.only(left: 12, right: 14),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: off ? ChipC.offStroke : fill.withValues(alpha: 0), width: 1, strokeAlign: BorderSide.strokeAlignInside),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            VSvg(fact.icon, size: 16, color: fg),
            const SizedBox(width: 6),
            Text(fact.label, style: VFont.geist(14, FontWeight.w500, fg, height: 18 / 14)),
            if (count != null) ...[
              const SizedBox(width: 6),
              AnimatedSwitcher(
                duration: VMotion.fast,
                transitionBuilder: (c, a) => FadeTransition(opacity: a, child: c),
                child: Text(
                  '$count',
                  key: ValueKey(count),
                  style: VFont.geist(12, FontWeight.w600, countFg, height: 16 / 12),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// "Quick chips (scrolls)": horizontal track, 16 side padding, 8 gap.
class QuickChipRow extends StatelessWidget {
  const QuickChipRow({super.key, required this.facts, required this.filter, required this.items, required this.onToggle, this.controller});
  final List<Fact> facts;
  final ChipFilter filter;

  /// Unfiltered results (counts are computed against these).
  final List<CatItem> items;
  final ValueChanged<Fact> onToggle;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: ListView.separated(
        controller: controller,
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: facts.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final f = facts[i];
          final on = filter.facts.contains(f);
          return QuickChip(fact: f, selected: on, count: filter.countWith(items, f), onTap: () => onToggle(f));
        },
      ),
    );
  }
}

/// "Comes with" block on Categories / Explore / More Finds (2738:53426): Geist SemiBold 12/16 label
/// (16 left), 10, the quick chip track.
class ComesWithRow extends StatelessWidget {
  const ComesWithRow({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Text('Comes with', style: VFont.geist(12, FontWeight.w600, CatC.meta, height: 16 / 12)),
        ),
        const SizedBox(height: 10),
        child,
      ],
    );
  }
}

// ───────────────────────────── Chips/Fact tag + Result card ─────────────────────────────

/// Chips/Fact tag (2683:251): padding 3 / 7, pill, Geist Medium 11 / 1.2.
class FactTag extends StatelessWidget {
  const FactTag({super.key, required this.label, this.match = false});
  final String label;
  final bool match;

  static TextStyle style(bool match) => VFont.geist(11, FontWeight.w500, match ? ChipC.tagMatchFg : CatC.meta, height: 1.2);

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: VMotion.fast,
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(color: match ? ChipC.tagMatch : ChipC.tag, borderRadius: BorderRadius.circular(999)),
      child: Text(label, maxLines: 1, softWrap: false, style: style(match)),
    );
  }
}

/// "Facts" line under the card (min height 20, gap 4): matching facts first and green; never
/// wraps — whatever does not fit on one line becomes `+N`. Empty when the seller gave no facts.
class FactTags extends StatelessWidget {
  const FactTags({super.key, required this.facts, this.match = const {}});
  final List<Fact> facts;
  final Set<Fact> match;

  static double _w(String s, bool m) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: FactTag.style(m)),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    return tp.width + 14;
  }

  @override
  Widget build(BuildContext context) {
    final ordered = [...facts.where(match.contains), ...facts.where((f) => !match.contains(f))];
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 20),
      child: LayoutBuilder(
        builder: (context, c) {
          // How many tags fit, leaving room for "+N" when some do not.
          var shown = ordered.length;
          double width(int n) {
            var w = 0.0;
            for (var k = 0; k < n; k++) {
              w += _w(ordered[k].label, match.contains(ordered[k])) + (k > 0 ? 4 : 0);
            }
            return w;
          }

          if (width(shown) > c.maxWidth) {
            while (shown > 0 && width(shown) + 4 + _w('+${ordered.length - shown}', false) > c.maxWidth) {
              shown--;
            }
          }
          return Row(
            children: [
              for (var k = 0; k < shown; k++) ...[
                if (k > 0) const SizedBox(width: 4),
                FactTag(label: ordered[k].label, match: match.contains(ordered[k])),
              ],
              if (shown < ordered.length) ...[if (shown > 0) const SizedBox(width: 4), FactTag(label: '+${ordered.length - shown}')],
            ],
          );
        },
      ),
    );
  }
}

/// Chips/Result card (2683:252): Home/Rail card unchanged, 6, one line of fact tags.
class ResultCard extends StatelessWidget {
  const ResultCard({super.key, required this.item, this.match = const {}, this.trending = false, this.photoSize});
  final CatItem item;
  final Set<Fact> match;
  final bool trending;
  final double? photoSize;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        railCard(item, trending: trending, fill: true, photoSize: photoSize),
        const SizedBox(height: 6),
        FactTags(facts: factsOf(item), match: match),
      ],
    );
  }
}

/// Results grid · 2 col with result cards (column gap 12, row gap 20, 16 sides). Search uses the
/// 148 rail photo ([photoSize]); category results keep their full-column photo.
class ResultGrid extends StatelessWidget {
  const ResultGrid({
    super.key,
    required this.items,
    this.match = const {},
    this.trending = const {},
    this.photoSize,
    this.insert,
    this.insertAfterRow = 2,
  });
  final List<CatItem> items;
  final Set<Fact> match;
  final Set<int> trending;
  final double? photoSize;
  final Widget? insert;
  final int insertAfterRow;

  Widget _card(int i) => ResultCard(item: items[i], match: match, trending: trending.contains(i), photoSize: photoSize);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          for (var r = 0; r < items.length; r += 2) ...[
            if (r > 0) const SizedBox(height: 20),
            if (insert != null && r == insertAfterRow * 2) ...[insert!, const SizedBox(height: 20)],
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _card(r)),
                const SizedBox(width: 12),
                Expanded(child: r + 1 < items.length ? _card(r + 1) : const SizedBox.shrink()),
              ],
            ),
          ],
          if (insert != null && items.length <= insertAfterRow * 2) ...[const SizedBox(height: 20), insert!],
        ],
      ),
    );
  }
}

// ───────────────────────────── Chips/Results meta ─────────────────────────────

/// Chips/Results meta (2683:286): summary (Geist 14/18) + underlined "Clear" (Geist SemiBold 13/17,
/// only with filters on), gap 8; Filters button on the right. Padding 0 16 12.
class ResultsMeta extends StatelessWidget {
  const ResultsMeta({super.key, required this.summary, required this.filters, this.onClear, this.onFilters});
  final String summary;

  /// Active filter count (0 = default "Filters").
  final int filters;
  final VoidCallback? onClear, onFilters;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    summary,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VFont.geist(14, FontWeight.w400, CatC.meta, height: 18 / 14),
                  ),
                ),
                if (filters > 0) ...[
                  const SizedBox(width: 8),
                  Pressable(
                    scale: 0.95,
                    onTap: onClear,
                    child: Text(
                      'Clear',
                      style: VFont.geist(
                        13,
                        FontWeight.w600,
                        CatC.label,
                        height: 17 / 13,
                      ).copyWith(decoration: TextDecoration.underline, decorationColor: CatC.label),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          FiltersButton(count: filters, onTap: onFilters),
        ],
      ),
    );
  }
}

/// Category/Filters button (2208:274) with a tap handler: "Filters" on chip fill, or
/// "Filters · n" on the label colour with the inverse label.
class FiltersButton extends StatelessWidget {
  const FiltersButton({super.key, required this.count, this.onTap});
  final int count;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final on = count > 0;
    return Pressable(
      scale: 0.95,
      onTap: onTap ?? () {},
      child: AnimatedContainer(
        duration: VMotion.fast,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(color: on ? CatC.chipOn : CatC.chip, borderRadius: BorderRadius.circular(999)),
        child: Text(
          on ? 'Filters · $count' : 'Filters',
          style: VFont.geist(13, FontWeight.w600, on ? CatC.chipOnFg : CatC.label, height: 17 / 13),
        ),
      ),
    );
  }
}

// ───────────────────────────── Empty state ─────────────────────────────

/// "Nothing matches" (2684:1980): pt 56, 132 art, gap 8, title (PJS Bold 20), body (Manrope 14 / 1.4,
/// 280 wide), Clear filters button (pt 12, padding 14 / 20, Onest SemiBold 14). The art is
/// a transparent PNG for light and dark.
class ChipsEmptyState extends StatelessWidget {
  const ChipsEmptyState({super.key, required this.onClear, this.art = 'assets/vingo/chips/empty_art.png'});

  /// Violet by default (Search); category pages pass their category-gradient art.
  final String art;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(40, 56, 40, 0),
      child: Column(
        children: [
          Image.asset(art, width: 132, height: 132),
          const SizedBox(height: 8),
          Text('Nothing with all of these yet', style: VFont.pjs(20, FontWeight.w700, CatC.label)),
          const SizedBox(height: 8),
          SizedBox(
            width: 280,
            child: Text(
              'Try removing one, or ask us to tell you when one is listed.',
              textAlign: TextAlign.center,
              style: VFont.manrope(14, FontWeight.w500, CatC.meta),
            ),
          ),
          const SizedBox(height: 8 + 12),
          Pressable(
            onTap: onClear,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(color: CatC.chipOn, borderRadius: BorderRadius.circular(999)),
              child: Text('Clear filters', style: VFont.onest(14, FontWeight.w600, CatC.chipOnFg)),
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────────── Chips/First-time hint ─────────────────────────────

/// Chips/First-time hint (2683:299): 370 wide, padding 16, radius 20, gap 8; title PJS Bold 16,
/// body Manrope Medium 14 / 1.4, "Got it" (padding 10 / 18, Onest SemiBold 14) right-aligned after
/// 4; an 18 × 10 arrow 36 from the left points up at the first chip. Shown once.
class FirstTimeHint extends StatelessWidget {
  const FirstTimeHint({super.key, required this.onDismiss});
  final VoidCallback onDismiss;

  /// Shown on the first search after release (kept for the app session).
  static bool seen = false;

  @override
  Widget build(BuildContext context) {
    final dark = VTheme.dark;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: ChipC.hint,
            borderRadius: BorderRadius.circular(20),
            boxShadow: ChipC.hintShadow,
            border: dark ? Border.all(color: VEdge.photo) : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('New: filter by what comes with it', style: VFont.pjs(16, FontWeight.w700, ChipC.hintTitle)),
              const SizedBox(height: 8),
              Text(
                'Tap Bill, Box, Warranty, Sealed or Original to see only the items that have them.',
                style: VFont.manrope(14, FontWeight.w500, ChipC.hintBody),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Pressable(
                    onTap: onDismiss,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                      decoration: BoxDecoration(color: ChipC.hintButton, borderRadius: BorderRadius.circular(999)),
                      child: Text('Got it', style: VFont.onest(14, FontWeight.w600, ChipC.hintButtonFg)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          left: 36 + 18 * 0.067,
          top: -9,
          child: VSvg('assets/vingo/chips/hint_arrow.svg', width: 18 * 0.866, height: 7.5, color: ChipC.hint),
        ),
      ],
    );
  }
}

// ───────────────────────────── Chips/Filter sheet ─────────────────────────────

/// Opens the filter sheet; resolves with the new filter on "Show N results", null otherwise.
Future<ChipFilter?> showChipFilterSheet(
  BuildContext context, {
  required ChipFilter filter,
  required List<Fact> facts,
  required List<CatItem> items,
}) {
  chipTrack('filter_sheet_opened', {'facts': facts.map((f) => f.name).toList()});
  return Navigator.of(context).push<ChipFilter>(_FilterSheetRoute(ChipFilterSheet(filter: filter, facts: facts, items: items)));
}

class _FilterSheetRoute extends PopupRoute<ChipFilter> {
  _FilterSheetRoute(this.sheet);
  final Widget sheet;

  @override
  Color? get barrierColor => CatC.scrim;
  @override
  bool get barrierDismissible => true;
  @override
  String? get barrierLabel => 'Dismiss';
  @override
  Duration get transitionDuration => VMotion.slow;
  @override
  Duration get reverseTransitionDuration => VMotion.base;

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) =>
      Align(alignment: Alignment.bottomCenter, child: sheet);

  @override
  Widget buildTransitions(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) {
    final a = CurvedAnimation(parent: animation, curve: VMotion.out, reverseCurve: VMotion.inOut);
    return SlideTransition(
      position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(a),
      child: child,
    );
  }
}

/// Chips/Filter sheet (2685:9048): sheet/bg, 28 top radii, grabber, Filter / Sort tabs, then
/// "Comes with" (the page's quick chips, wrapped, no counts), Price (Min / Max fields) and
/// Condition; footer "Clear all" + "Show N results". Dark: Dark/Elevation 4, dividers sheet/divider.
class ChipFilterSheet extends StatefulWidget {
  const ChipFilterSheet({super.key, required this.filter, required this.facts, required this.items});
  final ChipFilter filter;
  final List<Fact> facts;
  final List<CatItem> items;

  @override
  State<ChipFilterSheet> createState() => _ChipFilterSheetState();
}

class _ChipFilterSheetState extends State<ChipFilterSheet> {
  late final ChipFilter _f = widget.filter.copy();
  int _tab = 0, _sort = 0;
  double _drag = 0;

  static const _mins = [null, 1000, 5000, 10000, 20000];
  static const _maxes = [null, 2000, 10000, 50000, 100000];
  static const _sorts = ['Newest', 'Price: low to high', 'Price: high to low'];

  static String _money(int? v) {
    if (v == null) return 'Any';
    final s = v.toString();
    final last3 = s.length > 3 ? s.substring(s.length - 3) : s;
    var rest = s.length > 3 ? s.substring(0, s.length - 3) : '';
    final parts = <String>[];
    while (rest.length > 2) {
      parts.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) parts.insert(0, rest);
    return '₹${[...parts, last3].join(',')}';
  }

  int? _next(List<int?> opts, int? v) => opts[(opts.indexOf(v) + 1) % opts.length];

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final n = _f.apply(widget.items).length;
    return GestureDetector(
      onVerticalDragUpdate: (d) => setState(() => _drag = (_drag + d.delta.dy).clamp(0, 600)),
      onVerticalDragEnd: (d) {
        if (_drag > 120 || d.velocity.pixelsPerSecond.dy > 700) {
          Navigator.of(context).pop();
        } else {
          setState(() => _drag = 0);
        }
      },
      child: AnimatedContainer(
        duration: _drag == 0 ? VMotion.fast : Duration.zero,
        curve: VMotion.out,
        transform: Matrix4.translationValues(0, _drag, 0),
        width: VFrame.width,
        decoration: BoxDecoration(
          color: CatC.sheet,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: VTheme.pick(null, VShadow.darkElevation4),
        ),
        child: CustomPaint(
          foregroundPainter: TopEdgePainter(
            color: VEdge.floating,
            radius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 6),
                child: Center(
                  child: Container(
                    width: 36,
                    height: 5,
                    decoration: BoxDecoration(color: CatC.grabber, borderRadius: BorderRadius.circular(3)),
                  ),
                ),
              ),
              // Tabs: 24 gap, 16 sides, bottom divider; selected = 2 px underline + Bold label.
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: CatC.divider)),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(children: [_tabLabel('Filter', 0), const SizedBox(width: 24), _tabLabel('Sort', 1)]),
                ),
              ),
              AnimatedSize(
                duration: VMotion.base,
                curve: VMotion.out,
                alignment: Alignment.topCenter,
                child: _tab == 0 ? _filterContent() : _sortContent(),
              ),
              // Footer: top divider, padding 12 16 30, gap 12.
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: CatC.divider)),
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16, 12, 16, bottom > 30 ? bottom : 30),
                  child: Row(
                    children: [
                      Pressable(
                        onTap: () => setState(_f.clear),
                        child: Container(
                          height: 52,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          alignment: Alignment.center,
                          child: Text('Clear all', style: VFont.onest(16, FontWeight.w600, CatC.label, height: 22 / 16)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Pressable(
                          onTap: () {
                            chipTrack('filters_applied', {
                              'filter_name': [
                                ..._f.facts.map((f) => f.name),
                                if (_f.min != null || _f.max != null) 'price',
                                ..._f.conditions,
                              ],
                            });
                            Navigator.of(context).pop(_f);
                          },
                          child: Container(
                            height: 52,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(color: CatC.chipOn, borderRadius: BorderRadius.circular(999)),
                            child: Text(
                              'Show $n result${n == 1 ? '' : 's'}',
                              style: VFont.onest(16, FontWeight.w600, CatC.chipOnFg, height: 22 / 16),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tabLabel(String label, int i) {
    final on = _tab == i;
    return Pressable(
      scale: 0.97,
      onTap: () => setState(() => _tab = i),
      child: AnimatedContainer(
        duration: VMotion.fast,
        padding: const EdgeInsets.only(top: 10, bottom: 12),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: on ? CatC.label : CatC.label.withValues(alpha: 0), width: 2)),
        ),
        child: Text(label, style: VFont.pjs(16, on ? FontWeight.w700 : FontWeight.w600, on ? CatC.label : CatC.meta, height: 22 / 16)),
      ),
    );
  }

  Widget _heading(String t) => Text(t, style: VFont.pjs(16, FontWeight.w700, CatC.label, height: 22 / 16));

  Widget _filterContent() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _heading('Comes with'),
          const SizedBox(height: 2),
          Text('The seller says it’s included', style: VFont.geist(13, FontWeight.w400, CatC.meta, height: 18 / 13)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final f in widget.facts)
                QuickChip(
                  fact: f,
                  selected: _f.facts.contains(f),
                  onTap: () => setState(() => _f.facts.contains(f) ? _f.facts.remove(f) : _f.facts.add(f)),
                ),
            ],
          ),
          const SizedBox(height: 24),
          _heading('Price'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _field('Min', _f.min, () => setState(() => _f.min = _next(_mins, _f.min)))),
              const SizedBox(width: 12),
              Expanded(child: _field('Max', _f.max, () => setState(() => _f.max = _next(_maxes, _f.max)))),
            ],
          ),
          const SizedBox(height: 24),
          _heading('Condition'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in ChipFilter.conditionOptions)
                CatChip(
                  label: c,
                  selected: _f.conditions.contains(c),
                  onTap: () => setState(() => _f.conditions.contains(c) ? _f.conditions.remove(c) : _f.conditions.add(c)),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sortContent() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (var i = 0; i < _sorts.length; i++) CatChip(label: _sorts[i], selected: _sort == i, onTap: () => setState(() => _sort = i)),
        ],
      ),
    );
  }

  /// Field · Min / Max: bg/secondary, radius 14, padding 10 / 16, gap 2; label Geist 12/16, value
  /// Geist Medium 15/20 ("Any" in the label colour). Tap steps through preset amounts.
  Widget _field(String label, int? v, VoidCallback onTap) {
    return Pressable(
      scale: 0.98,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: ChipC.field,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: ChipC.fieldStroke, strokeAlign: BorderSide.strokeAlignInside),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: VFont.geist(12, FontWeight.w400, CatC.meta, height: 16 / 12)),
            const SizedBox(height: 2),
            Text(_money(v), style: VFont.geist(15, FontWeight.w500, v == null ? CatC.meta : CatC.label, height: 20 / 15)),
          ],
        ),
      ),
    );
  }
}

/// Width of a rail card photo on the search grid (2684:801: 179 wide card, 148 photo).
const double kSearchPhoto = RailCard.photo;
