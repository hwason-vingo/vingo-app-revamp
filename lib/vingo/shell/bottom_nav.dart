import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../widgets/edge.dart';
import '../widgets/primitives.dart';
import 'shell_style.dart';

enum NavTab { home, explore, sell, bids, profile }

const _items = [
  (tab: NavTab.home, label: 'For You', icon: 'house'),
  (tab: NavTab.explore, label: 'Explore', icon: 'squares'),
  (tab: NavTab.sell, label: 'Sell', icon: 'storefront'),
  (tab: NavTab.bids, label: 'Bids', icon: 'gavel'),
  (tab: NavTab.profile, label: 'User', icon: 'user'),
];

/// Home/Bottom nav (Dev handoff · Final homepage 977:1855): floating white pill, five items spaced
/// evenly. Selected = glass chip `nav/item/selected/tint` #A9D1F9 @20% with a white rim and soft
/// shadow, filled Phosphor icon in brand/purple/500; default = light icon; labels slate/700. Sizes are the handoff tokens (matched to the Blinkit floating bar):
/// pill nav/height 60 with 4 px padding, items/slider 70 × 52, icon 22, label 11 (Home/Nav label),
/// 20 px margin all round, clearance 100.
///
/// A page-colour fade (Bottom nav spec "Fade") rises from the screen bottom to 24 px above
/// the pill, so content scrolling under it drops back: almost gone below the pill's middle, half
/// strength at its top edge, untouched above. Nav and fade tuck away together while scrolling down
/// ([BottomNav.collapsed]) and return on scroll up.
///
/// Motion: the chip glides between tabs on a spring and stretches slightly while it travels;
/// the new icon pops (1 → 1.16 → 0.97 → 1) and lifts 2 px.
class BottomNav extends StatefulWidget {
  const BottomNav({super.key, required this.active, required this.onChange, this.bottomInset = 0});
  final NavTab active;
  final ValueChanged<NavTab> onChange;
  final double bottomInset;

  /// Space content must leave below its last section (nav/clearance).
  static const clearance = 100.0;

  /// Set by scrolling feeds: true while scrolling down (nav hides), false on scroll up / at top.
  static final collapsed = ValueNotifier<bool>(false);

  static const pillHeight = 60.0, bottomGap = 20.0;
  static const _pillH = pillHeight, _itemW = 70.0, _itemH = 52.0, _margin = 20.0, _gap = bottomGap;

  /// How far the fade reaches above the pill.
  static const fadeAbove = 24.0;
  static Color get selectedColor => VTheme.pick(const Color(0x33A9D1F9), const Color(0x33CBACF8)); // nav/item/selected/bg

  /// Events mode (Figma "Header & bottom nav · Events mode" 1763:1924): while the Home tab shows
  /// the Events hub (not Make a wish), the selected chip tint turns #FFE97F @20% with a yellow/700 icon (label stays slate/700).
  /// Dark mode · Events (2711:11005): clear glass chip (white 6 % + 8 % rim), icon and label #FFD23F.
  static final eventsMode = ValueNotifier<bool>(false);
  static Color get eventsSelectedBg => ShellC.eventsSelectedBg;
  static Color get eventsSelectedFg => ShellC.eventsSelectedFg;

  @override
  State<BottomNav> createState() => _BottomNavState();
}

class _BottomNavState extends State<BottomNav> with TickerProviderStateMixin {
  late final SpringValue _pos = SpringValue(this, widget.active.index.toDouble());
  late final AnimationController _stretch = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  late final AnimationController _hide = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
    reverseDuration: const Duration(milliseconds: 420),
  );

  @override
  void initState() {
    super.initState();
    BottomNav.collapsed.addListener(_onCollapsed);
    BottomNav.eventsMode.addListener(_onMode);
  }

  void _onCollapsed() {
    if (BottomNav.collapsed.value) {
      _hide.forward();
    } else {
      _hide.reverse();
    }
  }

  @override
  void didUpdateWidget(BottomNav old) {
    super.didUpdateWidget(old);
    if (old.active != widget.active) {
      _pos.to(widget.active.index.toDouble());
      _stretch.forward(from: 0);
    }
  }

  @override
  void dispose() {
    BottomNav.collapsed.removeListener(_onCollapsed);
    BottomNav.eventsMode.removeListener(_onMode);
    _hide.dispose();
    _pos.dispose();
    _stretch.dispose();
    super.dispose();
  }

  void _onMode() => setState(() {});

  bool get _gold => BottomNav.eventsMode.value && widget.active == NavTab.home;

  @override
  Widget build(BuildContext context) {
    const pillH = BottomNav._pillH, itemW = BottomNav._itemW, itemH = BottomNav._itemH;
    final bottom = BottomNav._gap + widget.bottomInset;
    final total = bottom + pillH + BottomNav._gap;
    // Dark (2695:9289): night/200 pill, veil/white-10 border, Dark/Elevation 3 Floating + its top hairline.
    final pill = Container(
      height: pillH,
      padding: ShellC.navPadding, // (pillH − itemH) / 2, less the dark 1 px border
      decoration: BoxDecoration(
        color: ShellC.navBg,
        border: ShellC.navBorder,
        borderRadius: BorderRadius.circular(999),
        boxShadow: VShadow.navBar,
      ),
      child: LayoutBuilder(
        builder: (context, c) {
          final step = (c.maxWidth - itemW) / (_items.length - 1);
          return Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedBuilder(
                animation: Listenable.merge([_pos.controller, _stretch]),
                builder: (_, _) {
                  final st = _stretch.isAnimating ? math.sin(_stretch.value * math.pi) : 0.0;
                  return Positioned(
                    left: _pos.value * step,
                    top: 0,
                    width: itemW,
                    height: itemH,
                    child: Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.diagonal3Values(1 + .1 * st, 1 - .03 * st, 1),
                      child: TweenAnimationBuilder<Color?>(
                        tween: ColorTween(end: _gold ? BottomNav.eventsSelectedBg : BottomNav.selectedColor),
                        duration: VMotion.theme,
                        builder: (_, c, _) => DecoratedBox(
                          decoration: BoxDecoration(
                            color: c,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: _gold ? ShellC.eventsSelectedRim : ShellC.navChipRim, width: _gold && VTheme.dark ? 1 : 0.5),
                            boxShadow: const [
                              BoxShadow(color: Color(0x0A1A1A1A), blurRadius: 1),
                              BoxShadow(color: Color(0x141A1A1A), offset: Offset(0, 2), blurRadius: 6),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              for (var i = 0; i < _items.length; i++)
                Positioned(
                  left: i * step,
                  top: 0,
                  width: itemW,
                  height: itemH,
                  child: _NavItem(
                    label: _items[i].label,
                    icon: _items[i].icon,
                    selected: _items[i].tab == widget.active,
                    gold: _gold,
                    onTap: () => widget.onChange(_items[i].tab),
                  ),
                ),
            ],
          );
        },
      ),
    );
    return AnimatedBuilder(
      animation: _hide,
      builder: (_, child) {
        // Slides fully below the screen edge (shadow included) with an ease that starts quick.
        final t = Curves.easeInOutCubic.transform(_hide.value);
        return Transform.translate(offset: Offset(0, (total + 24) * t), child: child);
      },
      child: SizedBox(
        height: total,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Page-colour fade: screen bottom → 24 px above the pill (nav/fade/*).
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: bottom + pillH + BottomNav.fadeAbove,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        VC.white.withAlpha(0xF5),
                        VC.white.withAlpha(0xE6),
                        VC.white.withAlpha(0x80),
                        VC.white.withAlpha(0x00),
                      ],
                      stops: [
                        0,
                        (bottom + pillH / 2) / (bottom + pillH + BottomNav.fadeAbove),
                        (bottom + pillH) / (bottom + pillH + BottomNav.fadeAbove),
                        1,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: BottomNav._margin,
              right: BottomNav._margin,
              bottom: bottom,
              child: TopEdge(color: VEdge.floating, child: pill),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatefulWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.gold,
    required this.onTap,
  });
  final String label, icon;
  final bool selected, gold;
  final VoidCallback onTap;

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> with SingleTickerProviderStateMixin {
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
    value: 1,
  );

  @override
  void didUpdateWidget(_NavItem old) {
    super.didUpdateWidget(old);
    if (widget.selected && !old.selected) _pop.forward(from: 0);
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  static double _k(double t, List<double> i, List<double> o) {
    for (var n = 1; n < i.length; n++) {
      if (t <= i[n]) return o[n - 1] + (o[n] - o[n - 1]) * ((t - i[n - 1]) / (i[n] - i[n - 1]));
    }
    return o.last;
  }

  @override
  Widget build(BuildContext context) {
    final gold = widget.selected && widget.gold;
    // Dark · Events: the selected label is gold like its icon.
    final fg = gold && VTheme.dark ? BottomNav.eventsSelectedFg : VC.slate700;
    return Pressable(
      scale: 0.92,
      onTap: widget.onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedBuilder(
            animation: _pop,
            builder: (_, child) {
              final t = VMotion.cue.transform(_pop.value);
              final s = _k(t, [0, .35, .7, 1], [1, 1.16, .97, 1]);
              return Transform.translate(
                offset: Offset(0, _k(t, [0, .35, 1], [0, -2, 0])),
                child: Transform.scale(scale: s, child: child),
              );
            },
            child: AnimatedSwitcher(
              duration: VMotion.fast,
              child: VSvg(
                'assets/vingo/nav/${widget.icon}_${widget.selected ? 'fill' : 'light'}.svg',
                key: ValueKey((widget.selected, gold)),
                size: 22,
                // Dark: every icon is #F5F5F7 (nav/item/fg), the selected one filled.
                color: gold ? BottomNav.eventsSelectedFg : ShellC.icon,
              ),
            ),
          ),
          const SizedBox(height: 2),
          AnimatedDefaultTextStyle(
            duration: VMotion.fast,
            style: VFont.pjs(11, FontWeight.w400, fg),
            child: Text(widget.label, maxLines: 1, softWrap: false),
          ),
        ],
      ),
    );
  }
}
