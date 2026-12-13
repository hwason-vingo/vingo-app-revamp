import 'package:flutter/widgets.dart';

import '../bid_models.dart';

/// Entry point into checkout after the user commits to a bid amount on the PDP
/// (slide-to-bid or the custom-bid sheet's Continue).
///
/// Flow (Figma "Dev handoff - Final Events"): 09 Select address (sheet) → 10 Map pin →
/// 11 Address details → 12 Review your bid (slide to place bid) → 13 Your bid is live.
///
/// Resolves `true` once the bid is placed and the user leaves the "bid is live" screen via
/// "Browse similar items" (back to the PDP, now showing "You're #1"); resolves `false` if they
/// back out before placing. "Go Home" pops to the first route and also resolves `true`.
Future<bool> startCheckout(BuildContext context, {required BidProduct product, required int amount}) async {
  // Placeholder until the checkout screens land.
  return true;
}
