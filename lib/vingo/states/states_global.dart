/// 01 · Global (light 2685:5261, dark 2738:47465…): app-wide states. They cover the whole app or
/// float over any screen, and win over every per-screen state.
library;

import 'dart:async';

import 'package:flutter/widgets.dart';

import '../shell/bottom_nav.dart';
import '../shell/home_feed.dart';
import 'states_frames.dart';
import 'states_tokens.dart';
import 'states_widgets.dart';

/// A demo request that fails again: what "Try again" runs on these pages.
Future<void> stFakeRequest() => Future<void>.delayed(const Duration(milliseconds: 900));

/// Global · 01 Opened offline · nothing saved (2685:5266). Cold start with no internet and an
/// empty cache; retries by itself when the connection returns.
class StOfflinePage extends StatelessWidget {
  const StOfflinePage({super.key});

  @override
  Widget build(BuildContext context) => const StMessageFrame(
    message: StMessage(
      art: StAsset.offline,
      title: 'You’re offline',
      body: 'Turn on Wi‑Fi or mobile data to see what’s on Vingo today.',
    ),
    actions: StPageActions(
      cta: StCta(label: 'Try again', onTap: stFakeRequest),
      link: 'Open Settings',
    ),
  );
}

/// Global · 04 Something went wrong (2685:5858) and 05 Trying again (2685:5887, [trying]): an
/// unhandled error. No error codes on screen. Trying again holds Loading for at least 600 ms.
class StErrorPage extends StatelessWidget {
  const StErrorPage({super.key, this.trying = false});
  final bool trying;

  @override
  Widget build(BuildContext context) => StMessageFrame(
    message: const StMessage(
      art: StAsset.error,
      title: 'Something went wrong',
      body: 'That’s on us, not you. Give it another try, or tell us if it keeps happening.',
    ),
    actions: StPageActions(
      cta: StCta(label: 'Try again', loading: trying, onTap: stFakeRequest),
      link: 'Get help',
    ),
  );
}

/// Global · 06 Vingo is down (2685:5919): 503 or the maintenance flag. Checks again every 30 s.
class StDownPage extends StatelessWidget {
  const StDownPage({super.key});

  @override
  Widget build(BuildContext context) => const StMessageFrame(
    message: StMessage(
      art: StAsset.maintenance,
      title: 'We’ll be right back',
      body: 'Vingo is getting a quick fix. We’ll open up again on our own, no need to refresh.',
    ),
    actions: StPageActions(cta: StCta(label: 'Check again', onTap: stFakeRequest)),
  );
}

/// Global · 07 Taking too long (2685:5948): first load passes 10 s with a connection. Loading
/// continues behind this screen.
class StSlowPage extends StatelessWidget {
  const StSlowPage({super.key});

  @override
  Widget build(BuildContext context) => StMessageFrame(
    message: const StMessage(
      art: StAsset.slow,
      title: 'This is taking a while',
      body: 'Your internet looks slow right now. Wait a little longer, or try again.',
    ),
    actions: StPageActions(
      cta: const StCta(label: 'Try again', onTap: stFakeRequest),
      link: 'Keep waiting',
      onLink: () => Navigator.of(context).maybePop(),
    ),
  );
}

/// Global · 02 Opened offline · saved content (2685:5295) and 03 Back online (2685:5571): the saved
/// home feed stays usable under a Notice 8 above the nav. Back online hides after 2 s (the demo
/// brings it back every few seconds so the motion can be checked).
class StSavedFeedPage extends StatefulWidget {
  const StSavedFeedPage({super.key, required this.status});
  final StNoticeStatus status;

  @override
  State<StSavedFeedPage> createState() => _StSavedFeedPageState();
}

class _StSavedFeedPageState extends State<StSavedFeedPage> {
  bool _shown = false;
  Timer? _t;

  bool get _online => widget.status == StNoticeStatus.backOnline;

  @override
  void initState() {
    super.initState();
    _t = Timer(const Duration(milliseconds: 300), _show);
  }

  void _show() {
    if (!mounted) return;
    setState(() => _shown = true);
    if (_online) _t = Timer(StMotion.backOnlineHide, _hide);
  }

  void _hide() {
    if (!mounted) return;
    setState(() => _shown = false);
    _t = Timer(const Duration(milliseconds: 1600), _show);
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: HomeFeed()),
        stNav(context, NavTab.home),
        Positioned(
          left: 16,
          right: 16,
          bottom: stNoticeBottom(context),
          child: StNoticeSlot(
            visible: _shown,
            child: StNotice(
              status: widget.status,
              body: _online ? null : 'Showing what we saved at 9:12',
            ),
          ),
        ),
      ],
    );
  }
}
