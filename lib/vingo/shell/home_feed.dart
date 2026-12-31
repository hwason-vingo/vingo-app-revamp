import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';

import '../category/category_body.dart';
import '../events/events_body.dart';
import '../home/home_body.dart';
import '../theme.dart';
import '../wish/wish_debug.dart' show WishDemo;
import '../wish/wish_flow.dart';
import 'bottom_nav.dart';
import 'header.dart';
import 'shell_style.dart';

/// The "For You" tab: the themed header plus the feed under it. The promo hubs in the header
/// switch the feed between the home sections (Top Deals) and the Events page, morphing the
/// header between its two Figma states.
class HomeFeed extends StatefulWidget {
  const HomeFeed({super.key, this.initialHub = HomeHub.topDeals, this.initialCategory = 0, this.wishDemo});
  final HomeHub initialHub;
  final int initialCategory;

  /// QA deep links (`?page=wish-…`): open Make a wish in a given state of the Orb flow.
  final WishDemo? wishDemo;

  @override
  State<HomeFeed> createState() => _HomeFeedState();
}

class _HomeFeedState extends State<HomeFeed> with TickerProviderStateMixin {
  late HomeHub _hub = widget.initialHub;
  late int _category = widget.initialCategory;
  final _scroll = ScrollController();
  final _scrolled = ValueNotifier<double>(0);

  /// Category change: the feed dips (opacity .35, +10 px) and rises back in 320 ms.
  late final AnimationController _dip = AnimationController(vsync: this, duration: const Duration(milliseconds: 320), value: 1);

  /// Events nav-backdrop fade follows the hub.
  late final AnimationController _events = AnimationController(
    vsync: this,
    duration: VMotion.morph,
    value: _hub == HomeHub.topDeals ? 0 : 1,
  );

  /// Make a wish: the Orb page (gradient + aura) fades in behind the cleared header.
  late final AnimationController _wish = AnimationController(
    vsync: this,
    duration: VMotion.morph,
    value: _hub == HomeHub.wish ? 1 : 0,
  );

  /// Make a wish · Orb flow (kept here so the typed wish survives hub and tab switches).
  late final WishFlow _flow = WishFlow(vsync: this);

  @override
  void initState() {
    super.initState();
    final demo = widget.wishDemo;
    if (demo != null) WidgetsBinding.instance.addPostFrameCallback((_) => demo.apply(_flow));
    _scroll.addListener(_onScroll);
    BottomNav.eventsMode.value = _hub == HomeHub.events;
  }

  double _lastOff = 0;

  /// Scrolling down tucks the nav away; scrolling up (or reaching the top) brings it back.
  void _onScroll() {
    final off = _scroll.offset;
    _scrolled.value = off;
    final d = off - _lastOff;
    if (off < 80) {
      BottomNav.collapsed.value = false;
      _lastOff = off;
    } else if (d > 8) {
      BottomNav.collapsed.value = true;
      _lastOff = off;
    } else if (d < -8) {
      BottomNav.collapsed.value = false;
      _lastOff = off;
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    _scrolled.dispose();
    _dip.dispose();
    _events.dispose();
    _wish.dispose();
    _flow.dispose();
    super.dispose();
  }

  void _setHub(HomeHub h) {
    if (h == _hub) return;
    setState(() => _hub = h);
    BottomNav.eventsMode.value = h == HomeHub.events;
    if (h == HomeHub.wish) {
      _wish.animateTo(1, curve: VMotion.inOut);
    } else {
      _wish.animateBack(0, curve: VMotion.inOut);
      _flow.setActive(false); // leaving mid-search cancels it; the typed wish stays
    }
    if (h == HomeHub.topDeals) {
      _events.animateBack(0, curve: VMotion.inOut);
    } else {
      _events.animateTo(1, curve: VMotion.inOut);
    }
    if (_scroll.hasClients && _scroll.offset > 0) {
      _scroll.animateTo(0, duration: VMotion.morph, curve: VMotion.inOut);
    }
  }

  void _setCategory(int c) {
    if (c == _category) return;
    setState(() => _category = c);
    _dip.forward(from: 0);
  }

  Widget _body() {
    switch (_hub) {
      case HomeHub.topDeals:
        return AnimatedBuilder(
          key: const ValueKey('home'),
          animation: _dip,
          builder: (_, child) {
            final v = Curves.easeOutCubic.transform(_dip.value);
            return Opacity(
              opacity: 0.35 + 0.65 * v,
              child: Transform.translate(offset: Offset(0, 10 * (1 - v)), child: child),
            );
          },
          // "For You" keeps the home sections; every other tab shows its category screen.
          child: _category == 0
              ? HomeBody(category: kCategories[_category])
              : CategoryBody(key: ValueKey(kCategories[_category]), name: kCategories[_category]),
        );
      case HomeHub.events:
        return const EventsBody(key: ValueKey('events'));
      case HomeHub.wish:
        // The Orb flow is painted around the feed (backdrop behind the header, stage above the
        // feed), so the body only reserves the screen down to the nav.
        return LayoutBuilder(
          key: const ValueKey('wish'),
          builder: (context, _) {
            final mq = MediaQuery.of(context);
            final h = mq.size.height - HomeHeader.heightFor(1, mq.padding.top) - BottomNav.clearance - mq.padding.bottom;
            return SizedBox(height: h.clamp(0.0, double.infinity));
          },
        );
    }
  }

  /// A band of the header's top colour at [alpha]. On the dark Drops header the top is a sweep, not one
  /// colour, so the band continues the sweep's top row ([ShellC.dropsTopRow]).
  Widget _band(Color c, double alpha) => VTheme.dark && _hub == HomeHub.events
      ? DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [for (final y in ShellC.dropsTopRow) y.withValues(alpha: alpha)]),
          ),
        )
      : ColoredBox(color: alpha == 1 ? c : c.withValues(alpha: alpha));

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final topInset = pad.top;
    final tint = switch (_hub) {
      HomeHub.topDeals => kCategoryTheme[kCategories[_category]]!,
      HomeHub.events => VC.yellow200,
      HomeHub.wish => VC.wishCanvas,
    };
    return Stack(
      children: [
        // Make a wish: page gradient + aura behind the header and feed (built only while shown).
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _wish,
              builder: (_, child) => _wish.value == 0 ? const SizedBox.shrink() : Opacity(opacity: _wish.value, child: child),
              child: WishBackdrop(flow: _flow),
            ),
          ),
        ),
        // Pull-down run-up: when the feed is dragged past the top, the gap above the header is
        // filled with the header's own top colour (never white), and grows exactly with the pull.
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: IgnorePointer(
            child: ValueListenableBuilder<double>(
              valueListenable: _scrolled,
              builder: (_, off, _) => off >= 0
                  ? const SizedBox.shrink()
                  : TweenAnimationBuilder<Color?>(
                      tween: ColorTween(end: tint),
                      duration: VMotion.theme,
                      builder: (_, c, _) => SizedBox(height: -off + 2, child: _band(c!, 1)),
                    ),
            ),
          ),
        ),
        Positioned.fill(
          child: SingleChildScrollView(
            controller: _scroll,
            clipBehavior: Clip.none,
            // Make a wish is one fixed screen (the Orb stage does not scroll with the header).
            physics: _hub == HomeHub.wish
                ? const NeverScrollableScrollPhysics()
                : const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HomeHeader(topInset: topInset, hub: _hub, category: _category, onHub: _setHub, onCategory: _setCategory),
                // Fade-through: the old feed leaves fast, the new one rises in.
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 460),
                  reverseDuration: const Duration(milliseconds: 160),
                  switchInCurve: const Interval(0.25, 1, curve: Cubic(0.22, 1, 0.36, 1)),
                  switchOutCurve: Curves.easeIn,
                  layoutBuilder: (current, previous) => Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      ...previous.map((p) => Positioned(left: 0, right: 0, top: 0, child: p)),
                      ?current,
                    ],
                  ),
                  transitionBuilder: (child, a) => FadeTransition(
                    opacity: a,
                    child: AnimatedBuilder(
                      animation: a,
                      builder: (_, c) => Transform.translate(offset: Offset(0, 18 * (1 - a.value)), child: c),
                      child: child,
                    ),
                  ),
                  child: _body(),
                ),
                SizedBox(height: BottomNav.clearance + pad.bottom),
              ],
            ),
          ),
        ),
        // Make a wish: hero, wish dialog, ball and thinking steps above the feed (only the dialog
        // takes touches, so the header stays interactive).
        if (_hub == HomeHub.wish)
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _wish,
              builder: (_, child) => Opacity(opacity: _wish.value, child: child),
              child: WishStage(flow: _flow),
            ),
          ),
        // Status-bar scrim: once the header scrolls under the status bar, the band keeps the
        // header's colour (category canvas on Top Deals, Events yellow) — frosted, never white.
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: topInset + 22,
          child: IgnorePointer(
            child: ValueListenableBuilder<double>(
              valueListenable: _scrolled,
              builder: (_, off, _) {
                final o = ((off - 8) / 32).clamp(0.0, 1.0);
                if (o == 0) return const SizedBox.shrink();
                return Opacity(
                  opacity: o,
                  child: TweenAnimationBuilder<Color?>(
                    tween: ColorTween(end: tint),
                    duration: VMotion.theme,
                    builder: (_, c, _) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Frosted band behind the status bar…
                        SizedBox(
                          height: topInset,
                          child: ClipRect(
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                              child: _band(c!, 0.94),
                            ),
                          ),
                        ),
                        // …that melts into the page instead of ending on a hard edge.
                        Expanded(
                          child: VTheme.dark && _hub == HomeHub.events
                              ? ShaderMask(
                                  blendMode: BlendMode.dstIn,
                                  shaderCallback: (r) => const LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [Color(0xFFFFFFFF), Color(0x00FFFFFF)],
                                  ).createShader(r),
                                  child: _band(c, 0.94),
                                )
                              : DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [c.withValues(alpha: 0.94), c.withValues(alpha: 0)],
                                    ),
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        // Sticky category bar: once the feed scrolls the tab bar up to the status bar, a copy of it
        // pins there on a frosted band of the header colour (search bar and promo pills scroll on).
        // It sits exactly where the header's bar was, so pinning never jumps; a soft shadow eases
        // in over the first 16 px. Category taps keep it pinned (the feed stays where it is).
        if (_hub == HomeHub.topDeals)
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: ValueListenableBuilder<double>(
              valueListenable: _scrolled,
              builder: (_, off, _) {
                if (off < HomeHeader.categoryPinAt) return const SizedBox.shrink();
                final s = ((off - HomeHeader.categoryPinAt) / 16).clamp(0.0, 1.0);
                return TweenAnimationBuilder<Color?>(
                  tween: ColorTween(end: tint),
                  duration: VMotion.theme,
                  builder: (_, c, child) => DecoratedBox(
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: (VTheme.dark ? const Color(0xFF000000) : const Color(0xFF1A1A1A)).withValues(alpha: (VTheme.dark ? 0.32 : 0.06) * s),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ClipRect(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                        child: Stack(
                          children: [
                            Positioned.fill(child: _band(c!, 0.94)),
                            child!,
                          ],
                        ),
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.only(top: topInset),
                    child: SizedBox(
                      height: HomeHeader.categoryBarHeight,
                      child: HomeHeader.categoryBar(selected: _category, onSelect: _setCategory),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
