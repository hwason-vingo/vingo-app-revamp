/// QA galleries: every failure component (05 · Failure components) and every skeleton (06 ·
/// Skeletons) on one scrolling page each, in the current light / dark palette.
library;

import 'package:flutter/widgets.dart';

import '../home/home_data.dart' show kRecentRail;
import '../home/rail_card.dart';
import '../theme.dart';
import 'skeletons.dart';
import 'states_global.dart' show stFakeRequest;
import 'states_tokens.dart';
import 'states_widgets.dart';

class _GalleryPage extends StatelessWidget {
  const _GalleryPage({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    return ColoredBox(
      color: VC.bg2,
      child: ListView(
        padding: EdgeInsets.only(top: pad.top + 8, bottom: pad.bottom + 40),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const StBackButton(),
                const SizedBox(width: 12),
                Text(title, style: VFont.pjs(20, FontWeight.w600, VC.ink, height: 1.2, ls: -0.4)),
              ],
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 28, 16, 12),
    child: Text(text, style: VFont.manrope(13, FontWeight.w700, VC.text2)),
  );
}

Widget _pad(Widget child) => Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: child);

Widget _page(Widget child, {double? height}) => Container(
  color: StC.pageBg,
  height: height,
  padding: const EdgeInsets.symmetric(vertical: 24),
  child: child,
);

/// `?page=state-components`: States/Message, CTA, Page actions, Notice, Bid bar locked, Inline
/// retry, Load more, Photo fallback, Page background and Failure sheet.
class StComponentsPage extends StatelessWidget {
  const StComponentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return _GalleryPage(
      title: 'Failure components',
      children: [
        const _Label('States/Message · Page'),
        _page(
          const StMessage(
            art: StAsset.error,
            title: 'Something went wrong',
            body: 'That’s on us, not you. Give it another try.',
          ),
        ),
        const _Label('States/Message · Section'),
        _page(
          const StMessage(
            size: StMessageSize.section,
            art: StAsset.server,
            title: 'We couldn’t load your feed',
            body: 'Pull down to refresh, or try again.',
            button: 'Try again',
            onButton: stFakeRequest,
          ),
        ),
        const _Label('States/CTA · Dark / Yellow · Default / Loading'),
        _page(
          const Column(
            children: [
              StCta(label: 'Try again', onTap: stFakeRequest),
              SizedBox(height: 16),
              StCta(label: 'Try again', loading: true),
              SizedBox(height: 16),
              StCta(label: 'Try again', tone: StTone.yellow, onTap: stFakeRequest),
              SizedBox(height: 16),
              StCta(label: 'Try again', tone: StTone.yellow, loading: true),
            ],
          ),
        ),
        const _Label('States/Page actions · with link / without'),
        _page(
          const Column(
            children: [
              StPageActions(cta: StCta(label: 'Try again', onTap: stFakeRequest), link: 'Get help'),
              SizedBox(height: 16),
              StPageActions(cta: StCta(label: 'Check again', onTap: stFakeRequest)),
            ],
          ),
        ),
        const _Label('States/Notice · Offline / Back online / Reconnecting / Error'),
        _page(
          Column(
            children: [
              for (final s in StNoticeStatus.values) ...[
                _pad(StNotice(status: s)),
                if (s != StNoticeStatus.error) const SizedBox(height: 24),
              ],
            ],
          ),
        ),
        const _Label('States/Bid bar locked · Reconnecting / Checking'),
        _page(
          Column(
            children: [
              _pad(const StBidBarLocked(state: StBidLock.reconnecting)),
              const SizedBox(height: 28),
              _pad(const StBidBarLocked(state: StBidLock.checking)),
            ],
          ),
        ),
        const _Label('States/Inline retry'),
        _page(_pad(const StInlineRetry(onRetry: stFakeRequest))),
        const _Label('States/Load more · Loading / Failed'),
        _page(Column(children: [const StLoadMore(), StLoadMore(failed: true, onRetry: () {})])),
        const _Label('States/Photo fallback · Rail / Grid / Hero'),
        _page(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _pad(
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StPhotoFallback(onRetry: () {}),
                    const SizedBox(width: 16),
                    StPhotoFallback(size: StPhotoSize.grid, onRetry: () {}),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              StPhotoFallback(size: StPhotoSize.hero, width: double.infinity, onRetry: () {}),
            ],
          ),
        ),
        const _Label('States/Page background · Purple / Yellow'),
        Row(
          children: [
            for (final w in StWash.values) ...[
              if (w == StWash.yellow) const SizedBox(width: 2),
              Expanded(
                child: SizedBox(
                  height: 440,
                  child: ColoredBox(
                    color: StC.pageBg,
                    child: Column(children: [SizedBox(height: StSize.wash, child: StWashBox(wash: w))]),
                  ),
                ),
              ),
            ],
          ],
        ),
        const _Label('States/Failure sheet'),
        Container(
          color: StC.scrim,
          padding: const EdgeInsets.only(top: 40),
          child: const StFailureSheet(
            art: StAsset.bid,
            title: 'Your bid didn’t go through',
            body: 'We couldn’t place your ₹836 bid. You haven’t been charged.',
            cta: 'Bid ₹836 again',
            onCta: stFakeRequest,
            link: 'Not now',
          ),
        ),
      ],
    );
  }
}

/// `?page=state-skeletons`: every skeleton under one shimmer, plus a skeleton → content swap.
class StSkeletonsPage extends StatefulWidget {
  const StSkeletonsPage({super.key});

  @override
  State<StSkeletonsPage> createState() => _StSkeletonsPageState();
}

class _StSkeletonsPageState extends State<StSkeletonsPage> {
  bool _loaded = false;

  @override
  Widget build(BuildContext context) {
    Widget sk(Widget child) => Container(color: StC.pageBg, padding: const EdgeInsets.symmetric(vertical: 16), child: child);
    return StShimmer(
      child: _GalleryPage(
        title: 'Skeletons',
        children: [
          const _Label('Skeleton → content (tap to load / unload)'),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _loaded = !_loaded),
            child: sk(
              SizedBox(
                height: 308,
                child: StSkeletonSwitch(
                  loaded: _loaded,
                  skeleton: const Align(alignment: Alignment.topLeft, child: SkelSectionRail()),
                  child: const RailSection(title: 'Recently viewed', items: kRecentRail),
                ),
              ),
            ),
          ),
          const _Label('Skeleton/Rail card · Grid card'),
          sk(_pad(const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [SkelRailCard(), SizedBox(width: 24), SkelGridCard()]))),
          const _Label('Skeleton/Section · Rail'),
          sk(const SkelSectionRail()),
          const _Label('Skeleton/Section · Categories'),
          sk(const SkelSectionCategories()),
          const _Label('Skeleton/Banner carousel'),
          sk(const SkelBannerCarousel()),
          const _Label('Skeleton/Results grid'),
          sk(const SkelResultsGrid()),
          const _Label('Skeleton/Drops'),
          sk(const SkelDrops()),
          const _Label('Skeleton/Filter grid'),
          sk(const SkelFilterGrid()),
          const _Label('Skeleton/Explore'),
          sk(const SkelExplore()),
          const _Label('Skeleton/PDP'),
          sk(const SkelPdp()),
        ],
      ),
    );
  }
}
