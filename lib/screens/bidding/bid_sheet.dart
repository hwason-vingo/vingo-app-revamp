import 'dart:math' as math;

// Figma: "Bid sheet · set max bid" 17:237 — BottomSheet 402x729 over the product page.
import 'package:flutter/widgets.dart';

import '../../app/chrome.dart';
import '../../app/nav.dart';
import '../../app/overlays.dart';
import '../../assets/images.dart';
import '../../components/components.dart';
import '../../components/slide_to_confirm.dart';
import '../../theme/theme.dart';
import '../../ui/format.dart';
import 'data.dart';

class BidSheetScreen extends StatefulWidget {
  const BidSheetScreen({super.key});
  @override
  State<BidSheetScreen> createState() => _BidSheetScreenState();
}

class _BidSheetScreenState extends State<BidSheetScreen> {
  static const _cur = Auction.currentBid;
  final int _min = nextMin(_cur);
  final int _step = increment(_cur);
  // Suggestions: next minimum, +1 step, +3 steps.
  late final List<int> _picks = [_min, _min + _step, _min + 3 * _step];
  late int _max = _picks[1];

  void _plus() => setState(() => _max = _max + increment(_max));
  void _minus() => setState(() => _max = math.max(_min, _max - increment(_max - 1)));

  @override
  Widget build(BuildContext context) {
    final nav = Nav.of(context);
    final c = context.colors;
    final chrome = Chrome.of(context);

    Widget row(String label, String value, {bool strong = false}) => Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            VText(label, variant: strong ? T.bodyMediumStrong : T.bodyMedium, color: strong ? c.textPrimary : c.textSecondary),
            VText(value, variant: strong ? T.bodyMediumStrong : T.bodyMedium),
          ],
        );

    return BottomSheet(
      height: 729,
      onDismiss: nav.closeLayer,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SheetHeader(title: 'Place a bid', onClose: nav.closeLayer),
        Expanded(
          child: VScroll(
            padding: EdgeInsets.only(top: 8, left: 24, right: 24, bottom: 40 + (chrome.fake ? 0 : chrome.bottom)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: gapped(20, [
              Row(children: [
                Img(Photo.watch.asset, width: 56, height: 56, radius: Radii.md),
                const SizedBox(width: 14),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const VText(Auction.title, variant: T.bodyMediumStrong),
                  const SizedBox(height: 2),
                  VText('Current bid ${rupees(_cur)} · ${Auction.bids} bids', variant: T.bodySmall, color: c.textSecondary),
                  const SizedBox(height: 2),
                  VText('Ends in 2h 14m', variant: T.captionStrong, color: c.textLive),
                ]),
              ]),
              Container(height: 1, color: c.borderSubtle),
              BidStepper(amount: rupees(_max), onMinus: _minus, onPlus: _plus, minusDisabled: _max <= _min),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: gapped(8, [
                  for (final p in _picks)
                    VChip(label: rupees(p), selected: p == _max, onPress: () => setState(() => _max = p)),
                ], horizontal: true),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(color: c.bgBrandSubtle, borderRadius: BorderRadius.circular(Radii.lg)),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  VIcon('sparkle', size: 20, color: c.iconBrand),
                  const SizedBox(width: 12),
                  Expanded(
                    child: VText(
                      'Vingo bids for you, ${rupees(increment(_min))} at a time, up to ${rupees(_max)}. If nobody bids higher you could win at ${rupees(_min)}.',
                      variant: T.bodySmall,
                    ),
                  ),
                ]),
              ),
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: gapped(8, [
                row('Item, if you win', 'up to ${rupees(_max)}'),
                row('Vingo verification', 'Free'),
                row('Delivery tomorrow', 'Free'),
                row('You pay at most', rupees(_max), strong: true),
              ])),
              SlideToConfirm(label: 'Slide to place bid', onConfirm: () => nav.goTab(TabId.bids)),
              VText(
                'Bids are binding. You can raise your max any time before the auction ends.',
                variant: T.captionRegular,
                color: c.textSecondary,
                align: TextAlign.center,
              ),
            ])),
          ),
        ),
      ]),
    );
  }
}
