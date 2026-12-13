import 'package:flutter/widgets.dart';

import '../../app/chrome.dart';
import '../../components/components.dart';
import '../../theme/theme.dart';

/// Tabs that exist in the product rules (Watchlist, Messages, Listings) but have NO frame in Figma yet.
/// Shown as an explicit, honest empty state so nobody mistakes them for finished design.
class Placeholder extends StatelessWidget {
  const Placeholder({super.key, required this.title, required this.icon, required this.note});
  final String title, icon, note;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final chrome = Chrome.of(context);
    return VScroll(
      padding: EdgeInsets.only(top: chrome.top + 12, bottom: chrome.tabBar + 24, left: 24, right: 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        VText(title, variant: T.titleXL),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(color: c.bgSecondary, borderRadius: BorderRadius.circular(Radii.xl)),
          child: Column(children: gapped(12, [
            VIcon(icon, size: 32, color: c.iconSecondary),
            const VText('Not designed yet', variant: T.headingCard),
            VText(note, variant: T.bodySmall, color: c.textSecondary, align: TextAlign.center),
          ])),
        ),
      ]),
    );
  }
}
