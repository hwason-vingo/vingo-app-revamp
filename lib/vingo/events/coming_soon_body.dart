import 'package:flutter/widgets.dart';

import '../bid/bid_models.dart';
import '../bid/pdp_screen.dart';
import '../theme.dart';
import '../widgets/cue.dart';
import '../widgets/primitives.dart';
import 'drop_card.dart';
import 'events_data.dart';
import 'events_ui.dart';

/// Coming soon hub body. There is no Figma frame for it, so it is a short teaser in the Events
/// language: same page backdrop, Title/Large header, a featured drop card (the drop card's photo,
/// progressive blur, tone, glass chips and pill CTA) and two compact upcoming rows, each with a
/// "Remind me" bell toggle.
class ComingSoonBody extends StatefulWidget {
  const ComingSoonBody({super.key});

  @override
  State<ComingSoonBody> createState() => _ComingSoonBodyState();
}

class _ComingSoonBodyState extends State<ComingSoonBody> {
  final _reminded = <String>{};

  void _toggle(UpcomingDrop d) {
    final on = !_reminded.contains(d.id);
    setState(() => on ? _reminded.add(d.id) : _reminded.remove(d.id));
    if (on) showEventsToast(context, 'We’ll remind you · ${d.date}, ${d.time}');
  }

  @override
  Widget build(BuildContext context) {
    final featured = kComingSoon.first;
    return EventsBackdrop(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 11),
          const SizedBox(height: 38, child: SectionHeader(title: 'Coming soon')),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 2, 20, 0),
            child: Text('Set a reminder and we’ll ping you the minute bidding opens.', style: VFont.manrope(13, FontWeight.w500, VC.text2)),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Pressable(
              scale: 0.98,
              onTap: () => pushPage(
                context,
                BidPdpScreen(
                  product: BidProduct(
                    id: featured.id,
                    title: featured.title,
                    image: featured.image,
                    seller: 'rahul.diecast',
                    categoryPath: 'Collectibles › Hot Wheels & Die-cast',
                    eventLabel: 'Freebie Friday',
                    endsIn: 'ends in 1h 30m',
                    topBid: 1,
                    bids: 0,
                  ),
                  opensIn: const Duration(hours: 4, minutes: 12, seconds: 36),
                ),
              ),
              child: _Featured(drop: featured, on: _reminded.contains(featured.id), onBell: () => _toggle(featured)),
            ),
          ),
          const SizedBox(height: 28),
          const SizedBox(height: 29, child: SectionHeader(title: 'Later this month')),
          const SizedBox(height: 14),
          for (final d in kComingSoon.skip(1)) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _Row(drop: d, on: _reminded.contains(d.id), onBell: () => _toggle(d)),
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

/// Wide drop card (362 × 232): date chip top-left, event + title + waiting, white Remind pill.
class _Featured extends StatelessWidget {
  const _Featured({required this.drop, required this.on, required this.onBell});
  final UpcomingDrop drop;
  final bool on;
  final VoidCallback onBell;

  @override
  Widget build(BuildContext context) {
    const r = DropCard.radius;
    return Container(
      height: 232,
      decoration: BoxDecoration(color: VC.onLightColour, borderRadius: BorderRadius.circular(r), boxShadow: VShadow.card()),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(r),
        child: Stack(
          children: [
            Positioned.fill(child: DropArt(image: drop.image)),
            Positioned(left: 12.133, top: 12.133, child: _DateChip(text: '${drop.date} · ${drop.time}')),
            Positioned(
              left: 17.333,
              right: 17.333,
              bottom: 17.333,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const VSvg('assets/vingo/common/ic_sparkle_white.svg', size: 11.267),
                            const SizedBox(width: 4.333),
                            Text(drop.event, style: VFont.manrope(10.4, FontWeight.w700, VC.onColour.withValues(alpha: .8))),
                          ],
                        ),
                        const SizedBox(height: 5.2),
                        Text(
                          drop.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: VFont.pjs(20.8, FontWeight.w600, VC.onColour, height: 1.2, ls: -0.416),
                        ),
                        const SizedBox(height: 5.2),
                        Text(
                          '${count(drop.waiting)} waiting',
                          style: VFont.manrope(13.618, FontWeight.w500, VC.onColour.withValues(alpha: .75)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  _RemindPill(on: on, onTap: onBell),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DateChip extends StatelessWidget {
  const _DateChip({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => InkGlass(
    padding: const EdgeInsets.fromLTRB(8.667, 5.2, 10.4, 5.2),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const VSvg('assets/vingo/common/ic_clock_white.svg', size: 11.267),
        const SizedBox(width: 5.2),
        Text(text, style: VFont.manrope(10.4, FontWeight.w700, VC.onColour)),
      ],
    ),
  );
}

/// White pill "Remind me" with a bell; flips to "Reminded" with the bell filled ink-on-yellow.
class _RemindPill extends StatelessWidget {
  const _RemindPill({required this.on, required this.onTap});
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    child: AnimatedContainer(
      duration: VMotion.fast,
      curve: Curves.easeOut,
      height: 45.067,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(color: on ? VC.yellow500 : VC.onColour, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Cue(
            kind: CueKind.wobble,
            active: on,
            duration: const Duration(milliseconds: 720),
            child: VSvg('assets/vingo/common/ic_bell_white.svg', size: 15.6, color: VC.onLightColour),
          ),
          const SizedBox(width: 5.2),
          Text(on ? 'Reminded' : 'Remind me', style: VFont.onest(13.867, FontWeight.w600, VC.onLightColour)),
        ],
      ),
    ),
  );
}

/// Compact upcoming row: 64 × 80 photo (radius 16), date line, title, event; bell circle.
class _Row extends StatelessWidget {
  const _Row({required this.drop, required this.on, required this.onBell});
  final UpcomingDrop drop;
  final bool on;
  final VoidCallback onBell;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(color: VC.white, borderRadius: BorderRadius.circular(22), boxShadow: VShadow.search),
    child: Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: ColoredBox(
            color: VC.bg2,
            child: Image.asset(drop.image, width: 64, height: 80, fit: BoxFit.cover),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const VSvg('assets/vingo/common/ic_clock.svg', size: 12.66),
                  const SizedBox(width: 4),
                  Text('${drop.date} · ${drop.time}', style: VFont.manrope(12, FontWeight.w700, VC.ink)),
                ],
              ),
              const SizedBox(height: 4),
              Text(drop.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: VFont.bodyMediumStrong),
              Text('${drop.event} · ${count(drop.waiting)} waiting', maxLines: 1, overflow: TextOverflow.ellipsis, style: VFont.caption),
            ],
          ),
        ),
        const SizedBox(width: 8),
        BellButton(size: 40, icon: 15.6, on: on, onTap: onBell),
        const SizedBox(width: 2),
      ],
    ),
  );
}
