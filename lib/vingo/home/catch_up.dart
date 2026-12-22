import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';

import '../shell/bottom_nav.dart';
import '../theme.dart';
import '../widgets/edge.dart';
import '../widgets/primitives.dart';
import 'home_style.dart';
import 'sections.dart' show SectionHeader;

/// Catch-up nudges — Figma "14 · Catch-up cards" (1994:2665). Shown only when the user has
/// something to finish: a listing draft, a payment due, or a buyer who has paid.
///
/// Two iterations are in the handoff and neither has been picked yet:
///   A · [CatchUpSection] — a small section first in the feed (Home/Section · Catch-up 1994:2725)
///   B · [CatchUpBar]     — a floating bar 8 px above the bottom nav (Home/Catch-up bar 1994:2724)
/// The feed shows A (mock 1994:2745). B is on the QA deep link `?page=home-catchup-b`.
enum CatchUpState { draft, paymentDue, paid }

enum CatchUpVariant { none, section, bar }

@immutable
class CatchUpCopy {
  const CatchUpCopy({
    required this.chip,
    required this.item,
    required this.message,
    required this.cta,
    required this.photo,
    required this.barTitle,
    required this.barSubtitle,
    this.progress,
    this.amount,
    this.amountNote,
  });
  final String chip, item, message, cta, photo, barTitle, barSubtitle;
  final double? progress;
  final String? amount, amountNote;
}

/// Copy from the handoff (Payment due / Paid messages are the product wording from the spec).
const kCatchUp = <CatchUpState, CatchUpCopy>{
  CatchUpState.draft: CatchUpCopy(
    chip: 'Draft',
    item: 'Apple Watch Series 9',
    message: 'Add 2 more photos to finish your listing.',
    cta: 'Finish listing',
    photo: HA.watchS9,
    progress: 0.65,
    barTitle: 'Finish your listing',
    barSubtitle: 'Apple Watch Series 9 · 65% done',
  ),
  CatchUpState.paymentDue: CatchUpCopy(
    chip: 'Payment due',
    item: 'Avant 906i speakers',
    message: 'Pay the full amount to confirm your order and get Quality Check.',
    cta: 'Pay now',
    photo: HA.speakers,
    amount: '₹22,000',
    amountNote: ' due',
    barTitle: 'Payment due · ₹22,000',
    barSubtitle: 'Pay to confirm and get Quality Check',
  ),
  CatchUpState.paid: CatchUpCopy(
    chip: 'Paid',
    item: 'PS5 Slim',
    message: 'Your buyer has paid. Get the item ready for Quality Check.',
    cta: 'Get it ready',
    photo: HA.ps4,
    amount: '₹14,500',
    amountNote: ' received',
    barTitle: 'Your buyer has paid',
    barSubtitle: 'Get PS5 Slim ready for Quality Check',
  ),
};

/// Which catch-up iteration the home feed shows, and in which state. Absent = section A,
/// Payment due (mock A). The B deep link wraps the feed in `CatchUpScope(variant: bar)`.
class CatchUpScope extends InheritedWidget {
  const CatchUpScope({super.key, required this.variant, this.state = CatchUpState.paymentDue, required super.child});
  final CatchUpVariant variant;
  final CatchUpState state;

  static CatchUpScope? maybeOf(BuildContext context) => context.dependOnInheritedWidgetOfExactType<CatchUpScope>();

  /// QA: `&state=draft|paymentDue|paid` on the web URL picks the demo state.
  static CatchUpState get urlState {
    if (!kIsWeb) return CatchUpState.paymentDue;
    final s = Uri.base.queryParameters['state'];
    return CatchUpState.values.firstWhere((v) => v.name == s, orElse: () => CatchUpState.paymentDue);
  }

  @override
  bool updateShouldNotify(CatchUpScope old) => old.variant != variant || old.state != state;
}

// ── A · Section ──────────────────────────────────────────────────────────

/// Home/Section · Catch-up (1994:2725): 16 px wrapper → Home/Section header ("Pick up where you
/// left off", its own 20 px padding) → 12 → Home/Catch-up card.
class CatchUpSection extends StatelessWidget {
  const CatchUpSection({super.key, required this.state});
  final CatchUpState state;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: HL.railX),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader(title: 'Pick up where you left off'),
          const SizedBox(height: 12),
          CatchUpCard(state: state),
        ],
      ),
    );
  }
}

/// Home/Catch-up card (1994:2696): white, 1 px #E8E8E8 border, r24, Elevation/1 Card, 16 padding.
/// Top row (14 gap, centred): 60 px photo (r16) · status chip (Onest SemiBold 11) / item
/// (SemiBold 15 / 20) / message (Manrope Medium 13 / 18), 6 apart. 16 → divider → 16 → footer:
/// Draft = 110 × 6 progress track + "65% done", otherwise amount (Bold 15) + note (Medium 12);
/// action on the right = ink pill 38 tall, Bold 13 white + 14 px arrow.
///
/// Dark (2695:9306): bg/secondary card, veil/white-10 border, Dark/Elevation 1 Card with its top
/// hairline; the ink action flips to soft white with ink text (bg/action, text/inverse).
///
/// Motion: the card presses down slightly with the action; the Draft progress fills in once.
class CatchUpCard extends StatefulWidget {
  const CatchUpCard({super.key, required this.state, this.onAction});
  final CatchUpState state;
  final VoidCallback? onAction;

  @override
  State<CatchUpCard> createState() => _CatchUpCardState();
}

class _CatchUpCardState extends State<CatchUpCard> with SingleTickerProviderStateMixin {
  late final AnimationController _fill = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 350), () {
      if (mounted) _fill.forward();
    });
  }

  @override
  void dispose() {
    _fill.dispose();
    super.dispose();
  }

  static (Color, Color) _chip(CatchUpState s) => switch (s) {
    CatchUpState.draft => (HC.warningSubtle, HC.textWarning),
    CatchUpState.paymentDue => (HC.errorSubtle, HC.textError),
    CatchUpState.paid => (HC.trustSubtle, HC.textTrust),
  };

  @override
  Widget build(BuildContext context) {
    final c = kCatchUp[widget.state]!;
    final (chipBg, chipFg) = _chip(widget.state);
    return Pressable(
      scale: 0.97,
      onTap: widget.onAction ?? () {},
      child: TopEdge(
        color: VEdge.hairline,
        radius: 24,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: HC.catchUpBg,
            border: Border.all(color: HC.catchUpBorder),
            borderRadius: BorderRadius.circular(24),
            boxShadow: HC.catchUpShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: ColoredBox(
                      color: VC.bg2,
                      child: Image.asset(c.photo, width: 60, height: 60, fit: BoxFit.cover),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(color: chipBg, borderRadius: BorderRadius.circular(999)),
                          child: Text(c.chip, style: VFont.onest(11, FontWeight.w600, chipFg)),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          c.item,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.ellipsis,
                          style: VFont.pjs(15, FontWeight.w600, VC.ink, height: 20 / 15),
                        ),
                        const SizedBox(height: 6),
                        Text(c.message, style: VFont.manrope(13, FontWeight.w500, VC.text2, height: 18 / 13)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(height: 1, child: ColoredBox(color: VC.line)),
              const SizedBox(height: 16),
              Row(
                children: [
                  if (c.progress != null) ...[
                    Container(
                      width: 110,
                      height: 6,
                      decoration: BoxDecoration(color: VC.bg2, borderRadius: BorderRadius.circular(3)),
                      alignment: Alignment.centerLeft,
                      child: AnimatedBuilder(
                        animation: _fill,
                        builder: (_, _) => Container(
                          width: 110 * c.progress! * VMotion.out.transform(_fill.value),
                          height: 6,
                          decoration: BoxDecoration(color: VC.green500, borderRadius: BorderRadius.circular(3)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text('${(c.progress! * 100).round()}% done', style: VFont.pjs(12, FontWeight.w500, VC.text2)),
                  ] else
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: c.amount, style: VFont.pjs(15, FontWeight.w700, VC.ink)),
                          TextSpan(text: c.amountNote, style: VFont.pjs(12, FontWeight.w500, VC.text2)),
                        ],
                      ),
                    ),
                  const Spacer(),
                  Container(
                    height: 38,
                    padding: const EdgeInsets.only(left: 16, right: 14),
                    decoration: BoxDecoration(color: VC.ink, borderRadius: BorderRadius.circular(999)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(c.cta, style: VFont.pjs(13, FontWeight.w700, VC.white)),
                        const SizedBox(width: 6),
                        VSvg(HA.arrow14, size: 14, color: VC.white),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── B · Floating bar ─────────────────────────────────────────────────────

/// Home/Catch-up bar (1994:2724): white pill 322 × 52, centred 14 px above the nav and deliberately
/// smaller than it (nav 362 × 60). Home/Nav bar shadow, 5 px padding, 10 gap: 37 px photo in a 2 px
/// #9FD3FE ring · title Bold 13 / 17 + subtitle Medium 11 #5E5E5E
/// (1 apart, ellipsised) · 48 px #9FD3FE go button with the 18 px arrow.
///
/// Dark (2695:9327): bg/secondary pill, veil/white-10 border, Dark/Elevation 1 Card with its top hairline;
/// the #9FD3FE ring and go button (with its ink arrow) stay.
///
/// Motion (port of the RN build): rises in 24 px + fades over 520 ms (ease-out, 450 ms delay),
/// then the arrow nudges 4 px right once; presses scale to 0.97. When the nav tucks away on
/// scroll, the bar drops into the nav's slot and comes back up with it.
class CatchUpBar extends StatefulWidget {
  const CatchUpBar({super.key, required this.state, this.onTap});
  final CatchUpState state;
  final VoidCallback? onTap;

  /// Extra feed clearance while the bar is shown (bar 52 + 14 gap) — mock B "Nav clearance" 166 vs 100.
  static const clearance = 66.0;

  /// Bar size and its gap above the nav pill.
  static const width = 322.0, height = 52.0, gap = 14.0;

  @override
  State<CatchUpBar> createState() => _CatchUpBarState();
}

class _CatchUpBarState extends State<CatchUpBar> with TickerProviderStateMixin {
  late final AnimationController _enter = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
  late final AnimationController _nudge = AnimationController(vsync: this, duration: const Duration(milliseconds: 680));
  late final AnimationController _drop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
    reverseDuration: const Duration(milliseconds: 420),
    value: BottomNav.collapsed.value ? 1 : 0,
  );

  @override
  void initState() {
    super.initState();
    BottomNav.collapsed.addListener(_onNav);
    _play();
  }

  void _play() {
    _enter.value = 0;
    Future.delayed(const Duration(milliseconds: 450), () {
      if (!mounted) return;
      _enter.animateTo(1, curve: VMotion.out).whenComplete(() {
        if (mounted) _nudge.forward(from: 0);
      });
    });
  }

  void _onNav() => BottomNav.collapsed.value ? _drop.forward() : _drop.reverse();

  @override
  void didUpdateWidget(CatchUpBar old) {
    super.didUpdateWidget(old);
    if (old.state != widget.state) _play();
  }

  @override
  void dispose() {
    BottomNav.collapsed.removeListener(_onNav);
    _enter.dispose();
    _nudge.dispose();
    _drop.dispose();
    super.dispose();
  }

  /// 0 → 4 px over 260 ms (ease-out quad), back over 420 ms with a soft overshoot.
  double _nudgeX(double t) {
    const split = 260 / 680;
    if (t <= split) return 4 * Curves.easeOutQuad.transform(t / split);
    return 4 * (1 - const Cubic(0.34, 1.56, 0.64, 1).transform((t - split) / (1 - split)));
  }

  @override
  Widget build(BuildContext context) {
    final c = kCatchUp[widget.state]!;
    final bar = Container(
      width: CatchUpBar.width,
      height: CatchUpBar.height,
      padding: const EdgeInsets.symmetric(horizontal: 5),
      decoration: BoxDecoration(
        color: HC.catchUpBg,
        border: VTheme.dark ? Border.all(color: HC.catchUpBorder) : null,
        borderRadius: BorderRadius.circular(999),
        boxShadow: VTheme.pick(VShadow.navBar, VShadow.darkElevation1),
      ),
      child: Row(
        children: [
          Container(
            width: 41,
            height: 41,
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(color: HC.navBlue, shape: BoxShape.circle),
            child: ClipOval(
              child: ColoredBox(
                color: VC.bg2,
                child: Image.asset(c.photo, fit: BoxFit.cover),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  c.barTitle,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: VFont.pjs(13, FontWeight.w700, VC.ink, height: 17 / 13),
                ),
                const SizedBox(height: 1),
                Text(
                  c.barSubtitle,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: VFont.pjs(11, FontWeight.w500, VC.text2),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: HC.navBlue, shape: BoxShape.circle),
            child: AnimatedBuilder(
              animation: _nudge,
              builder: (_, child) => Transform.translate(offset: Offset(_nudgeX(_nudge.value), 0), child: child),
              child: const VSvg(HA.arrow18, size: 18),
            ),
          ),
        ],
      ),
    );
    return AnimatedBuilder(
      animation: Listenable.merge([_enter, _drop]),
      builder: (_, child) {
        final e = _enter.value;
        // Drop by the nav pill + this bar's gap so it docks where the nav was.
        final drop = (BottomNav.pillHeight + CatchUpBar.gap) * Curves.easeInOutCubic.transform(_drop.value);
        return Opacity(
          opacity: e.clamp(0.0, 1.0),
          child: Transform.translate(offset: Offset(0, 24 * (1 - e) + drop), child: child),
        );
      },
      child: Pressable(
        scale: 0.97,
        onTap: widget.onTap ?? () {},
        child: TopEdge(color: VEdge.hairline, child: bar),
      ),
    );
  }
}
