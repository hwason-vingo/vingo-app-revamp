import 'package:flutter/widgets.dart';

import '../../theme.dart';
import '../bid_models.dart';
import 'checkout_flow.dart';
import 'co_widgets.dart';

/// `?page=checkout`: a stand-in for the PDP (white page + product photo) that opens the address
/// sheet after the first frame and shows what `startCheckout` resolved to.
class CheckoutDemoPage extends StatefulWidget {
  const CheckoutDemoPage({super.key, this.product = datsun});
  final BidProduct product;

  @override
  State<CheckoutDemoPage> createState() => _CheckoutDemoPageState();
}

class _CheckoutDemoPageState extends State<CheckoutDemoPage> {
  bool? _result;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _open());
  }

  Future<void> _open() async {
    if (!mounted) return;
    final r = await startCheckout(context, product: widget.product, amount: widget.product.nextBid);
    if (mounted) setState(() => _result = r);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    return ColoredBox(
      color: VC.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 400, width: double.infinity, child: Image.asset(p.image, fit: BoxFit.cover)),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.title, style: VFont.titleLarge),
                const SizedBox(height: 12),
                Text(
                  _result == null ? 'Checkout open…' : 'startCheckout → $_result',
                  style: VFont.manrope(13, FontWeight.w700, VC.text2),
                ),
                const SizedBox(height: 20),
                CoButton(label: 'Open checkout (${inr(p.nextBid)})', onTap: _open),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
