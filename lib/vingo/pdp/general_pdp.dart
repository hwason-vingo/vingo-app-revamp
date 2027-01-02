import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:share_plus/share_plus.dart';

import '../theme.dart';
import '../widgets/primitives.dart';
import 'pdp_kit.dart';
import 'pdp_model.dart';
import 'pdp_pages.dart';
import 'pdp_sheets.dart';

export 'pdp_model.dart' show PdpStanding;

/// General product page (Figma "Dev handoff PDP" 3077:26696, rebuilt 31 Dec 2026: 01–47 and the
/// tap map 3310:3521).
///
/// Opened by every product card outside Explore and the Events / Drops live drops (those keep their
/// own pages). It is a mock: the copy is Farhan's DJI Mini 3, with a tapped product's name, price
/// and photo swapped in.
///
/// Light only: there is no dark frame, so the page and everything it opens stay light (pdp_kit).
///
/// Tap map: photo swipe → next photo; photo tap → Photos (04, 05); share → share menu; heart →
/// Saved (07); Like new / fault photo → Condition (32); bid card → All bids (25) or Your bid (19,
/// 20, 22); Slide to bid past 82 % → Place a bid (08, 09); Buy now → Checkout (42); Pincode
/// → field in place + keypad (27) → 28 / 29 in the same row; Vingo checks it first → 30; Reject it → 31; video → 06; See all details → 33;
/// Farhan → Seller profile (36, 37); blue seal → 38; Ask Farhan → 39 → WhatsApp; Seller’s reviews swipe
/// (35); Pay online, Refunds → 34; a question → opens in place; similar item → its page (01); Report
/// listing → 40 → 41. Header turns white with the name and price once the photo scrolls away (03).
class GeneralPdpScreen extends StatefulWidget {
  const GeneralPdpScreen({
    super.key,
    this.title,
    this.price,
    this.was,
    this.photo,
    this.initial = PdpStanding.none,
    this.sold = false,
    this.loading = false,
    this.scrollTo,
    this.simulate = true,
    this.demo,
  });

  /// A tapped card's name, price and photo, shown instead of the mock drone's.
  final String? title, price, was, photo;

  /// Bid standing to open in (debug links: 17, 18, 23, no bids).
  final PdpStanding initial;

  /// 46 Sold / 47 Loading.
  final bool sold, loading;

  /// Scroll offset to open at (debug link for 03).
  final double? scrollTo;

  /// While leading, someone outbids you after a few seconds.
  final bool simulate;

  /// Debug: a sheet or step to open on the first frame (`?page=pdp-<demo>`).
  final String? demo;

  @override
  State<GeneralPdpScreen> createState() => _GeneralPdpScreenState();
}

/// Opens the general PDP (Cupertino push: back button and edge swipe return to the caller).
Future<void> openGeneralPdp(BuildContext context, {String? title, String? subtitle, String? price, String? was, String? photo}) =>
    pushPage(context, GeneralPdpScreen(title: title, price: price, was: was, photo: photo));

int? _parseRs(String? s) {
  if (s == null) return null;
  final d = s.replaceAll(RegExp(r'[^0-9]'), '');
  return d.isEmpty ? null : int.tryParse(d);
}

class _GeneralPdpScreenState extends State<GeneralPdpScreen> {
  final _scroll = ScrollController();
  final _pages = PageController();
  final _scrolled = ValueNotifier<double>(0);
  int _page = 0;

  late final PdpListing _l = () {
    final p = _parseRs(widget.price), w = _parseRs(widget.was);
    return PdpListing(
      title: widget.title ?? 'DJI Mini 3',
      price: p ?? 32000,
      was: p == null ? 58000 : (w != null && w > p ? w : (p * 1.8).round()),
      photo: widget.photo,
    );
  }();

  late PdpStanding _standing = widget.initial;
  int _myBid = 31000;
  int _top = 31500; // highest once you're outbid
  bool _saved = false, _hasAddress = false, _loading = false;
  Timer? _sim, _boot;

  // Delivery pincode, in place (27 typing → 28 we deliver / 29 not yet).
  final _bidKey = GlobalKey(), _reviewsKey = GlobalKey();
  final _reviews = ScrollController();
  PdpPin _pin = PdpPin.idle;
  String _pinV = '', _pinDone = '';

  @override
  void initState() {
    super.initState();
    _loading = widget.loading;
    // 47 Loading: a short skeleton on a normal open, then the page fades in.
    if (!_loading && widget.demo == null && widget.scrollTo == null && widget.initial == PdpStanding.none && !widget.sold) {
      _loading = true;
      _boot = Timer(const Duration(milliseconds: 450), () {
        if (mounted) setState(() => _loading = false);
      });
    }
    _scroll.addListener(() => _scrolled.value = _scroll.offset);
    if (widget.scrollTo != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scroll.jumpTo(widget.scrollTo!));
    }
    if (widget.demo != null) WidgetsBinding.instance.addPostFrameCallback((_) => _runDemo(widget.demo!));
    if (_standing == PdpStanding.leading) _armSim();
  }

  @override
  void dispose() {
    _sim?.cancel();
    _boot?.cancel();
    _scroll.dispose();
    _reviews.dispose();
    _pages.dispose();
    _scrolled.dispose();
    super.dispose();
  }

  void _armSim() {
    _sim?.cancel();
    if (!widget.simulate) return;
    _sim = Timer(const Duration(seconds: 9), () {
      if (!mounted || _standing != PdpStanding.leading) return;
      HapticFeedback.mediumImpact();
      setState(() {
        _top = _myBid + 500;
        _standing = PdpStanding.outbid;
      });
    });
  }

  // ── Flows ──────────────────────────────────────────────────────────────
  PdpSheets get _s => PdpSheets(context, _l);

  /// Slide to bid / raise → Place a bid (09) → address (13) or review (15) → Bid placed (16).
  Future<void> _placeBid() async {
    final floor = _standing == PdpStanding.outbid ? _top : pdpHighest;
    final r = await _s.placeBid(start: (floor + 500).clamp(0, _l.price), highest: floor);
    if (r == null || !mounted) return;
    if (r >= _l.price) return _buyNow();
    await _reviewAndPlace(r);
  }

  Future<void> _reviewAndPlace(int amount) async {
    if (!_hasAddress) {
      final ok = await _s.deliverTo();
      if (ok != true || !mounted) return;
      _hasAddress = true;
    }
    final mine = await pushPage<int>(
      context,
      // Edit returns to Place a bid on top of the review, with the amount kept.
      PdpReviewBidPage(listing: _l, amount: amount, onEdit: (cur) => _s.placeBid(start: cur, highest: pdpHighest)),
    );
    if (mine == null || !mounted) return;
    setState(() {
      _myBid = mine;
      _standing = mine > pdpHighest ? PdpStanding.leading : PdpStanding.outbid;
      if (_standing == PdpStanding.outbid) _top = pdpHighest;
    });
    final next = await fadePage<String>(context, BidPlacedPage(listing: _l, amount: mine, highest: mine > pdpHighest));
    if (!mounted) return;
    if (next == 'similar') _scrollToSimilar();
    if (_standing == PdpStanding.leading) _armSim();
  }

  Future<void> _buyNow([int? amount]) async {
    final r = await pushPage<String>(context, CheckoutPage(listing: _l, amount: amount ?? _l.price));
    if (r == 'home' && mounted) Navigator.of(context).popUntil((route) => route.isFirst);
  }

  Future<void> _bidCard() async {
    switch (_standing) {
      case PdpStanding.none:
        final r = await _s.allBids();
        if (r == true) unawaited(_placeBid());
      case PdpStanding.noBids:
        await _s.howBidding();
      case PdpStanding.leading:
      case PdpStanding.outbid:
        final r = await _s.yourBid(mine: _myBid, outbid: _standing == PdpStanding.outbid, top: _top);
        if (!mounted) return;
        if (r == 'raise') unawaited(_placeBid());
        if (r == 'withdraw') {
          final w = await _s.withdraw(_myBid);
          if (w == true && mounted) {
            _sim?.cancel();
            setState(() => _standing = PdpStanding.none);
          }
        }
      case PdpStanding.picked:
        final r = await _s.picked(_myBid);
        if (r == true) unawaited(_buyNow(_myBid));
    }
  }

  /// Scrolls so [key]'s top sits [y] below the top of the screen.
  Future<void> _scrollToKey(GlobalKey key, double y) async {
    final box = key.currentContext?.findRenderObject() as RenderBox?;
    final root = context.findRenderObject() as RenderBox?;
    if (box == null || root == null || !_scroll.hasClients) return;
    final now = box.localToGlobal(Offset.zero, ancestor: root).dy;
    final to = (_scroll.offset + now - y).clamp(0.0, _scroll.position.maxScrollExtent);
    await _scroll.animateTo(to, duration: const Duration(milliseconds: 420), curve: Curves.easeOutCubic);
  }

  /// 27: the Pincode button turns into a field in place and the number keyboard slides up.
  void _openPin([String start = '']) {
    HapticFeedback.selectionClick();
    setState(() {
      _pin = PdpPin.typing;
      _pinV = start;
    });
    unawaited(_scrollToKey(_bidKey, MediaQuery.paddingOf(context).top + 92));
  }

  void _pinKey(String k) => setState(() {
    if (k == '<') {
      if (_pinV.isNotEmpty) _pinV = _pinV.substring(0, _pinV.length - 1);
    } else if (_pinV.length < 6) {
      _pinV += k;
    }
  });

  /// 28 / 29: the answer shows in the same row.
  void _checkPin([String? pin]) {
    final v = pin ?? _pinV;
    if (v.length != 6) {
      HapticFeedback.heavyImpact();
      return;
    }
    HapticFeedback.lightImpact();
    setState(() {
      _pinDone = v;
      _pin = v.startsWith('56') ? PdpPin.deliver : PdpPin.notYet;
    });
  }

  void _closePin() {
    if (_pin != PdpPin.typing) return;
    setState(() => _pin = _pinDone.isEmpty ? PdpPin.idle : (_pinDone.startsWith('56') ? PdpPin.deliver : PdpPin.notYet));
  }

  void _scrollToSimilar() {
    if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 700), curve: Curves.easeInOutCubic);
  }

  void _toggleSave() {
    HapticFeedback.lightImpact();
    setState(() => _saved = !_saved);
    if (_saved) _showSaved();
  }

  OverlayEntry? _savedToast;
  void _showSaved() {
    _savedToast?.remove();
    final top = MediaQuery.paddingOf(context).top;
    late OverlayEntry e;
    e = OverlayEntry(builder: (_) => _SavedToast(top: top + 70, onDone: () {
      e.remove();
      if (_savedToast == e) _savedToast = null;
    }));
    _savedToast = e;
    Overlay.of(context).insert(e);
  }

  void _share() {
    final box = context.findRenderObject() as RenderBox?;
    unawaited(SharePlus.instance.share(ShareParams(
      text: '${_l.title} · ${pdpRs(_l.price)} on Vingo',
      sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
    )));
  }

  void _seller({bool reviews = false}) => pushPage(context, SellerProfilePage(reviews: reviews, onAsk: _s.askFarhan, onVerified: _s.verified));

  Future<void> _runDemo(String d) async {
    switch (d) {
      case 'sliding':
        return;
      case 'place-bid':
        await _placeBid();
      case 'bids':
        await _bidCard();
      case 'your-bid':
        await _bidCard();
      case 'withdraw':
        await _s.withdraw(_myBid);
      case 'picked':
        await _s.picked(_myBid);
      case 'lost':
        await _s.anotherPicked();
      case 'how-bidding':
        await _s.howBidding();
      case 'pincode':
        _openPin('5601');
      case 'pincode-ok':
        _checkPin('560102');
        await _scrollToKey(_bidKey, MediaQuery.paddingOf(context).top + 92);
      case 'pincode-no':
        _checkPin('411001');
        await _scrollToKey(_bidKey, MediaQuery.paddingOf(context).top + 92);
      case 'checks':
        await _s.vingoChecks();
      case 'reject':
        await _s.reject();
      case 'paying':
        await _s.paying();
      case 'condition':
        await _s.condition();
      case 'details':
        await _s.details();
      case 'reviews':
        // 35 Seller’s reviews, swiped: the section under the header, moved on by one card.
        await _scrollToKey(_reviewsKey, MediaQuery.paddingOf(context).top + 347);
        if (_reviews.hasClients) await _reviews.animateTo(_ReviewsBlock.snapFor(1), duration: const Duration(milliseconds: 380), curve: Curves.easeOutCubic);
      case 'verified':
        await _s.verified();
      case 'ask':
        await _s.askFarhan();
      case 'report':
        await _s.report();
      case 'report-sent':
        await _s.reportSent();
      case 'deliver-to':
        await _s.deliverTo();
      case 'type':
        await _s.typeAmount(30800, highest: pdpHighest);
      case 'payment-failed':
        await _s.paymentFailed();
      case 'saved':
        _toggleSave();
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final top = mq.padding.top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: PdpC.ui,
      child: ColoredBox(
        color: PdpC.bg,
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 360),
                child: _loading ? _Skeleton(top: top) : _content(top),
              ),
            ),
            // Header (01 → 03): floating buttons over the photo; white with the name and price
            // once the photo has scrolled away.
            Positioned(left: 0, right: 0, top: 0, child: _header(top)),
            // Bottom bar: always on screen, on a white fade.
            Positioned(left: 0, right: 0, bottom: 0, child: _bottomBar(mq.padding.bottom)),
            // 27: number keyboard for the pincode, over the bottom bar.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: IgnorePointer(
                ignoring: _pin != PdpPin.typing,
                child: AnimatedSlide(
                  offset: Offset(0, _pin == PdpPin.typing ? 0 : 1),
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOutCubic,
                  child: PdpKeypad(onKey: _pinKey),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _content(double top) => Listener(
    key: const ValueKey('page'),
    // Tapping the page outside the pincode row puts the keyboard away.
    onPointerDown: _pin == PdpPin.typing ? (e) => _maybeClosePin(e.position) : null,
    child: _scrollView(top),
  );

  void _maybeClosePin(Offset p) {
    final box = _bidKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    final t = box.localToGlobal(Offset.zero).dy + box.size.height + 16; // delivery row top
    if (p.dy < t || p.dy > t + 112) _closePin();
  }

  Widget _scrollView(double top) => SingleChildScrollView(
    controller: _scroll,
    physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
    padding: const EdgeInsets.only(bottom: 150),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _hero(),
        _nameBlock(),
        const SizedBox(height: 16),
        Padding(
          key: _bidKey,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: widget.sold ? _SoldCard() : _BidCard(standing: _standing, mine: _myBid, top: _top, onTap: _bidCard),
        ),
        const SizedBox(height: 28),
        _Delivery(
          pin: _pin,
          typed: _pinV,
          checked: _pinDone,
          onPincode: _openPin,
          onCheck: _checkPin,
          onChecks: _s.vingoChecks,
          onReject: _s.reject,
        ),
        const SizedBox(height: 32),
        _Video(onTap: () => fadePage(context, const VideoPage())),
        const SizedBox(height: 32),
        const _SpecTiles(),
        const SizedBox(height: 32),
        _Scuff(onTap: _s.condition),
        const SizedBox(height: 32),
        _DetailsBlock(onAll: _s.details),
        const SizedBox(height: 32),
        _PayingBlock(onTap: _s.paying),
        const SizedBox(height: 32),
        _SellerBlock(onSeller: _seller, onSeal: _s.verified, onAsk: _s.askFarhan),
        const SizedBox(height: 32),
        _ReviewsBlock(key: _reviewsKey, controller: _reviews),
        const SizedBox(height: 32),
        _Rail(title: 'More from Farhan', items: pdpMoreFromFarhan, size: 112, onAll: _seller, onItem: _openItem, showOff: false),
        const SizedBox(height: 32),
        _Rail(title: 'Similar items', items: pdpSimilar, size: 148, onAll: () {}, onItem: _openItem),
        const SizedBox(height: 32),
        const _Questions(),
        const SizedBox(height: 32),
        _ReportRow(onTap: () async {
          final sent = await _s.report();
          if (sent == true && mounted) await _s.reportSent();
        }),
      ],
    ),
  );

  void _openItem(String title, int price, String photo) =>
      pushPage(context, GeneralPdpScreen(title: title, price: pdpRs(price), photo: photo));

  Widget _header(double top) => ValueListenableBuilder<double>(
    valueListenable: _scrolled,
    builder: (_, off, _) {
      final w = ((off - 250) / 60).clamp(0.0, 1.0); // photo bottom 400 − header
      return Container(
        padding: EdgeInsets.only(top: top + 7, left: 16, right: 16, bottom: 14),
        decoration: BoxDecoration(
          color: PdpC.bg.withValues(alpha: w),
          border: Border(bottom: BorderSide(color: PdpC.line.withValues(alpha: w))),
        ),
        child: SizedBox(
          height: 40,
          child: Row(
            children: [
              PdpCircle(icon: '$pdpV/ic_back.svg', frosted: w < 0.5, onTap: () => Navigator.of(context).maybePop()),
              const SizedBox(width: 8),
              Expanded(
                child: IgnorePointer(
                  ignoring: w < 0.5,
                  child: Opacity(
                    opacity: w,
                    child: Transform.translate(
                      offset: Offset(0, 6 * (1 - w)),
                      child: Row(
                        children: [
                          ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.asset(_l.thumb, width: 40, height: 40, fit: BoxFit.cover)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(_l.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: onest(15)),
                                Text('${pdpRs(_l.price)}, like new', maxLines: 1, style: man(13)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              PdpCircle(icon: '$pdpV/ic_share.svg', frosted: w < 0.5, onTap: _share),
              const SizedBox(width: 8),
              _HeartPill(saved: _saved, frosted: w < 0.5, onTap: _toggleSave),
            ],
          ),
        ),
      );
    },
  );

  // Photo (PDP/Top): full width from the very top, 400 tall, dots 20 above its bottom.
  Widget _hero() => SizedBox(
    height: 400,
    child: Stack(
      children: [
        PageView.builder(
          controller: _pages,
          itemCount: _l.photos.length,
          onPageChanged: (i) => setState(() => _page = i),
          itemBuilder: (_, i) => Pressable(
            scale: 0.99,
            onTap: () => fadePage(context, PhotoViewerPage(photos: _l.photos, initial: i)),
            child: Image.asset(_l.photos[i].asset, fit: BoxFit.cover),
          ),
        ),
        // Dark only: veil/canvas-72 → 0 over the top 24 % so the status bar and header read.
        if (VTheme.dark)
          const Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 96,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xB80F0F11), Color(0x000F0F11)])),
              ),
            ),
          ),
        Positioned(left: 0, right: 0, bottom: 14, child: Center(child: _Dots(n: _l.photos.length, i: _page))),
      ],
    ),
  );

  Widget _nameBlock() => Padding(
    padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Text(_l.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: pdpTitleXL)),
            const SizedBox(width: 16),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Pressable(
                onTap: _s.condition,
                child: Row(
                  children: [
                    Art3d(PdpArt.check, size: 18),
                    const SizedBox(width: 4),
                    Text(_l.condition, style: onest(13)),
                    const SizedBox(width: 4),
                    VSvg('$pdpV/ic_chev14.svg', size: 12, color: PdpC.ink),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: Text(pdpRs(_l.price), style: pdpAmount(28)))),
            const SizedBox(width: 8),
            Text(pdpRs(_l.was), style: man(13).copyWith(decoration: TextDecoration.lineThrough, decorationColor: PdpC.text2)),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(color: PdpC.blue, borderRadius: BorderRadius.circular(18)),
              child: Text('${_l.off}% off', style: onest(13, c: PdpC.onColour)),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _bottomBar(double safe) {
    final Widget bar;
    if (widget.sold) {
      bar = PdpButton(label: 'See similar drones', height: 60, onTap: _scrollToSimilar);
    } else if (_standing == PdpStanding.picked) {
      bar = PdpSlider(label: 'Slide to pay ${pdpRs(_myBid)}', onDone: () => _buyNow(_myBid));
    } else {
      final raise = _standing == PdpStanding.leading || _standing == PdpStanding.outbid;
      bar = Row(
        children: [
          Pressable(
            onTap: _buyNow,
            scale: 0.96,
            child: Container(
              width: 117,
              height: 60,
              decoration: BoxDecoration(color: PdpC.blue50, borderRadius: BorderRadius.circular(30)),
              alignment: Alignment.center,
              child: Text('Buy now', style: onest(16)),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: PdpSlider(key: ValueKey(raise), label: raise ? 'Slide to raise' : 'Slide to bid', onDone: _placeBid)),
        ],
      );
    }
    return IgnorePointer(
      ignoring: _loading,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 300),
        opacity: _loading ? 0 : 1,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 19),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              stops: [0, 0.7, 1],
              colors: [PdpC.bg, PdpC.bg, PdpC.bg.withValues(alpha: 0)],
            ),
          ),
          child: AnimatedSwitcher(duration: const Duration(milliseconds: 260), child: KeyedSubtree(key: ValueKey('${widget.sold}$_standing'), child: bar)),
        ),
      ),
    );
  }
}

// ── Pieces ─────────────────────────────────────────────────────────────────

class _InnerGlow extends StatelessWidget {
  const _InnerGlow({required this.radius});
  final double radius;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: const Color(0x66FFFFFF), width: 1.2),
    ),
  );
}

class _Dots extends StatelessWidget {
  const _Dots({required this.n, required this.i});
  final int n, i;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var k = 0; k < n; k++)
        AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          margin: EdgeInsets.only(right: k == n - 1 ? 0 : 6),
          width: k == i ? 20 : 6,
          height: 6,
          decoration: BoxDecoration(color: k == i ? PdpC.blue : PdpC.dot, borderRadius: BorderRadius.circular(3)),
        ),
    ],
  );
}

class _HeartPill extends StatelessWidget {
  const _HeartPill({required this.saved, required this.frosted, required this.onTap});
  final bool saved, frosted;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    child: Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 13),
      decoration: BoxDecoration(
        color: frosted ? PdpC.frost : PdpC.blue50,
        borderRadius: BorderRadius.circular(40),
        border: frosted ? Border.all(color: PdpC.frostLine) : null,
        boxShadow: frosted ? [BoxShadow(color: PdpC.frostShadow, offset: const Offset(0, 4), blurRadius: 14)] : null,
      ),
      child: Row(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (c, a) => FadeTransition(opacity: a, child: SlideTransition(position: Tween(begin: const Offset(0, 0.4), end: Offset.zero).animate(a), child: c)),
            child: Text(saved ? '38' : '37', key: ValueKey(saved), style: onest(13)),
          ),
          const SizedBox(width: 6),
          TweenAnimationBuilder<double>(
            key: ValueKey(saved),
            tween: Tween(begin: saved ? 0.6 : 1, end: 1),
            duration: const Duration(milliseconds: 420),
            curve: Curves.elasticOut,
            builder: (_, s, c) => Transform.scale(scale: s, child: c),
            child: saved
                ? const VSvg('$pdpV/ic_heart.svg', size: 18, color: Color(0xFFF2364B))
                : VSvg('$pdpV/ic_heart.svg', size: 18, color: PdpC.ink),
          ),
        ],
      ),
    ),
  );
}

/// 07 Saved: a frosted pill under the header — "Saved · See saved items".
class _SavedToast extends StatefulWidget {
  const _SavedToast({required this.top, required this.onDone});
  final double top;
  final VoidCallback onDone;
  @override
  State<_SavedToast> createState() => _SavedToastState();
}

class _SavedToastState extends State<_SavedToast> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 320))..forward();
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 2400), () async {
      if (!mounted) return;
      await _c.reverse();
      widget.onDone();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Positioned(
    left: 26,
    right: 26,
    top: widget.top,
    child: FadeTransition(
      opacity: _c,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, -0.4), end: Offset.zero).animate(CurvedAnimation(parent: _c, curve: Curves.easeOutCubic)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              color: PdpC.pick(const Color(0xE6FFFFFF), const Color(0xE61A1A1D)),
              child: Row(
                children: [
                  const VSvg('$pdpV/ic_heart.svg', size: 16, color: Color(0xFFF2364B)),
                  const SizedBox(width: 8),
                  Expanded(child: Text('Saved', style: onest(14))),
                  Text('See saved items', style: onest(14, c: PdpC.blue600)),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// PDP/Bid card (3312:14665): a soft Vingo blue wash that runs the full width and fades to white.
class _BidCard extends StatelessWidget {
  const _BidCard({required this.standing, required this.mine, required this.top, required this.onTap});
  final PdpStanding standing;
  final int mine, top;
  final VoidCallback onTap;

  Widget _avatars(List<(String, Color, Color)> a) => SizedBox(
    height: 28,
    width: 28 + 20.0 * (a.length - 1),
    child: Stack(
      children: [
        for (var i = 0; i < a.length; i++)
          Positioned(
            left: 20.0 * i,
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: PdpC.bg, width: 2),
                gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: PdpC.avatar(a[i].$2, a[i].$3), stops: PdpC.avatarStops()),
              ),
              alignment: Alignment.center,
              child: Text(a[i].$1, style: VFontOnestBold.s11),
            ),
          ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    const r = ('R', Color(0xFFB5F0D9), Color(0xFF0ACE82));
    const v = ('V', Color(0xFFE5D6FC), Color(0xFFA875F4));
    const p = ('P', Color(0xFFFFF4BF), Color(0xFFFFDA2A));
    const y = ('Y', Color(0xFF83CAFE), Color(0xFF31A7FE));
    final (art, avatars, title, line, link) = switch (standing) {
      PdpStanding.none => (PdpArt.gavel, [r, v, p], '6 bids placed', 'Rohan is leading at ${pdpRs(pdpHighest)}', ''),
      PdpStanding.leading => (PdpArt.gavel, [y, r, v], 'You’re leading', '${pdpRs(mine)}, the highest of 7', ''),
      PdpStanding.outbid => (PdpArt.gavel, [r, y, v], 'You’re ${pdpRs(top - mine)} behind', 'Rohan is leading at ${pdpRs(top)}', ''),
      PdpStanding.picked => (PdpArt.handshake, <(String, Color, Color)>[], 'Farhan picked your bid', '${pdpRs(mine)}, pay within 48 hours', 'Your bid'),
      PdpStanding.noBids => (PdpArt.gavel, <(String, Color, Color)>[], 'No bids yet', 'Yours can be the first', 'How it works'),
    };
    return Pressable(
      onTap: onTap,
      scale: 0.985,
      child: _BidBox(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 320),
          transitionBuilder: (c, a) => FadeTransition(
            opacity: a,
            child: SlideTransition(position: Tween(begin: const Offset(0, 0.12), end: Offset.zero).animate(a), child: c),
          ),
          child: Row(
            key: ValueKey(standing),
            children: [
              Art3d(art, size: 44),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: onest(16)),
                    Text(line, maxLines: 1, overflow: TextOverflow.ellipsis, style: man(13)),
                  ],
                ),
              ),
              if (avatars.isNotEmpty) ...[const SizedBox(width: 10), _avatars(avatars)],
              const SizedBox(width: 10),
              if (link.isNotEmpty) ...[Text(link, style: onest(13)), const SizedBox(width: 4)],
              VSvg('$pdpV/ic_chev14.svg', size: 14, color: PdpC.ink),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small bold initials in the bid avatars (Onest Bold 11).
abstract final class VFontOnestBold {
  static TextStyle get s11 => onest(12.83, h: 1.35).copyWith(fontWeight: FontWeight.w700);
}

/// 46 Sold: the bid card says it's gone.
class _SoldCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) => _BidBox(
    child: Row(
      children: [
        Art3d(PdpArt.stateGone, size: 36),
        const SizedBox(width: 10),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [Text('This one is sold', style: onest(14)), Text('There are more like it below', style: man(12))],
        ),
      ],
    ),
  );
}

/// PDP/Bid card frame: 64 high, white, 1 brand/blue/200 outline, r20, inset 0 0 14 #C2E5FF @75 %.
class _BidBox extends StatelessWidget {
  const _BidBox({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => PdpGlowBox(
    height: 76,
    radius: 20,
    line: PdpC.blue200,
    lineWidth: 1,
    glows: [BoxShadow(color: PdpC.pick(const Color(0xBFC2E5FF), const Color(0x8C345288)), blurRadius: 14)],
    padding: const EdgeInsets.fromLTRB(12, 8, 14, 8),
    child: child,
  );
}

/// Pincode in the delivery row (PDP/Delivery states).
enum PdpPin { idle, typing, deliver, notYet }

/// PDP/Delivery (two lines, Pincode in place) + Vingo checks it first + Reject it.
class _Delivery extends StatelessWidget {
  const _Delivery({
    required this.pin,
    required this.typed,
    required this.checked,
    required this.onPincode,
    required this.onCheck,
    required this.onChecks,
    required this.onReject,
  });
  final PdpPin pin;
  final String typed, checked;
  final VoidCallback onPincode, onChecks, onReject;
  final VoidCallback onCheck;

  static const _motion = Duration(milliseconds: 260);

  @override
  Widget build(BuildContext context) {
    final no = pin == PdpPin.notYet;
    final Widget text = Column(
      key: ValueKey(no),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: no
          ? [
              Text('Only in Bengaluru', style: onest(15)),
              const SizedBox(height: 1),
              Pressable(
                onTap: () => HapticFeedback.lightImpact(),
                child: Text('Tell me when you’re here', style: onest(12, c: PdpC.blue600)),
              ),
            ]
          : [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text('₹249', style: man(13).copyWith(decoration: TextDecoration.lineThrough, decorationColor: PdpC.text2)),
                  const SizedBox(width: 7),
                  Text.rich(
                    TextSpan(children: [
                      TextSpan(text: 'Free', style: onest(15, c: PdpC.blue600)),
                      TextSpan(text: ' delivery', style: onest(15)),
                    ]),
                  ),
                ],
              ),
              const SizedBox(height: 1),
              Text(pin == PdpPin.deliver ? 'Sat, 2 Jan to HSR Layout' : 'Sat, 2 Jan if you buy today', style: man(12)),
            ],
    );
    final typing = pin == PdpPin.typing;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 56,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    children: [
                      Art3d(PdpArt.truck, size: 36),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: Duration(milliseconds: 200),
                          layoutBuilder: (c, prev) => Stack(alignment: Alignment.centerLeft, children: [...prev, ?c]),
                          child: text,
                        ),
                      ),
                      AnimatedSwitcher(
                        duration: Duration(milliseconds: 200),
                        transitionBuilder: (c, a) => FadeTransition(opacity: a, child: ScaleTransition(scale: Tween(begin: 0.9, end: 1.0).animate(a), child: c)),
                        child: typing
                            ? SizedBox.shrink()
                            : Padding(
                                key: ValueKey(checked),
                                padding: EdgeInsets.only(left: 12),
                                child: Pressable(
                                  onTap: onPincode,
                                  scale: 0.95,
                                  child: Container(
                                    height: 32,
                                    padding: EdgeInsets.only(left: 10, right: 12),
                                    decoration: BoxDecoration(color: PdpC.blue50, borderRadius: BorderRadius.circular(42)),
                                    child: Row(children: [
                                      VSvg('$pdpV/ic_pin.svg', size: 14, color: PdpC.ink),
                                      SizedBox(width: 4),
                                      Text(checked.isEmpty ? 'Pincode' : checked, style: onest(13)),
                                    ]),
                                  ),
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
              // 27: the field opens right under the row.
              AnimatedSize(
                duration: _motion,
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: !typing
                    ? SizedBox(width: double.infinity)
                    : Padding(
                        padding: EdgeInsets.only(top: 10),
                        child: Container(
                          height: 46,
                          padding: EdgeInsets.only(left: 14, right: 6),
                          decoration: BoxDecoration(
                            color: PdpC.bg,
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(color: PdpC.blue, width: 1.5),
                          ),
                          child: Row(
                            children: [
                              VSvg('$pdpV/ic_pin.svg', size: 16, color: PdpC.ink),
                              SizedBox(width: 10),
                              Text(typed, style: onest(15)),
                              SizedBox(width: 2),
                              PdpCaret(height: 18),
                              Spacer(),
                              Pressable(
                                onTap: onCheck,
                                scale: 0.95,
                                child: AnimatedOpacity(
                                  duration: Duration(milliseconds: 160),
                                  opacity: typed.length == 6 || typed.isEmpty ? 1 : 0.9,
                                  child: Container(
                                    height: 34,
                                    padding: EdgeInsets.symmetric(horizontal: 14),
                                    decoration: BoxDecoration(color: PdpC.blue, borderRadius: BorderRadius.circular(20)),
                                    alignment: Alignment.center,
                                    child: Text('Check', style: onest(13, c: PdpC.onColour)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PdpRow(lead: PdpArtTile(PdpArt.shield, size: 40, art: 25.7, radius: 14.3), gap: 11, titleSize: 14, lineSize: 13, title: 'Vingo checks it first', line: 'On Fri, 1 Jan, before it comes to you', trailing: _chev, onTap: onChecks),
              SizedBox(height: 11),
              PdpRow(lead: PdpArtTile(PdpArt.returns, size: 40, art: 25.7, radius: 14.3), gap: 11, titleSize: 14, lineSize: 13, title: 'Not as described? Reject it', line: 'Full refund if you reject it at your door', trailing: _chev, onTap: onReject),
            ],
          ),
        ),
      ],
    );
  }

  static Widget get _chev => VSvg('$pdpV/ic_chev18.svg', size: 16, color: PdpC.ink);
}

class _Video extends StatelessWidget {
  const _Video({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    scale: 0.99,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: SizedBox(
              height: 272,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset('$pdpV/video.jpg', fit: BoxFit.cover),
                  const _InnerGlow(radius: 28),
                  Center(
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: const BoxDecoration(color: Color(0xDBFFFFFF), shape: BoxShape.circle),
                      alignment: Alignment.center,
                      child: Padding(padding: EdgeInsets.only(left: 2), child: VSvg('$pdpV/ic_play.svg', size: 21, color: VC.onLightColour)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16.5, 20, 0),
          child: SizedBox(height: 49.5, child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [Text('See it fly', style: pdpTitleL), const SizedBox(height: 2), Text('One video of the whole drone, 0:24', style: man(13))],
                ),
              ),
              VSvg('$pdpV/ic_sound.svg', size: 22, color: PdpC.ink),
            ],
          )),
        ),
      ],
    ),
  );
}

class _SpecTiles extends StatelessWidget {
  const _SpecTiles();
  @override
  Widget build(BuildContext context) {
    Widget tile(String icon, String v, String l) => SizedBox(
      width: 93,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16.1),
              border: Border.all(color: PdpC.artLine, width: 0.73),
              gradient: LinearGradient(begin: Alignment(-0.3, -1), end: Alignment(0.3, 1), colors: PdpC.artWash, stops: PdpC.artWashStops),
            ),
            alignment: Alignment.center,
            child: VSvg(icon, size: 20.5, color: PdpC.ink),
          ),
          const SizedBox(height: 8),
          Text(v, style: onest(13)),
          Text(l, style: man(12)),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(left: 20),
      child: Row(
        children: [
          tile('$pdpV/ic_video.svg', '4K HDR', 'Video'),
          tile('$pdpV/ic_range.svg', '10 km', 'Range'),
          tile('$pdpV/ic_battery.svg', '2', 'Batteries'),
          tile('$pdpV/ic_bill.svg', 'Yes', 'Original bill'),
        ],
      ),
    );
  }
}

/// PDP/Scuff and checks: the leg photo with a magnifier on the scuff and a thumbnail that marks
/// the leg, the title, then the three checked parts as photos with blue ticks.
class _Scuff extends StatelessWidget {
  const _Scuff({required this.onTap});
  final VoidCallback onTap;

  static const _lift = [BoxShadow(color: Color(0x380D2640), blurRadius: 24, offset: Offset(0, 8))];

  /// A 114 photo showing [asset] at [scale] × its size, offset by ([dx], [dy]) of the box.
  static Widget _photo(String asset, {double scale = 1, double dx = 0, double dy = 0}) => ClipRRect(
    borderRadius: BorderRadius.circular(26),
    child: SizedBox(
      width: 114,
      height: 114,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned(left: dx * 114, top: dy * 114, width: scale * 114, height: scale * 114, child: Image.asset(asset, fit: BoxFit.cover)),
          Positioned(
            left: 80,
            top: 80,
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(color: PdpC.blue, shape: BoxShape.circle, border: Border.all(color: PdpC.bg, width: 1.54)),
              alignment: Alignment.center,
              child: const VSvg('$pdpV/ic_tick.svg', size: 10),
            ),
          ),
        ],
      ),
    ),
  );

  static Widget _check(Widget photo, String t, String l) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      photo,
      const SizedBox(height: 8),
      Text(t, style: onest(14)),
      const SizedBox(height: 1),
      Text(l, style: man(12)),
    ],
  );

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    scale: 0.99,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(32),
            child: SizedBox(
              height: 400,
              child: LayoutBuilder(
                builder: (_, c) {
                  final x = (c.maxWidth - 370) / 2; // keep the 370 Figma composition centred
                  return Stack(
                    clipBehavior: Clip.hardEdge,
                    children: [
                      Positioned(left: x - 122.5, top: -8.5, width: 500, height: 500, child: Image.asset('$pdpV/scuff.jpg', fit: BoxFit.cover)),
                      // Pointer from the ring to the magnifier.
                      Positioned(left: x + 138.5, top: 176.87, width: 50.52, height: 44.58, child: const CustomPaint(painter: _PointerPainter())),
                      Positioned(
                        left: x + 100,
                        top: 214,
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: PdpC.onColour, width: 2)),
                        ),
                      ),
                      // Magnifier: the same photo at 1150, centred on the scuff.
                      Positioned(
                        left: x + 166,
                        top: 24,
                        child: Container(
                          width: 184,
                          height: 184,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: PdpC.bg,
                            border: Border.all(color: PdpC.onColour, width: 4),
                            boxShadow: _lift,
                          ),
                          child: ClipOval(
                            child: Stack(
                              clipBehavior: Clip.hardEdge,
                              children: [
                                Positioned(left: -470.35, top: -470.35, width: 1150, height: 1150, child: Image.asset('$pdpV/scuff.jpg', fit: BoxFit.cover)),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // Where it is: the whole drone with a dot on the leg.
                      Positioned(
                        left: x + 246,
                        top: 276,
                        child: Container(
                          width: 108,
                          height: 108,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: PdpC.onColour, width: 3),
                            boxShadow: _lift,
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(21),
                            child: Stack(
                              children: [
                                Positioned.fill(child: Image.asset('$pdpV/hero.jpg', fit: BoxFit.cover)),
                                Positioned(
                                  left: 9.58 - 3,
                                  top: 65.44 - 3,
                                  child: Container(
                                    width: 22,
                                    height: 22,
                                    decoration: BoxDecoration(color: PdpC.blue, shape: BoxShape.circle, border: Border.all(color: PdpC.bg, width: 3)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16.5, 20, 0),
          child: SizedBox(height: 49.5, child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [Text('One scuff on one leg', style: pdpTitleL), const SizedBox(height: 2), Text('The only flaw Farhan reported', style: man(13))],
                ),
              ),
              const SizedBox(width: 6),
              VSvg('$pdpV/ic_chev18.svg', size: 16, color: PdpC.ink),
            ],
          )),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _check(_photo('$pdpV/check_camera.jpg'), 'Camera', 'Clear, steady')),
              const SizedBox(width: 8),
              Expanded(child: _check(_photo('$pdpV/hero.jpg', scale: 2.9412, dx: -1.7941, dy: -0.6765), 'Motors', 'All four smooth')),
              const SizedBox(width: 8),
              Expanded(child: _check(_photo('$pdpV/check_batteries.jpg', scale: 2.2727, dx: -0.2273, dy: -1.0909), 'Batteries', 'Both hold charge')),
            ],
          ),
        ),
      ],
    ),
  );
}

/// 2 white line from the ring up to the magnifier (Figma "Pointer", −41.42°).
class _PointerPainter extends CustomPainter {
  const _PointerPainter();
  @override
  void paint(Canvas canvas, Size size) => canvas.drawLine(
    Offset(0, size.height),
    Offset(size.width, 0),
    Paint()
      ..color = PdpC.onColour
      ..strokeWidth = 2,
  );
  @override
  bool shouldRepaint(_PointerPainter o) => false;
}

class _DetailsBlock extends StatelessWidget {
  const _DetailsBlock({required this.onAll});
  final VoidCallback onAll;
  @override
  Widget build(BuildContext context) {
    Widget cell(String l, String v) => Expanded(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(l, style: man(12)), const SizedBox(height: 1), Text(v, style: onest(14))]),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Details', style: pdpTitleL),
          const SizedBox(height: 16),
          Row(children: [cell('Brand', 'DJI'), const SizedBox(width: 16), cell('Model', 'Mini 3')]),
          const SizedBox(height: 16),
          Row(children: [cell('Bought', 'January 2026'), const SizedBox(width: 16), cell('Warranty', 'Until January 2027')]),
          const SizedBox(height: 16),
          Row(children: [cell('Repairs', 'None'), const SizedBox(width: 16), cell('In the box', 'Controller, 2 batteries')]),
          const SizedBox(height: 14),
          PdpButton(label: 'See all details', secondary: true, height: 40, fontSize: 14, onTap: onAll),
        ],
      ),
    );
  }
}

class _SellerBlock extends StatelessWidget {
  const _SellerBlock({required this.onSeller, required this.onSeal, required this.onAsk});
  final VoidCallback onSeller, onSeal, onAsk;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Pressable(
          onTap: onSeller,
          scale: 0.98,
          child: Row(
            children: [
              ClipOval(child: Image.asset('$pdpV/farhan.jpg', width: 44, height: 44, fit: BoxFit.cover)),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Text('Farhan', style: pdpTitleL),
                      const SizedBox(width: 5),
                      Pressable(onTap: onSeal, child: const VSvg('$pdpV/ic_seal.svg', size: 20)),
                    ]),
                    const SizedBox(height: 2),
                    Text('KYC and phone verified', style: man(13)),
                  ],
                ),
              ),
              VSvg('$pdpV/ic_chev18.svg', size: 16, color: PdpC.ink),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const PdpSellerStats(),
        const SizedBox(height: 9),
        Text('“31 flights. Never crashed.”', style: onest(15)),
        const SizedBox(height: 2),
        Text('Selling because the trip is over.', style: man(13)),
        const SizedBox(height: 12),
        PdpAskRow(onAsk: onAsk),
      ],
    ),
  );
}

/// Seller’s reviews: a swipeable row of outlined cards (no "All" link). Each swipe settles on a
/// card centred on screen (Figma 35); the first card sits at the page margin.
class _ReviewsBlock extends StatelessWidget {
  const _ReviewsBlock({super.key, required this.controller});
  final ScrollController controller;

  static const _w = 300.0, _gap = 8.0, _left = 16.0;

  /// Scroll offset that centres card [i] on a 402 screen (card 0 stays at the margin).
  static double snapFor(int i, [double view = 402]) => i == 0 ? 0 : _left + i * (_w + _gap) - (view - _w) / 2;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Text('Seller’s reviews', style: pdpTitleL)),
      const SizedBox(height: 14),
      SizedBox(
        height: 136,
        child: LayoutBuilder(
          builder: (_, c) => ListView.separated(
            controller: controller,
            scrollDirection: Axis.horizontal,
            physics: _CardSnap(view: c.maxWidth, count: pdpSellerReviews.length),
            padding: const EdgeInsets.only(left: _left, right: _left),
            itemCount: pdpSellerReviews.length,
            separatorBuilder: (_, _) => const SizedBox(width: _gap),
            itemBuilder: (_, i) {
              final r = pdpSellerReviews[i];
              return PdpGlowBox(
                width: _w,
                radius: 20,
                line: PdpC.cardLine,
                lineWidth: 1,
                glows: const [
                  BoxShadow(color: Color(0x5983CAFE), blurRadius: 2, offset: Offset(0, -1)),
                  BoxShadow(color: Color(0x9EC1E5FF), blurRadius: 30),
                ],
                padding: const EdgeInsets.fromLTRB(17, 14, 17, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const PdpStars(),
                    const SizedBox(height: 8),
                    SizedBox(height: 40, child: Text(r.$3, maxLines: 2, style: pjs(15, FontWeight.w600, h: 20 / 15, ls: -0.36))),
                    const Spacer(),
                    Row(children: [
                      if (r.$4.isNotEmpty)
                        ClipOval(child: Image.asset(r.$4, width: 26, height: 26, fit: BoxFit.cover))
                      else
                        Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(color: r.$5, shape: BoxShape.circle),
                          alignment: Alignment.center,
                          child: Text(r.$1[0], style: onest(12)),
                        ),
                      const SizedBox(width: 6),
                      Text(r.$1, style: onest(13)),
                      const SizedBox(width: 6),
                      Text(r.$2, style: man(12)),
                    ]),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    ],
  );
}

/// Settles a horizontal swipe on the nearest review card (one card per flick).
class _CardSnap extends ScrollPhysics {
  const _CardSnap({super.parent, required this.view, required this.count});
  final double view;
  final int count;

  @override
  _CardSnap applyTo(ScrollPhysics? ancestor) => _CardSnap(parent: buildParent(ancestor), view: view, count: count);

  double _target(ScrollMetrics p, double v) {
    var best = 0, dist = double.infinity;
    for (var i = 0; i < count; i++) {
      final d = (_ReviewsBlock.snapFor(i, view) - p.pixels).abs();
      if (d < dist) {
        dist = d;
        best = i;
      }
    }
    final here = _ReviewsBlock.snapFor(best, view);
    if (v > 300 && here <= p.pixels) best++;
    if (v < -300 && here >= p.pixels) best--;
    return _ReviewsBlock.snapFor(best.clamp(0, count - 1), view).clamp(p.minScrollExtent, p.maxScrollExtent);
  }

  @override
  Simulation? createBallisticSimulation(ScrollMetrics position, double velocity) {
    if ((velocity <= 0 && position.pixels <= position.minScrollExtent) || (velocity >= 0 && position.pixels >= position.maxScrollExtent)) {
      return super.createBallisticSimulation(position, velocity);
    }
    final t = _target(position, velocity);
    if ((t - position.pixels).abs() < 0.5) return null;
    return ScrollSpringSimulation(const SpringDescription(mass: 1, stiffness: 260, damping: 30), position.pixels, t, velocity, tolerance: toleranceFor(position));
  }

  @override
  bool get allowImplicitScrolling => false;
}

class _PayingBlock extends StatelessWidget {
  const _PayingBlock({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Paying and refunds', style: pdpTitleL),
        const SizedBox(height: 12),
        PdpRow(lead: PdpArtTile(PdpArt.securePay, size: 40, art: 25.7, radius: 14.3), gap: 11, titleSize: 14, lineSize: 13, title: 'Pay online', line: 'At checkout, or within 48 hours if your bid is accepted', trailing: _Delivery._chev, onTap: onTap),
        const SizedBox(height: 12),
        PdpRow(lead: PdpArtTile(PdpArt.returns, size: 40, art: 25.7, radius: 14.3), gap: 11, titleSize: 14, lineSize: 13, title: 'Refunds', line: '2–3 business days to UPI or wallet, 5–7 to card or net banking', trailing: _Delivery._chev, onTap: onTap),
      ],
    ),
  );
}

class _SectionHead extends StatelessWidget {
  const _SectionHead({required this.title, required this.link, required this.onLink});
  final String title, link;
  final VoidCallback onLink;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Row(
      children: [
        Expanded(child: Text(title, style: pdpTitleL)),
        Pressable(onTap: onLink, child: Text(link, style: onest(13, c: PdpC.text2))),
      ],
    ),
  );
}

class _Rail extends StatelessWidget {
  const _Rail({required this.title, required this.items, required this.size, required this.onAll, required this.onItem, this.showOff = true});
  final String title;
  final List<(String, int, String, String)> items;
  final double size;
  final VoidCallback onAll;
  final void Function(String, int, String) onItem;
  final bool showOff;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _SectionHead(title: title, link: 'See all', onLink: onAll),
      const SizedBox(height: 14),
      SizedBox(
        height: size + 44,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: items.length,
          separatorBuilder: (_, _) => SizedBox(width: size > 120 ? 9 : 8),
          itemBuilder: (_, i) {
            final it = items[i];
            return Pressable(
              onTap: () => onItem(it.$1, it.$2, it.$4),
              scale: 0.97,
              child: SizedBox(
                width: size,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(borderRadius: BorderRadius.circular(28), child: Image.asset(it.$4, width: size, height: size, fit: BoxFit.cover)),
                    const SizedBox(height: 6),
                    Text(it.$1, maxLines: 1, overflow: TextOverflow.ellipsis, style: size > 120 ? man(13, c: PdpC.ink) : onest(12)),
                    SizedBox(height: size > 120 ? 2 : 1),
                    Row(children: [
                      Text(pdpRs(it.$2), style: pjs(14, FontWeight.w700, h: 1.26)),
                      if (showOff) ...[const SizedBox(width: 5), Text(it.$3, style: onest(12, c: PdpC.blue600))],
                    ]),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    ],
  );
}

class _Questions extends StatefulWidget {
  const _Questions();
  @override
  State<_Questions> createState() => _QuestionsState();
}

class _QuestionsState extends State<_Questions> {
  static const _qs = [
    ('How does bidding work?', 'Pick an amount below the asking price. Farhan picks one bid, and you pay only if it’s yours.'),
    ('When do I pay?', 'At checkout if you buy now, or within 48 hours if Farhan picks your bid.'),
    ('Can I check it first?', 'Yes. Open the box at your door. If it isn’t as described, reject it and get a full refund.'),
    ('Can I return it later?', 'Once you accept it at your door, it can’t be returned. Check it before you accept.'),
  ];
  int _open = 2;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Questions', style: pdpTitleL),
        const SizedBox(height: 3),
        for (var i = 0; i < _qs.length; i++) ...[
          Pressable(
            scale: 1,
            onTap: () => setState(() => _open = _open == i ? -1 : i),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(children: [
                    Expanded(child: Text(_qs[i].$1, style: onest(14))),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: VSvg(_open == i ? '$pdpV/ic_minus.svg' : '$pdpV/ic_plus.svg', key: ValueKey(_open == i), size: 16, color: PdpC.ink),
                    ),
                  ]),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child: _open == i
                        ? Padding(padding: const EdgeInsets.only(top: 5), child: Text(_qs[i].$2, style: man(13)))
                        : const SizedBox(width: double.infinity),
                  ),
                ],
              ),
            ),
          ),
          if (i < _qs.length - 1) const SizedBox(height: 1, child: ColoredBox(color: Color(0xFFEBEBEB))),
        ],
      ],
    ),
  );
}

class _ReportRow extends StatelessWidget {
  const _ReportRow({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Row(
      children: [
        Pressable(
          onTap: onTap,
          child: Row(children: [VSvg('$pdpV/ic_flag.svg', size: 16, color: PdpC.text2), const SizedBox(width: 5), Text('Report listing', style: man(13))]),
        ),
        const Spacer(),
        Text('VNG-47820', style: man(12)),
      ],
    ),
  );
}

/// 47 Loading: blue-50 blocks where the photo, name, price and bid card go, breathing.
class _Skeleton extends StatefulWidget {
  const _Skeleton({required this.top});
  final double top;
  @override
  State<_Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<_Skeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat(reverse: true);
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _b(double w, double h, double r) => Container(
    width: w,
    height: h,
    decoration: BoxDecoration(color: PdpC.skeleton, borderRadius: BorderRadius.circular(r)),
  );

  @override
  Widget build(BuildContext context) => FadeTransition(
    key: const ValueKey('skeleton'),
    opacity: Tween(begin: 0.55, end: 1.0).animate(_c),
    // 47 Loading: photo 400 from the top, name 130×26, price 220×32, two 76 cards.
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(height: 400, color: PdpC.skeleton),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _b(130, 26, 8),
              const SizedBox(height: 8),
              _b(220, 32, 10),
              const SizedBox(height: 16),
              _b(double.infinity, 76, 20),
              const SizedBox(height: 14),
              _b(double.infinity, 76, 20),
            ],
          ),
        ),
      ],
    ),
  );
}
