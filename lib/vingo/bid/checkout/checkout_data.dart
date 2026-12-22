/// Copy, demo addresses and fees for the bid checkout (Figma "Dev handoff - Final Events",
/// frames 09–13: 1553:32792 · 1553:33087 · 1553:33180 · 1553:33243 · 1553:33326).
library;

import 'package:flutter/widgets.dart';

import '../../theme.dart';

// ── Handoff colours that theme.dart doesn't carry yet ─────────────────────
// (vg/color/border-default, text-tertiary, icon-tertiary, scrim). Recommended for VC; kept local
// so this area doesn't edit the shared theme.
abstract final class CoC {
  static Color get border => VTheme.pick(const Color(0xFFD1D1D1), const Color(0xFF3A3A41)); // vg/color/border-default (form/field-stroke)
  static Color get text3 => VTheme.pick(const Color(0xFF8C8C8C), const Color(0xFF8E8E98)); // vg/color/text-tertiary
  static Color get icon3 => VTheme.pick(const Color(0xFFBABABA), const Color(0xFF5C5C66)); // muted icon stroke (search pin, row chevrons) → icon/tertiary
  static Color get scrim => VTheme.pick(const Color(0x731A1A1A), const Color(0x73000000)); // bg/inverse @ 45 % (sheet/scrim → black)
}

/// Elevation/3 Floating (sheets, floating map controls, pin head). Dark: Dark/Elevation 3 Floating.
List<BoxShadow> get coFloating => VTheme.pick(_coFloating, VShadow.darkElevation3);
const _coFloating = [
  BoxShadow(color: Color(0x1A000000), offset: Offset(0, 4), blurRadius: 12),
  BoxShadow(color: Color(0x29000000), offset: Offset(0, 12), blurRadius: 40),
];

// ── Assets ────────────────────────────────────────────────────────────────
abstract final class CoAsset {
  static const arrowLeft = 'assets/vingo/bid/co_ic_arrow_left.svg';
  static const plus = 'assets/vingo/bid/co_ic_plus.svg';
  static const pin = 'assets/vingo/bid/co_ic_pin.svg';
  static const chevron = 'assets/vingo/common/ic_chevron_right.svg';
  static const check3d = 'assets/vingo/bid/co_3d_check.png';
  static const pin3d = 'assets/vingo/bid/co_3d_pin.png';
  static const truck3d = 'assets/vingo/bid/co_3d_truck.png';
  static const shield3d = 'assets/vingo/bid/co_3d_shield.png';
}

// ── Addresses ─────────────────────────────────────────────────────────────
/// A place picked on the map (frame 10 sheet: title + one-line address).
class CoLocality {
  const CoLocality(this.area, this.line, this.short);
  final String area; // "Chikkabellandur"
  final String line; // "Gunjur Rd, Chikkabellandur, Bengaluru, Karnataka 560035"
  final String short; // "Gunjur Rd, Chikkabellandur, Bengaluru 560035" (frame 11 "Deliver to")
}

/// "Use my current location" / the pin's starting point.
const coCurrentLocation = CoLocality(
  'Chikkabellandur',
  'Gunjur Rd, Chikkabellandur, Bengaluru, Karnataka 560035',
  'Gunjur Rd, Chikkabellandur, Bengaluru 560035',
);

/// Where the pin lands when the map is panned away from the current location (demo reverse-geocode).
const coNearby = [
  coCurrentLocation,
  CoLocality('Bellandur', 'Outer Ring Rd, Bellandur, Bengaluru, Karnataka 560103', 'Outer Ring Rd, Bellandur, Bengaluru 560103'),
  CoLocality('Varthur', 'Varthur Main Rd, Varthur, Bengaluru, Karnataka 560087', 'Varthur Main Rd, Varthur, Bengaluru 560087'),
  CoLocality('Carmelaram', 'Sarjapur Rd, Carmelaram, Bengaluru, Karnataka 560035', 'Sarjapur Rd, Carmelaram, Bengaluru 560035'),
  CoLocality('Kaikondrahalli', 'Kasavanahalli Rd, Kaikondrahalli, Bengaluru, Karnataka 560035', 'Kasavanahalli Rd, Kaikondrahalli, Bengaluru 560035'),
  CoLocality('Doddakannelli', 'Doddakannelli Rd, Doddakannelli, Bengaluru, Karnataka 560035', 'Doddakannelli Rd, Doddakannelli, Bengaluru 560035'),
];

const coAddressLabels = ['Home', 'Shop', 'Other'];

/// A saved delivery address (frame 11 form → frame 12 "Deliver to · Home").
class CoAddress {
  const CoAddress({
    required this.label,
    required this.house,
    required this.building,
    required this.street,
    required this.city,
    required this.pin,
  });
  final String label, house, building, street, city, pin;

  /// "402, Gayathri Complex, Sri Balaji Monarca, Gunjur Rd, Bengaluru 560035"
  String get full => [house, building, street, '$city $pin'].where((s) => s.trim().isNotEmpty).join(', ');
}

/// Frame 11's prefilled demo values (and frame 12's address).
const coDemoAddress = CoAddress(
  label: 'Home',
  house: '402',
  building: 'Gayathri Complex',
  street: 'Sri Balaji Monarca, Gunjur Rd',
  city: 'Bengaluru',
  pin: '560035',
);

/// Addresses saved this session. Frame 09 shows the empty state ("You haven't saved an address
/// yet."); after the first "Save address" the next checkout lists it and goes straight to review.
final ValueNotifier<List<CoAddress>> coSavedAddresses = ValueNotifier(const []);

// ── Fees & copy ───────────────────────────────────────────────────────────
const coDeliveryFee = 249; // shown struck through, delivery is free
const coPlacingDelay = Duration(milliseconds: 900);

abstract final class CoCopy {
  // 09
  static const sheetTitle = 'Select delivery address';
  static const search = 'Search for area, street name…';
  static const useCurrent = 'Use my current location';
  static const addNew = 'Add new address';
  static const saved = 'Saved addresses';
  static const noSaved = 'You haven’t saved an address yet.';
  // 10
  static const tipTitle = 'Your order will be delivered here';
  static const tipLine = 'Move the pin to change location';
  static const useCurrentPill = 'Use current location';
  static const confirm = 'Confirm location';
  // 11
  static const detailsTitle = 'Address details';
  static const deliverTo = 'Deliver to';
  static const change = 'Change';
  static const house = 'House / Flat no.';
  static const building = 'Building / Society';
  static const street = 'Street';
  static const saveAs = 'Save address as';
  static const save = 'Save address';
  // 12
  static const reviewTitle = 'Review your bid';
  static const yourBid = 'Your bid';
  static const edit = 'Edit';
  static const delivery = 'Delivery';
  static const pickupTitle = 'Vingo picks up from the seller';
  static const pickupLine = 'Our team verifies it, then ships it to you';
  static const priceBreakdown = 'Price breakdown';
  static const free = 'Free';
  static const total = 'Total if accepted';
  static const acceptTitle = 'The seller has to accept your bid first';
  static const acceptLine = 'Once accepted, you’ll have 24 hours to pay. Nothing is charged before that.';
  static const slide = 'Slide to place bid';
  static const placing = 'Placing your bid…';
  // 13
  static const liveTitle = 'Your bid is live';
  static const whatNow = 'What happens now';
  static const browse = 'Browse similar items';
  static const goHome = 'Go Home';
}
