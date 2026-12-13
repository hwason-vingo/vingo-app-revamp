import 'package:flutter/widgets.dart';

import '../components/components.dart';
import '../theme/theme.dart';
import 'chrome.dart';
import 'nav.dart';
import 'registry.dart';
import 'types.dart';

/// Renders the current navigation state:
///   base  (onboarding step, or a tab screen with Status Bar + Tab Bar drawn here)
///   stack (pushed pages, each draws its own chrome with [ScreenFrame])
///   layer (bottom sheet / overlay)
class Shell extends StatelessWidget {
  const Shell({super.key});

  @override
  Widget build(BuildContext context) {
    final nav = Nav.of(context);
    final s = nav.state;
    final baseDef = getScreen(s.base);
    final isTab = baseDef?.kind == ScreenKind.tab;
    final layerDef = s.layer != null ? getScreen(s.layer!) : null;

    return ColoredBox(
      color: context.colors.bgPrimary,
      child: Stack(fit: StackFit.expand, children: [
        // Same slot + same widget type keeps state (like React reusing the component).
        if (baseDef != null) Positioned.fill(child: baseDef.builder(context)),
        if (isTab && kFakeChrome)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: FakeStatusBar(style: baseDef?.statusBar ?? StatusBarStyle.dark),
          ),
        if (isTab)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: VTabBar(
              mode: s.mode == Mode.buying ? TabBarMode.buying : TabBarMode.selling,
              active: s.tab,
              badges: s.mode == Mode.buying ? const {TabId.bids: true} : const {TabId.offers: true},
              showHomeIndicator: kFakeChrome,
              onTabPress: nav.goTab,
              onProfileLongPress: () => nav.go(S.quickSwitch),
            ),
          ),
        for (var i = 0; i < s.stack.length; i++)
          if (getScreen(s.stack[i]) case final d?)
            Positioned.fill(key: ValueKey('${s.stack[i]}-$i'), child: d.builder(context)),
        if (layerDef != null) Positioned.fill(key: ValueKey(layerDef.id), child: layerDef.builder(context)),
      ]),
    );
  }
}
