/// Figma: "Selling · Today" (18:266).
library;

import 'package:flutter/widgets.dart';

import '../../app/chrome.dart';
import '../../assets/images.dart';
import '../../app/nav.dart';
import '../../app/types.dart';
import '../../components/components.dart';
import '../../theme/theme.dart';
import 'data.dart';

class _Glow extends StatelessWidget {
  const _Glow();

  @override
  Widget build(BuildContext context) {
    final b = context.colors.bgBrand;
    // Figma: 200px ellipse, #5A2EF5 @60%, 30px blur (frame is 320 incl. blur margin).
    return IgnorePointer(
      child: SizedBox(
        width: 320,
        height: 320,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              radius: 0.5,
              colors: [
                b.withValues(alpha: 0.58),
                b.withValues(alpha: 0.55),
                b.withValues(alpha: 0.3),
                b.withValues(alpha: 0.1),
                b.withValues(alpha: 0),
              ],
              stops: const [0, 0.4, 0.625, 0.8, 1],
            ),
          ),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.kind, required this.card, this.onPress, this.children = const []});
  final String kind;
  final TodayCard card;
  final VoidCallback? onPress;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Tap(
      button: false,
      onPress: onPress,
      child: Container(
        width: 354,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(border: Border.all(color: c.borderDefault), borderRadius: BorderRadius.circular(Radii.xl)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: gapped(14, [
          Row(children: [
            Img(card.photo.asset, width: 56, height: 56, radius: 12),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: gapped(2, [
                VText(kind, variant: T.captionStrong, color: c.textBrand),
                VText(card.title, variant: T.bodyMediumStrong),
                VText(card.body, variant: T.bodySmall, color: c.textSecondary),
              ])),
            ),
          ]),
          ...children,
        ])),
      ),
    );
  }
}

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});
  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  int _chip = 0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final chrome = Chrome.of(context);
    final nav = Nav.of(context);
    return VScroll(
      padding: EdgeInsets.only(top: chrome.top + 12, bottom: chrome.tabBar + 24, left: 24, right: 24),
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 354,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: gapped(20, [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  VText(Today.greeting[0], variant: T.titleXL),
                  VText(Today.greeting[1], variant: T.titleXL),
                ]),
                Tap(
                  semanticLabel: 'New listing',
                  onPress: () => nav.go(S.newListing),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.borderDefault)),
                    alignment: Alignment.center,
                    child: VIcon('plus', size: 20, color: c.iconPrimary),
                  ),
                ),
              ],
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(Radii.xl),
              child: Container(
                width: 354,
                height: 124,
                color: c.bgInverse,
                child: Stack(clipBehavior: Clip.none, children: [
                  const Positioned(left: 160, top: -110, child: _Glow()),
                  Positioned(left: 20, top: 20, child: VText(Today.payoutCaption, variant: T.captionRegular, color: c.textTertiary)),
                  Positioned(left: 20, top: 38, child: VText(Today.payoutAmount, variant: T.titleXL, color: c.textInverse)),
                  Positioned(left: 20, top: 84, child: VText(Today.payoutFoot, variant: T.bodySmall, color: c.textInverse)),
                  for (var i = 0; i < Today.bars.length; i++)
                    Positioned(
                      left: 236 + i * 16.0,
                      top: 100 - Today.bars[i],
                      width: 10,
                      height: Today.bars[i],
                      child: Opacity(
                        opacity: i != 5 ? 0.35 : 1,
                        child: DecoratedBox(
                          decoration: BoxDecoration(color: c.textInverse, borderRadius: BorderRadius.circular(3)),
                        ),
                      ),
                    ),
                ]),
              ),
            ),
            Row(children: gapped(8, [
              for (var i = 0; i < Today.chips.length; i++)
                VChip(label: Today.chips[i], selected: _chip == i, onPress: () => setState(() => _chip = i)),
            ], horizontal: true)),
            _Card(kind: 'OFFERS', card: Today.offers, onPress: () => nav.goTab(TabId.offers), children: [
              Row(children: [
                VButton(label: 'Review offers', variant: ButtonVariant.dark, size: ButtonSize.small, onPress: () => nav.goTab(TabId.offers)),
                const SizedBox(width: 8),
                VButton(label: 'Counter ₹60,000', variant: ButtonVariant.secondary, size: ButtonSize.small, onPress: () => nav.goTab(TabId.offers)),
              ]),
            ]),
            const _Card(kind: 'PICKUP', card: Today.pickup),
            _Card(kind: 'DRAFT', card: Today.draft, onPress: () => nav.go(S.newListing), children: [
              VButton(label: 'Continue', variant: ButtonVariant.secondary, size: ButtonSize.small, onPress: () => nav.go(S.newListing)),
            ]),
          ])),
        ),
      ),
    );
  }
}
