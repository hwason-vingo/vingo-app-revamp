import 'package:flutter/widgets.dart';

/// Home feed under the header (Top Deals hub). Figma 936:1181 body: Banner carousel →
/// Picked for you → Browse categories → Recently viewed → Sell banner → Collector boxes →
/// Sold near you → Sell categories.  (Placeholder — being built.)
class HomeBody extends StatelessWidget {
  const HomeBody({super.key, required this.category});
  final String category;

  @override
  Widget build(BuildContext context) => const SizedBox(height: 1200);
}
