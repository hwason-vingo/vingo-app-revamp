/// Figma: "Quick switch · long-press Profile" (18:182). Explore (Shell base) is dimmed by the scrim.
library;

import 'package:flutter/widgets.dart';

import '../../app/chrome.dart';
import '../../app/nav.dart';
import '../../app/types.dart';
import '../../components/components.dart';
import '../../theme/theme.dart';
import 'data.dart';

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.title, required this.sub, required this.subColor, required this.selected, required this.onPress});
  final String icon, title, sub;
  final Color subColor;
  final bool selected;
  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Tap(
      button: false,
      onPress: onPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: selected ? c.bgBrandSubtle : c.bgSecondary,
              borderRadius: BorderRadius.circular(Radii.md),
            ),
            alignment: Alignment.center,
            child: VIcon(icon, size: 20, color: selected ? c.iconBrand : c.iconPrimary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              VText(title, variant: T.bodyMediumStrong),
              VText(sub, variant: T.captionRegular, color: subColor, softWrap: false),
            ]),
          ),
          if (selected) ...[const SizedBox(width: 14), VIcon('check', size: 20, color: c.iconBrand)],
        ]),
      ),
    );
  }
}

class QuickSwitchOverlay extends StatelessWidget {
  const QuickSwitchOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final chrome = Chrome.of(context);
    final nav = Nav.of(context);
    final mode = nav.state.mode;
    return Stack(fit: StackFit.expand, children: [
      Positioned(
        top: 0,
        left: 0,
        right: 0,
        bottom: chrome.tabBar,
        child: Tap(
          button: false,
          semanticLabel: 'Close',
          onPress: nav.closeLayer,
          child: ColoredBox(color: c.bgScrim),
        ),
      ),
      Positioned(
        left: 114,
        width: 272,
        bottom: chrome.tabBar + 12,
        child: Stack(clipBehavior: Clip.none, children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: c.bgPrimary,
              borderRadius: BorderRadius.circular(Radii.xl),
              boxShadow: shadow(Elevation.floating),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
              Padding(
                padding: const EdgeInsets.only(left: 20, top: 8, bottom: 4),
                child: VText(QuickSwitch.title, variant: T.captionStrong, color: c.textSecondary),
              ),
              _Row(
                icon: 'search',
                title: QuickSwitch.buying.$1,
                sub: QuickSwitch.buying.$2,
                subColor: c.textSecondary,
                selected: mode == Mode.buying,
                onPress: () => nav.switchMode(Mode.buying),
              ),
              _Row(
                icon: 'tag',
                title: QuickSwitch.selling.$1,
                sub: QuickSwitch.selling.$2,
                subColor: c.textLive,
                selected: mode == Mode.selling,
                onPress: () => nav.switchMode(Mode.selling),
              ),
            ]),
          ),
          Positioned(
            left: 106,
            top: -38,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(color: c.bgInverse, borderRadius: BorderRadius.circular(Radii.full)),
              child: VText(QuickSwitch.hint, variant: T.captionStrong, color: c.textInverse),
            ),
          ),
        ]),
      ),
      Positioned(
        left: 0,
        right: 0,
        bottom: 0,
        child: VTabBar(
          mode: mode == Mode.buying ? TabBarMode.buying : TabBarMode.selling,
          active: TabId.profile,
          badges: mode == Mode.buying ? const {TabId.bids: true} : const {TabId.offers: true},
          showHomeIndicator: chrome.fake,
          onTabPress: nav.goTab,
        ),
      ),
      Positioned(
        right: 20,
        bottom: chrome.tabBar - 54,
        width: 56,
        height: 56,
        child: IgnorePointer(
          child: Opacity(
            opacity: 0.14,
            child: DecoratedBox(decoration: BoxDecoration(color: c.bgBrand, shape: BoxShape.circle)),
          ),
        ),
      ),
    ]);
  }
}
