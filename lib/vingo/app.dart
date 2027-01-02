import 'dart:ui' as ui;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageTransitionsBuilder, CupertinoSwitch;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/scheduler.dart' show timeDilation;
import 'package:flutter/services.dart' show SystemChrome;
import 'package:material_ui/material_ui.dart' show MaterialApp, ThemeData, PageTransitionsTheme, Colors, ColorScheme, NoSplash;
import 'bids/bids_list.dart';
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
///   ?tab=bids                   open the Bids tab (MOCK, see lib/vingo/bids)
///   ?tab=user                   open the User tab (Profile placeholder with the Dark mode switch)
///   ?page=`id`                  push a registered inner page on top (see debug_routes.dart)
///   &dark=1                     start in dark mode (add to any of the above)
///   &slow=8                     play every animation 8× slower (motion review)
///   &bare=1                     no bezel (exact 402 × 874 for pixel diffs)
class VingoFinalApp extends StatefulWidget {
  const VingoFinalApp({super.key});

  @override
  State<VingoFinalApp> createState() => _VingoFinalAppState();
}

class _VingoFinalAppState extends State<VingoFinalApp> {
  final params = kIsWeb ? Uri.base.queryParameters : const <String, String>{};

  @override
  void initState() {
    super.initState();
    final slow = double.tryParse(params['slow'] ?? '');
    if (slow != null && slow > 0) timeDilation = slow;
    if (params.containsKey('signedin')) HomeHeader.signedIn.value = true;
    if (params['dark'] == '1') VTheme.mode.value = true;
  }

  @override
  Widget build(BuildContext context) => _ThemeSwitcher(builder: _app);

  /// The whole app for the current [VTheme] palette. [_ThemeSwitcher] builds it under a key per
  /// mode, so a switch remounts every screen (const widgets, tweens and painters included).
  Widget _app(BuildContext context) {
    final dark = VTheme.dark;
    return MaterialApp(
      title: 'Vingo',
      debugShowCheckedModeBanner: false,
      color: VC.yellow500,
      theme: ThemeData(
        useMaterial3: true,
        brightness: dark ? Brightness.dark : Brightness.light,
        scaffoldBackgroundColor: VC.white,
        canvasColor: VC.white,
        fontFamily: 'PlusJakartaSans',
        colorScheme: dark
            ? ColorScheme.dark(primary: VC.ink, secondary: VC.yellow500, surface: VC.white)
            : ColorScheme.light(primary: VC.ink, secondary: VC.yellow500, surface: VC.white),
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

/// Light ⇄ dark switch for the whole app. [VTheme.setDark] first asks it for a snapshot of the
/// current frame ([VTheme.beforeSwitch]); when [VTheme.mode] then changes it remounts the app under
/// a new key (so every screen, const widgets included, is rebuilt with the new palette) and
/// cross-fades the snapshot away over [VMotion.theme] (250 ms ease-out). Also sets the status-bar
/// style for the mode (light text in dark). A change of [VTheme.mode] made directly switches
/// without the fade.
class _ThemeSwitcher extends StatefulWidget {
  const _ThemeSwitcher({required this.builder});
  final WidgetBuilder builder;

  @override
  State<_ThemeSwitcher> createState() => _ThemeSwitcherState();
}

class _ThemeSwitcherState extends State<_ThemeSwitcher> with SingleTickerProviderStateMixin {
  final _boundary = GlobalKey();
  late bool _dark = VTheme.dark;
  ui.Image? _snapshot, _pending;
  late final AnimationController _fade = AnimationController(vsync: this, duration: VMotion.theme);

  @override
  void initState() {
    super.initState();
    VTheme.mode.addListener(_onMode);
    VTheme.beforeSwitch = _capture;
    _applySystemUi();
  }

  @override
  void dispose() {
    VTheme.mode.removeListener(_onMode);
    if (VTheme.beforeSwitch == _capture) VTheme.beforeSwitch = null;
    _fade.dispose();
    _snapshot?.dispose();
    _pending?.dispose();
    super.dispose();
  }

  void _applySystemUi() {
    if (!kIsWeb) SystemChrome.setSystemUIOverlayStyle(VTheme.systemUi);
  }

  /// Snapshot of the app as it is now (old palette), taken before [VTheme.mode] changes.
  Future<void> _capture() async {
    final box = _boundary.currentContext?.findRenderObject();
    if (box is! RenderRepaintBoundary) return;
    try {
      final shot = await box.toImage(pixelRatio: MediaQuery.devicePixelRatioOf(context));
      _pending?.dispose();
      _pending = shot;
    } catch (_) {
      // No snapshot: the switch happens without the fade.
    }
  }

  void _onMode() {
    if (VTheme.dark == _dark) return;
    final shot = _pending;
    _pending = null;
    setState(() {
      _snapshot?.dispose();
      _snapshot = shot;
      _dark = VTheme.dark;
    });
    _applySystemUi();
    if (shot != null) {
      _fade.forward(from: 0).whenComplete(() {
        if (!mounted || _snapshot != shot) return;
        setState(() => _snapshot = null);
        shot.dispose();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final shot = _snapshot;
    return Stack(
      textDirection: TextDirection.ltr,
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          key: _boundary,
          child: KeyedSubtree(key: ValueKey(_dark), child: Builder(builder: widget.builder)),
        ),
        if (shot != null)
          IgnorePointer(
            child: FadeTransition(
              opacity: ReverseAnimation(CurvedAnimation(parent: _fade, curve: Curves.easeOut)),
              child: RawImage(image: shot, fit: BoxFit.fill),
            ),
          ),
      ],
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
  /// The selected tab survives the remount of a light ⇄ dark switch (the switch lives on the User tab).
  static NavTab? _lastTab;
  static bool _openedDebugPage = false;

  late NavTab _tab = _lastTab ??
      switch (widget.params['tab']) {
        'explore' => NavTab.explore,
        'bids' => NavTab.bids,
        'user' => NavTab.profile,
        _ => NavTab.home,
      };

  @override
  void initState() {
    super.initState();
    final page = widget.params['page'];
    if (page != null && debugPages.containsKey(page) && !_openedDebugPage) {
      _openedDebugPage = true;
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
                const BidsListScreen(), // MOCK, not final (Figma "Bids" 3379:2372)
                const _ProfileTab(),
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
                _lastTab = t;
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

/// Sell / User are outside this handoff; they get a calm placeholder so the nav is testable.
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

/// User tab: the profile is outside the handoffs, so this is a calm placeholder holding the one
/// setting that exists — the Dark mode switch, the only trigger for dark mode ([VTheme.mode]).
class _ProfileTab extends StatelessWidget {
  const _ProfileTab();

  /// After the first visit the page no longer plays its entrance, so a light ⇄ dark switch (which
  /// remounts the app) does not replay it.
  static bool _entered = false;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Profile', style: VFont.pjs(28, FontWeight.w600, VC.ink, ls: -0.56)),
        const SizedBox(height: 6),
        Text('Sign in to see your orders and listings.', style: VFont.manrope(14, FontWeight.w500, VC.text2)),
        const SizedBox(height: 24),
        const _DarkModeRow(),
      ],
    );
    final animate = !_entered;
    _entered = true;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + 24, 20, 0),
      child: animate ? Entrance(child: content) : content,
    );
  }
}

/// "Dark mode" row: label + caption and an iOS switch (track `bg/trust` when on, `border/default`
/// when off, white knob). Tapping anywhere on the row toggles it too.
class _DarkModeRow extends StatelessWidget {
  const _DarkModeRow();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: VTheme.mode,
      builder: (context, dark, _) => Pressable(
        scale: 0.98,
        onTap: () => VTheme.setDark(!dark),
        child: Container(
          height: 68,
          padding: const EdgeInsets.fromLTRB(16, 0, 12, 0),
          decoration: BoxDecoration(color: VC.bg2, borderRadius: BorderRadius.circular(16)),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Dark mode', style: VFont.bodyLarge),
                    const SizedBox(height: 2),
                    Text(dark ? 'On' : 'Off', style: VFont.caption),
                  ],
                ),
              ),
              CupertinoSwitch(
                value: dark,
                onChanged: VTheme.setDark,
                activeTrackColor: VC.green500,
                inactiveTrackColor: VTheme.pick(const Color(0xFFD1D1D1), const Color(0xFF3A3A41)), // border/default
                thumbColor: VC.onColour,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
