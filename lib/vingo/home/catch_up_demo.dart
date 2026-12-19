import 'package:flutter/widgets.dart';

import '../shell/bottom_nav.dart';
import '../shell/home_feed.dart';
import '../theme.dart';
import 'catch_up.dart';

/// QA pages for the catch-up iterations (web deep links, see debug_routes.dart):
///   ?page=home-catchup-a   the For You feed with section A (same as the plain feed)
///   ?page=home-catchup-b   mock "Catch-up bar (B)" 1994:2985: no section, the bar floats 8 px above the nav
/// Add `&state=draft|paymentDue|paid` to pick the state (default Payment due, as in the mocks).
class CatchUpDemoPage extends StatelessWidget {
  const CatchUpDemoPage({super.key, required this.variant});
  final CatchUpVariant variant;

  @override
  Widget build(BuildContext context) {
    final state = CatchUpScope.urlState;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final navInset = (bottom - BottomNav.bottomGap).clamp(0.0, 100.0);
    return ColoredBox(
      color: VC.white,
      child: CatchUpScope(
        variant: variant,
        state: state,
        child: Stack(
          children: [
            const Positioned.fill(child: HomeFeed()),
            if (variant == CatchUpVariant.bar)
              Positioned(
                left: 0,
                right: 0,
                // Nav pill bottom (20 + safe-area extra) + pill 60 + 14 px gap; bar centred.
                bottom: BottomNav.bottomGap + navInset + BottomNav.pillHeight + CatchUpBar.gap,
                child: Center(child: CatchUpBar(state: state)),
              ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: BottomNav(active: NavTab.home, onChange: (_) {}, bottomInset: navInset),
            ),
          ],
        ),
      ),
    );
  }
}
