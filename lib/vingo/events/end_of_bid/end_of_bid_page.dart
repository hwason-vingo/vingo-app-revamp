import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../bid/bid_models.dart';
import '../../theme.dart';
import '../../widgets/primitives.dart';
import '../events_ui.dart' show showEventsToast;
import 'eob_data.dart';
import 'eob_motion.dart';
import 'eob_parts.dart';
import 'similar_listings_page.dart';

/// "End of bid · Final · line" (1690:1518, you're #2: next in line) and "· lost" (1690:1628).
///
/// Entrance (end-of-bid motion spec): the glow blooms and breathes, three rings ripple out
/// (back-ease, staggered 120 ms; the dotted one keeps turning), the hero card rises with a
/// back-ease and floats, a sheen crosses it, then the eyebrow pops (spring), the title words
/// spring up one by one and copy, rail and buttons rise in.
class EndOfBidPage extends StatefulWidget {
  const EndOfBidPage({
    super.key,
    required this.outcome,
    this.rank = 2,
    this.total = 93,
    this.soldFor = 1240,
    this.item = kEobItem,
  }) : assert(outcome != EobOutcome.won);

  final EobOutcome outcome;
  /// Your final place; null when you never bid (then: "Bid over" / "Sold at ₹1,240").
  final int? rank;
  final int total, soldFor;
  final EobItem item;

  @override
  State<EndOfBidPage> createState() => _EndOfBidPageState();
}

class _EndOfBidPageState extends State<EndOfBidPage> with SingleTickerProviderStateMixin, EobClock {
  bool _reminded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ms == 0) startClock(MediaQuery.disableAnimationsOf(context) ? 4000 : 0);
  }

  bool get _line => widget.outcome == EobOutcome.line;

  void _seeAll() => pushPage(context, const SimilarListingsPage());

  void _home() => Navigator.of(context).popUntil((r) => r.isFirst);

  @override
  Widget build(BuildContext context) {
    final t = ms;
    final pad = MediaQuery.paddingOf(context);
    final dy = pad.top - 62;
    final w = MediaQuery.sizeOf(context).width;
    final cx = w / 2;
    final cy = 262 + dy;
    final o = widget.outcome;

    // Halo.
    final glowOp = timeline(t, 60, 900);
    final glowS = lerp3(loop(t, 3200, 900, Ease.inOutSine), 1, 1.06, 1);
    final ringOp = <double>[], ringS = <double>[];
    for (var k = 0; k < 3; k++) {
      final r = timeline(t, 200 + 120.0 * k, 800, Ease.out(Ease.back(1.3)));
      ringOp.add(const [1.0, 0.7, 0.8][k] * (r / 0.4).clamp(0.0, 1.0));
      ringS.add(0.55 + 0.45 * r);
    }
    final turn = 2 * math.pi * ((t / 26000) % 1);

    // Card.
    final card = timeline(t, 380, 900, Ease.out(Ease.back(1.25)));
    final float = lerp3(loop(t, 3600, 1300, Ease.inOutSine), 0, -6, 0);
    final cardTy = 140 * (1 - card) + float;
    final sheenT = timeline(t, 1100, 900, Ease.inOutCubic);

    // Copy.
    const at = 1150.0;
    double rise(double delay) => timeline(t, at + delay, 560);
    final eyebrowP = springAt(RnSpring.eyebrowPop, t - at, 0, 1);

    final title = switch (o) {
      EobOutcome.line => 'So close, Bid is over!',
      _ => 'Not this time',
    };
    final words = title.split(' ');
    final body = _line
        ? 'You’re **next in line** if the winner doesn’t pay within 24 hours.'
        : 'The Datsun 240Z went for **${inr(widget.soldFor)}**. Next Freebie Friday drops in 6 days.';
    final rank = widget.rank;
    final pillLabel = rank == null
        ? 'Sold at ${inr(widget.soldFor)}'
        : (_line ? '#$rank in line' : '#$rank of ${widget.total}');
    final eyebrow = rank == null ? 'Bid over' : pillLabel;

    Widget fadeUp(double p, double d, Widget child) => Opacity(
      opacity: p.clamp(0.0, 1.0),
      child: Transform.translate(offset: Offset(0, d * (1 - p)), child: child),
    );

    return Stack(
      children: [
        Positioned.fill(child: EobWash(outcome: o)),
        Positioned(
          left: cx - EobHalo.size / 2,
          top: cy - EobHalo.size / 2,
          child: EobHalo(
            outcome: o,
            glowOpacity: glowOp,
            glowScale: glowS,
            ringOpacity: ringOp,
            ringScale: ringS,
            ringTurn: turn,
          ),
        ),
        Positioned(
          left: cx - EobHeroCard.w / 2,
          top: cy - EobHeroCard.h / 2,
          child: Opacity(
            opacity: (card / 0.3).clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(0, cardTy),
              child: Transform.scale(
                scale: 0.8 + 0.2 * card,
                child: EobHeroCard(
                  outcome: o,
                  item: widget.item,
                  sweep: sheenT > 0 && sheenT < 1 ? sheenT : null,
                  pill: EobPill(outcome: o, label: pillLabel),
                  onShare: () => showEventsToast(context, 'Link copied', icon: 'assets/vingo/events/ic_share_white_18.svg'),
                ),
              ),
            ),
          ),
        ),

        // Eyebrow · title · body.
        Positioned(
          left: 20,
          right: 20,
          top: 452 + dy,
          child: Column(
            children: [
              Opacity(
                opacity: (eyebrowP * 2).clamp(0.0, 1.0),
                child: Transform.scale(scale: 0.6 + 0.4 * eyebrowP, child: EobEyebrow(outcome: o, text: eyebrow)),
              ),
              const SizedBox(height: 6.8),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final (i, word) in words.indexed) ...[
                      if (i > 0) Text(' ', style: VFont.pjs(34, FontWeight.w700, VC.ink, height: 1.2)),
                      Builder(
                        builder: (_) {
                          final p = springAt(RnSpring.titleWord, t - (at + 120 + 90.0 * i), 0, 1);
                          return Opacity(
                            opacity: (p / 0.6).clamp(0.0, 1.0),
                            child: Transform.translate(
                              offset: Offset(0, 26 * (1 - p)),
                              child: Transform.scale(
                                scale: 0.85 + 0.15 * p,
                                child: Text(word, style: VFont.pjs(34, FontWeight.w700, VC.ink, height: 1.2, ls: -0.68)),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 9),
              fadeUp(
                rise(380),
                16,
                SizedBox(width: _line ? 300 : 320, child: EobBody(body)),
              ),
            ],
          ),
        ),

        // Rail.
        Positioned(
          left: 0,
          right: 0,
          top: (_line ? 600 : 604) + dy,
          child: fadeUp(
            rise(560),
            16,
            EobSimilarRail(onSeeAll: _seeAll, onOpen: (_) => _seeAll()),
          ),
        ),

        // CTA + link.
        Positioned(
          left: 20,
          right: 20,
          bottom: math.max(pad.bottom, 8) + 6,
          child: fadeUp(
            rise(680),
            30,
            Column(
              children: [
                EobCta(label: _line ? 'Got it' : 'Shop similar', onTap: _line ? () => Navigator.of(context).maybePop() : _seeAll),
                const SizedBox(height: 14),
                EobLink(
                  label: _line ? 'Go Home' : (_reminded ? 'Reminder set' : 'Set a reminder'),
                  onTap: _line
                      ? _home
                      : () {
                          setState(() => _reminded = !_reminded);
                          if (_reminded) showEventsToast(context, 'We’ll remind you · Next Freebie Friday');
                        },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
