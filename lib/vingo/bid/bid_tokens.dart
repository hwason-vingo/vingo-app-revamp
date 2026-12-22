/// Values the bid flow frames ("Dev handoff - Final Events", 1553:30270 …) name but that are not
/// (yet) in lib/vingo/theme.dart. Kept here so the PDP doesn't hard-code them inline; candidates to
/// move into `VC` / `VFont` / `VShadow`.
library;

import 'package:flutter/widgets.dart';

import '../theme.dart';
import 'dark_paint.dart';

abstract final class BidC {
  /// vg/color/border-default (#D1D1D1) — chips, dividers, ruler ticks.
  static Color get border => VTheme.pick(const Color(0xFFD1D1D1), const Color(0xFF3A3A41));

  /// vg/color/text-tertiary as used in these frames (#8C8C8C).
  static Color get text3 => VTheme.pick(const Color(0xFF8C8C8C), const Color(0xFF8E8E98));

  /// vg/brand/red-500 in the bid frames (#FF4C36) — bg/live, unchanged in dark.
  static const red500 = Color(0xFFFF4C36);

  /// vg/brand/red-100 ("Live" pill) — bg/live-subtle.
  static Color get red100 => VTheme.pick(const Color(0xFFFFC9C3), const Color(0xFF371B1A));

  /// Sheet scrim: vg/color/bg-inverse at 45 % (sheet/scrim #1A1A1A → #000000, same opacity).
  static Color get sheetScrim => VTheme.pick(const Color(0x731A1A1A), const Color(0x73000000));

  /// Reactions scrim: white at 62 % (#FFFFFF9E); full-screen burst: white at 72 %.
  static const reactScrim = 0.62;
  static const burstScrim = 0.72;

  /// PDP trust cards (Guaranteed by Vingo, Verification rail, Meet the seller) — 2080:2516 / 2080:2541.
  static Color get cardInk => VTheme.pick(const Color(0xFF171B24), const Color(0xFFF5F5F7)); // text/primary
  static Color get cardMuted => VTheme.pick(const Color(0xFF5A616F), const Color(0xFFB4B4BD)); // text/secondary
  static Color get cardBorder => VTheme.pick(const Color(0xFFE9ECF0), const Color(0xFF2E2E33)); // border/default → border/subtle
  static Color get successSurface => VTheme.pick(const Color(0xFFECFDF3), const Color(0xFF0F2E1C)); // feedback/success-surface → bg/trust-subtle
  static Color get verifyBg => VTheme.pick(const Color(0xFFECE4FB), const Color(0xFF271C3A)); // verify-rail/bg
  static Color get verifyTitle => VTheme.pick(const Color(0xFF693CB6), const Color(0xFFE5D8FB)); // verify-rail/title
  static Color get sellerAvatarText => VTheme.pick(const Color(0xFF0A6BB5), const Color(0xFFD1E4FC)); // brand/blue/on-surface → soft/blue
  static const videoControl = Color(0x66000000); // functional-video/control-bg (unchanged)
  static const infoBorder = Color(0xFF84CAFF); // functional/info-200 (condition chip) — no dark token yet
  static const blueAccent = Color(0xFF31A7FE); // brand/blue/accent (unchanged)
  static Color get addressBg => VTheme.pick(const Color(0x66E5D6FC), const Color(0x66271C3A)); // delivery address row (surface/tint/purple @ 40 %)
  static Color get deliveryFrom => VTheme.pick(const Color(0x66B5F0D9), const Color(0x660F2E1C)); // free-delivery row gradient start (tint/green @ 40 %)
  static Color get deliveryTo => VTheme.pick(const Color(0x66FAFBFC), const Color(0x661A1A1D)); // free-delivery row gradient end (bg/secondary @ 40 %)
}

/// Figma text styles used by the PDP (names follow the handoff).
abstract final class BidText {
  static TextStyle get heading => VFont.pjs(20, FontWeight.w600, VC.ink, height: 1.2, ls: -0.4); // Heading/Section
  static TextStyle get display => VFont.pjs(34, FontWeight.w700, VC.ink, height: 1.2, ls: -0.68); // Display/Large
  static TextStyle get title => VFont.pjs(24, FontWeight.w600, VC.ink, height: 1.2, ls: -0.48); // Title/Large
  static TextStyle get captionStrong => VFont.manrope(12, FontWeight.w700, VC.ink); // Caption/Strong
  static TextStyle get caption => VFont.manrope(12, FontWeight.w500, VC.text2); // Caption/Regular
  static TextStyle get bodySmall => VFont.manrope(13, FontWeight.w500, VC.text2); // Body/Small
  static TextStyle get bodySmallStrong => VFont.manrope(13, FontWeight.w700, VC.ink); // Body/Small Strong
  static TextStyle get bodyMediumStrong => VFont.manrope(14, FontWeight.w700, VC.ink); // Body/Medium Strong
  static TextStyle get card => VFont.onest(15, FontWeight.w600, VC.ink); // Heading/Card
  static TextStyle get button => VFont.onest(16, FontWeight.w600, VC.ink); // Label/Button
}

abstract final class BidShadow {
  /// Elevation/3 Floating (dark: Dark/Elevation 3 Floating).
  static List<BoxShadow> get floating => VTheme.pick(_floating, VShadow.darkElevation3);
  static const _floating = [
    BoxShadow(color: Color(0x29000000), offset: Offset(0, 12), blurRadius: 40),
    BoxShadow(color: Color(0x1A000000), offset: Offset(0, 4), blurRadius: 12),
  ];
}

/// Asset paths (assets/vingo/bid + reused assets/vingo/common).
abstract final class BidAssets {
  static const _b = 'assets/vingo/bid';
  static const condition = '$_b/ic_condition_package.svg';
  static const mapPin = '$_b/ph_map_pin.svg';
  static const caretDown = '$_b/ph_caret_down.svg';
  static const motorcycle = '$_b/ph_motorcycle.svg';
  static const handCoins = '$_b/ph_hand_coins.svg';
  static const caretRight16 = '$_b/ph_caret_right_16.svg';
  static const wallet = '$_b/ph_wallet.svg';
  static const shieldCheck24 = '$_b/ph_shield_check_24.svg';
  static const razorpay = '$_b/pay_razorpay.svg';
  static const payCred = '$_b/pay_cred.svg';
  static const payGpay = '$_b/pay_gpay.svg';
  static const payVisa = '$_b/pay_visa.svg';
  static const payMastercard = '$_b/pay_mastercard.svg';
  static const payPhonepe = '$_b/pay_phonepe.svg';
  static const payPaytm = '$_b/pay_paytm.svg';
  static const arrowLeft = '$_b/ic_arrow_left.svg';
  static const share = '$_b/ic_share.svg';
  static const heart = '$_b/ic_heart.svg';
  static const heartFill = '$_b/ic_heart_fill.svg';
  static const trophy = '$_b/ic_trophy.svg';
  static const chevron14 = '$_b/ic_chevron_right_14.svg';
  static const chevronMuted = '$_b/ic_chevron_right_muted.svg';
  static const verified = '$_b/ic_verified.svg';
  static const plus = '$_b/ic_plus.svg';
  static const arrowRight14 = '$_b/ic_arrow_right_14.svg';
  static const clock14 = '$_b/ic_clock_14.svg';
  static const sliders = 'assets/vingo/common/ic_sliders.svg';
  static const arrowRight = 'assets/vingo/common/ic_arrow_right.svg';

  // "Icon 3D/*" (cut from the Figma sprite sheets)
  static const phReceipt = '$_b/ph_receipt.svg';
  static const phTruck = '$_b/ph_truck.svg';
  static const phShieldCheck = '$_b/ph_shield_check.svg';
  static const phPackage = '$_b/ph_package.svg';
  static const phCaretRight = '$_b/ph_caret_right.svg';
  static const phPlay = '$_b/ph_play_fill.svg';
  static const phCornersOut = '$_b/ph_corners_out.svg';
  static const phStar = '$_b/ph_star_fill.svg';
  static const phCalendar = '$_b/ph_calendar_blank.svg';
  static const qcConnector = '$_b/qc_connector.svg';
  static const verifyThumb = '$_b/verify_thumb.png';
  static const functionalVideo = '$_b/functional_video.png';
  static const i3dCheck = '$_b/i3d_check.png';
  static const i3dTruck = '$_b/i3d_truck.png';
  static const i3dShield = '$_b/i3d_shield.png';
  static const i3dPin = '$_b/i3d_pin.png';
  static const i3dGavel = '$_b/i3d_gavel.png';
  static const i3dEye = '$_b/i3d_eye.png';
  static const i3dRet = '$_b/i3d_ret.png';
  static const i3dCard = '$_b/i3d_card.png';
  static const i3dHand = '$_b/i3d_handshake.png';

  static const similar = ['$_b/similar_1.jpg', '$_b/similar_2.jpg', '$_b/similar_3.jpg'];
}

/// "Icon 3D/*": a 3D illustration clipped to a circle.
class Icon3d extends StatelessWidget {
  const Icon3d(this.asset, {super.key, this.size = 32});
  final String asset;
  final double size;

  @override
  Widget build(BuildContext context) => ClipOval(
    child: Image.asset(icon3dFor(asset), width: size, height: size, fit: BoxFit.cover, filterQuality: FilterQuality.medium),
  );
}

/// 1 px divider (vg/color/border-default).
class BidDivider extends StatelessWidget {
  const BidDivider({super.key});
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 1,
    width: double.infinity,
    child: ColoredBox(color: BidC.border),
  );
}
