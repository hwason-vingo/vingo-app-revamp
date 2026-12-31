/// Tokens for the failure and loading states — Figma "Dev handoff · Failure states" (light, 2682:7954)
/// and its dark twin (2738:*), file 5O9okqX3nC2RU5GPTQ0YRO, collection "States". Light values are the
/// light page, dark values the dark page; names follow the Figma variable paths (`states/...`).
///
/// Every colour is a getter on [VTheme], like the rest of lib/vingo, so the states repaint with the
/// app when the Dark mode switch flips.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../theme.dart';

// ── Colour ───────────────────────────────────────────────────────────────
abstract final class StC {
  // states/page/*
  static Color get pageBg => VC.white; // #FFFFFF / #0F0F11
  static Color get washPurple => VTheme.pick(const Color(0xFFCDBBF7), const Color(0xFF6143A3)); // page/wash
  static Color get washYellow => VTheme.pick(const Color(0xFFFFE97F), const Color(0xFF7D6912)); // page/wash-drops

  // states/skeleton/*
  static Color get skeletonBase => VTheme.pick(const Color(0xFFE8E8E8), const Color(0xFF242428));
  static Color get skeletonShine => VTheme.pick(const Color(0xFFF2F2F2), const Color(0xFF2E2E33));
  static Color get skeletonOnColour => VTheme.pick(const Color(0x8CFFFFFF), const Color(0x1AFFFFFF)); // white 55 % / 10 %

  // states/message/*
  static Color get title => VC.ink; // #1A1A1A / #F5F5F7
  static Color get body => VC.text2; // #5E5E5E / #B4B4BD
  static Color get link => VC.ink;

  // vg/color/bg-action + text-inverse (dark buttons: CTA tone Dark, Button Primary)
  static Color get actionBg => VC.ink; // #1A1A1A / #F5F5F7
  static Color get actionFg => VC.white; // #FFFFFF / #0F0F11

  // cta/primary (yellow): solid in light, accent → soft gradient in dark; ink label in both.
  static const ctaYellow = VC.yellow500;
  static const ctaYellowFg = VC.onLightColour;
  static const ctaYellowDarkFrom = Color(0xFFD8C042); // accent/yellow
  static const ctaYellowDarkTo = Color(0xFFECE3A3); // soft/yellow

  // states/inline/*
  static Color get inlineBg => VTheme.pick(const Color(0xFFEEE8FC), const Color(0xFF271C3A));
  static Color get inlineIconBg => VTheme.pick(const Color(0xFFFFFFFF), const Color(0xFF3D2C63));
  static Color get inlineIconFg => VTheme.pick(const Color(0xFF420F8E), const Color(0xFFC0B2EF));

  // states/notice/*
  static Color get noticeBg => VTheme.pick(const Color(0xFFFFFFFF), const Color(0xFF242428));
  static Color get offlineIconBg => VTheme.pick(const Color(0xFF1A1A1A), const Color(0xFFF5F5F7));
  static Color get offlineIconFg => VTheme.pick(const Color(0xFFFFFFFF), const Color(0xFF0F0F11));
  static Color get onlineIconBg => VTheme.pick(const Color(0xFFB5F0D9), const Color(0xFF164C28));
  static Color get onlineIconFg => VTheme.pick(const Color(0xFF00681C), const Color(0xFF6CF394));
  static Color get liveIconBg => VTheme.pick(const Color(0xFFFFF4BF), const Color(0xFF5D530E));
  static Color get liveIconFg => VTheme.pick(const Color(0xFF997400), const Color(0xFFD8C042));
  static Color get errorIconBg => VTheme.pick(const Color(0xFFFFC9C3), const Color(0xFF5F272A));
  static Color get errorIconFg => VTheme.pick(const Color(0xFF990000), const Color(0xFFF19B9A));

  // states/photo/*
  static Color get photoBg => VTheme.pick(const Color(0xFFF2F2F2), const Color(0xFF242428));
  static Color get photoIcon => VTheme.pick(const Color(0xFF8C8C8C), const Color(0xFF8E8E98));

  // states/bid-locked/*
  static Color get lockedBg => VTheme.pick(const Color(0xFFE8E8E8), const Color(0xFF242428));
  static Color get lockedFg => VTheme.pick(const Color(0xFF5E5E5E), const Color(0xFFB4B4BD));
  static Color get lockedStatusIcon => VTheme.pick(const Color(0xFF997400), const Color(0xFFD8C042)); // icon/warning

  // states/sheet/*
  static Color get sheetBg => VTheme.pick(const Color(0xFFFFFFFF), const Color(0xFF1A1A1D));
  static Color get scrim => VTheme.pick(const Color(0x66000000), const Color(0xA3000000)); // black 40 % / 64 %
  static Color get grabber => VTheme.pick(const Color(0xFF1A1A1A), const Color(0xFF5C5C66));

  /// vg/veil/white-10: the 1 px edge dark surfaces get instead of a shadow. Transparent in light.
  static Color get veil => VTheme.pick(const Color(0x00FFFFFF), const Color(0x1AFFFFFF));

  /// Search field on Search · No results (Home/Search bar fill; dark = raised surface).
  static Color get searchBg => VTheme.pick(const Color(0xFFFFFFFF), const Color(0xFF1A1A1D));
  static Color get searchText => VTheme.pick(const Color(0xFF171B24), const Color(0xFFF5F5F7));
}

// ── Size ─────────────────────────────────────────────────────────────────
/// states/size/* and the component paddings, in the 402 × 874 frame.
abstract final class StSize {
  static const artPage = 200.0, artSheet = 148.0, artSection = 120.0;
  static const bodyWidth = 306.0, titleWidth = 342.0;
  static const gapArt = 24.0, gapText = 8.0, padX = 20.0;
  static const ctaWidth = 362.0, ctaHeight = 56.0, spinner = 20.0;
  static const linkGap = 18.0, linkHit = 44.0; // Page actions: link 18 below the CTA, 44 pt hit area
  static const noticeHeight = 56.0, noticeChip = 36.0, noticeGap = 10.0, noticePadX = 10.0;
  static const noticeAboveNav = 8.0, noticeAboveIndicator = 16.0;
  static const sheetRadius = 32.0;
  static const wash = 371.0; // Page background wash height

  // Message positions in the frame (Message top y, Actions top y)
  static const messageTop = 236.0, actionsTop = 744.0;

  // Skeletons
  static const lineRadius = 999.0, cardRadius = 16.0, photoRadius = 20.0, bannerRadius = 24.0;
}

// ── Motion ───────────────────────────────────────────────────────────────
abstract final class StMotion {
  /// "Try again" keeps the CTA in Loading for at least this long, so it never flickers.
  static const minLoading = Duration(milliseconds: 600);

  /// Automatic retries: 1 s, 2 s, 4 s, then stop and show the state.
  static const retries = [Duration(seconds: 1), Duration(seconds: 2), Duration(seconds: 4)];

  /// Notice: slides up 24 and fades in, 280 ms ease-out. Back online hides after 2 s, Error after 4 s.
  static const noticeIn = VMotion.base;
  static const noticeRise = 24.0;
  static const backOnlineHide = Duration(seconds: 2), errorHide = Duration(seconds: 4);

  /// Message: art fades in and rises 12 over 420 ms; the text follows 60 ms later.
  static const textDelay = Duration(milliseconds: 60);

  /// CTA spinner: one turn every 900 ms, linear.
  static const spin = Duration(milliseconds: 900);

  /// Skeleton shimmer: one band sweeps the screen in 1400 ms (linear), then pauses 200 ms.
  static const sweep = Duration(milliseconds: 1400), sweepPause = Duration(milliseconds: 200);

  /// Skeletons appear only after 200 ms and stay at least 400 ms; content cross-fades in 180 ms.
  static const skeletonDelay = Duration(milliseconds: 200), skeletonMin = Duration(milliseconds: 400);
  static const contentIn = VMotion.fast;

  /// Past 10 s a load becomes Taking too long (whole screen) or Inline retry (one section).
  static const tooLong = Duration(seconds: 10);

  /// Checking payment cannot be dismissed for the first 60 s.
  static const paymentLock = Duration(seconds: 60);
}

// ── Shadow ───────────────────────────────────────────────────────────────
abstract final class StShadow {
  /// Notice, bid-bar status pill and yellow CTA: `0 10 14 #1A1A1A1F, 0 2 3 #1A1A1A0F`;
  /// dark = `0 2 4 #00000066, 0 12 16 #0000008C`.
  static List<BoxShadow> get floating => VTheme.pick(_floating, _floatingDark);
  static const _floating = [
    BoxShadow(color: Color(0x1F1A1A1A), offset: Offset(0, 10), blurRadius: 14),
    BoxShadow(color: Color(0x0F1A1A1A), offset: Offset(0, 2), blurRadius: 3),
  ];
  static const _floatingDark = [
    BoxShadow(color: Color(0x66000000), offset: Offset(0, 2), blurRadius: 4),
    BoxShadow(color: Color(0x8C000000), offset: Offset(0, 12), blurRadius: 16),
  ];

  /// Failure sheet: `0 -4 12 #0000001F`; dark `0 -8 20 #00000099`.
  static List<BoxShadow> get sheet => VTheme.pick(
    const [BoxShadow(color: Color(0x1F000000), offset: Offset(0, -4), blurRadius: 12)],
    const [BoxShadow(color: Color(0x99000000), offset: Offset(0, -8), blurRadius: 20)],
  );

  /// Search field (Home/Search bar effect).
  static List<BoxShadow> get search => VShadow.search;
}

// ── Assets ───────────────────────────────────────────────────────────────
abstract final class StAsset {
  static const _d = 'assets/vingo/states';

  // States 3D/* (600 × 600 PNG @3x, transparent); the same art serves light and dark (Figma 3057:4797).
  // Category screens use the category-gradient versions instead: CategoryDef.failedArt / noResultsArt.
  static const offline = '$_d/3d_offline.png';
  static const error = '$_d/3d_error.png';
  static const maintenance = '$_d/3d_maintenance.png';
  static const slow = '$_d/3d_slow.png';
  static const noResults = '$_d/3d_no_results.png';
  static const payment = '$_d/3d_payment.png';
  static const server = '$_d/3d_server.png';
  static const bid = '$_d/3d_bid.png';
  static const gone = '$_d/3d_gone.png';
  static const location = '$_d/3d_location.png';
  static const photo = '$_d/3d_photo.png';
  static const alert = '$_d/3d_alert.png';

  // Icons (1.75 stroke, #1A1A1A; tinted with a token through VSvg)
  static const wifiOff18 = '$_d/ic_wifi_off_18.svg';
  static const wifi18 = '$_d/ic_wifi_18.svg';
  static const spinner18 = '$_d/ic_spinner_18.svg';
  static const alert18 = '$_d/ic_alert_18.svg';
  static const clock18 = '$_d/ic_clock_18.svg';
  static const refresh18 = '$_d/ic_refresh_18.svg';
  static const spinner20 = '$_d/ic_spinner_20.svg';
  static const alert22 = '$_d/ic_alert_22.svg';
  static const imageOff24 = '$_d/ic_image_off.svg';
  static const imageOff28 = '$_d/ic_image_off_28.svg';
  static const imageOff40 = '$_d/ic_image_off_40.svg';
  static const close18 = '$_d/ic_close_18.svg';
  static const arrowLeft20 = '$_d/ic_arrow_left_20.svg';

  /// Solid photo/bg tiles, used as the photo of a card whose image failed (so the card keeps its
  /// Trending tab and likes pill).
  static String get photoFallback => VTheme.pick('$_d/photo_fallback.png', '$_d/photo_fallback_dark.png');

  static const logo = 'assets/vingo/header/logo.svg';
}

// ── Gradients ────────────────────────────────────────────────────────────
/// A CSS `linear-gradient(<angle>deg, …)` (Figma exports gradients this way): the line runs through
/// the centre at [angle] (0 = to top, 90 = to right) and is long enough for the corners to hit the
/// first and last stop.
class CssLinearGradient extends Gradient {
  const CssLinearGradient({required this.angle, required super.colors, super.stops});
  final double angle;

  @override
  Shader createShader(Rect rect, {TextDirection? textDirection}) {
    final a = angle * math.pi / 180;
    final d = Offset(math.sin(a), -math.cos(a));
    final len = (rect.width * d.dx).abs() + (rect.height * d.dy).abs();
    final half = d * (len / 2);
    final s = stops ?? [for (var i = 0; i < colors.length; i++) i / (colors.length - 1)];
    return ui.Gradient.linear(rect.center - half, rect.center + half, colors, [for (final v in s) v.clamp(0.0, 1.0)]);
  }

  @override
  Gradient withOpacity(double opacity) => CssLinearGradient(
    angle: angle,
    colors: [for (final c in colors) c.withValues(alpha: c.a * opacity)],
    stops: stops,
  );

  @override
  Gradient scale(double factor) =>
      CssLinearGradient(angle: angle, colors: [for (final c in colors) Color.lerp(null, c, factor)!], stops: stops);
}

/// Vertical fade of [c] through the given alphas (top → bottom).
LinearGradient stFade(Color c, List<double> alphas, List<double> stops) => LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [for (final a in alphas) c.withValues(alpha: a)],
  stops: stops,
);

/// The dark yellow CTA fill: `linear-gradient(153deg, accent/yellow 8 %, soft/yellow 92 %)`.
const stCtaYellowDark = CssLinearGradient(
  angle: 153.056,
  colors: [StC.ctaYellowDarkFrom, StC.ctaYellowDarkTo],
  stops: [0.0833, 0.9167],
);

// ── Dark edge ────────────────────────────────────────────────────────────
/// The bright top hairline of a raised dark surface (Figma inner shadow `0 1 0 #FFFFFF1A`), drawn
/// inside [radius]. Paints nothing in light mode.
class StTopEdge extends StatelessWidget {
  const StTopEdge({super.key, required this.radius, required this.child});
  final BorderRadius radius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!VTheme.dark) return child;
    return CustomPaint(foregroundPainter: _TopEdgePainter(radius, VEdge.floating), child: child);
  }
}

class _TopEdgePainter extends CustomPainter {
  _TopEdgePainter(this.radius, this.color);
  final BorderRadius radius;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final r = radius.toRRect(Offset.zero & size);
    final band = Path.combine(PathOperation.difference, Path()..addRRect(r), Path()..addRRect(r.shift(const Offset(0, 1))));
    canvas.drawPath(band, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_TopEdgePainter old) => old.radius != radius || old.color != color;
}
