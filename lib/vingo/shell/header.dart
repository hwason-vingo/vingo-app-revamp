import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../category/category_data.dart';
import '../category/live_pets.dart' show SearchPage;
import '../widgets/cue.dart';
import '../widgets/edge.dart';
import '../widgets/primitives.dart';
import 'shell_style.dart';

/// The three promo hubs under search. Top Deals = the regular home feed; Events (renamed from
/// "Deals") and Make a wish switch the page into the expanded "event tabs" header. Make a wish
/// (Figma Wish page, "Wish · Reeded glass" 2481:1182) also drops the search bar, lifts the tab row
/// to y118 and clears the canvas so the Orb page (lib/vingo/wish) shows through.
enum HomeHub { topDeals, events, wish }

/// Home/Category tab bar (Figma "Dev handoff · Categories" read-me): For You, the 17 categories,
/// More Finds. "For You" keeps the home feed; every other tab shows the category body.
final kCategories = ['For You', for (final c in kCategoryDefs) c.name, 'More Finds'];

/// Header canvas colour per tab: `header/theme/for-you` and `Category/theme/<category>`.
/// More Finds: `Category/theme/more-finds` #E2E2E8 (pearl grey, More Finds · spec 2488:212).
/// A getter, so it reads the light or dark palette each time ([VTheme]).
Map<String, Color> get kCategoryTheme => {
  'For You': VTheme.pick(const Color(0xFFCDBBF7), const Color(0xFF6143A3)), // theme/for-you: light purple
  for (final c in kCategoryDefs) c.name: c.colors.theme,
  'More Finds': kMoreFindsColors.theme,
};

/// "Search for `<term>`" per category (Figma category mocks); For You keeps rolling. More Finds
/// reads "Search in More Finds" (2486:19639).
final _searchTerm = <String, String>{for (final c in kCategoryDefs) c.name: c.search, 'More Finds': _inMoreFinds};
const _inMoreFinds = 'in More Finds';

final _tabCue = <String, CueKind>{
  'For You': CueKind.hop,
  for (final c in kCategoryDefs) c.name: c.cue,
  'More Finds': CueKind.pop,
};

final _tabIcon = <String, String>{
  'For You': 'for_you',
  for (final c in kCategoryDefs) c.name: c.icon,
  'More Finds': 'more_finds',
};

/// Tab widths from Figma: max(72, label + 14).
const _tabW = [72.0, 80.0, 84.0, 72.0, 72.0, 90.0, 72.0, 72.0, 72.0, 72.0, 79.0, 72.0, 106.0, 72.0, 72.0, 72.0, 72.0, 72.0, 72.0];
const _hubs = [
  (label: 'Top Deals', asset: 'assets/vingo/header/promo_top_deals.png', cue: CueKind.wobble),
  (label: 'Drops', asset: 'assets/vingo/header/promo_events.png', cue: CueKind.flash),
  (label: 'Make a wish', asset: 'assets/vingo/header/promo_make_a_wish.png', cue: CueKind.bounce),
];

/// Figma geometry (y measured in the 402-wide frame with a 47 px status bar).
abstract final class _G {
  static const homeHeight = 394.0, homeCanvas = 371.0; // Home/Header
  static const eventsHeight = 277.0; // Home/Header · Events selected
  static const topBar = 47.0, search = 115.0, promoRow = 173.0, tabBar = 245.0;
  static const pillTop = promoRow + 16, pillH = 42.0, pillIcon = 28.0;
  static const colLeft = 16.0, colW = 123.333;
  static const tabRowTop = 187.0, tabIcon = 40.0, tabIconSel = 50.0, underlineTop = tabRowTop + 82;
  static const tileH = 59.0, tileGap = 6.0, tilePadX = 10.0;
}

/// Home/Header (Figma 928:1162) and Home/Header · Events selected (1293:13157) as one widget.
///
/// Motion:
/// * hub switch (Top Deals ⇄ Events/Coming soon) — the pills shed their backgrounds while each
///   icon grows (28 → 40/50) and its label drops beneath it; the category row fades and lifts
///   away; the canvas cross-fades from the category colour to the yellow events gradient and the
///   header shortens 394 → 277. Reversible, driven by one controller ([VMotion.morph]).
/// * hub select inside the events tabs — underline and the 50 px "selected" icon glide (spring).
/// * category select — canvas colour cross-fades (250 ms), the white tile glides with a slight
///   stretch, the tab bar auto-scrolls, and the picked glyph plays its micro-cue.
/// * search placeholder rolls through trending terms every 2.8 s.
class HomeHeader extends StatefulWidget {
  /// Signed-in state of the top bar: false = "Sign in" pill, true = bell + wishlist buttons.
  /// Web deep link: `?signedin=1`.
  static final signedIn = ValueNotifier<bool>(false);

  const HomeHeader({
    super.key,
    required this.topInset,
    required this.hub,
    required this.category,
    required this.onHub,
    required this.onCategory,
  });

  /// Height of the status-bar area (47 in Figma; the real safe-area top on device).
  final double topInset;
  final HomeHub hub;
  final int category;
  final ValueChanged<HomeHub> onHub;
  final ValueChanged<int> onCategory;

  /// Header height for a given morph progress (0 = home, 1 = events) and wish progress [w].
  static double heightFor(double t, double topInset) =>
      lerpDouble(_G.homeHeight, _G.eventsHeight, t)! + (topInset - VFrame.figmaStatusBar);

  /// Feed scroll offset at which the category tab bar reaches the status bar and pins there.
  static const double categoryPinAt = _G.tabBar - _G.topBar;

  /// Height of the category tab bar (14 + 59 tile + 16).
  static const double categoryBarHeight = 89;

  /// The category tab bar on its own, for the copy pinned under the status bar while the feed
  /// scrolls ([HomeFeed]). It shares its horizontal scroll with the bar in the header.
  static Widget categoryBar({required int selected, required ValueChanged<int> onSelect}) =>
      _CategoryBar(selected: selected, onSelect: onSelect, pinned: true);

  @override
  State<HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends State<HomeHeader> with TickerProviderStateMixin {
  late final AnimationController _morph = AnimationController(
    vsync: this,
    duration: VMotion.morph,
    value: widget.hub == HomeHub.topDeals ? 0 : 1,
  );
  late final AnimationController _wish = AnimationController(
    vsync: this,
    duration: VMotion.morph,
    value: widget.hub == HomeHub.wish ? 1 : 0,
  );
  late final SpringValue _sel = SpringValue(
    this,
    widget.hub.index.toDouble(),
    spring: const SpringDescription(mass: 1, stiffness: 300, damping: 26),
  );

  @override
  void didUpdateWidget(HomeHeader old) {
    super.didUpdateWidget(old);
    if (old.hub != widget.hub) {
      _sel.to(widget.hub.index.toDouble());
      final expanded = widget.hub != HomeHub.topDeals;
      if (widget.hub == HomeHub.wish) {
        _wish.animateTo(1, curve: VMotion.inOut);
      } else {
        _wish.animateBack(0, curve: VMotion.inOut);
      }
      if (expanded) {
        _morph.animateTo(1, curve: VMotion.inOut);
      } else {
        _morph.animateBack(0, curve: VMotion.inOut);
      }
    }
  }

  @override
  void dispose() {
    _morph.dispose();
    _wish.dispose();
    _sel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dy = widget.topInset - VFrame.figmaStatusBar;
    return AnimatedBuilder(
      animation: Listenable.merge([_morph, _wish, _sel.controller]),
      builder: (context, _) {
        final t = _morph.value, w = _wish.value;
        // Make a wish keeps the full header (search bar stays); only the canvas colour clears.
        final height = HomeHeader.heightFor(t, widget.topInset);
        return SizedBox(
          height: height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // ── Canvas (category colour → yellow events gradient) ──
              Positioned(
                left: 0,
                right: 0,
                top: -800, // runs up into the overscroll area
                height: 800 + lerpDouble(_G.homeCanvas, _G.eventsHeight, t)! + dy,
                // Make a wish: the canvas clears so the Orb page behind shows through.
                child: Opacity(
                  opacity: 1 - w,
                  child: _Canvas(color: kCategoryTheme[kCategories[widget.category]]!, events: t, topRun: 800),
                ),
              ),
              // ── Top bar · y47 ──
              Positioned(left: 0, right: 0, top: _G.topBar + dy, height: 52, child: const _TopBar()),
              // ── Search · y115 ──
              Positioned(
                left: 16,
                right: 16,
                top: _G.search + dy,
                height: 58,
                child: _SearchBar(term: _searchTerm[kCategories[widget.category]]),
              ),
              // ── Category tab bar · y245 — fades and lifts away as the hub row expands ──
              Positioned(
                left: 0,
                right: 0,
                top: _G.tabBar + dy,
                height: 89,
                child: IgnorePointer(
                  ignoring: t > 0.01,
                  child: Opacity(
                    opacity: (1 - t * 1.8).clamp(0.0, 1.0),
                    child: Transform.translate(
                      offset: Offset(0, -14 * Curves.easeIn.transform(t)),
                      child: _CategoryBar(selected: widget.category, onSelect: widget.onCategory),
                    ),
                  ),
                ),
              ),
              // ── Promo pills ⇄ event tabs ──
              ..._hubItems(t, dy),
            ],
          ),
        );
      },
    );
  }

  // Pill-mode widths come from the label text (8 + icon 28 + gap 6 + text + 16).
  static final _pillWidths = <String, double>{};
  double _pillWidth(String label, bool bold) {
    final key = '$label$bold';
    return _pillWidths[key] ??= () {
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: VFont.pjs(14, bold ? FontWeight.w600 : FontWeight.w400, VC.ink, height: 20 / 14),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      return 8 + _G.pillIcon + 6 + tp.width + 16 + (bold ? 2 : 0); // selected pill has a 1px white border
    }();
  }

  List<Widget> _hubItems(double t, double dy) {
    final sel = _sel.value;
    final te = VMotion.out.transform(t); // eased for positions
    var pillX = _G.colLeft;
    final out = <Widget>[];
    for (var i = 0; i < _hubs.length; i++) {
      final h = _hubs[i];
      final s = (1 - (sel - i).abs()).clamp(0.0, 1.0); // selectedness 0..1
      final bold = s > 0.5;
      final pw = _pillWidth(h.label, bold);
      // Pill geometry (home)
      final pillRect = Rect.fromLTWH(pillX, _G.pillTop + dy, pw, _G.pillH);
      pillX += pw + 10;
      // Column geometry (events)
      final colRect = Rect.fromLTWH(_G.colLeft + i * _G.colW, _G.tabRowTop + dy, _G.colW, 90);
      final box = Rect.lerp(pillRect, colRect, te)!;

      // Icon: 28 at pill-left → 40 (50 when selected) centred in the column
      final tabIcon = lerpDouble(_G.tabIcon, _G.tabIconSel, s)!;
      final tabIconTop = lerpDouble(7, 0, s)!;
      final iconSize = lerpDouble(_G.pillIcon, tabIcon, te)!;
      final iconLeftPill = 8.0, iconTopPill = 7.0;
      final iconLeftTab = (box.width - tabIcon) / 2;
      final iconLeft = lerpDouble(iconLeftPill, iconLeftTab, te)!;
      final iconTop = lerpDouble(iconTopPill, tabIconTop, te)!;

      // Label: right of the icon → centred under it
      final labelStyle = VFont.pjs(
        14,
        bold ? FontWeight.w600 : FontWeight.w400,
        Color.lerp(VC.ink, Color.lerp(VC.text2, VC.ink, s)!, t)!,
        height: 20 / 14,
      );
      final tp = TextPainter(
        text: TextSpan(text: h.label, style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      final labelLeft = lerpDouble(42 + (bold ? 1 : 0), (box.width - tp.width) / 2, te)!;
      final labelTop = lerpDouble(11, 56, te)!;

      // Pill background: selected = white + shadow, default = white @55%; fades out as the row expands.
      // Dark: glass on the canvas — white @10 % / @20 % with a white @32 % border, no shadow.
      final bgOpacity = (1 - t * 1.6).clamp(0.0, 1.0);
      final bgColor = Color.lerp(ShellC.pillDefaultBg, ShellC.pillSelectedBg, s)!;

      out.add(
        Positioned.fromRect(
          rect: box,
          child: Pressable(
            scale: 0.95,
            onTap: () => widget.onHub(HomeHub.values[i]),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                if (bgOpacity > 0)
                  Positioned.fill(
                    child: Opacity(
                      opacity: bgOpacity,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: bgColor,
                          borderRadius: BorderRadius.circular(999),
                          border: s > 0.5 ? Border.all(color: ShellC.pillSelectedBorder) : null,
                          boxShadow: s > 0.01 && !VTheme.dark ? VShadow.pillSelected.map((b) => b.scale(s)).toList() : null,
                        ),
                      ),
                    ),
                  ),
                // yellow glow behind the selected Events icon
                if (t > 0 && s > 0 && i == HomeHub.events.index)
                  Positioned(
                    left: iconLeft + iconSize / 2 - 34,
                    top: iconTop + iconSize / 2 - 34,
                    width: 68,
                    height: 68,
                    child: IgnorePointer(
                      child: Opacity(
                        opacity: (t * s).clamp(0.0, 1.0),
                        child: const DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(colors: [Color(0x66FFDA2A), Color(0x00FFDA2A)]),
                          ),
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  left: iconLeft,
                  top: iconTop,
                  width: iconSize,
                  height: iconSize,
                  child: Cue(
                    kind: h.cue,
                    active: s > 0.99,
                    child: Image.asset(h.asset, fit: BoxFit.contain, filterQuality: FilterQuality.medium),
                  ),
                ),
                Positioned(
                  left: labelLeft,
                  top: labelTop,
                  child: Text(h.label, style: labelStyle, maxLines: 1, softWrap: false),
                ),
              ],
            ),
          ),
        ),
      );
    }
    // Underline under the selected event tab (54 × 2.5, r2), glides with the selection spring
    if (t > 0) {
      final ux = _G.colLeft + sel * _G.colW + (_G.colW - 54) / 2;
      out.add(
        Positioned(
          left: ux,
          top: _G.underlineTop + dy,
          width: 54,
          height: 2.5,
          child: IgnorePointer(
            child: Opacity(
              opacity: Curves.easeIn.transform(((t - 0.35) / 0.65).clamp(0.0, 1.0)),
              child: Transform.scale(
                scaleX: Curves.easeOutBack.transform(((t - 0.35) / 0.65).clamp(0.0, 1.0)),
                child: DecoratedBox(
                  decoration: BoxDecoration(color: ShellC.dropsUnderline, borderRadius: BorderRadius.all(Radius.circular(2))),
                ),
              ),
            ),
          ),
        ),
      );
    }
    return out;
  }
}

/// Canvas: category colour (250 ms cross-fade) with the white fade on top; the yellow events
/// gradient cross-fades in over it as [events] goes 0 → 1.
///
/// Dark: the fade runs to the night/50 canvas (its own stops for the category themes, the light stops
/// for Drops), and the events layer is the violet Drops canvas with a pink glow top right and a blue
/// glow top left, sinking into the canvas before the tabs ([ShellC.dropsSweep], [DropsGlowPainter],
/// [ShellC.dropsSink]).
class _Canvas extends StatelessWidget {
  const _Canvas({required this.color, required this.events, required this.topRun});
  final Color color;
  final double events, topRun;

  static LinearGradient get _fade => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [VC.white.withAlpha(0x00), VC.white.withAlpha(0x4D), VC.white.withAlpha(0x8C), VC.white.withAlpha(0xDB), VC.white],
    stops: [0, .45, .7, .88, 1],
  );

  /// Dark fade: the category stops morph into the Drops stops with [events].
  static LinearGradient _darkFade(double events) => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      for (var i = 0; i < ShellC.fadeAlphas.length; i++)
        VC.white.withAlpha(lerpDouble(ShellC.darkFadeAlphas[i], ShellC.fadeAlphas[i], events)!.round()),
    ],
    stops: [for (var i = 0; i < ShellC.fadeStops.length; i++) lerpDouble(ShellC.darkFadeStops[i], ShellC.fadeStops[i], events)!],
  );
  static LinearGradient get _eventsGradient => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [VC.yellow200, VC.yellow100, VC.yellow50, VC.white],
    stops: [0, .5, .85, 1],
  );

  @override
  Widget build(BuildContext context) {
    final dark = VTheme.dark;
    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(end: color),
      duration: VMotion.theme,
      curve: Curves.easeOut,
      builder: (_, c, _) => Column(
        children: [
          // overscroll run-up: solid top colour (dark Drops: the sweep's top row)
          SizedBox(
            height: topRun,
            child: dark
                ? DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [for (final y in ShellC.dropsTopRow) Color.lerp(c, y, events)!]),
                    ),
                  )
                : ColoredBox(color: Color.lerp(c, VC.yellow200, events)!),
          ),
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Ends 2 px short, under the opaque bottom of the white fade: two layers ending on
                // the same fractional pixel otherwise leave a hairline of colour mid-scroll.
                Padding(padding: const EdgeInsets.only(bottom: 2), child: ColoredBox(color: c!)),
                if (events > 0)
                  Opacity(
                    opacity: events,
                    child: dark
                        ? const Stack(
                            fit: StackFit.expand,
                            children: [
                              DecoratedBox(decoration: BoxDecoration(gradient: ShellC.dropsSweep)),
                              CustomPaint(painter: DropsGlowPainter()),
                              DecoratedBox(decoration: BoxDecoration(gradient: ShellC.dropsSink)),
                            ],
                          )
                        : DecoratedBox(decoration: BoxDecoration(gradient: _eventsGradient)),
                  ),
                DecoratedBox(decoration: BoxDecoration(gradient: dark ? _darkFade(events) : _fade)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Logo, pin and chevron are ink SVGs; dark tints them header/fg.
              VSvg('assets/vingo/header/logo.svg', width: 74, height: 21.891, color: ShellC.icon),
              const SizedBox(height: 6),
              Pressable(
                scale: 0.97,
                onTap: () {},
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    VSvg('assets/vingo/header/pin.svg', size: 16, color: ShellC.icon),
                    const SizedBox(width: 4),
                    Text('Indiranagar, 560038', style: VFont.pjs(14, FontWeight.w600, VC.ink, height: 20 / 14)),
                    const SizedBox(width: 4),
                    VSvg('assets/vingo/header/chevron_down.svg', size: 16, color: ShellC.icon),
                  ],
                ),
              ),
            ],
          ),
          // Signed out: ink "Sign in" pill. Signed in: bell + wishlist (Home/Header icon button 2681:3945).
          ValueListenableBuilder<bool>(
            valueListenable: HomeHeader.signedIn,
            builder: (_, signedIn, _) => signedIn
                ? const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _HeaderIconButton('assets/vingo/header/bell.svg', dot: true),
                      SizedBox(width: 8),
                      _HeaderIconButton('assets/vingo/header/heart_filled.svg'),
                    ],
                  )
                : Pressable(
                    onTap: () => HomeHeader.signedIn.value = true,
                    child: Container(
                      height: 36,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: VC.ink, borderRadius: BorderRadius.circular(999)),
                      child: Text('Sign in', style: VFont.pjs(14, FontWeight.w600, VC.white)),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Home/Header icon button (Figma 2681:3945): 40 px white glass circle (88 % white, 1 px white rim,
/// card shadow) with a 20 px ink icon; the bell carries an optional 9 px unread dot (#FF4C36).
/// Dark (2695:6331): night/200 circle, veil/white-10 rim, Dark/Elevation 2 with its top hairline,
/// #F5F5F7 icon; the dot's ring takes the button colour.
class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton(this.icon, {this.dot = false});
  final String icon;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      scale: 0.92,
      onTap: () {},
      child: TopEdge(
        color: VEdge.search,
        child: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: ShellC.iconButtonBg,
            shape: BoxShape.circle,
            border: Border.all(color: ShellC.iconButtonRim),
            boxShadow: VShadow.search,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              VSvg(icon, size: 20, color: ShellC.icon),
              if (dot)
                Positioned(
                  right: -1,
                  top: -2,
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF4C36),
                      shape: BoxShape.circle,
                      border: Border.all(color: ShellC.unreadDotRim, width: 1.5),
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

class _SearchBar extends StatelessWidget {
  const _SearchBar({this.term});

  /// Category placeholder term; null keeps the trending terms rolling.
  final String? term;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      scale: 0.985,
      onTap: () => pushPage(context, const SearchPage()),
      // Dark: night/200 with a veil/white-10 border and the Dark/Elevation 2 top hairline.
      child: TopEdge(
        color: VEdge.search,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: ShellC.searchBg,
            border: ShellC.searchBorder,
            borderRadius: BorderRadius.circular(999),
            boxShadow: VShadow.search,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              VSvg('assets/vingo/header/search.svg', size: 20, color: ShellC.icon),
              const SizedBox(width: 8),
              _RollingSearch(pinned: term),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Search for iPhones" — the term rolls up to the next trending search every 2.8 s. On a
/// category tab the placeholder rolls to that category's term ([pinned]) and stays there.
class _RollingSearch extends StatefulWidget {
  const _RollingSearch({this.pinned});
  final String? pinned;

  @override
  State<_RollingSearch> createState() => _RollingSearchState();
}

class _RollingSearchState extends State<_RollingSearch> with SingleTickerProviderStateMixin {
  static const _terms = ['iPhones', 'PS5 controller', 'Apple Watch', 'film cameras', 'AirPods Pro'];
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 360));
  late final Timer _timer;
  var _i = 0;
  late String _cur = widget.pinned ?? _terms[0];
  late String _next = _cur;

  void _rollTo(String t) {
    _next = t;
    _c.forward(from: 0).whenComplete(() {
      if (!mounted) return;
      setState(() => _cur = _next);
      _c.value = 0;
    });
  }

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 2800), (_) {
      if (widget.pinned != null || _c.isAnimating) return;
      _i = (_i + 1) % _terms.length;
      _rollTo(_terms[_i]);
    });
  }

  @override
  void didUpdateWidget(_RollingSearch old) {
    super.didUpdateWidget(old);
    if (old.pinned != widget.pinned) _rollTo(widget.pinned ?? _terms[_i]);
  }

  @override
  void dispose() {
    _timer.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = VFont.pjs(14, FontWeight.w600, VC.ink, height: 20 / 14);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(_cur == _inMoreFinds ? 'Search ' : 'Search for ', style: style),
        ClipRect(
          child: SizedBox(
            height: 20,
            child: AnimatedBuilder(
              animation: _c,
              builder: (_, _) {
                final v = Curves.easeInOutCubic.transform(_c.value);
                final w0 = _w(_cur, style), w1 = _w(_next, style);
                return SizedBox(
                  width: lerpDouble(w0, w1, v),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: 0,
                        top: -20 * v,
                        child: Opacity(
                          opacity: 1 - v,
                          child: Text(_cur, style: style),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        top: 20 * (1 - v),
                        child: Opacity(
                          opacity: v,
                          child: Text(_next, style: style),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  static double _w(String s, TextStyle st) => (TextPainter(
    text: TextSpan(text: s, style: st),
    textDirection: TextDirection.ltr,
  )..layout()).width;
}

/// Home/Category tab bar: 12 tabs (59 tall, width max(72, label + 14), gap 6, padding 10).
/// The white tile glides (and stretches) to the selected tab; the bar scrolls so the selection's
/// centre sits ~150 px from the left edge (clamped at both ends).
class _CategoryBar extends StatefulWidget {
  const _CategoryBar({required this.selected, required this.onSelect, this.pinned = false});
  final int selected;

  /// The copy pinned under the status bar; while it is up, it leads the shared scroll.
  final bool pinned;
  final ValueChanged<int> onSelect;

  @override
  State<_CategoryBar> createState() => _CategoryBarState();
}

class _CategoryBarState extends State<_CategoryBar> with TickerProviderStateMixin {
  static const _anchor = 150.0;
  static final _x = [for (var i = 0, x = 0.0; i < _tabW.length; x += _tabW[i] + _G.tileGap, i++) x];
  static final _content = _x.last + _tabW.last;

  late final _scroll = ScrollController(initialScrollOffset: _shared.value ?? _offsetFor(widget.selected, VFrame.width));
  late final SpringValue _tile = SpringValue(this, widget.selected.toDouble());
  late final AnimationController _stretch = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));

  static double _offsetFor(int i, double view) {
    final max = math.max(0.0, _content + 2 * _G.tilePadX - view);
    return (_G.tilePadX + _x[i] + _tabW[i] / 2 - _anchor).clamp(0.0, max);
  }

  /// Tile left / width at a fractional tab position (lerps between neighbouring tabs).
  /// Horizontal offset shared by the header bar and its pinned copy, so swapping between them
  /// never jumps.
  static final _shared = ValueNotifier<double?>(null);

  static int _pinnedUp = 0;

  bool _writing = false;
  void _onOwnScroll() {
    if (_writing) return;
    _writing = true;
    _shared.value = _scroll.offset;
    _writing = false;
  }

  void _onShared() {
    final v = _shared.value;
    if (_writing || v == null || !_scroll.hasClients) return;
    if ((_scroll.offset - v).abs() > 0.5) {
      _writing = true;
      _scroll.jumpTo(v.clamp(0.0, _scroll.position.maxScrollExtent));
      _writing = false;
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.pinned) _pinnedUp++;
    _scroll.addListener(_onOwnScroll);
    _shared.addListener(_onShared);
  }

  static (double, double) _at(double v) {
    final i = v.floor().clamp(0, _tabW.length - 1), j = (i + 1).clamp(0, _tabW.length - 1);
    final f = (v - i).clamp(-1.0, 2.0);
    return (lerpDouble(_x[i], _x[j], f)!, lerpDouble(_tabW[i], _tabW[j], f)!);
  }

  @override
  void didUpdateWidget(_CategoryBar old) {
    super.didUpdateWidget(old);
    if (old.selected != widget.selected) {
      _tile.to(widget.selected.toDouble());
      _stretch.forward(from: 0);
      if (_scroll.hasClients && (widget.pinned || _pinnedUp == 0)) {
        _scroll.animateTo(_offsetFor(widget.selected, _scroll.position.viewportDimension), duration: VMotion.slow, curve: VMotion.out);
      }
    }
  }

  @override
  void dispose() {
    _shared.removeListener(_onShared);
    if (widget.pinned) _pinnedUp--;
    _scroll.dispose();
    _tile.dispose();
    _stretch.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: _scroll,
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(_G.tilePadX, 14, _G.tilePadX, 16),
      child: SizedBox(
        width: _content,
        height: _G.tileH,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            AnimatedBuilder(
              animation: Listenable.merge([_tile.controller, _stretch]),
              builder: (_, _) {
                // quick stretch then settle — the tile "leans" into the move
                final st = _stretch.isAnimating ? math.sin(_stretch.value * math.pi) * (1 - _stretch.value * .4) : 0.0;
                final (left, width) = _at(_tile.value);
                return Positioned(
                  left: left,
                  top: 0,
                  width: width,
                  height: _G.tileH,
                  child: Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.diagonal3Values(1 + .08 * st, 1 - .04 * st, 1),
                    child: DecoratedBox(
                      // Dark: white @20 %, no shadow (the lighter fill marks the selection).
                      decoration: BoxDecoration(
                        color: ShellC.tabSelectedBg,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: VTheme.dark ? null : VShadow.tabSelected,
                      ),
                    ),
                  ),
                );
              },
            ),
            for (var i = 0; i < kCategories.length; i++)
              Positioned(
                left: _x[i],
                top: 0,
                width: _tabW[i],
                height: _G.tileH,
                child: Pressable(
                  scale: 0.93,
                  onTap: () => widget.onSelect(i),
                  child: _CategoryTab(name: kCategories[i], selected: i == widget.selected),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CategoryTab extends StatelessWidget {
  const _CategoryTab({required this.name, required this.selected});
  final String name;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final file = _tabIcon[name]!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          Cue(
            kind: _tabCue[name]!,
            active: selected,
            child: VSvg('assets/vingo/category/tabs/$file.svg', size: 22, color: ShellC.icon),
          ),
          const SizedBox(height: 5),
          SizedBox(
            height: 16,
            child: OverflowBox(
              maxWidth: 120,
              child: Text(
                name,
                maxLines: 1,
                softWrap: false,
                style: VFont.pjs(12, selected ? FontWeight.w600 : FontWeight.w500, VC.ink, height: 16 / 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
