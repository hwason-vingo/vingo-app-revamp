import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../widgets/primitives.dart';

enum NavTab { home, explore, sell, bids, profile }

const _items = [
  (tab: NavTab.home, label: 'For You', icon: 'house'),
  (tab: NavTab.explore, label: 'Explore', icon: 'squares'),
  (tab: NavTab.sell, label: 'Sell', icon: 'storefront'),
  (tab: NavTab.bids, label: 'Bids', icon: 'gavel'),
  (tab: NavTab.profile, label: 'User', icon: 'user'),
];

/// Home/Bottom nav (Figma 977:2038): floating white pill (60 tall, 4 px padding, 16 px margin),
/// five 72 × 52 items spaced evenly. Selected = yellow pill (#FFDA2A, "Nav selected glass"
/// shadows), filled Phosphor icon, ink label; default = light icon, slate/700 label.
///
/// Motion: the yellow pill glides between tabs on a spring and stretches slightly while it
/// travels; the new icon pops (1 → 1.16 → 0.97 → 1) and lifts 2 px.
class BottomNav extends StatefulWidget {
  const BottomNav({super.key, required this.active, required this.onChange, this.bottomInset = 0});
  final NavTab active;
  final ValueChanged<NavTab> onChange;
  final double bottomInset;

  /// Space content must leave below its last section (nav/clearance).
  static const clearance = 92.0;

  @override
  State<BottomNav> createState() => _BottomNavState();
}

class _BottomNavState extends State<BottomNav> with TickerProviderStateMixin {
  late final SpringValue _pos = SpringValue(this, widget.active.index.toDouble());
  late final AnimationController _stretch = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));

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
    _pos.dispose();
    _stretch.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + widget.bottomInset),
      child: Container(
        height: 60,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: VC.white, borderRadius: BorderRadius.circular(999), boxShadow: VShadow.navBar),
        child: LayoutBuilder(
          builder: (context, c) {
            final step = (c.maxWidth - 72) / (_items.length - 1);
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
                      width: 72,
                      height: 52,
                      child: Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.diagonal3Values(1 + .1 * st, 1 - .03 * st, 1),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: VC.yellow500,
                            borderRadius: BorderRadius.circular(999),
                            boxShadow: VShadow.navSelected,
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
                    width: 72,
                    height: 52,
                    child: _NavItem(
                      label: _items[i].label,
                      icon: _items[i].icon,
                      selected: _items[i].tab == widget.active,
                      onTap: () => widget.onChange(_items[i].tab),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _NavItem extends StatefulWidget {
  const _NavItem({required this.label, required this.icon, required this.selected, required this.onTap});
  final String label, icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> with SingleTickerProviderStateMixin {
  late final AnimationController _pop = AnimationController(vsync: this, duration: const Duration(milliseconds: 420), value: 1);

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
    final fg = widget.selected ? VC.ink : VC.slate700;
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
                key: ValueKey(widget.selected),
                size: 20,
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
