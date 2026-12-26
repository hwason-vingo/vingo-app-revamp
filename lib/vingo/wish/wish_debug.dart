import 'package:flutter/widgets.dart';

import '../shell/bottom_nav.dart';
import '../shell/header.dart';
import '../shell/home_feed.dart';
import 'wish_flow.dart';
import 'wish_sheet.dart';
import 'wish_style.dart';

const _kDemoWish = 'PS5 + 2 controllers, under ₹35k';

/// A state of the Orb flow for QA deep links (`?page=wish-…`, see docs/VINGO_FINAL.md).
class WishDemo {
  const WishDemo({this.text = '', this.focus = false, this.freezeMs, this.sheetPage, this.sheetLoading = false, this.play = false});
  final String text;
  final bool focus;

  /// Hold the flow this many ms after send.
  final int? freezeMs;

  /// Open the results sheet on this match.
  final int? sheetPage;
  final bool sheetLoading;

  /// Send [text] right away and let the whole flow play.
  final bool play;

  void apply(WishFlow flow) {
    flow.text.text = text;
    if (focus) {
      flow.focus.requestFocus();
      // Focus selects the whole field on web; put the caret at the end once it has settled.
      Future.delayed(const Duration(milliseconds: 150), () => flow.text.selection = TextSelection.collapsed(offset: text.length));
    }
    if (play) {
      flow.send();
    } else if (sheetPage != null) {
      flow.freezeAt(WishT.total, withWish: text);
      flow.sheetOpen = true;
      flow.openSheetWith(WishSheetRoute(wish: flow.wish, initialPage: sheetPage!, loaded: !sheetLoading, holdLoading: sheetLoading));
    } else if (freezeMs != null) {
      flow.freezeAt(freezeMs!, withWish: text);
    }
  }
}

/// The For You tab (header + Make a wish hub + nav) in one Orb state, pushed as a page.
class WishDemoPage extends StatelessWidget {
  const WishDemoPage({super.key, required this.demo});
  final WishDemo demo;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Stack(
      children: [
        Positioned.fill(child: HomeFeed(initialHub: HomeHub.wish, wishDemo: demo)),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: BottomNav(active: NavTab.home, onChange: (_) {}, bottomInset: (bottom - BottomNav.bottomGap).clamp(0, 100)),
        ),
      ],
    );
  }
}

WidgetBuilder _p(WishDemo d) => (_) => WishDemoPage(demo: d);

/// Every screen of the Orb row (Figma Wish page, "Wish · Orb · 01 … 13").
final Map<String, Widget Function(BuildContext)> wishDebugPages = {
  'wish-idle': _p(const WishDemo()), // 01 Idle
  'wish-typing': _p(const WishDemo(text: 'PS5 + 2 contr', focus: true)), // 02 Typing
  'wish-typed': _p(const WishDemo(text: _kDemoWish)), // 03 Typed
  'wish-gather': _p(const WishDemo(text: _kDemoWish, freezeMs: 620)), // 04 Gathering into the ball
  'wish-understanding': _p(const WishDemo(text: _kDemoWish, freezeMs: 2400)), // 05 Thinking · Understanding
  'wish-scanning': _p(const WishDemo(text: _kDemoWish, freezeMs: 4400)), // 06 Thinking · Scanning
  'wish-matching': _p(const WishDemo(text: _kDemoWish, freezeMs: 6400)), // 07 Thinking · Matching
  'wish-done': _p(const WishDemo(text: _kDemoWish, freezeMs: 7380)), // 08 Thinking · Done
  'wish-opening': _p(const WishDemo(text: _kDemoWish, freezeMs: 8000)), // 09 Ball opens into gradient
  'wish-sheet-loading': _p(const WishDemo(text: _kDemoWish, sheetPage: 0, sheetLoading: true)), // 10 Sheet loading
  'wish-sheet': _p(const WishDemo(text: _kDemoWish, sheetPage: 0)), // 11 Sheet · Match 1
  'wish-sheet-2': _p(const WishDemo(text: _kDemoWish, sheetPage: 1)), // 12 Sheet · Match 2
  'wish-sheet-3': _p(const WishDemo(text: _kDemoWish, sheetPage: 2)), // 13 Sheet · Match 3
  'wish-play': _p(const WishDemo(text: _kDemoWish, play: true)), // whole flow, live
  'wish-long': _p(const WishDemo(
    text: 'A Sony PS5 disc edition with two DualSense controllers, the original box and every cable, ideally under ₹35k near Indiranagar',
  )),
};
