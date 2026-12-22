import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/scheduler.dart' show timeDilation;
import 'package:material_ui/material_ui.dart' show MaterialApp, ThemeData, PageTransitionsTheme, Colors, ColorScheme, NoSplash;
import 'package:flutter/widgets.dart';

import 'debug_routes.dart';
import 'explore/explore_screen.dart';
import 'shell/bottom_nav.dart';
import 'shell/header.dart';
import 'shell/home_feed.dart';
import 'theme.dart';
import 'widgets/device_frame.dart';
import 'widgets/primitives.dart';

/// Final Home + Events build (Figma dev handoff pages). Launches straight into the For You tab.
///
/// Web deep links for QA (also used by tool/vingo_shots.mjs):
///   ?hub=events | wish          open Home with that hub selected (`coming` = old alias of wish)
///   ?category=3                 open Home with that category tab selected
///   ?tab=explore[&cat=N]        open the Explore tab (N = 0 Electronics … 16 Beauty; default 1 Collectibles)
///   ?page=`id`                  push a registered inner page on top (see debug_routes.dart)
///   &slow=8                     play every animation 8× slower (motion review)
///   &bare=1                     no bezel (exact 402 × 874 for pixel diffs)
class VingoFinalApp extends StatelessWidget {
  const VingoFinalApp({super.key});

  @override
  Widget build(BuildContext context) {
    final params = kIsWeb ? Uri.base.queryParameters : const <String, String>{};
    final slow = double.tryParse(params['slow'] ?? '');
    if (slow != null && slow > 0) timeDilation = slow;
    if (params.containsKey('signedin')) HomeHeader.signedIn.value = true;
    return MaterialApp(
      title: 'Vingo',
      debugShowCheckedModeBanner: false,
      color: VC.yellow500,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: VC.white,
        canvasColor: VC.white,
        fontFamily: 'PlusJakartaSans',
        colorScheme: const ColorScheme.light(primary: VC.ink, secondary: VC.yellow500, surface: VC.white),
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
        // iOS-style pushes with edge-swipe back on every platform (the app is designed for iPhone).
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
            TargetPlatform.android: CupertinoPageTransitionsBuilder(),
            TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
            TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
            TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
            TargetPlatform.fuchsia: CupertinoPageTransitionsBuilder(),
          },
        ),
      ),
      builder: (context, child) => DeviceFrame(
        bare: params.containsKey('bare'),
        child: DefaultTextStyle(style: VFont.pjs(14, FontWeight.w400, VC.ink), child: child!),
      ),
      home: VingoRoot(params: params),
    );
  }
}

/// Tabs + floating bottom nav. Inner pages are pushed on the app navigator, above the nav.
class VingoRoot extends StatefulWidget {
  const VingoRoot({super.key, this.params = const {}});
  final Map<String, String> params;

  @override
  State<VingoRoot> createState() => _VingoRootState();
}

class _VingoRootState extends State<VingoRoot> {
  late NavTab _tab = widget.params['tab'] == 'explore' ? NavTab.explore : NavTab.home;

  @override
  void initState() {
    super.initState();
    final page = widget.params['page'];
    if (page != null && debugPages.containsKey(page)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) pushPage(context, debugPages[page]!(context));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.params;
    final hub = switch (p['hub']) {
      'events' => HomeHub.events,
      'wish' || 'coming' => HomeHub.wish,
      _ => HomeHub.topDeals,
    };
    final category = (int.tryParse(p['category'] ?? '') ?? 0).clamp(0, kCategories.length - 1);
    final bottom = MediaQuery.paddingOf(context).bottom;
    return ColoredBox(
      color: VC.white,
      child: Stack(
        children: [
          Positioned.fill(
            child: IndexedStack(
              index: _tab.index,
              children: [
                HomeFeed(initialHub: hub, initialCategory: category),
                ExploreScreen(initial: int.tryParse(p['cat'] ?? '')),
                const _TabPlaceholder(title: 'Sell', line: 'Instant price. Free pickup.'),
                const _TabPlaceholder(title: 'Bids', line: 'Your live bids and wins show up here.'),
                const _TabPlaceholder(title: 'Profile', line: 'Sign in to see your orders and listings.'),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            // The pill sits just above the home indicator: 12 px gap + whatever the safe area adds beyond it.
            child: BottomNav(
              active: _tab,
              onChange: (t) {
                BottomNav.collapsed.value = false;
                setState(() => _tab = t);
              },
              bottomInset: (bottom - BottomNav.bottomGap).clamp(0, 100),
            ),
          ),
        ],
      ),
    );
  }
}

/// Sell / Bids / User are outside this handoff; they get a calm placeholder so the nav is testable.
class _TabPlaceholder extends StatelessWidget {
  const _TabPlaceholder({required this.title, required this.line});
  final String title, line;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + 24, 20, 0),
      child: Entrance(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: VFont.pjs(28, FontWeight.w600, VC.ink, ls: -0.56)),
            const SizedBox(height: 6),
            Text(line, style: VFont.manrope(14, FontWeight.w500, VC.text2)),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(color: VC.yellow50, borderRadius: BorderRadius.circular(999)),
              child: Text('Not part of this handoff yet', style: VFont.manrope(12, FontWeight.w700, VC.ink)),
            ),
          ],
        ),
      ),
    );
  }
}
