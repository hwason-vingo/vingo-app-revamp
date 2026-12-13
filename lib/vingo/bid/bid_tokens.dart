/// Values the bid flow frames ("Dev handoff - Final Events", 1553:30270 …) name but that are not
/// (yet) in lib/vingo/theme.dart. Kept here so the PDP doesn't hard-code them inline; candidates to
/// move into `VC` / `VFont` / `VShadow`.
library;

import 'package:flutter/widgets.dart';

import '../theme.dart';

abstract final class BidC {
  /// vg/color/border-default (#D1D1D1) — chips, dividers, ruler ticks.
  static const border = Color(0xFFD1D1D1);

  /// vg/color/text-tertiary as used in these frames (#8C8C8C).
  static const text3 = Color(0xFF8C8C8C);

  /// vg/brand/red-500 in the bid frames (#FF4C36; theme.dart's VC.red500 is #FF5A47).
  static const red500 = Color(0xFFFF4C36);

  /// vg/brand/red-100 ("Live" pill).
  static const red100 = Color(0xFFFFC9C3);

  /// Sheet scrim: vg/color/bg-inverse at 45 %.
  static const sheetScrim = Color(0x731A1A1A);

  /// Reactions scrim: white at 62 % (#FFFFFF9E); full-screen burst: white at 72 %.
  static const reactScrim = 0.62;
  static const burstScrim = 0.72;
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
  /// Elevation/3 Floating.
  static const floating = [
    BoxShadow(color: Color(0x29000000), offset: Offset(0, 12), blurRadius: 40),
    BoxShadow(color: Color(0x1A000000), offset: Offset(0, 4), blurRadius: 12),
  ];
}

/// Asset paths (assets/vingo/bid + reused assets/vingo/common).
abstract final class BidAssets {
  static const _b = 'assets/vingo/bid';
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
    child: Image.asset(asset, width: size, height: size, fit: BoxFit.cover, filterQuality: FilterQuality.medium),
  );
}

/// 1 px divider (vg/color/border-default).
class BidDivider extends StatelessWidget {
  const BidDivider({super.key});
  @override
  Widget build(BuildContext context) => const SizedBox(
    height: 1,
    width: double.infinity,
    child: ColoredBox(color: BidC.border),
  );
}
