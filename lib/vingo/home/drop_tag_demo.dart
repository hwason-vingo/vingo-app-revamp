import 'package:flutter/widgets.dart';

import '../theme.dart';
import 'home_data.dart';
import 'rail_card.dart';

/// QA page (`?page=home-drop-tag`): a rail with today's drop in it, to check the "Drop of the day" tag
/// (Home handoff 04b · Drop of the day tag) in light and dark.
class DropTagDemoPage extends StatelessWidget {
  const DropTagDemoPage({super.key});

  @override
  Widget build(BuildContext context) {
    final rail = homeContentFor('Collectibles').rails.first;
    return ColoredBox(
      color: VC.white,
      child: Padding(
        padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top + 24),
        child: Align(
          alignment: Alignment.topCenter,
          child: RailSection(title: rail.title, items: rail.items),
        ),
      ),
    );
  }
}
