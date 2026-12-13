import 'package:flutter/widgets.dart';

import 'bid_models.dart';

/// Product page for a live drop (Figma "Bid flow · 03 PDP" 1553:30270 and its states). (Placeholder — being built.)
class BidPdpScreen extends StatelessWidget {
  const BidPdpScreen({super.key, this.product = datsun});
  final BidProduct product;

  @override
  Widget build(BuildContext context) => const ColoredBox(color: Color(0xFFFFFFFF));
}
