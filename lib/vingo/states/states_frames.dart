/// Shared screen scaffolds for the failure / loading demo pages: the full-page message layout, the
/// Home header frame, the Category results header frame and the Explore header frame. Each keeps the
/// real header, tabs and bottom nav working; only the part that failed (or is loading) is replaced.
///
/// Figma frames are 402 × 874. Screens with the iOS "Status Bar" (62) are offset by
/// `padding.top − 62`; screens with "Home/Status bar" (47) by `padding.top − 47`, like the app.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../category/category_data.dart';
import '../category/filter_card.dart' show kCatLabel, kCatMeta;
import '../category/results_page.dart' show CatChip, CatFiltersButton;
import '../category/sub_tile.dart';
import '../explore/explore_data.dart';
import '../shell/bottom_nav.dart';
import '../shell/header.dart';
import '../theme.dart';
import '../widgets/primitives.dart';
import 'states_tokens.dart';
import 'states_widgets.dart';

// Category text colours (light values from the Categories page; the dark page uses ink / text2).
Color get _label => VTheme.pick(kCatLabel, VC.ink);
Color get _meta => VTheme.pick(kCatMeta, VC.text2);

/// Offset of a frame drawn under the iOS Status Bar (62).
double stDy62(BuildContext context) => MediaQuery.paddingOf(context).top - 62;

/// Offset of a frame drawn under Home/Status bar (47).
double stDy47(BuildContext context) => MediaQuery.paddingOf(context).top - VFrame.figmaStatusBar;

/// The bottom nav as the app draws it (pill 20 above the safe area). Any tab leaves the demo.
Widget stNav(BuildContext context, NavTab active) {
  final pad = MediaQuery.paddingOf(context);
  return Positioned(
    left: 0,
    right: 0,
    bottom: 0,
    child: BottomNav(
      active: active,
      onChange: (_) => Navigator.of(context).popUntil((r) => r.isFirst),
      bottomInset: (pad.bottom - BottomNav.bottomGap).clamp(0, 100),
    ),
  );
}

/// Bottom offset of a Notice: 8 above the nav pill, or 16 above the home indicator without a nav.
double stNoticeBottom(BuildContext context, {bool nav = true}) {
  final b = MediaQuery.paddingOf(context).bottom;
  if (!nav) return b + StSize.noticeAboveIndicator;
  return math.max(b - BottomNav.bottomGap, 0) + BottomNav.bottomGap + BottomNav.pillHeight + StSize.noticeAboveNav;
}

/// Sets the nav's Events tint (yellow selected chip) while a Drops frame is shown.
mixin StEventsMode<T extends StatefulWidget> on State<T> {
  late final bool _was;

  bool get eventsMode;

  @override
  void initState() {
    super.initState();
    _was = BottomNav.eventsMode.value;
    WidgetsBinding.instance.addPostFrameCallback((_) => BottomNav.eventsMode.value = eventsMode);
  }

  @override
  void dispose() {
    final was = _was;
    WidgetsBinding.instance.addPostFrameCallback((_) => BottomNav.eventsMode.value = was);
    super.dispose();
  }
}

// ── Full-page message ────────────────────────────────────────────────────
/// Page background → Message (top y 236) → Page actions (top y 744, held above the home indicator);
/// an Events/Back button at (16, 54) on stack screens; optionally a title and a nav.
class StMessageFrame extends StatelessWidget {
  const StMessageFrame({
    super.key,
    this.wash = StWash.purple,
    required this.message,
    this.actions,
    this.back = false,
    this.messageTop = StSize.messageTop,
    this.nav,
    this.extra = const [],
  });
  final StWash wash;
  final Widget message;
  final Widget? actions;
  final bool back;
  final double messageTop;
  final NavTab? nav;
  final List<Widget> extra;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final dy = stDy62(context);
    return StPageBackground(
      wash: wash,
      child: Positioned.fill(
        child: Stack(
          children: [
            Positioned(left: 0, right: 0, top: messageTop + dy, child: Center(child: message)),
            if (actions != null)
              // Actions top = 744 in the frame, i.e. 96 above the 34 pt home indicator.
              Positioned(left: 0, right: 0, top: mq.size.height - mq.padding.bottom - 96, child: actions!),
            if (back) Positioned(left: 16, top: 54 + dy, child: const StBackButton()),
            ...extra,
            if (nav != null) stNav(context, nav!),
          ],
        ),
      ),
    );
  }
}

// ── Home header frame ────────────────────────────────────────────────────
/// The real Home/Header (hub + category tabs keep working) with a state body below it, placed at
/// its Figma y: the body for Top Deals starts under the tab bar (y 345 For You, 337 categories),
/// for Events / Drops under the 277 header.
class StHomeFrame extends StatefulWidget {
  const StHomeFrame({super.key, this.hub = HomeHub.topDeals, this.category = 0, required this.body});
  final HomeHub hub;
  final int category;

  /// Body for the current hub/category and its top y in the Figma frame.
  final (double, Widget) Function(HomeHub hub, int category) body;

  @override
  State<StHomeFrame> createState() => _StHomeFrameState();
}

class _StHomeFrameState extends State<StHomeFrame> with StEventsMode {
  late HomeHub _hub = widget.hub;
  late int _category = widget.category;

  @override
  bool get eventsMode => _hub == HomeHub.events;

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final (top, body) = widget.body(_hub, _category);
    final headerH = _hub == HomeHub.topDeals ? 394.0 : 277.0; // Figma Home/Header heights
    return ColoredBox(
      color: VC.white,
      child: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  HomeHeader(
                    topInset: pad.top,
                    hub: _hub,
                    category: _category,
                    onHub: (h) {
                      setState(() => _hub = h);
                      BottomNav.eventsMode.value = h == HomeHub.events;
                    },
                    onCategory: (c) => setState(() => _category = c),
                  ),
                  Transform.translate(offset: Offset(0, top - headerH), child: body),
                  SizedBox(height: BottomNav.clearance + pad.bottom),
                ],
              ),
            ),
          ),
          stNav(context, NavTab.home),
        ],
      ),
    );
  }
}

// ── Category results frame ───────────────────────────────────────────────
/// Category/Results header (2209:680) + chip track, as on the results page, with a state body 16
/// below the chips (Figma y 297). Sub-category tiles and chips keep working.
class StResultsFrame extends StatefulWidget {
  const StResultsFrame({super.key, required this.body, this.category = 'Gaming', this.sub = 'Consoles'});
  final String category, sub;
  final Widget Function(CategoryDef c, CatSub s) body;

  @override
  State<StResultsFrame> createState() => _StResultsFrameState();
}

class _StResultsFrameState extends State<StResultsFrame> {
  late final CategoryDef _c = kCategoryDefs.firstWhere((c) => c.name == widget.category);
  late int _sub = math.max(0, _c.subs.indexWhere((s) => s.label == widget.sub));
  late final Set<String> _quick = {if (widget.category == 'Gaming' && widget.sub == 'Consoles') 'PlayStation'};
  late final _row = ScrollController(initialScrollOffset: _offsetFor(_sub));

  double _x(int i) {
    var x = 16.0;
    for (var j = 0; j < i; j++) {
      x += SubTile.widthFor(_c.subs[j]) + 8;
    }
    return x;
  }

  double _offsetFor(int i) {
    const view = VFrame.width;
    final max = (_x(_c.subs.length) - 8 + 16 - view).clamp(0.0, double.infinity);
    return (_x(i) + SubTile.widthFor(_c.subs[i]) / 2 - view / 2).clamp(0.0, max);
  }

  @override
  void dispose() {
    _row.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final s = _c.subs[_sub];
    return ColoredBox(
      color: VC.white,
      child: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [_c.colors.tint, VC.white],
                      ),
                    ),
                    child: Padding(
                      padding: EdgeInsets.only(top: pad.top + 14, bottom: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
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
                                    decoration: BoxDecoration(color: VC.white, shape: BoxShape.circle),
                                    child: RotatedBox(
                                      quarterTurns: 2,
                                      child: VSvg('assets/vingo/category/ic_arrow_18.svg', size: 18, color: VTheme.pick(null, VC.ink)),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(_c.title, style: VFont.geist(13, FontWeight.w500, _meta, height: 17 / 13)),
                                      const SizedBox(height: 2),
                                      Text(
                                        s.label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: VFont.pjs(24, FontWeight.w600, _label, height: 30 / 24),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            height: 64 + 6 + 32,
                            child: ListView.separated(
                              controller: _row,
                              scrollDirection: Axis.horizontal,
                              physics: const BouncingScrollPhysics(),
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: _c.subs.length,
                              separatorBuilder: (_, _) => const SizedBox(width: 8),
                              itemBuilder: (_, i) => Align(
                                alignment: Alignment.topCenter,
                                child: SubTile(
                                  sub: _c.subs[i],
                                  tint: _c.colors.tint,
                                  selected: i == _sub,
                                  onTap: () => setState(() {
                                    _sub = i;
                                    _quick.clear();
                                  }),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 34,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        const CatChip(label: 'Newest', selected: true, sort: true),
                        for (final q in quickChips(_c, s)) ...[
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
                  const SizedBox(height: 16),
                  widget.body(_c, s),
                  SizedBox(height: 104 + pad.bottom),
                ],
              ),
            ),
          ),
          stNav(context, NavTab.home),
        ],
      ),
    );
  }
}

/// Category/Results meta: "Showing … near you" + the Filters button (h41 with its 12 bottom gap).
class StResultsMeta extends StatelessWidget {
  const StResultsMeta({super.key, required this.sub, this.filters = 1});
  final CatSub sub;
  final int filters;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
    child: Row(
      children: [
        Expanded(
          child: Text(
            'Showing ${sub.label.toLowerCase()} near you',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: VFont.geist(14, FontWeight.w400, _meta, height: 18 / 14),
          ),
        ),
        const SizedBox(width: 12),
        CatFiltersButton(count: filters),
      ],
    ),
  );
}

// ── Explore header frame ─────────────────────────────────────────────────
/// Explore header (2308:206): category canvas + white fade (0 / 35 / 80 / 100 % at 0 / 40 / 70 /
/// 100), Home/Search bar "Search Vingo" at y 56 and the tab track at y 128; a state body at y 176.
/// Tabs keep working (the canvas follows the selected category).
class StExploreFrame extends StatefulWidget {
  const StExploreFrame({super.key, this.initial = 0, required this.body});
  final int initial;

  /// Body and its top y in the Figma frame.
  final (double, Widget) Function(int category) body;

  @override
  State<StExploreFrame> createState() => _StExploreFrameState();
}

class _StExploreFrameState extends State<StExploreFrame> {
  late int _sel = widget.initial;
  final _tabs = ScrollController();

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  TextStyle _tabStyle(bool on) => VFont.geist(12, on ? FontWeight.w600 : FontWeight.w500, VC.ink, height: 16 / 12);

  @override
  Widget build(BuildContext context) {
    final dy = stDy47(context);
    final cats = kExploreCategories;
    final (top, body) = widget.body(_sel);
    return ColoredBox(
      color: VC.white,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: XD.headerHeight + dy,
            child: TweenAnimationBuilder<Color?>(
              tween: ColorTween(end: cats[_sel].colors.theme),
              duration: VMotion.theme,
              curve: Curves.easeOut,
              builder: (_, c, _) => DecoratedBox(
                decoration: BoxDecoration(color: c),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: stFade(VC.white, const [0, 0.35, 0.80, 1], const [0, 0.4, 0.7, 1]),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            top: XD.searchTop + dy,
            height: XD.searchHeight,
            child: Pressable(
              scale: 0.985,
              onTap: () {},
              child: Container(
                decoration: BoxDecoration(color: VC.white, borderRadius: BorderRadius.circular(999)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const VSvg('assets/vingo/header/search.svg', size: 20),
                    const SizedBox(width: 8),
                    Text('Search Vingo', style: VFont.pjs(14, FontWeight.w600, VC.ink)),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: XD.tabsTop + dy,
            height: XD.tabHeight,
            child: ListView.separated(
              controller: _tabs,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: XD.trackInset),
              physics: const BouncingScrollPhysics(),
              itemCount: cats.length,
              separatorBuilder: (_, _) => const SizedBox(width: XD.tabGap),
              itemBuilder: (_, i) => Pressable(
                onTap: () => setState(() => _sel = i),
                child: AnimatedContainer(
                  duration: VMotion.theme,
                  curve: Curves.easeOut,
                  padding: const EdgeInsets.symmetric(horizontal: XD.tabPadX, vertical: 6),
                  decoration: BoxDecoration(
                    color: VC.white.withValues(alpha: i == _sel ? 1 : 0.5),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(cats[i].explore, maxLines: 1, softWrap: false, style: _tabStyle(i == _sel)),
                ),
              ),
            ),
          ),
          Positioned(left: 0, right: 0, top: top + dy, child: body),
          stNav(context, NavTab.explore),
        ],
      ),
    );
  }
}

/// Search field (Search · No results, 2685:8427): 370 × 52 pill, 16 padding, gap 12, 20 px
/// arrow-left → query (PJS Medium 15) → 18 px close; Home/Search bar shadow.
class StSearchField extends StatelessWidget {
  const StSearchField({super.key, required this.query});
  final String query;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(color: StC.searchBg, borderRadius: BorderRadius.circular(999), boxShadow: StShadow.search),
      child: Row(
        children: [
          Pressable(
            scale: 0.9,
            onTap: () => Navigator.of(context).maybePop(),
            child: VSvg(StAsset.arrowLeft20, size: 20, color: StC.searchText),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(query, maxLines: 1, style: VFont.pjs(15, FontWeight.w500, StC.searchText))),
          const SizedBox(width: 12),
          Pressable(scale: 0.9, onTap: () {}, child: VSvg(StAsset.close18, size: 18, color: VC.text3)),
        ],
      ),
    );
  }
}
