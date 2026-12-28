import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter, PointerDeviceKind;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../events/end_of_bid/bagged_it_page.dart';
import '../events/end_of_bid/end_of_bid_page.dart';
import '../events/end_of_bid/eob_data.dart';
import '../events/end_of_bid/eob_parts.dart' show EobOutcome;
import '../events/end_of_bid/won_sheet.dart' show WonPayOverlay;
import '../theme.dart';
import '../widgets/cue.dart';
import '../widgets/primitives.dart';
import 'auction.dart';
import 'bid_bar.dart';
import 'bid_live_overlay.dart';
import 'bid_models.dart';
import 'bid_tokens.dart';
import 'dark_paint.dart';
import 'checkout/checkout_flow.dart';
import 'custom_bid_sheet.dart';
import 'how_bidding_sheet.dart';
import 'leaderboard.dart';
import 'opens_soon.dart';
import 'pdp_sections.dart';
import 'reactions.dart';

export 'auction.dart' show BidDemo;

/// What to open on top of the PDP right away (debug routes).
enum BidOverlay { none, customBid, howBidding, reactions, burst, bidLive, wonPay }

/// Product page for a live drop (Figma "Dev handoff - Final Events": 03 PDP 1553:30270, 04 full
/// scroll 1553:30592, 05/06 reactions, 07 custom bid, 08 how bidding works, 14/15/16 bid states).
///
/// Pushed full-screen over the tab shell; draws its own bottom bar. Slide-to-bid / Custom →
/// [startCheckout]; on success the page celebrates "You’re #1" and then simulates the live
/// auction: every 5 s someone overtakes you (green #1 → yellow #2–3 → red #4–5, then you bid back).
class BidPdpScreen extends StatefulWidget {
  const BidPdpScreen({
    super.key,
    this.product = datsun,
    this.initialState = BidDemo.idle,
    this.initialOverlay = BidOverlay.none,
    this.simulate = true,
    this.opensIn,
    this.endsIn,
  });

  final BidProduct product;
  final BidDemo initialState;
  final BidOverlay initialOverlay;

  /// Run the demo auction (other bidders reacting to yours).
  final bool simulate;

  /// Upcoming drop: show the "02b · Opens soon" state until this runs out, then go live.
  final Duration? opensIn;

  /// Override the time left (QA: watch the drop end). Long-press the clock to end it now.
  final Duration? endsIn;

  @override
  State<BidPdpScreen> createState() => _BidPdpScreenState();
}

class _BidPdpScreenState extends State<BidPdpScreen> with SingleTickerProviderStateMixin {
  late final Auction _auction = Auction(widget.product, demo: widget.initialState)..addListener(_changed);
  final _scroll = ScrollController();
  final _rootKey = GlobalKey();
  final _reactKey = GlobalKey();

  Rect? _pickerAnchor; // picker open when set
  final _reactions = ReactionLayerController();
  int _celebrate = 0;
  bool _liked = false;
  Timer? _sim;
  Timer? _end;
  late DateTime? _opensAt = widget.opensIn == null ? null : DateTime.now().add(widget.opensIn!);
  ({int amount, int from, int rank, int total})? _live;
  bool _pay = false;
  bool _ended = false;

  static const _heroH = 400.0;

  /// The 🔥 button rides the photo's bottom edge; once that edge scrolls up to the header it
  /// flies into the header (left of share) and flies back when you scroll up again.
  late final AnimationController _dock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 560),
    reverseDuration: const Duration(milliseconds: 480),
  );
  static const _reactTop = 376.0;

  void _onScroll() {
    final barH = MediaQuery.paddingOf(context).top - 8 + 40 + 8;
    final off = _scroll.offset;
    final dockAt = _reactTop - barH;
    if (off > dockAt + 4 && _dock.status != AnimationStatus.forward && _dock.value < 1) {
      HapticFeedback.selectionClick();
      _dock.forward();
    } else if (off < dockAt - 4 && _dock.status != AnimationStatus.reverse && _dock.value > 0) {
      _dock.reverse();
    }
  }

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) { if (mounted) setState(() {}); });
    // The Won sheet's trophy pops 140 ms after the sheet mounts: have it decoded by then.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) precacheImage(AssetImage(VTheme.art3d('assets/vingo/events/won_trophy.png')), context);
    });
    if (widget.endsIn != null) _auction.endsAt = DateTime.now().add(widget.endsIn!);
    _scheduleSim();
    _scheduleEnd();
    if (widget.initialOverlay != BidOverlay.none) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        switch (widget.initialOverlay) {
          case BidOverlay.customBid:
            _custom();
          case BidOverlay.howBidding:
            _info();
          case BidOverlay.reactions:
            _openReactions();
          case BidOverlay.burst:
            _pick('🔥');
          case BidOverlay.bidLive:
            final m = _auction.mine;
            setState(() => _live = (amount: m?.amount ?? _auction.nextBid, from: _auction.topBid - 20, rank: _auction.myRank ?? 1, total: _auction.count));
          case BidOverlay.wonPay:
            setState(() => _pay = true);
          case BidOverlay.none:
            break;
        }
      });
    }
  }

  @override
  void dispose() {
    _sim?.cancel();
    _end?.cancel();
    _dock.dispose();
    _auction.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  // ── live auction ──
  /// Live-auction demo (about 10 s on the slide-to-bid page): every 2.5 s the bar flips once —
  /// #1 green → #2 yellow → #4 red → you bid back to #1 green — then the drop ends while you lead:
  /// the "You won · Pay now" sheet shows, and the "You bagged it" page follows on its own.
  static const _simEvery = Duration(milliseconds: 2500);
  int _demoStep = 0;

  void _scheduleSim() {
    _sim?.cancel();
    if (!widget.simulate || _auction.standing == BidStanding.none || _ended || _soon) return;
    _sim = Timer(_simEvery, () {
      if (!mounted) return;
      switch (_demoStep++) {
        case 0: // → #2, yellow
          _auction.rivalOutbids();
          HapticFeedback.mediumImpact();
          _scheduleSim();
        case 1: // → #4, red
          _auction.rivalOutbids();
          _auction.rivalOutbids();
          HapticFeedback.mediumImpact();
          _scheduleSim();
        case 2: // bid back → #1, green
          _placeBid(_auction.nextBid);
        default: // drop ends while you lead → Pay now → You bagged it
          _endDrop();
          if (_pay) {
            _sim = Timer(const Duration(milliseconds: 2800), () {
              if (mounted && _pay) _paid();
            });
          }
      }
    });
  }

  void _placeBid(int amount) {
    _auction.placeMyBid(amount);
    if (_auction.standing == BidStanding.winning) {
      _celebrate++;
      HapticFeedback.lightImpact();
    }
    _scheduleSim();
  }

  /// First bid goes through checkout (address, review, "Your bid is live" page). Later bids reuse
  /// that address: the bid is placed right away and the 13b "Bid live" overlay plays on the PDP.
  Future<void> _bid(int amount) async {
    final prev = _auction.mine?.amount;
    if (prev != null) {
      _placeBid(amount);
      setState(() => _live = (amount: amount, from: prev, rank: _auction.myRank ?? 1, total: _auction.count));
      return;
    }
    final ok = await startCheckout(context, product: widget.product, amount: amount);
    if (ok && mounted) _placeBid(amount);
  }

  // ── opens soon / drop end ──
  bool get _soon => _opensAt != null && DateTime.now().isBefore(_opensAt!);

  void _opened() {
    setState(() => _opensAt = null);
    _scheduleSim();
  }

  void _scheduleEnd() {
    _end?.cancel();
    final left = _auction.endsAt.difference(DateTime.now());
    if (left > const Duration(hours: 3)) return;
    _end = Timer(left.isNegative ? Duration.zero : left, _endDrop);
  }

  /// The drop is over: #1 → "You won · Pay now" sheet over the PDP; #2 → next in line;
  /// otherwise "Not this time".
  void _endDrop() {
    if (!mounted || _ended || _soon) return;
    _ended = true;
    _sim?.cancel();
    _end?.cancel();
    HapticFeedback.heavyImpact();
    final a = _auction;
    final rank = a.myRank;
    final item = EobItem.of(widget.product, bids: a.count);
    if (rank == 1) {
      setState(() => _pay = true);
      return;
    }
    fadePage<void>(
      context,
      EndOfBidPage(
        outcome: rank == 2 ? EobOutcome.line : EobOutcome.lost,
        rank: rank,
        total: a.count,
        soldFor: a.topBid,
        item: item,
      ),
    ).then((_) => _resetEnd());
  }

  void _resetEnd() {
    if (!mounted) return;
    _ended = false;
  }

  void _paid() {
    final a = _auction;
    setState(() => _pay = false);
    fadePage<void>(
      context,
      BaggedItPage(price: a.mine?.amount ?? a.topBid, outbid: math.max(0, a.count - 1), item: EobItem.of(widget.product, bids: a.count)),
    ).then((_) => _resetEnd());
  }

  Future<void> _slide() => _bid(_auction.nextBid);

  Future<void> _custom() async {
    final amount = await showCustomBidSheet(
      context,
      product: widget.product,
      topBid: _auction.topBid,
      leaderName: _auction.leader.who.name,
      minBid: _auction.nextBid,
    );
    if (amount != null && mounted) await _bid(amount);
  }

  Future<void> _info() => showHowBiddingSheet(context, product: widget.product);

  void _withdraw() {
    _sim?.cancel();
    _auction.withdraw();
    HapticFeedback.selectionClick();
  }

  // ── reactions ──
  Rect? _reactRect() {
    final root = _rootKey.currentContext?.findRenderObject() as RenderBox?;
    final btn = _reactKey.currentContext?.findRenderObject() as RenderBox?;
    if (root == null || btn == null) return null;
    return btn.localToGlobal(Offset.zero, ancestor: root) & btn.size;
  }

  void _openReactions() {
    final r = _reactRect();
    if (r == null) return;
    HapticFeedback.selectionClick();
    setState(() => _pickerAnchor = r);
  }

  void _pick(String emoji) {
    final r = _reactRect();
    if (r == null) return;
    _reactions.spawn(emoji);
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final bottomSpace = BidBottomBar.barBottom(context) + 176 + 6; // Figma: 201 below the content
    final a = _auction;
    final soon = _soon;

    final content = <Widget>[
      // Condition chip (2023:41109)
      const Align(alignment: Alignment.centerLeft, child: ConditionChip()),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.product.categoryPath.replaceAll('›', ' › '), style: BidText.caption),
          const SizedBox(height: 4),
          Text(widget.product.title, style: BidText.title),
        ],
      ),
      if (soon) const OpensSoonSection() else ...[
        BidsSection(auction: a),
        BidSummary(auction: a, onWithdraw: _withdraw),
      ],
      ...pdpInfoSections(context, widget.product),
    ];

    return ColoredBox(
      color: VC.white,
      child: Stack(
        key: _rootKey,
        children: [
          // ── page ──
          Positioned.fill(
            // Mouse-drag scrolling too, so the web design preview behaves like a phone.
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context).copyWith(dragDevices: PointerDeviceKind.values.toSet()),
              child: SingleChildScrollView(
                controller: _scroll,
                physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                child: Stack(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Hero(product: widget.product, scroll: _scroll, height: _heroH, onLongPress: _openReactions, chip: !soon),
                        const SizedBox(height: 10),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (final (i, w) in content.indexed) ...[if (i > 0) const SizedBox(height: 16), w],
                            ],
                          ),
                        ),
                        SizedBox(height: bottomSpace),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── header ──
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: _Header(
              scroll: _scroll,
              title: widget.product.title,
              topInset: top,
              liked: _liked,
              dock: _dock,
              onBack: () => Navigator.of(context).maybePop(),
              onShare: () {},
              onLike: () => setState(() => _liked = !_liked),
            ),
          ),

          // ── 🔥 reaction button: photo edge (338, 376) ⇄ header slot left of share ──
          AnimatedBuilder(
            animation: Listenable.merge([_scroll, _dock]),
            builder: (context, button) {
              final w = MediaQuery.sizeOf(context).width;
              final off = _scroll.hasClients ? _scroll.offset : 0.0;
              final t = _dock.value;
              final path = Curves.easeInOutCubic.transform(t);
              // Centres: on the photo edge (48 button) and in the header (40 slot, right 108).
              final from = Offset(w - 16 - 24, _reactTop - off + 24);
              final to = Offset(w - 108 - 20, top - 8 + 20);
              final c = Offset.lerp(from, to, path)!;
              // Hop: arc up (or down when returning) and a little spin + squash at the ends.
              final arc = math.sin(math.pi * t);
              final scale = 1 + (40 / 48 - 1) * Curves.easeOutBack.transform(t) + 0.18 * arc;
              return Positioned(
                left: c.dx - 24,
                top: c.dy - 24 - 34 * arc,
                child: Transform.rotate(
                  angle: -0.5 * arc * (_dock.status == AnimationStatus.reverse ? -1 : 1),
                  child: Transform.scale(scale: scale, child: button),
                ),
              );
            },
            child: ReactionButton(key: _reactKey, onTap: _openReactions, onLongPress: _openReactions),
          ),

          // ── bottom bar ──
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: soon
                ? OpensSoonBar(opensAt: _opensAt!, onOpen: _opened)
                : BidBottomBar(
                    auction: a,
                    celebrate: _celebrate,
                    onCustom: _custom,
                    onSlide: _slide,
                    onInfo: _info,
                    onClockLongPress: _endDrop,
                  ),
          ),

          // ── reactions ──
          if (_pickerAnchor != null)
            Positioned.fill(
              child: ReactionPicker(
                anchor: _pickerAnchor!,
                onPick: _pick,
                onClose: () => setState(() => _pickerAnchor = null),
              ),
            ),
          if (_reactRect() case final r?)
            Positioned.fill(
              child: ReactionLayer(controller: _reactions, origin: r.topCenter, ambient: !soon),
            ),

          // ── 13b bid live / won · pay now ──
          if (_live != null)
            Positioned.fill(
              child: BidLiveOverlay(
                key: ValueKey(_live),
                amount: _live!.amount,
                from: _live!.from,
                rank: _live!.rank,
                total: _live!.total,
                autoDismiss: widget.initialOverlay != BidOverlay.bidLive,
                onDone: () => setState(() => _live = null),
              ),
            ),
          if (_pay)
            Positioned.fill(
              child: WonPayOverlay(
                amount: a.mine?.amount ?? a.topBid,
                onPay: _paid,
                onClose: () => setState(() {
                  _pay = false;
                  _ended = false;
                }),
              ),
            ),
        ],
      ),
    );
  }
}

/// 402 × 400 photo: stretches on pull-down overscroll, parallaxes (0.45×) on scroll.
/// "Freebie Friday · ends in 1h 27m" chip sits at (14, 351).
class _Hero extends StatelessWidget {
  const _Hero({
    required this.product,
    required this.scroll,
    required this.height,
    required this.onLongPress,
    this.chip = true,
  });
  final BidProduct product;
  final bool chip;
  final ScrollController scroll;
  final double height;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: scroll,
              builder: (_, image) {
                final off = scroll.hasClients ? scroll.offset : 0.0;
                if (off < 0) {
                  // Pull-down: grow upwards so the photo stays pinned to the screen top.
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [Positioned(left: 0, right: 0, top: off, height: height - off, child: image!)],
                  );
                }
                return ClipRect(
                  child: Transform.translate(offset: Offset(0, off * 0.45), child: image),
                );
              },
              child: GestureDetector(
                onLongPress: () {
                  HapticFeedback.mediumImpact();
                  onLongPress();
                },
                child: ColoredBox(
                  color: VC.bg2,
                  child: Image.asset(product.image, fit: BoxFit.cover, filterQuality: FilterQuality.medium),
                ),
              ),
            ),
          ),
          // Dark only: 96 px status scrim (veil/canvas-72 → 0) keeps the status bar readable.
          if (VTheme.dark)
            const Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: 96,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xB80F0F11), Color(0x000F0F11)],
                    ),
                  ),
                ),
              ),
            ),
          if (chip) Positioned(left: 14, top: 351, child: _FreebieChip(product: product)),
        ],
      ),
    );
  }
}

class _FreebieChip extends StatelessWidget {
  const _FreebieChip({required this.product});
  final BidProduct product;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
      decoration: BoxDecoration(
        color: VTheme.pick(VC.white, DarkInk.night200), // events/freebie-chip/bg
        borderRadius: BorderRadius.circular(999),
        boxShadow: BidShadow.floating,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          VSvg(BidAssets.clock14, size: 14, color: darkTint(DarkInk.night900)),
          const SizedBox(width: 8),
          Text(product.eventLabel, style: BidText.captionStrong),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(color: VC.ink, borderRadius: BorderRadius.circular(999)),
            child: Text(product.endsIn, style: VFont.manrope(12, FontWeight.w700, VC.white)),
          ),
        ],
      ),
    );
  }
}

/// Back · share · heart (40 round #F2F2F2 buttons at y = status bar − 8). Once the photo scrolls
/// away a frosted bar (blur 20, white 78 %) fades in behind them with the product title.
class _Header extends StatelessWidget {
  const _Header({
    required this.scroll,
    required this.title,
    required this.topInset,
    required this.liked,
    required this.dock,
    required this.onBack,
    required this.onShare,
    required this.onLike,
  });
  final ScrollController scroll;
  final String title;
  final double topInset;
  final bool liked;
  final Animation<double> dock;
  final VoidCallback onBack, onShare, onLike;

  @override
  Widget build(BuildContext context) {
    final btnTop = topInset - 8;
    final barH = btnTop + 40 + 8;
    return AnimatedBuilder(
      animation: Listenable.merge([scroll, dock]),
      builder: (context, buttons) {
        final off = scroll.hasClients ? scroll.offset : 0.0;
        final p = ((off - (400 - barH - 60)) / 60).clamp(0.0, 1.0);
        return SizedBox(
          height: barH,
          child: Stack(
            children: [
              if (p > 0)
                Positioned.fill(
                  child: ClipRect(
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 20 * p, sigmaY: 20 * p),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: VC.white.withValues(alpha: 0.78 * p),
                          border: Border(
                            bottom: BorderSide(color: BidC.border.withValues(alpha: p)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              Positioned(
                left: 68 + 44 * dock.value,
                right: 112 + 44 * dock.value,
                top: btnTop,
                height: 40,
                child: Opacity(
                  opacity: p,
                  child: Transform.translate(
                    offset: Offset(0, 6 * (1 - p)),
                    child: Center(
                      child: Text(title, style: BidText.bodyMediumStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                ),
              ),
              buttons!,
            ],
          ),
        );
      },
      child: Stack(
        children: [
          Positioned(
            left: 16,
            top: btnTop,
            child: _RoundButton(onTap: onBack, child: VSvg(BidAssets.arrowLeft, size: 18, color: darkTint(DarkInk.night900))),
          ),
          Positioned(
            right: 60,
            top: btnTop,
            child: _RoundButton(onTap: onShare, child: VSvg(BidAssets.share, size: 18, color: darkTint(DarkInk.night900))),
          ),
          Positioned(
            right: 12,
            top: btnTop,
            child: _RoundButton(
              onTap: onLike,
              child: Cue(
                kind: CueKind.beat,
                active: liked,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 160),
                  child: VSvg(
                    liked ? BidAssets.heartFill : BidAssets.heart,
                    key: ValueKey(liked),
                    size: 18,
                    color: liked ? null : darkTint(DarkInk.night900),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.onTap, required this.child});
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    scale: 0.9,
    child: Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(color: VC.bg2, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: child,
    ),
  );
}
