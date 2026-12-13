// Figma: "Product · auction (full scroll)" 17:2 — 402x2280, pinned Top Bar + Action Footer.
import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../app/chrome.dart';
import '../../app/nav.dart';
import '../../app/types.dart';
import '../../assets/images.dart';
import '../../components/components.dart';
import '../../theme/theme.dart';
import '../../ui/format.dart';
import 'data.dart';

class _Rule extends StatelessWidget {
  const _Rule();
  @override
  Widget build(BuildContext context) => Container(height: 1, color: context.colors.borderSubtle);
}

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key});
  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  bool _saved = false;
  // Status bar is light over the photo; flip to dark once the white sheet scrolls under it.
  bool _pastGallery = false;
  final _scroll = ScrollController();
  final DateTime _endsAt = DateTime.now().add(const Duration(milliseconds: Auction.endsInMs));
  late final Timer _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));

  @override
  void initState() {
    super.initState();
    _timer;
    _scroll.addListener(() {
      final past = _scroll.offset > 340;
      if (past != _pastGallery) setState(() => _pastGallery = past);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final nav = Nav.of(context);
    final chrome = Chrome.of(context);
    final c = context.colors;
    final left = formatCountdown(_endsAt.difference(DateTime.now()).inMilliseconds);
    final hasLayer = nav.state.layer != null;
    void open() => nav.go(S.bidSheet);

    Widget between(List<Widget> children, {CrossAxisAlignment cross = CrossAxisAlignment.center}) =>
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: cross, children: children);
    Widget section(double gap, List<Widget> children) =>
        Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: gapped(gap, children));

    final sheet = Container(
      decoration: BoxDecoration(
        color: c.bgPrimary,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(Radii.x2l)),
      ),
      padding: const EdgeInsets.only(top: 32, left: 24, right: 24, bottom: 150),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: gapped(24, [
        section(8, [
          const VText(Auction.title, variant: T.titleXL, align: TextAlign.center),
          const VText(Auction.meta, variant: T.bodyMedium, align: TextAlign.center),
          VText(Auction.condition, variant: T.bodyMedium, color: c.textSecondary, align: TextAlign.center),
        ]),
        const RatingTrio(rating: '4.9', count: '14'),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          decoration: BoxDecoration(
            border: Border.all(color: c.borderDefault),
            borderRadius: BorderRadius.circular(Radii.xl),
          ),
          child: section(14, [
            between([
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                VText('Current bid', variant: T.captionRegular, color: c.textSecondary),
                const SizedBox(height: 2),
                VText(rupees(Auction.currentBid), variant: T.titleLarge),
              ]),
              // RN Badge is alignSelf: flex-start → sits at the top of the row.
              VBadge(type: BadgeType.live, label: 'Ends in $left'),
            ], cross: CrossAxisAlignment.start),
            section(8, [
              for (final (name, amount, ago) in Auction.bidders)
                between([
                  VText(name, variant: T.bodySmall),
                  VText('${rupees(amount)} · $ago', variant: T.bodySmall, color: c.textSecondary),
                ]),
            ]),
            Container(
              padding: const EdgeInsets.only(top: 12),
              decoration: BoxDecoration(border: Border(top: BorderSide(color: c.borderSubtle))),
              child: between([
                VText('Or buy it now for ${rupees(Auction.buyNow)}', variant: T.bodyMediumStrong),
                Tap(onPress: () {}, child: const VText('Buy now', variant: T.bodyMediumStrong, underline: true)),
              ]),
            ),
          ]),
        ),
        const _Rule(),
        section(24, [
          HighlightRow(
            icon: VIcon('verified', size: 28, color: c.iconPrimary),
            title: 'Re-verified by Vingo',
            description: 'Our hub checks movement, case and papers before it ships. Not as described? Full refund.',
          ),
          HighlightRow(
            icon: VIcon('truck', size: 28, color: c.iconPrimary),
            title: 'Delivered tomorrow by 7 PM',
            description: 'We pick it up from Arjun and bring it to your door. Free.',
          ),
          HighlightRow(
            icon: VIcon('returns', size: 28, color: c.iconPrimary),
            title: '3-day returns',
            description: 'Change your mind after delivery? Send it back within 3 days.',
          ),
        ]),
        const _Rule(),
        const SellerRow(),
        const _Rule(),
        section(12, const [
          VText('About this item', variant: T.titleMedium),
          VText(Auction.about, variant: T.bodyLarge),
          VButton(label: 'Show more', variant: ButtonVariant.tertiary, size: ButtonSize.medium, fullWidth: true),
        ]),
        const _Rule(),
        section(16, const [
          VText('Meet the seller', variant: T.titleMedium),
          SellerCard(),
          Align(
            alignment: Alignment.centerLeft,
            child: VButton(label: 'Message Arjun', variant: ButtonVariant.secondary, size: ButtonSize.medium),
          ),
        ]),
        const _Rule(),
        section(16, [
          const VText('More like this', variant: T.titleMedium),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              ListingCard(
                type: ListingType.auction, title: 'Steel diver, black dial', meta: 'Good · Jayanagar',
                price: '₹39,000', priceNote: '6 bids', image: Photo.watch, badgeLabel: 'LIVE · 5h',
              ),
              ListingCard(
                type: ListingType.buyNow, title: 'Field watch, 38 mm', meta: 'Like new · HSR',
                price: '₹22,500', priceNote: '★ 4.8', image: Photo.watch,
              ),
            ],
          ),
        ]),
      ])),
    );

    return ScreenFrame(
      statusBar: _pastGallery ? StatusBarStyle.dark : StatusBarStyle.light,
      homeIndicator: true,
      child: Stack(fit: StackFit.expand, children: [
        VScroll(
          controller: _scroll,
          child: Stack(children: [
            Img(Photo.watch.asset, width: double.infinity, height: 430),
            Positioned(
              right: 18,
              top: 370,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: const Color(0x8C000000), borderRadius: BorderRadius.circular(Radii.sm)),
                child: VText('1 / 12', variant: T.captionStrong, color: c.textOnBrand),
              ),
            ),
            Padding(padding: const EdgeInsets.only(top: 400), child: sheet),
          ]),
        ),
        if (_pastGallery && !hasLayer)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: chrome.top,
            child: IgnorePointer(child: ColoredBox(color: c.bgPrimary)),
          ),
        // Figma's bid-sheet frame shows the bare gallery behind the scrim (no top bar).
        if (!hasLayer)
          Positioned(
            top: chrome.top - 4,
            left: 0,
            right: 0,
            child: VTopBar(
              type: TopBarType.overlay,
              onBack: nav.back,
              favorited: _saved,
              onFavorite: () => setState(() => _saved = !_saved),
            ),
          ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: ActionFooter(
            type: ActionFooterType.auction,
            price: rupees(Auction.currentBid),
            note: 'Current bid · ${Auction.bids} bids',
            urgency: 'Ends in $left',
            onActionPress: open,
          ),
        ),
      ]),
    );
  }
}
