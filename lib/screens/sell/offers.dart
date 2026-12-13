/// Figma: "Selling · Offers" (18:382). Accept / Counter / Decline are wired to local state.
library;

import 'package:flutter/widgets.dart';

import '../../app/chrome.dart';
import '../../assets/images.dart';
import '../../components/components.dart';
import '../../theme/theme.dart';
import 'data.dart';

const _tabs = [
  (OfferStatus.waiting, 'Waiting'),
  (OfferStatus.countered, 'Countered'),
  (OfferStatus.accepted, 'Accepted'),
];

class OffersScreen extends StatefulWidget {
  const OffersScreen({super.key});
  @override
  State<OffersScreen> createState() => _OffersScreenState();
}

class _OffersScreenState extends State<OffersScreen> {
  List<Offer> _offers = offers;
  OfferStatus _tab = OfferStatus.waiting;

  void _setStatus(String id, OfferStatus s) =>
      setState(() => _offers = [for (final o in _offers) o.id == id ? o.withStatus(s) : o]);
  void _decline(String id) => setState(() => _offers = _offers.where((o) => o.id != id).toList());

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final chrome = Chrome.of(context);
    final waiting = _offers.where((o) => o.status == OfferStatus.waiting).length;
    final visible = _offers.where((o) => o.status == _tab);

    return VScroll(
      padding: EdgeInsets.only(top: chrome.top + 12, bottom: chrome.tabBar + 24, left: 24, right: 24),
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 354,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: gapped(20, [
            const VText('Offers', variant: T.titleXL),
            Row(children: gapped(8, [
              for (final (status, label) in _tabs)
                VChip(
                  label: status == OfferStatus.waiting ? '$label · $waiting' : label,
                  selected: _tab == status,
                  onPress: () => setState(() => _tab = status),
                ),
            ], horizontal: true)),
            Row(children: [
              Img(OfferItem.photo.asset, width: 64, height: 64, radius: 14),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const VText(OfferItem.title, variant: T.bodyLargeStrong),
                  const SizedBox(height: 2),
                  VText(OfferItem.meta, variant: T.bodySmall, color: c.textSecondary),
                ]),
              ),
            ]),
            for (final o in visible)
              Container(
                key: ValueKey(o.id),
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(border: Border(top: BorderSide(color: c.borderSubtle))),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: gapped(12, [
                  Row(children: [
                    Img(o.avatar.asset, width: 40, height: 40, radius: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        VText('${o.name} offered ${o.amount}', variant: T.bodyMediumStrong),
                        VText(o.meta, variant: T.captionRegular, color: c.textSecondary),
                      ]),
                    ),
                  ]),
                  if (o.quote != null)
                    SizedBox(width: 300, child: VText(o.quote!, variant: T.bodySmall, color: c.textSecondary)),
                  if (o.status == OfferStatus.waiting)
                    Row(children: [
                      VButton(label: 'Accept', variant: ButtonVariant.dark, size: ButtonSize.small, onPress: () => _setStatus(o.id, OfferStatus.accepted)),
                      const SizedBox(width: 8),
                      VButton(label: 'Counter', variant: ButtonVariant.secondary, size: ButtonSize.small, onPress: () => _setStatus(o.id, OfferStatus.countered)),
                      const SizedBox(width: 8),
                      Tap(
                        onPress: () => _decline(o.id),
                        child: Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: VText('Decline', variant: T.bodySmallStrong, color: c.textSecondary, underline: true),
                        ),
                      ),
                    ]),
                ])),
              ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(color: c.bgSecondary, borderRadius: BorderRadius.circular(Radii.lg)),
              child: Row(children: [
                VIcon('sparkle', size: 18, color: c.iconBrand),
                const SizedBox(width: 10),
                SizedBox(width: 290, child: VText(offersNote, variant: T.bodySmall, color: c.textSecondary)),
              ]),
            ),
          ])),
        ),
      ),
    );
  }
}
