// Figma: "Bids · live" 17:314 — tab content (Shell draws status bar + tab bar).
import 'package:flutter/widgets.dart';

import '../../app/chrome.dart';
import '../../app/nav.dart';
import '../../app/types.dart';
import '../../assets/images.dart';
import '../../components/components.dart';
import '../../theme/theme.dart';
import 'data.dart';

const _filters = [
  (BidFilter.live, 'Live · 3'),
  (BidFilter.won, 'Won · 1'),
  (BidFilter.lost, 'Lost'),
  (BidFilter.offers, 'Offers'),
];

class BidsScreen extends StatefulWidget {
  const BidsScreen({super.key});
  @override
  State<BidsScreen> createState() => _BidsScreenState();
}

class _BidsScreenState extends State<BidsScreen> {
  BidFilter _filter = BidFilter.live;

  @override
  Widget build(BuildContext context) {
    final nav = Nav.of(context);
    final chrome = Chrome.of(context);
    final c = context.colors;

    Widget row(BidRow r) {
      final outbid = r.state == BidState.outbid;
      return Tap(
        button: false,
        onPress: () {
          if (r.id == 'camera') nav.go(S.wonTracking);
        },
        child: Container(
          padding: const EdgeInsets.only(top: 4, bottom: 20),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.borderSubtle))),
          child: Row(children: [
            Img(r.image.asset, width: 88, height: 88, radius: 14),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: gapped(3, [
                Row(children: [
                  VIcon(outbid ? 'clock' : 'check', size: 14, color: outbid ? c.iconLive : c.textSuccess),
                  const SizedBox(width: 4),
                  VText(outbid ? 'Outbid' : 'Leading', variant: T.captionStrong, color: outbid ? c.textLive : c.textSuccess),
                ]),
                VText(r.title, variant: T.bodyMediumStrong),
                VText(r.detail, variant: T.bodySmall, color: c.textSecondary),
                VText(r.ends, variant: T.captionRegular, color: c.textSecondary),
                if (outbid) VButton(label: 'Raise', size: ButtonSize.small, onPress: () => nav.go(S.bidSheet)),
              ])),
            ),
          ]),
        ),
      );
    }

    return VScroll(
      padding: EdgeInsets.only(top: chrome.top + 16, bottom: chrome.tabBar + 24, left: 24, right: 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: gapped(20, [
        const VText('Bids', variant: T.titleXL),
        Row(children: gapped(8, [
          for (final (id, label) in _filters)
            VChip(label: label, selected: _filter == id, onPress: () => setState(() => _filter = id)),
        ], horizontal: true)),
        if (_filter == BidFilter.live) ...[
          for (final r in liveBids) row(r),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(color: c.bgSecondary, borderRadius: BorderRadius.circular(Radii.lg)),
            child: Row(children: [
              VIcon('sparkle', size: 18, color: c.iconBrand),
              const SizedBox(width: 10),
              Expanded(
                child: VText(
                  'Last-minute bids add 2 minutes to the clock, so nobody can snipe you.',
                  variant: T.bodySmall,
                  color: c.textSecondary,
                ),
              ),
            ]),
          ),
        ],
      ])),
    );
  }
}
