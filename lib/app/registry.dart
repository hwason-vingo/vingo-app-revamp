import '../screens/bidding/index.dart' as bidding;
import '../screens/buy/index.dart' as buy;
import '../screens/home/index.dart' as home;
import '../screens/misc/index.dart' as misc;
import '../screens/onboarding/index.dart' as onboarding;
import '../screens/sell/index.dart' as sell;
import 'types.dart';

/// Single source of truth: every Figma frame → screen. Order = gallery order.
final List<ScreenDef> screens = [
  ...onboarding.screens,
  ...home.screens,
  ...buy.screens,
  ...bidding.screens,
  ...sell.screens,
  ...misc.screens,
];

final Map<String, ScreenDef> _byId = {for (final s in screens) s.id: s};
ScreenDef? getScreen(String id) => _byId[id];
