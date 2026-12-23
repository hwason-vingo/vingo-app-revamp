/// Building blocks of the end-of-bid screens (Figma section "06 · End of bid" 1760:1555):
/// EOB hero (1760:1772), Eyebrow (1760:1796), Info chip (1760:1810), the gloss CTA, the
/// "Still want one?" rail and the halo (glow + three rings) behind the hero.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../bid/bid_models.dart';
import '../../bid/dark_paint.dart';
import '../../theme.dart';
import '../../widgets/gloss.dart';
import '../../widgets/primitives.dart';
import '../drop_card.dart' show DropArt;
import '../events_ui.dart' show InkGlass;
import 'eob_data.dart';

const _ev = 'assets/vingo/events';

/// How the drop ended for you: won (#1, paid), next in line (#2), lost (#3+).
enum EobOutcome { won, line, lost }

/// CSS `linear-gradient(<deg>, …)` — Flutter's [LinearGradient] works in alignment space, which
/// skews angles on non-square boxes; this one lays the gradient line out in pixels like CSS.
class CssGradient extends LinearGradient {
  const CssGradient(this.deg, {required super.colors, super.stops});
  final double deg;

  @override
  Shader createShader(Rect rect, {TextDirection? textDirection}) {
    final a = deg * math.pi / 180;
    final dir = Offset(math.sin(a), -math.cos(a));
    final half = (rect.width * math.sin(a).abs() + rect.height * math.cos(a).abs()) / 2;
    final c = rect.center;
    return ui.Gradient.linear(c - dir * half, c + dir * half, colors, stops);
  }
}

/// Per-outcome colours and art (events/eob/* variables).
class EobStyle {
  const EobStyle._({
    required this.bg,
    required this.glow,
    required this.rings,
    required this.rim,
    required this.rimStops,
    required this.heroShadow,
  });

  final List<Color> bg; // page wash, 130.5°, stops 0 / 55 / 100
  final String glow;
  final List<String> rings; // 268, 312, 360 (dotted, png)
  final List<Color> rim;
  final List<double> rimStops;
  final Color heroShadow;

  static const _rimStops = [0.0, 0.2, 0.46, 0.68, 1.0];

  static EobStyle of(EobOutcome o) => VTheme.dark ? _dark(o) : _light(o);

  /// "Dev handoff · Events dark mode" 06 · End of bid: eob/bg-*, metals, glow + ring tints.
  static EobStyle _dark(EobOutcome o) => switch (o) {
    EobOutcome.won => const EobStyle._(
      // Revised dark page: violet wash (painted by [EobWash]), bright gold rim FFF6D0.
      bg: [Color(0xFF7A3FF2), Color(0xFF241052), Color(0xFF0F0F11)],
      glow: '$_ev/won_gold_glow_dark.svg',
      rings: ['$_ev/won_ring1_dark.svg', '$_ev/won_ring2_dark.svg', '$_ev/won_ring3_dark.png'],
      rim: [Color(0xFFFFF6D0), Color(0xFFFFF6D0), Color(0xFFFFF6D0), Color(0xFFFFF6D0), Color(0xFFFFF6D0)],
      rimStops: _rimStops,
      heroShadow: Color(0x59A06A08),
    ),
    EobOutcome.line => const EobStyle._(
      bg: [Color(0xFF373737), Color(0xFF171717), Color(0xFF0F0F11)],
      glow: '$_ev/line_glow_dark.svg',
      rings: ['$_ev/line_ring1_dark.svg', '$_ev/line_ring2_dark.svg', '$_ev/line_ring3_dark.png'],
      rim: [Color(0xFFFFFFFF), Color(0xFFD2D2D2), Color(0xFF4E4E4E), Color(0xFFE4E4E4), Color(0xFF373737)],
      rimStops: [0, 0.3, 0.55, 0.75, 1],
      heroShadow: Color(0x66000000),
    ),
    EobOutcome.lost => const EobStyle._(
      bg: [Color(0xFF5F272A), Color(0xFF211111), Color(0xFF0F0F11)],
      glow: '$_ev/lost_glow_dark.svg',
      rings: ['$_ev/lost_ring1_dark.svg', '$_ev/lost_ring2_dark.svg', '$_ev/lost_ring3_dark.png'],
      rim: [Color(0xFFFAD1D2), Color(0xFFF5BABC), Color(0xFF934447), Color(0xFFF8CBCC), Color(0xFF934447)],
      rimStops: _rimStops,
      heroShadow: Color(0x59934447),
    ),
  };

  static EobStyle _light(EobOutcome o) => switch (o) {
    EobOutcome.won => const EobStyle._(
      bg: [Color(0xFFFFE280), Color(0xFFFFF4CC), Color(0xFFFFFDF5)],
      glow: '$_ev/won_gold_glow.svg',
      rings: ['$_ev/won_ring1.svg', '$_ev/won_ring2.svg', '$_ev/won_ring3.png'],
      rim: [Color(0xFFFFF4C8), Color(0xFFF8D467), Color(0xFFC58A12), Color(0xFFFCE08C), Color(0xFFA06A08)],
      rimStops: _rimStops,
      heroShadow: Color(0x59A06A08),
    ),
    EobOutcome.line => const EobStyle._(
      bg: [Color(0xFFEAE7E1), Color(0xFFF4F2EE), Color(0xFFFCFBF9)],
      glow: '$_ev/line_glow.svg',
      rings: ['$_ev/line_ring1.svg', '$_ev/line_ring2.svg', '$_ev/line_ring3.png'],
      rim: [Color(0xFFFFFFFF), Color(0xFFD9D6D1), Color(0xFF9E9991), Color(0xFFEDEBE5), Color(0xFF8C8780)],
      rimStops: [0, 0.3, 0.55, 0.75, 1],
      heroShadow: Color(0x3840382E),
    ),
    EobOutcome.lost => const EobStyle._(
      bg: [Color(0xFFFFCFC6), Color(0xFFFFEEEA), Color(0xFFFFFBFA)],
      glow: '$_ev/lost_glow.svg',
      rings: ['$_ev/lost_ring1.svg', '$_ev/lost_ring2.svg', '$_ev/lost_ring3.png'],
      rim: [Color(0xFFFFE9DF), Color(0xFFF3B9A1), Color(0xFFB6604A), Color(0xFFF7CAB8), Color(0xFF8E4A36)],
      rimStops: _rimStops,
      heroShadow: Color(0x598E4A36),
    ),
  };

  Gradient get wash => CssGradient(130.5, colors: bg, stops: const [0, 0.55, 1]);
}

/// Full-bleed page wash.
class EobWash extends StatelessWidget {
  const EobWash({super.key, required this.outcome});
  final EobOutcome outcome;

  @override
  Widget build(BuildContext context) {
    if (VTheme.dark && outcome == EobOutcome.won) return const CustomPaint(painter: VioletWashPainter(), child: SizedBox.expand());
    return DecoratedBox(decoration: BoxDecoration(gradient: EobStyle.of(outcome).wash), child: const SizedBox.expand());
  }
}

/// Dark won wash (Dev handoff · Events dark mode, "You bagged it"): violet 7A3FF2 → 4F22B5 26 →
/// 241052 52 → 110D1E 76 → 0F0F11 down the 874-tall frame, a blue glow top left and a pink
/// glow top right.
class VioletWashPainter extends CustomPainter {
  const VioletWashPainter({this.height = 874});

  /// Height the vertical ramp spans (the frame; sheets pass their own).
  final double height;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final ramp = Rect.fromLTWH(0, 0, size.width, height);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF7A3FF2), Color(0xFF4F22B5), Color(0xFF241052), Color(0xFF110D1E), Color(0xFF0F0F11)],
          stops: [0, 0.26, 0.52, 0.76, 1],
        ).createShader(ramp),
    );
    final k = height / 874;
    void glow(Offset c, double rx, double ry, List<Color> colors, List<double> stops) {
      canvas
        ..save()
        ..translate(c.dx, c.dy)
        ..scale(rx / ry, 1)
        ..drawCircle(
          Offset.zero,
          ry,
          Paint()..shader = RadialGradient(colors: colors, stops: stops).createShader(Rect.fromCircle(center: Offset.zero, radius: ry)),
        )
        ..restore();
    }

    glow(Offset(0, 77 * k), 201 * size.width / 402, 257 * k, const [Color(0x4D5AC8FF), Color(0x005AC8FF)], const [0, 1]);
    glow(Offset(size.width * 381.9 / 402, 27.3 * k), 201 * size.width / 402, 273 * k,
        const [Color(0x61FF7AC6), Color(0x1AFF7AC6), Color(0x00FF7AC6)], const [0, 0.5, 1]);
  }

  @override
  bool shouldRepaint(VioletWashPainter old) => old.height != height;
}

/// Gradient-filled text (₹836 on the won sheets).
class GradientText extends StatelessWidget {
  const GradientText(this.text, {super.key, required this.style, required this.gradient, this.shadows});
  final String text;
  final TextStyle style;
  final Gradient gradient;
  final List<Shadow>? shadows;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      // The white emboss line sits under the fill.
      if (shadows != null) Text(text, style: style.copyWith(shadows: shadows, color: const Color(0x00000000))),
      ShaderMask(
        blendMode: BlendMode.srcIn,
        shaderCallback: gradient.createShader,
        child: Text(text, style: style.copyWith(color: VC.onColour)),
      ),
    ],
  );
}

/// "₹836" display amount: Plus Jakarta Sans Bold 56, gold #E7B238 → #A06A08 → #5E4100.
class GoldAmount extends StatelessWidget {
  const GoldAmount(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => GradientText(
    text,
    style: VFont.pjs(56, FontWeight.w700, VC.ink, height: 1.1, ls: -1.12),
    gradient: const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFFE7B238), Color(0xFFA06A08), Color(0xFF5E4100)],
    ),
    shadows: const [Shadow(color: Color(0xE6FFFFFF), offset: Offset(0, 1))],
  );
}

// ── Hero card ─────────────────────────────────────────────────────────────

/// The drop card at 73 % (189.9 × 268.4, radius 21.5) inside a 3 pt metal rim. [pill] is the
/// result pill (static [EobPill], or the won roll); [sweep] (0…1) runs a white sheen band across.
class EobHeroCard extends StatelessWidget {
  const EobHeroCard({
    super.key,
    required this.outcome,
    required this.pill,
    this.sweep,
    this.onShare,
    this.item = kEobItem,
  });

  static const w = 189.9, h = 268.392, radius = 21.522;

  final EobOutcome outcome;
  final Widget pill;
  final double? sweep;
  final VoidCallback? onShare;
  final EobItem item;

  @override
  Widget build(BuildContext context) {
    final st = EobStyle.of(outcome);
    // The hero is the drop card: pinned to light in dark mode.
    final white75 = VC.onColour.withValues(alpha: 0.75);
    return SizedBox(
      width: w,
      height: h,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius),
                gradient: CssGradient(135, colors: st.rim, stops: st.rimStops),
                boxShadow: [BoxShadow(color: st.heroShadow, offset: const Offset(0, 18), blurRadius: 40)],
              ),
            ),
          ),
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(3),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(radius - 3),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ColoredBox(color: VC.onLightColour, child: DropArt(image: item.image, blur: 5.7)),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: CssGradient(
                          125.28,
                          colors: [Color(0x00FFFFFF), Color(0x00FFFFFF), Color(0x47FFFFFF), Color(0x14FFFFFF), Color(0x00FFFFFF)],
                          stops: [0.25, 0.50714, 0.57857, 0.60714, 0.66429],
                        ),
                      ),
                    ),
                    if (sweep != null && sweep! > 0 && sweep! < 1)
                      LayoutBuilder(
                        builder: (_, c) {
                          final bw = c.maxWidth, bh = c.maxHeight;
                          final x = -bw * 0.6 + (bw * 2.2) * sweep!;
                          return Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Positioned(
                                left: x - bw * 0.3,
                                top: -bh * 0.3,
                                width: bw * 0.32,
                                height: bh * 1.6,
                                child: Transform.rotate(
                                  angle: 24 * math.pi / 180,
                                  child: const DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [Color(0x00FFFFFF), Color(0x57FFFFFF), Color(0x00FFFFFF)],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),
          // Ended chip + share.
          Positioned(
            left: 8.86,
            right: 8.86,
            top: 8.86,
            child: Row(
              children: [
                InkGlass(
                  border: 0.633,
                  padding: const EdgeInsets.fromLTRB(6.33, 3.8, 7.6, 3.8),
                  shadows: VShadow.card(0.7304),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const VSvg('$_ev/eob_ic_clock.svg', size: 8.229),
                      const SizedBox(width: 3.8),
                      Text('Ended ${item.ended}', style: VFont.manrope(7.596, FontWeight.w700, VC.onColour, height: 1.2)),
                    ],
                  ),
                ),
                const Spacer(),
                Pressable(
                  onTap: onShare,
                  child: InkGlass(
                    size: 23.208,
                    border: 0.633,
                    shadows: VShadow.card(0.7304),
                    child: const VSvg('$_ev/eob_ic_share_white.svg', size: 10.775),
                  ),
                ),
              ],
            ),
          ),
          // Event · title · seller · result pill.
          Positioned(
            left: 12.66,
            right: 12.66,
            bottom: 16.2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const VSvg('$_ev/eob_ic_sparkle.svg', size: 8.229),
                    const SizedBox(width: 3.3),
                    Text(item.event, style: VFont.manrope(7.596, FontWeight.w700, VC.onColour.withValues(alpha: 0.8), height: 1.2)),
                  ],
                ),
                const SizedBox(height: 3.8),
                Text(
                  item.title,
                  maxLines: 2,
                  style: VFont.pjs(15.192, FontWeight.w600, VC.onColour, height: 1.2, ls: -0.3),
                ),
                const SizedBox(height: 3.8),
                Row(
                  children: [
                    Flexible(
                      child: Text.rich(
                        TextSpan(
                          text: 'by ',
                          children: [
                            TextSpan(text: item.seller, style: VFont.manrope(9.946, FontWeight.w700, VC.onColour, height: 1.3)),
                          ],
                        ),
                        maxLines: 1,
                        style: VFont.manrope(9.946, FontWeight.w500, white75, height: 1.3),
                      ),
                    ),
                    const SizedBox(width: 3.3),
                    const VSvg('$_ev/eob_ic_verified.svg', size: 9.117),
                    const SizedBox(width: 3.3),
                    Text('· ${item.bids} bids', style: VFont.manrope(9.946, FontWeight.w500, white75, height: 1.3)),
                  ],
                ),
                const SizedBox(height: 10.128),
                SizedBox(height: EobPill.height, child: pill),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Result pill on the hero (32.9 tall): gold "Won at ₹836", yellow "#2 in line", white "#7 of 93".
class EobPill extends StatelessWidget {
  const EobPill({super.key, required this.outcome, required this.label, this.child});
  final EobOutcome outcome;
  final String label;

  /// Replaces the icon + label (the won roll).
  final Widget? child;

  static const height = 32.916;

  static LinearGradient get goldFill => VTheme.dark ? _goldFillDark : _goldFill;
  static const _goldFill = LinearGradient(
    colors: [Color(0xFFFFF4C8), Color(0xFFF8D467), Color(0xFFD99E21), Color(0xFFFCE08C), Color(0xFFC68D1B)],
    stops: [0, 0.22, 0.5, 0.74, 1],
  );

  /// events/eob/won-pill (dark): soft → rim → accent → soft → accent yellow.
  static const _goldFillDark = LinearGradient(
    colors: [Color(0xFFFFF6D0), Color(0xFFFFE27A), Color(0xFFFFC226), Color(0xFFFFF0B8), Color(0xFFFFA51A)],
    stops: [0, 0.2, 0.46, 0.68, 1],
  );

  static String iconOf(EobOutcome o) => switch (o) {
    EobOutcome.won => VTheme.pick('$_ev/eob_ic_trophy.svg', '$_ev/eob_ic_trophy_dark.svg'),
    EobOutcome.line => '$_ev/eob_ic_clock_ink.svg',
    EobOutcome.lost => '$_ev/eob_ic_gavel.svg',
  };

  static TextStyle textOf(EobOutcome o) =>
      VFont.onest(
        10.128,
        FontWeight.w600,
        o == EobOutcome.won ? VTheme.pick(const Color(0xFF402A00), const Color(0xFF17180A)) : VC.onLightColour,
      );

  @override
  Widget build(BuildContext context) {
    final won = outcome == EobOutcome.won;
    final box = Container(
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: switch (outcome) {
          EobOutcome.won => null,
          // Dark: the 3D gold button is painted behind (Gold3D).
          EobOutcome.line => VTheme.dark ? null : VC.yellow500,
          EobOutcome.lost => VC.onColour,
        },
        // Dark: the line pill is the yellow CTA sweep; the won pill gets the dark gold metal.
        gradient: won ? goldFill : null,
        border: won ? Border.all(color: VTheme.pick(const Color(0xCCFFF7DB), const Color(0xCCFFEFB0))) : null,
      ),
      child: child ??
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              VSvg(iconOf(outcome), size: 11),
              const SizedBox(width: 3.8),
              Text(label, style: textOf(outcome)),
            ],
          ),
    );
    return VTheme.dark && outcome == EobOutcome.line ? Gold3D.behind(box) : box;
  }
}

// ── Eyebrow ───────────────────────────────────────────────────────────────

/// Events/Eyebrow: 25 tall caps pill. Won / Bid live = gold metal with laurels 10 px out;
/// Line = soft yellow, Lost = soft red.
class EobEyebrow extends StatelessWidget {
  const EobEyebrow({super.key, required this.outcome, required this.text});
  final EobOutcome outcome;
  final String text;

  @override
  Widget build(BuildContext context) {
    final won = outcome == EobOutcome.won;
    final dark = VTheme.dark;
    final (Color? bg, Color rim, Color fg) = switch (outcome) {
      EobOutcome.won => dark
          ? (null, const Color(0x99E08E00), const Color(0xFF17180A))
          : (null, const Color(0x99A06A08), const Color(0xFF5E4100)),
      EobOutcome.line => dark
          ? (const Color(0x24FFC933), const Color(0xB3FFC933), const Color(0xFFFFE27A))
          : (const Color(0xFFFFF4C2), const Color(0x73FFDA2A), const Color(0xFF8A6A00)),
      EobOutcome.lost => dark
          ? (const Color(0xFF371B1A), const Color(0xFFDCAEAE), const Color(0xFFFAD1D2))
          : (const Color(0xFFFFE3DE), const Color(0x73FF4C36), const Color(0xFFE0381F)),
    };
    final pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        gradient: won
            ? LinearGradient(
                colors: dark
                    ? const [Color(0xFFFFF6D0), Color(0xFFFFE27A), Color(0xFFFFC226), Color(0xFFFFF0B8), Color(0xFFFFA51A)]
                    : const [Color(0xFFFFF4C8), Color(0xFFF8D467), Color(0xFFC58A12), Color(0xFFFCE08C), Color(0xFFA06A08)],
                stops: const [0, 0.2, 0.46, 0.68, 1],
              )
            : null,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: rim),
        boxShadow: won ? const [BoxShadow(color: Color(0x40A06A08), offset: Offset(0, 2), blurRadius: 6)] : null,
      ),
      child: Text(text.toUpperCase(), style: VFont.onest(11, FontWeight.w600, fg, height: 1.2, ls: 1.1)),
    );
    if (!won) return pill;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        VSvg(VTheme.pick('$_ev/won_laurel_l.svg', '$_ev/won_laurel_l_dark.svg'), width: 15.439, height: 22.019),
        const SizedBox(width: 9.84),
        CustomPaint(
          foregroundPainter: const InsetShadowPainter([InsetShadow(Color(0xB3FFFFFF), Offset(0, 1), 1)], 999),
          child: pill,
        ),
        const SizedBox(width: 9.84),
        VSvg(VTheme.pick('$_ev/won_laurel_r.svg', '$_ev/won_laurel_r_dark.svg'), width: 15.439, height: 22.019),
      ],
    );
  }
}

// ── Info chip (won · paid) ────────────────────────────────────────────────

class EobInfoChip extends StatelessWidget {
  const EobInfoChip({super.key, required this.icon, required this.text});
  final Widget icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(14, 9, 16, 9),
    // Dark: info-chip bg night/200, stroke night/400, Dark/Elevation 1.
    decoration: VTheme.dark
        ? BoxDecoration(
            color: DarkInk.night200,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: DarkInk.night400),
            boxShadow: DarkInk.elevation1,
          )
        : BoxDecoration(
            color: VC.white.withValues(alpha: 0.75),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: VC.white),
            boxShadow: const [BoxShadow(color: Color(0x0D000000), offset: Offset(0, 2), blurRadius: 8)],
          ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(width: 16, height: 16, child: icon),
        const SizedBox(width: 8),
        Text(
          text,
          style: VFont.manrope(13, FontWeight.w700, VC.ink).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
        ),
      ],
    ),
  );
}

// ── Buttons ───────────────────────────────────────────────────────────────

/// 56-tall yellow gloss pill (Home / Nav bar shadow), Onest SemiBold 16.
class EobCta extends StatelessWidget {
  const EobCta({super.key, required this.label, required this.onTap, this.icon});
  final String label;
  final String? icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    scale: 0.98,
    // Dark: accent/yellow → soft/yellow + Dark/Elevation 3 (white 32 % gloss kept), label cta/primary/fg.
    child: Gloss(
      gold3d: VTheme.dark,
      color: VC.yellow500,
      gradient: VTheme.dark ? cssGradient(140.9, const [DarkInk.accentYellow, DarkInk.softYellow], const [0.083333, 0.916667]) : null,
      insetShadows: VTheme.dark ? Gloss.darkLip : null,
      radius: 28,
      height: 56,
      shadows: VTheme.pick(VShadow.navBar, DarkInk.elevation3),
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[VSvg(icon!, size: 18, color: darkTint(VC.onLightColour)), const SizedBox(width: 8)],
            Text(label, style: VFont.onest(16, FontWeight.w600, VC.onLightColour)),
          ],
        ),
      ),
    ),
  );
}

/// Text link under the CTA (dims to 60 % while pressed).
class EobLink extends StatefulWidget {
  const EobLink({super.key, required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  State<EobLink> createState() => _EobLinkState();
}

class _EobLinkState extends State<EobLink> {
  bool _down = false;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTapDown: (_) => setState(() => _down = true),
    onTapUp: (_) => setState(() => _down = false),
    onTapCancel: () => setState(() => _down = false),
    onTap: widget.onTap,
    child: SizedBox(
      height: 20,
      child: Center(
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 90),
          opacity: _down ? 0.6 : 1,
          child: Text(widget.label, style: VFont.onest(16, FontWeight.w600, VC.ink)),
        ),
      ),
    ),
  );
}

// ── "Still want one?" rail ────────────────────────────────────────────────

class EobSimilarRail extends StatelessWidget {
  const EobSimilarRail({super.key, required this.onSeeAll, required this.onOpen});
  final VoidCallback onSeeAll;
  final ValueChanged<SimilarListing> onOpen;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 112,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Expanded(child: Text('Still want one?', style: VFont.pjs(16, FontWeight.w700, VC.ink, height: 1.25))),
              Pressable(
                onTap: onSeeAll,
                child: Text('See all', style: VFont.manrope(13, FontWeight.w700, VC.ink.withValues(alpha: VTheme.pick(0.6, 1.0)))),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 82,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            clipBehavior: Clip.none,
            itemCount: 3,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (_, i) {
              // Rail picks (Figma): Supra, Laurel, 911.
              final item = kSimilarListings[const [0, 1, 4][i]];
              return _RailCard(item: item, onTap: () => onOpen(item));
            },
          ),
        ),
      ],
    ),
  );
}

class _RailCard extends StatelessWidget {
  const _RailCard({required this.item, required this.onTap});
  final SimilarListing item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    scale: 0.97,
    child: Container(
      width: 200,
      height: 80,
      padding: const EdgeInsets.all(9),
      // Dark: similar-card bg night/100, stroke night/300, Dark/Elevation 1.
      decoration: VTheme.dark
          ? BoxDecoration(
              color: DarkInk.night100,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: DarkInk.night300),
              boxShadow: DarkInk.elevation1,
            )
          : BoxDecoration(
              color: const Color(0xC7FFFFFF),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xF2FFFFFF)),
              boxShadow: const [BoxShadow(color: Color(0x148C261A), offset: Offset(0, 6), blurRadius: 20)],
            ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(item.image, width: 60, height: 60, fit: BoxFit.cover),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: VFont.pjs(13, FontWeight.w600, VC.ink, height: 1.3)),
                const SizedBox(height: 2),
                Text(item.railMeta, style: VFont.manrope(11, FontWeight.w500, VC.text2)),
                const SizedBox(height: 2),
                Text(inr(item.price), style: VFont.pjs(14, FontWeight.w700, VC.ink, height: 1.3)),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

// ── Halo ──────────────────────────────────────────────────────────────────

/// Glow (420) and the three rings (268 / 312 / 360 dotted at 80 %) centred on the hero.
/// Each ring takes its own opacity / scale / turn so the screens can animate them.
class EobHalo extends StatelessWidget {
  const EobHalo({
    super.key,
    required this.outcome,
    this.glowOpacity = 1,
    this.glowScale = 1,
    this.ringOpacity = const [1, 1, 0.8],
    this.ringScale = const [1, 1, 1],
    this.ringTurn = 0,
  });

  static const size = 420.0;

  final EobOutcome outcome;
  final double glowOpacity, glowScale, ringTurn;
  final List<double> ringOpacity, ringScale;

  @override
  Widget build(BuildContext context) {
    final st = EobStyle.of(outcome);
    Widget ring(int i, double d) {
      final asset = st.rings[i];
      Widget img = asset.endsWith('.png')
          ? Image.asset(asset, width: d, height: d, filterQuality: FilterQuality.medium)
          : VSvg(asset, size: d);
      if (i == 2 && ringTurn != 0) img = Transform.rotate(angle: ringTurn, child: img);
      return Center(
        child: Opacity(
          opacity: ringOpacity[i].clamp(0.0, 1.0),
          child: Transform.scale(scale: ringScale[i], child: img),
        ),
      );
    }

    return IgnorePointer(
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: Opacity(
                opacity: glowOpacity.clamp(0.0, 1.0),
                child: Transform.scale(scale: glowScale, child: VSvg(st.glow, size: size)),
              ),
            ),
            Positioned.fill(child: ring(0, 268)),
            Positioned.fill(child: ring(1, 312)),
            Positioned.fill(child: ring(2, 360)),
          ],
        ),
      ),
    );
  }
}

/// Body copy with **bold** runs (Manrope Medium 16/24 #5E5E5E, bold runs Bold ink).
class EobBody extends StatelessWidget {
  const EobBody(this.text, {super.key, this.size = 16, this.height = 1.5});
  final String text;
  final double size, height;

  @override
  Widget build(BuildContext context) {
    final parts = text.split('**');
    return Text.rich(
      TextSpan(
        children: [
          for (final (i, p) in parts.indexed)
            TextSpan(
              text: p,
              style: i.isOdd ? VFont.manrope(size, FontWeight.w700, VC.ink, height: height) : null,
            ),
        ],
      ),
      textAlign: TextAlign.center,
      style: VFont.manrope(size, FontWeight.w500, VC.text2, height: height),
    );
  }
}
