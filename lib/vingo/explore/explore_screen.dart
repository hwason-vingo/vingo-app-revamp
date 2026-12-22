import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';

import '../category/category_data.dart';
import '../category/category_style.dart';
import '../category/live_pets.dart' show SearchPage;
import '../category/results_page.dart';
import '../shell/bottom_nav.dart';
import '../theme.dart';
import '../widgets/primitives.dart';
import 'explore_data.dart';
import 'explore_poster.dart';
import 'explore_sub_tile.dart';

/// Explore tab — Figma "Dev handoff · Explore" (2308:206), mocks 2321:275 … 2321:1774.
///
/// The poster track is the single source of motion: its scroll position (in poster slots) drives
/// the header canvas colour (lerped continuously between neighbouring category themes while you
/// swipe), the selected tab (auto-scrolled into view) and the "Jump into" row (cross-fades and
/// slides to the new category's sub-tiles once the track passes half a slot). Tapping a tab pages
/// the track to that poster; for a jump of several slots the canvas tweens straight from the old
/// to the new theme instead of flashing through every colour in between.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key, this.initial});

  /// Category index (0 = Gaming … 9 = Gardening); null = the session default.
  final int? initial;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _cats = kExploreCategories;
  late int _sel = (widget.initial ?? exploreSessionIndex).clamp(0, _cats.length - 1);

  /// The track loops (Gardening is followed by Gaming, as in the 2321:1774 mock): it is a long run
  /// of virtual slots, slot n showing category n mod 10, starting in the middle.
  static const _loops = 200;
  late final ScrollController _track = ScrollController(
    initialScrollOffset: (_loops ~/ 2 * _cats.length + _sel) * XD.step,
  );
  final _tabs = ScrollController();

  /// Set while a tab tap is paging the track: (from index, to index, from offset, to offset).
  (int, int, double, double)? _jump;

  @override
  void initState() {
    super.initState();
    _track.addListener(_onTrack);
    WidgetsBinding.instance.addPostFrameCallback((_) => _revealTab(animate: false));
  }

  @override
  void dispose() {
    _track.dispose();
    _tabs.dispose();
    super.dispose();
  }

  double get _page => _track.hasClients ? _track.offset / XD.step : _sel.toDouble();

  void _onTrack() {
    final i = _page.round() % _cats.length;
    if (i != _sel && _jump == null) _select(i);
  }

  void _select(int i) {
    setState(() => _sel = i);
    exploreSessionIndex = i;
    _revealTab();
  }

  Future<void> _tapTab(int i) async {
    if (i == _sel || !_track.hasClients) return;
    final from = _sel;
    // Nearest slot showing category i, in whichever direction is shorter.
    var delta = (i - from) % _cats.length;
    if (delta > _cats.length ~/ 2) delta -= _cats.length;
    final to = (_page.round() + delta) * XD.step;
    _jump = (from, i, _track.offset, to);
    _select(i);
    final d = Duration(milliseconds: (360 + 40 * delta.abs()).clamp(360, 600));
    await _track.animateTo(to, duration: d, curve: VMotion.out);
    _jump = null;
    if (mounted) setState(() {});
  }

  /// Auto-scrolls the tab row so the selected tab sits at the 16 px inset (clamped to the ends).
  void _revealTab({bool animate = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_tabs.hasClients) return;
      var x = 0.0;
      for (var i = 0; i < _sel; i++) {
        x += _ExploreTab.widthFor(_cats[i].explore, false) + XD.tabGap;
      }
      final target = x.clamp(0.0, _tabs.position.maxScrollExtent);
      if (animate) {
        _tabs.animateTo(target, duration: VMotion.slow, curve: VMotion.out);
      } else {
        _tabs.jumpTo(target);
      }
    });
  }

  /// Header canvas colour for the current track position.
  Color _canvas() => _lerp((c) => c.theme);

  /// [pick] of the category colours, lerped between neighbours for the current track position
  /// (or tweened straight across a tab jump).
  Color _lerp(Color Function(CatColors) pick) {
    final j = _jump;
    if (j != null && _track.hasClients && j.$3 != j.$4) {
      final t = ((_track.offset - j.$3) / (j.$4 - j.$3)).clamp(0.0, 1.0);
      return Color.lerp(pick(_cats[j.$1].colors), pick(_cats[j.$2].colors), t)!;
    }
    final p = _page;
    final a = p.floor();
    return Color.lerp(pick(_cats[a % _cats.length].colors), pick(_cats[(a + 1) % _cats.length].colors), p - a)!;
  }

  /// Dark only: the peak glow layer between the theme fill and the fade.
  Widget _glow(Widget fade) {
    if (!VTheme.dark) return fade;
    final peak = _lerp((c) => c.peak);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [peak, peak.withValues(alpha: 0)],
          stops: const [0, 0.6],
        ),
      ),
      child: fade,
    );
  }

  void _openCategory(int i) => pushPage(context, CategoryResultsPage(category: _cats[i], sub: 0, nav: NavTab.explore));
  void _openSub(int i, int s) => pushPage(context, CategoryResultsPage(category: _cats[i], sub: s, nav: NavTab.explore));

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final dy = pad.top - VFrame.figmaStatusBar;
    final c = _cats[_sel];
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.depth == 0 && n is ScrollUpdateNotification && n.metrics.axis == Axis.vertical) {
          BottomNav.collapsed.value = (n.scrollDelta ?? 0) > 0 && n.metrics.pixels > 0;
        }
        return false;
      },
      child: ScrollConfiguration(
        // Mouse drags too, so the web preview swipes like the phone.
        behavior: ScrollConfiguration.of(context)
            .copyWith(dragDevices: PointerDeviceKind.values.toSet(), scrollbars: false),
        child: ColoredBox(
          color: VC.white,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
            child: Stack(
              children: [
                // Header canvas: theme fill + white fade 0 → 35 → 80 → 100 % (top → bottom).
                // Dark: the family peak glows down from the top (100 → 0 % at 60 %) under the
                // bg/primary fade.
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: XD.headerHeight + dy,
                  child: AnimatedBuilder(
                    animation: _track,
                    builder: (_, _) => DecoratedBox(
                      decoration: BoxDecoration(color: _canvas()),
                      child: _glow(
                        DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [VC.white.withAlpha(0x00), VC.white.withAlpha(0x59), VC.white.withAlpha(0xCC), VC.white],
                            stops: [0, 0.4, 0.7, 1],
                          ),
                        ),
                        ),
                      ),
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: XD.searchTop + dy),
                    const Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: _ExploreSearch()),
                    const SizedBox(height: XD.tabsTop - XD.searchTop - XD.searchHeight),
                    SizedBox(
                      height: XD.tabHeight,
                      child: ListView.separated(
                        controller: _tabs,
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: XD.trackInset),
                        physics: const BouncingScrollPhysics(),
                        itemCount: _cats.length,
                        separatorBuilder: (_, _) => const SizedBox(width: XD.tabGap),
                        itemBuilder: (_, i) =>
                            _ExploreTab(label: _cats[i].explore, selected: i == _sel, onTap: () => _tapTab(i)),
                      ),
                    ),
                    const SizedBox(height: XD.posterTop - XD.tabsTop - XD.tabHeight),
                    SizedBox(
                      height: XD.posterH,
                      child: ListView.separated(
                        controller: _track,
                        scrollDirection: Axis.horizontal,
                        physics: const _SlotPhysics(XD.step, parent: ClampingScrollPhysics()),
                        padding: const EdgeInsets.only(left: XD.trackInset),
                        itemCount: _cats.length * _loops,
                        separatorBuilder: (_, _) => const SizedBox(width: XD.trackGap),
                        // A poster leaving the first slot fades out as it slides past the inset,
                        // so the track always starts clean at 16 px (as in the mocks).
                        itemBuilder: (_, i) => AnimatedBuilder(
                          animation: _track,
                          builder: (_, child) => Opacity(opacity: (1 + (i - _page)).clamp(0.0, 1.0), child: child),
                          child: ExplorePosterCard(
                            category: _cats[i % _cats.length],
                            onOpen: () => i % _cats.length == _sel ? _openCategory(_sel) : _tapTab(i % _cats.length),
                            onSub: (s) => _openSub(i % _cats.length, s),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: XD.sectionGap),
                    _JumpInto(key: ValueKey(_sel), category: c, onSub: (s) => _openSub(_sel, s)),
                    const SizedBox(height: BottomNav.clearance + 4),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Home/Search bar on Explore: effects removed, bg/primary fill, "Search Vingo".
/// Dark (2715:3467): header/search/bg, veil white-10 stroke, Dark/Elevation 2 + top hairline.
class _ExploreSearch extends StatelessWidget {
  const _ExploreSearch();

  @override
  Widget build(BuildContext context) {
    final dark = VTheme.dark;
    final bar = Container(
      height: XD.searchHeight,
      decoration: BoxDecoration(
        color: CatC.field,
        borderRadius: BorderRadius.circular(999),
        boxShadow: dark ? VShadow.darkElevation2 : null,
      ),
      foregroundDecoration: dark
          ? BoxDecoration(border: Border.all(color: VEdge.photo), borderRadius: BorderRadius.circular(999))
          : null,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          VSvg('assets/vingo/header/search.svg', size: 20, color: VTheme.pick(null, VC.ink)),
          const SizedBox(width: 8),
          Text('Search Vingo', style: VFont.pjs(14, FontWeight.w600, VC.ink)),
        ],
      ),
    );
    return Pressable(
      scale: 0.985,
      // Quick chips · 04 Explore: the search bar opens the same screens as 02 Search.
      onTap: () => pushPage(context, const SearchPage()),
      child: dark
          ? CustomPaint(foregroundPainter: TopEdgePainter(color: VEdge.search, radius: BorderRadius.circular(999)), child: bar)
          : bar,
    );
  }
}

/// Explore/Tab (2309:218): selected = white 100 % + Geist SemiBold; default = white 50 % + Medium.
/// Dark (2713:8640): Home/header/pill — white 20 % + white 32 % stroke selected, white 10 % default.
class _ExploreTab extends StatelessWidget {
  const _ExploreTab({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  static TextStyle _style(bool selected) =>
      VFont.geist(12, selected ? FontWeight.w600 : FontWeight.w500, VC.ink, height: 16 / 12);

  static double widthFor(String label, bool selected) {
    final tp = TextPainter(
      text: TextSpan(text: label, style: _style(selected)),
      textDirection: TextDirection.ltr,
    )..layout();
    return tp.width + XD.tabPadX * 2;
  }

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: VMotion.theme,
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: XD.tabPadX, vertical: 6),
        decoration: BoxDecoration(
          color: XC.tabFill(selected),
          borderRadius: BorderRadius.circular(999),
        ),
        // Inside stroke over the fill, so the tab keeps its 28 px height.
        foregroundDecoration: VTheme.dark
            ? BoxDecoration(
                border: Border.all(color: XC.tabStroke.withValues(alpha: selected ? XC.tabStroke.a : 0)),
                borderRadius: BorderRadius.circular(999),
              )
            : null,
        child: Text(label, maxLines: 1, softWrap: false, style: _style(selected)),
      ),
    );
  }
}

/// "Jump into `<category>`" + its sub-tile row. Keyed by category: on change it fades in and slides
/// from the right, tiles staggered so the row "deals" into place.
class _JumpInto extends StatefulWidget {
  const _JumpInto({super.key, required this.category, required this.onSub});
  final CategoryDef category;
  final ValueChanged<int> onSub;

  @override
  State<_JumpInto> createState() => _JumpIntoState();
}

class _JumpIntoState extends State<_JumpInto> with SingleTickerProviderStateMixin {
  late final AnimationController _in = AnimationController(vsync: this, duration: const Duration(milliseconds: 520))
    ..forward();

  @override
  void dispose() {
    _in.dispose();
    super.dispose();
  }

  Widget _stagger(int i, Widget child) {
    final start = (i * 0.06).clamp(0.0, 0.4);
    final a = CurvedAnimation(
      parent: _in,
      curve: Interval(start, start + 0.6, curve: VMotion.out),
    );
    return AnimatedBuilder(
      animation: a,
      builder: (_, c) => Opacity(
        opacity: a.value,
        child: Transform.translate(offset: Offset(28 * (1 - a.value), 0), child: c),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.category;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _stagger(0, Text('Jump into ${c.explore}', style: VFont.pjs(20, FontWeight.w700, VC.ink))),
        ),
        const SizedBox(height: XD.titleGap),
        SizedBox(
          height: 122,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            clipBehavior: Clip.none,
            itemCount: c.subs.length,
            separatorBuilder: (_, _) => const SizedBox(width: XD.tileGap),
            itemBuilder: (_, i) =>
                _stagger(i + 1, ExploreSubTile(sub: c.subs[i], colors: c.colors, onTap: () => widget.onSub(i))),
          ),
        ),
      ],
    );
  }
}

/// Snaps a horizontal track to whole slots of [step] (poster + gap), like a pager whose page is
/// narrower than the viewport so the next poster peeks.
class _SlotPhysics extends ScrollPhysics {
  const _SlotPhysics(this.step, {super.parent});
  final double step;

  @override
  _SlotPhysics applyTo(ScrollPhysics? ancestor) => _SlotPhysics(step, parent: buildParent(ancestor));

  @override
  SpringDescription get spring => const SpringDescription(mass: 1, stiffness: 260, damping: 30);

  @override
  Simulation? createBallisticSimulation(ScrollMetrics position, double velocity) {
    if ((velocity <= 0 && position.pixels <= position.minScrollExtent) ||
        (velocity >= 0 && position.pixels >= position.maxScrollExtent)) {
      return super.createBallisticSimulation(position, velocity);
    }
    final tol = toleranceFor(position);
    var page = position.pixels / step;
    if (velocity < -tol.velocity) {
      page = page.floorToDouble();
    } else if (velocity > tol.velocity) {
      page = page.ceilToDouble();
    } else {
      page = page.roundToDouble();
    }
    final target = (page * step).clamp(position.minScrollExtent, position.maxScrollExtent);
    if ((target - position.pixels).abs() < tol.distance) return null;
    return ScrollSpringSimulation(spring, position.pixels, target, velocity, tolerance: tol);
  }

  @override
  bool get allowImplicitScrolling => false;
}
