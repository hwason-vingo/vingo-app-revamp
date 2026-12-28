import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../widgets/primitives.dart';
import '../bid_models.dart';
import 'checkout_data.dart';
import 'co_address_details.dart';
import 'co_bid_live.dart';
import 'co_map_pin.dart';
import 'co_review_bid.dart';
import 'co_select_address.dart';
import 'co_sheet.dart';

/// Entry point into checkout after the user commits to a bid amount on the PDP
/// (slide-to-bid or the custom-bid sheet's Continue).
///
/// Flow (Figma "Dev handoff - Final Events"): 09 Select address (sheet) → 10 Map pin →
/// 11 Address details → 12 Review your bid (slide to place bid) → 13 Your bid is live.
///
/// Resolves `true` once the bid is placed and the user leaves the "bid is live" screen via
/// "Browse similar items" (back to the PDP, now showing "You're #1"); resolves `false` if they
/// back out before placing. "Go Home" pops to the first route and also resolves `true`.
///
/// [skipAddressIfSaved] (general PDP, "Address if none is saved, else review your bid"): with a
/// saved address, go straight to 12 Review your bid with it.
Future<bool> startCheckout(BuildContext context, {required BidProduct product, required int amount, bool skipAddressIfSaved = false}) async {
  final session = CheckoutSession(product: product, amount: amount, origin: ModalRoute.of(context));
  final saved = coSavedAddresses.value;
  if (skipAddressIfSaved && saved.isNotEmpty) {
    unawaited(session._run(context, ReviewBidPage(session: session..address = saved.last)));
    return session._result.future;
  }
  final pick = await showCoSheet<CoAddressPick>(context, child: const SelectAddressSheet());
  if (pick == null || !context.mounted) return false;
  final first = switch (pick) {
    CoPickSaved(:final address) => ReviewBidPage(session: session..address = address),
    CoPickNew() => MapPinPage(session: session),
  };
  unawaited(session._run(context, first));
  return session._result.future;
}

/// State shared by the checkout pages (product, amount, chosen place / address) plus the
/// navigation between them. Pages take one so they can also be built standalone (debug pages).
class CheckoutSession {
  CheckoutSession({required this.product, required this.amount, this.origin});

  /// Demo session for the `?page=` debug routes.
  factory CheckoutSession.demo() => CheckoutSession(product: datsun, amount: datsun.nextBid)..address = coDemoAddress;

  final BidProduct product;
  final int amount;

  /// The route checkout was started from (the PDP). "Browse similar items" pops back to it.
  final Route<dynamic>? origin;

  CoLocality locality = coCurrentLocation;
  CoAddress? address;
  bool placed = false;
  final Completer<bool> _result = Completer<bool>();

  void _resolve(bool v) {
    if (!_result.isCompleted) _result.complete(v);
  }

  /// Pushes the first checkout page; if it's popped (edge swipe / back) before the bid is
  /// placed, checkout resolves `false`.
  Future<void> _run(BuildContext context, Widget first) async {
    await pushPage<void>(context, first);
    if (!placed) _resolve(false);
  }

  void _popToOrigin(BuildContext context) {
    final o = origin;
    Navigator.of(context).popUntil((r) => o == null ? r.isFirst : (r == o || r.isFirst));
  }

  // 10 → 11
  void confirmLocation(BuildContext context, CoLocality place) {
    locality = place;
    pushPage<void>(context, AddressDetailsPage(session: this));
  }

  // 11 → 12
  void saveAddress(BuildContext context, CoAddress a) {
    address = a;
    final list = [...coSavedAddresses.value.where((s) => s.full != a.full), a];
    coSavedAddresses.value = list;
    pushPage<void>(context, ReviewBidPage(session: this));
  }

  /// 12 "Edit": back to the PDP to change the amount.
  void editAmount(BuildContext context) {
    _resolve(false);
    _popToOrigin(context);
  }

  /// 12 slide confirmed: short placing state, then 13 replaces the review (no swipe back).
  Future<void> placeBid(BuildContext context) async {
    await Future<void>.delayed(coPlacingDelay);
    if (!context.mounted) return;
    placed = true;
    unawaited(Navigator.of(context).pushReplacement<void, void>(_FadeRoute(BidLivePage(session: this))));
    // Keep the slider in its "done" state until the review page is gone.
    await Future<void>.delayed(const Duration(milliseconds: 700));
  }

  // 13
  void browseSimilar(BuildContext context) {
    _resolve(true);
    _popToOrigin(context);
  }

  void goHome(BuildContext context) {
    _resolve(true);
    Navigator.of(context).popUntil((r) => r.isFirst);
  }
}

/// What the address sheet (09) hands back.
sealed class CoAddressPick {
  const CoAddressPick();
}

class CoPickSaved extends CoAddressPick {
  const CoPickSaved(this.address);
  final CoAddress address;
}

/// "Use my current location", "Add new address" or the search field → map pin (10).
class CoPickNew extends CoAddressPick {
  const CoPickNew();
}

/// Fade-through replacement for 13 (same motion as `fadePage`, but not swipe-dismissable).
class _FadeRoute extends PageRouteBuilder<void> {
  _FadeRoute(Widget page)
    : super(
        transitionDuration: const Duration(milliseconds: 360),
        reverseTransitionDuration: const Duration(milliseconds: 260),
        pageBuilder: (_, _, _) => page,
        transitionsBuilder: (_, a, _, child) {
          final c = CurvedAnimation(parent: a, curve: const Cubic(0.22, 1, 0.36, 1));
          return FadeTransition(
            opacity: c,
            child: ScaleTransition(scale: Tween(begin: 0.98, end: 1.0).animate(c), child: child),
          );
        },
      );
}
