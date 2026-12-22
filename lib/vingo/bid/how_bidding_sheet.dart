import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../widgets/primitives.dart';
import 'bid_models.dart';
import 'bid_sheet.dart';
import 'bid_tokens.dart';
import 'dark_paint.dart';

/// "How bidding works" (Figma 08, 1553:32491).
Future<void> showHowBiddingSheet(BuildContext context, {required BidProduct product}) =>
    showVingoSheet<void>(context, (_) => HowBiddingSheet(product: product));

class HowBiddingSheet extends StatelessWidget {
  const HowBiddingSheet({super.key, required this.product});
  final BidProduct product;

  @override
  Widget build(BuildContext context) {
    const steps = [
      (BidAssets.i3dGavel, 'Place your bid', 'Name a price you’re happy with.'),
      (BidAssets.i3dHand, 'The seller accepts', 'The seller reviews the bids and accepts one.'),
      (BidAssets.i3dCard, 'Pay to confirm your order', 'Your order is confirmed as soon as you pay.'),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHeader(title: 'How bidding works', subtitle: '${product.eventLabel} · highest bid wins'),
        const SizedBox(height: 16),
        for (final (i, s) in steps.indexed) ...[
          if (i > 0) const SizedBox(height: 14),
          Entrance(
            delay: Duration(milliseconds: 80 + 60 * i),
            dy: 8,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon3d(s.$1),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.$2, style: BidText.bodyMediumStrong),
                      const SizedBox(height: 2),
                      Text(s.$3, style: BidText.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 40,
                decoration: BoxDecoration(
                  color: VTheme.pick(VC.yellow500, DarkInk.accentYellow),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'You’re not paying now. You only pay if the seller accepts.',
                  style: BidText.bodyMediumStrong,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const BidDivider(),
        const SizedBox(height: 16),
        Text(
          'After that, we take over. The seller ships to Vingo, our team verifies it, and Vingo ships it to you.',
          style: BidText.bodySmall,
        ),
        const SizedBox(height: 16),
        SheetButton(label: 'Got it', height: 54, onTap: () => VingoSheet.close(context)),
      ],
    );
  }
}
