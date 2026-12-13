// Figma page "Home page" (43:2): Home · Home 46:607, Home · Events 48:265,
// Home · Picks for you 48:544, Home · New finds 49:643. Content-only tab screen.
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../app/chrome.dart';
import '../../app/nav.dart';
import '../../app/types.dart';
import '../../assets/images.dart';
import '../../components/components.dart';
import '../../theme/theme.dart';
import '../../ui/format.dart';
import 'data.dart' as data;
import 'data.dart' show FeedId;

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key, this.initialFeed = FeedId.home});
  final FeedId initialFeed;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  late FeedId _feed = widget.initialFeed;

  @override
  void didUpdateWidget(ExploreScreen old) {
    super.didUpdateWidget(old);
    if (old.initialFeed != widget.initialFeed) _feed = widget.initialFeed;
  }

  @override
  Widget build(BuildContext context) {
    final chrome = Chrome.of(context);
    return ColoredBox(
      color: context.colors.bgPrimary,
      child: VScroll(
        padding: EdgeInsets.only(bottom: chrome.tabBar + 37),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _Header(feed: _feed, onFeed: (f) => setState(() => _feed = f), top: chrome.top),
          switch (_feed) {
            FeedId.home => const _HomeFeed(),
            FeedId.events => const _EventsFeed(),
            FeedId.picks => const _PicksFeed(),
            FeedId.newFinds => const _NewFeed(),
          },
        ]),
      ),
    );
  }
}

/* ───────────────────────── Header ───────────────────────── */

class _Header extends StatefulWidget {
  const _Header({required this.feed, required this.onFeed, required this.top});
  final FeedId feed;
  final ValueChanged<FeedId> onFeed;
  final double top;

  @override
  State<_Header> createState() => _HeaderState();
}

class _HeaderState extends State<_Header> {
  CategoryIconName _category = CategoryIconName.all;
  final _tabs = ScrollController();

  @override
  void initState() {
    super.initState();
    _syncTabs();
  }

  @override
  void didUpdateWidget(_Header old) {
    super.didUpdateWidget(old);
    if (old.feed != widget.feed) _syncTabs();
  }

  // Figma scrolls the feed tab row to its end for Picks / New finds.
  void _syncTabs() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_tabs.hasClients) return;
      final toEnd = widget.feed == FeedId.picks || widget.feed == FeedId.newFinds;
      _tabs.jumpTo(toEnd ? _tabs.position.maxScrollExtent : 0);
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final nav = Nav.of(context);
    final theme = data.feedHeader[widget.feed]!;
    final g = theme.gradient ?? (lightColors.bgBrand, darkColors.borderBrand);
    // Nested theme for the chips. Like the React provider (useState(initial)), it keeps the scheme it
    // was mounted with: opening on Home and switching to Events keeps the dark chip styling.
    return ThemeProvider(
      initial: theme.dark ? Scheme.dark : Scheme.light,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [g.$1, g.$2]),
        ),
        child: Padding(
          padding: EdgeInsets.only(top: widget.top, bottom: 6),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Padding(
              padding: const EdgeInsets.only(top: 6, left: 16, right: 16),
              child: HomeSearch(
                width: null,
                placeholder: 'Search for "${theme.search}"',
                onPress: () => nav.go(S.searchResults),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 42,
              child: VScroll(
                horizontal: true,
                controller: _tabs,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: gapped(8, [
                    for (final (id, label, icon) in data.feedTabs)
                      HomeTab(
                        label: label,
                        selected: widget.feed == id,
                        icon: VIcon(icon, size: 16, color: lightColors.iconPrimary),
                        onPress: () => widget.onFeed(id),
                      ),
                  ], horizontal: true),
                ),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 60,
              child: VScroll(
                horizontal: true,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: gapped(2, [
                    for (final cat in CategoryIconName.values)
                      HomeCategory(category: cat, selected: _category == cat, onPress: () => setState(() => _category = cat)),
                  ], horizontal: true),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

/* ───────────────────────── Shared pieces ───────────────────────── */

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.subtitle, required this.top});
  final String title, subtitle;
  final double top;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(top: top, bottom: 14, left: 24, right: 24),
        child: SectionHeader(title: title, subtitle: subtitle, onArrowPress: () => Nav.of(context).go(S.categories)),
      );
}

/// Horizontal rail: gap 12, 24px side padding, items top-aligned.
class _HRail extends StatelessWidget {
  const _HRail({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => VScroll(
        horizontal: true,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: gapped(12, children, horizontal: true)),
      );
}

class _Rail extends StatelessWidget {
  const _Rail(this.items);
  final List<Listing> items;

  @override
  Widget build(BuildContext context) => _HRail(children: [
        for (final it in items) ListingCard.from(it, onPress: () => Nav.of(context).go(S.product)),
      ]);
}

class _Strip extends StatelessWidget {
  const _Strip({required this.surface, required this.icon, required this.children});
  final Color surface;
  final String icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 20, left: 24, right: 24),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(Radii.lg)),
          child: Row(children: gapped(12, [VIcon(icon, size: 20, color: context.colors.iconPrimary), ...children], horizontal: true)),
        ),
      );
}

/* ───────────────────────── Home ───────────────────────── */

class _HomeFeed extends StatelessWidget {
  const _HomeFeed();

  @override
  Widget build(BuildContext context) {
    final nav = Nav.of(context);
    final c = context.colors;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
        padding: const EdgeInsets.only(top: 20, left: 24, right: 24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(Radii.xl),
            child: Container(
              color: c.surfaceIris,
              padding: const EdgeInsets.only(left: 20, right: 8, top: 18, bottom: 18),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    VText('VINGO DAYS · TILL SUNDAY', variant: T.captionBadge, color: c.textBrand),
                    const SizedBox(height: 6),
                    const VText('Re-verified phones, up to 30% below new', variant: T.titleSmall),
                    const SizedBox(height: 6),
                    const Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: VButton(label: 'Shop the drop', variant: ButtonVariant.dark, size: ButtonSize.small),
                    ),
                  ]),
                ),
                const SizedBox(width: 4),
                MultiplyImage(Object3d.phone.asset, width: 112, height: 126),
              ]),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: gapped(6, [
              for (var i = 0; i < 5; i++)
                Container(
                  height: 6,
                  width: i == 0 ? 16 : 6,
                  decoration: BoxDecoration(
                    color: i == 0 ? c.bgBrand : c.borderDefault,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
            ], horizontal: true),
          ),
        ]),
      ),
      const _Section(top: 24, title: 'Ending soon near you', subtitle: 'Live auctions in Bengaluru, closing in the next 3 hours'),
      _Rail(data.endingSoon),
      const _Section(top: 32, title: 'Shop by moment', subtitle: 'Picked for what you’re planning, not just what it is'),
      _HRail(children: [for (final m in data.moments) MomentCard(theme: m, onPress: () => nav.go(S.categories))]),
      const _Section(top: 32, title: 'Fresh near you', subtitle: 'Listed in the last 24 hours within 5 km'),
      _Rail(data.freshNearYou),
      const SizedBox(height: 2),
    ]);
  }
}

/* ───────────────────────── Events ───────────────────────── */

class _EventsFeed extends StatefulWidget {
  const _EventsFeed();
  @override
  State<_EventsFeed> createState() => _EventsFeedState();
}

class _EventsFeedState extends State<_EventsFeed> {
  final DateTime _endsAt = DateTime.now().add(data.heroCountdown);
  late final Timer _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final left = math.max(0, (_endsAt.difference(DateTime.now()).inMilliseconds / 1000).floor());
    final parts = [
      (pad2(left ~/ 3600), 'hrs'),
      (pad2((left % 3600) ~/ 60), 'min'),
      (pad2(left % 60), 'sec'),
    ];

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
        padding: const EdgeInsets.only(top: 20, left: 24, right: 24),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(Radii.xl),
          child: Container(
            height: 296,
            color: c.bgInverse,
            child: Stack(children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: gapped(10, [
                  const VBadge(type: BadgeType.live, label: 'LIVE TONIGHT · 8 PM'),
                  SizedBox(width: 200, child: VText('Watch night auction', variant: T.titleLarge, color: c.textInverse)),
                  SizedBox(
                    width: 200,
                    child: VText('38 re-verified watches · opening bids from ₹4,000',
                        variant: T.bodySmall, color: lightColors.textTertiary),
                  ),
                  Container(
                    height: 106,
                    padding: const EdgeInsets.only(top: 6),
                    child: Row(children: [
                      for (final (v, u) in parts) ...[
                        Container(
                          width: 50,
                          height: 52,
                          decoration: BoxDecoration(color: darkColors.bgGlass, borderRadius: BorderRadius.circular(12)),
                          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                            VText(v, variant: T.titleSmall, color: c.textInverse),
                            VText(u, variant: T.captionRegular, color: lightColors.textTertiary),
                          ]),
                        ),
                        const SizedBox(width: 8),
                      ],
                      const Spacer(),
                      const SizedBox(width: 8),
                      const VButton(label: 'Remind me', size: ButtonSize.small),
                    ]),
                  ),
                ])),
              ),
              Positioned(left: 234, top: 20, child: Img(Object3d.watch.asset, width: 100, height: 112, radius: 16)),
            ]),
          ),
        ),
      ),
      const _Section(top: 28, title: 'Live now', subtitle: 'Auctions you can still win tonight'),
      _Rail(data.liveNow),
      const _Section(top: 32, title: 'Upcoming events', subtitle: 'Drops and swap meets in Bengaluru'),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(children: [
          for (var i = 0; i < data.upcomingEvents.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                border: i < data.upcomingEvents.length - 1 ? Border(bottom: BorderSide(color: c.borderSubtle)) : null,
              ),
              child: Row(children: [
                Container(
                  width: 52,
                  height: 56,
                  decoration: BoxDecoration(
                    color: c.surface(data.upcomingEvents[i].$3),
                    borderRadius: BorderRadius.circular(Radii.lg),
                  ),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    VText(data.upcomingEvents[i].$1, variant: T.captionBadge, color: c.textSecondary),
                    VText(data.upcomingEvents[i].$2, variant: T.titleSmall),
                  ]),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    VText(data.upcomingEvents[i].$4, variant: T.bodyMediumStrong, maxLines: 1),
                    const SizedBox(height: 2),
                    VText(data.upcomingEvents[i].$5, variant: T.captionRegular, color: c.textSecondary),
                  ]),
                ),
                const SizedBox(width: 14),
                const VButton(label: 'Remind me', variant: ButtonVariant.secondary, size: ButtonSize.small),
              ]),
            ),
        ]),
      ),
    ]);
  }
}

/* ───────────────────────── Picks for you ───────────────────────── */

class _PicksFeed extends StatelessWidget {
  const _PicksFeed();

  @override
  Widget build(BuildContext context) {
    final nav = Nav.of(context);
    final c = context.colors;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _Strip(surface: c.bgBrandSubtle, icon: 'sparkle', children: [
        const Expanded(child: VText('Picked from your interests: watches, cameras and audio', variant: T.bodySmall)),
        VText('Edit', variant: T.bodySmallStrong, color: c.textBrand),
      ]),
      const _Section(top: 28, title: 'Because you watched', subtitle: 'Similar to Steel automatic, green dial'),
      _Rail(data.becauseYouWatched),
      const _Section(top: 32, title: 'Under your budget', subtitle: 'Everything here is under ₹30k'),
      _Rail(data.underBudget),
      const _Section(top: 32, title: 'Your shelves', subtitle: 'Saved searches and things you keep coming back to'),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (label, more) in data.shelves)
              CollectionTile(label: label, more: more, onPress: () => nav.go(S.categories)),
          ],
        ),
      ),
    ]);
  }
}

/* ───────────────────────── New finds ───────────────────────── */

class _NewFeed extends StatefulWidget {
  const _NewFeed();
  @override
  State<_NewFeed> createState() => _NewFeedState();
}

class _NewFeedState extends State<_NewFeed> {
  String _chip = data.filterChips.first;

  @override
  Widget build(BuildContext context) {
    final nav = Nav.of(context);
    final c = context.colors;
    final grid = data.newFindsGrid;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _Strip(surface: c.bgSuccessSubtle, icon: 'bolt', children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const VText('128 new listings near you since yesterday', variant: T.bodySmallStrong),
            const SizedBox(height: 2),
            VText('Updated 2 min ago · within 5 km', variant: T.captionRegular, color: c.textSecondary),
          ]),
        ),
      ]),
      VScroll(
        horizontal: true,
        padding: const EdgeInsets.only(left: 24, right: 24, top: 16),
        child: Row(
          children: gapped(8, [
            for (final chip in data.filterChips)
              VChip(label: chip, selected: _chip == chip, onPress: () => setState(() => _chip = chip)),
          ], horizontal: true),
        ),
      ),
      const _Section(top: 24, title: 'Listed in the last 24 hours', subtitle: 'Fresh, re-verified and within 5 km'),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: gapped(20, [
            for (var i = 0; i < grid.length; i += 2)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final it in grid.sublist(i, math.min(i + 2, grid.length)))
                    ListingCard.from(it, onPress: () => nav.go(S.product)),
                ],
              ),
          ]),
        ),
      ),
    ]);
  }
}
