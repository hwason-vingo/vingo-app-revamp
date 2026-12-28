import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../bid/bid_models.dart';
import '../bid/checkout/checkout_flow.dart';
import '../theme.dart';
import '../widgets/gloss.dart';
import '../widgets/primitives.dart';
import 'pdp_kit.dart';
import 'pdp_pages.dart';
import 'pdp_sheets.dart';

/// General product page (Figma "Dev handoff PDP" 3077:26696; page 3100:388 / full scroll
/// 3077:26697, tap map 3098:1113).
///
/// Opened by every product card outside Explore and the Events / Drops live drops (those keep
/// their own pages). It is a mock: the copy is the Figma mock content, with the tapped product's
/// title, subtitle, price and photo swapped in when the card provides them.
///
/// Light only: there is no dark frame, so the page and everything it opens stay light (pdp_kit).
///
/// Tap map: photo → viewer (03); back / share / heart; "12 bids" → All bids (06); By Friday →
/// Delivery (09); Verified → Verified seller (17); Full refund → Returns (13); Details / Read more
/// → Details (07); condition photo → Condition (08); seller row → Seller profile (15); the four
/// rows → 09 / 10 / 11 / 12; Returns & Payments → 13; Chat on WhatsApp → WhatsApp; similar item →
/// its PDP; Report listing → 14 → 14b; Custom → Place a bid (18); Slide to bid → address (19) if
/// none is saved, else Review your bid (22) → Bid is live (23) → back here leading (24); outbid (25)
/// when someone bids over you.
class GeneralPdpScreen extends StatefulWidget {
  const GeneralPdpScreen({
    super.key,
    this.title,
    this.subtitle,
    this.price,
    this.was,
    this.photo,
    this.initial = PdpStanding.none,
    this.initialSheet,
    this.scrollTo,
    this.simulate = true,
    this.initialPhoto = 0,
  });

  /// Hero photo to open on (debug link for 02 Photo 2).
  final int initialPhoto;

  /// Shown instead of the mock "Apple iPhone 13" / "128 GB · Starlight · Like new" / ₹7,999 / ₹59,900.
  final String? title, subtitle, price, was;

  /// Asset shown as the first hero photo instead of the mock iPhone.
  final String? photo;

  /// Bid state to open in (debug links: 24 leading, 25 outbid).
  final PdpStanding initial;

  /// Sheet to open on first frame (debug links).
  final PdpSheetId? initialSheet;

  /// Scroll offset to open at (debug link for 05 Scrolled).
  final double? scrollTo;

  /// While leading, someone outbids you after a few seconds (like the Events live PDP).
  final bool simulate;

  @override
  State<GeneralPdpScreen> createState() => _GeneralPdpScreenState();
}

enum PdpStanding { none, leading, outbid }

enum PdpSheetId { bids, details, condition, delivery, price, reviews, howBidding, returns, report, reportSent, verified, placeBid }

/// Opens the general PDP (Cupertino push: back button and edge swipe return to the caller).
Future<void> openGeneralPdp(BuildContext context, {String? title, String? subtitle, String? price, String? was, String? photo}) =>
    pushPage(context, GeneralPdpScreen(title: title, subtitle: subtitle, price: price, was: was, photo: photo));

/// The product as checkout (Lane A 19–23, the Events screens) sees it.
BidProduct pdpCheckoutProduct({
  String title = 'Apple iPhone 13',
  String subtitle = '128 GB · Starlight · Like new',
  String? image,
  int topBid = 10735,
  int bids = 12,
}) {
  final i = subtitle.lastIndexOf(' · ');
  return BidProduct(
    id: 'pdp-general',
    title: title,
    image: image ?? '$pdpA/thumb.jpg',
    seller: 'Mustafa Khan',
    categoryPath: '',
    // The review page prints "eventLabel · endsIn": split the subtitle so it reads in full.
    eventLabel: i < 0 ? subtitle : subtitle.substring(0, i),
    endsIn: i < 0 ? '' : subtitle.substring(i + 3),
    topBid: topBid,
    bids: bids,
  );
}

const _step = 250; // ₹ between bids
const _ask = 7999;

class _GeneralPdpScreenState extends State<GeneralPdpScreen> {
  final _scroll = ScrollController();
  late int _page = widget.initialPhoto;
  late final _pages = PageController(initialPage: widget.initialPhoto);
  bool _liked = false;
  bool _barOn = false;

  late PdpStanding _standing = widget.initial;
  int _top = 10735;
  int _count = 12;
  int? _mine;
  Timer? _sim;

  String get _title => widget.title ?? 'Apple iPhone 13';
  String get _subtitle => widget.subtitle ?? '128 GB · Starlight · Like new';
  int get _next => _top + _step;

  static const _captions = [
    ('Back', 'Like new, no marks'),
    ('Front', 'Screen on, no dead pixels'),
    ('Screen on', 'No scratches, no marks'),
    ('In the box', 'Phone, cable, case'),
    ('One light scuff', 'Lower corner, 4 mm'),
  ];

  List<PdpPhoto> get _photos => [
    for (var i = 0; i < 5; i++)
      PdpPhoto(i == 0 && widget.photo != null ? widget.photo! : '$pdpA/photo_${i + 1}.jpg', _captions[i].$1, _captions[i].$2),
  ];

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    switch (widget.initial) {
      case PdpStanding.leading:
        _mine = _next;
        _top = _mine!;
        _count = 13;
        _armSim();
      case PdpStanding.outbid:
        _mine = _next;
        _top = _mine! + _step;
        _count = 14;
      case PdpStanding.none:
        break;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.scrollTo != null) _scroll.jumpTo(widget.scrollTo!);
      if (widget.initialSheet != null) _openSheet(widget.initialSheet!);
    });
  }

  @override
  void dispose() {
    _sim?.cancel();
    _scroll.dispose();
    _pages.dispose();
    super.dispose();
  }

  void _onScroll() {
    final on = _scroll.offset > 400 - MediaQuery.paddingOf(context).top - 56;
    if (on != _barOn) setState(() => _barOn = on);
  }

  void _armSim() {
    _sim?.cancel();
    if (!widget.simulate) return;
    _sim = Timer(const Duration(seconds: 8), () {
      if (!mounted || _standing != PdpStanding.leading) return;
      HapticFeedback.heavyImpact();
      setState(() {
        _standing = PdpStanding.outbid;
        _top += _step;
        _count += 1;
      });
    });
  }

  // ── Actions ───────────────────────────────────────────────────────────────
  BidProduct get _product => pdpCheckoutProduct(title: _title, subtitle: _subtitle, image: widget.photo, topBid: _top, bids: _count);

  Future<void> _bid(int amount, {bool chooseAddress = false}) async {
    final ok = await startCheckout(context, product: _product, amount: amount, skipAddressIfSaved: !chooseAddress);
    if (!ok || !mounted) return;
    setState(() {
      _standing = PdpStanding.leading;
      _mine = amount;
      _top = amount;
      _count += 1;
    });
    _armSim();
  }

  Future<void> _custom() async {
    final amount = await showPdpSheet<int>(
      context,
      PlaceBidSheet(title: _title, subtitle: _subtitle, thumb: widget.photo ?? '$pdpA/thumb.jpg', topBid: _top, minBid: _next),
    );
    if (amount != null && mounted) await _bid(amount);
  }

  void _share() {
    final text = '$_title on Vingo · ${widget.price ?? '₹7,999'} · https://justvingo.com';
    unawaited(
      SharePlus.instance.share(ShareParams(text: text)).catchError((_) {
        Clipboard.setData(ClipboardData(text: text));
        if (mounted) showPdpToast(context, 'Link copied');
        return const ShareResult('', ShareResultStatus.unavailable);
      }),
    );
  }

  void _whatsApp() {
    final msg = Uri.encodeComponent('Hi! I have a question about this listing on Vingo: $_title · https://justvingo.com');
    unawaited(launchUrl(Uri.parse('https://wa.me/?text=$msg'), mode: LaunchMode.externalApplication));
  }

  void _seller({bool reviews = false}) => pushPage(
    context,
    SellerProfilePage(
      reviews: reviews,
      onWhatsApp: _whatsApp,
      onShare: _share,
      onItem: (ctx, it) => openGeneralPdp(ctx, title: it.title, price: it.price, was: '', photo: it.photo),
    ),
  );

  void _viewer() => fadePage(context, PhotoViewerPage(photos: _photos, initial: _page));

  List<PdpBid> get _bidList {
    final list = [...pdpMockBids];
    if (_mine != null) list.insert(0, PdpBid('You', 'Just now', _mine!, VC.yellow500, you: true));
    if (_standing == PdpStanding.outbid) list.insert(0, PdpBid('N••••a', 'Just now', _top, const Color(0xFFD9C9FB)));
    return list;
  }

  Future<void> _openSheet(PdpSheetId id) async {
    Future<T?> show<T>(Widget w) => showPdpSheet<T>(context, w);
    switch (id) {
      case PdpSheetId.bids:
        final go = await show<bool>(
          BidsSheet(bids: _bidList, ask: _ask, nextBid: _next, onBid: () => Navigator.of(context).pop(true)),
        );
        if (go == true && mounted) await _bid(_next);
      case PdpSheetId.details:
        await show<void>(DetailsSheet(title: _title));
      case PdpSheetId.condition:
        await show<void>(const ConditionSheet());
      case PdpSheetId.delivery:
        final next = await show<String>(
          DeliverySheet(
            onChange: () => Navigator.of(context).pop('change'),
            onReturns: () => Navigator.of(context).pop('returns'),
          ),
        );
        if (!mounted) return;
        if (next == 'change') await _bid(_next, chooseAddress: true);
        if (next == 'returns') await _openSheet(PdpSheetId.returns);
      case PdpSheetId.price:
        await show<void>(PriceSheet(bid: _next));
      case PdpSheetId.reviews:
        final go = await show<bool>(ReviewsSheet(onSeller: () => Navigator.of(context).pop(true)));
        if (go == true && mounted) _seller(reviews: true);
      case PdpSheetId.howBidding:
        await show<void>(const HowBiddingSheet());
      case PdpSheetId.returns:
        await show<void>(const ReturnsSheet());
      case PdpSheetId.report:
        await show<void>(const ReportSheet());
      case PdpSheetId.reportSent:
        await show<void>(const ReportSheet(sent: true));
      case PdpSheetId.verified:
        await show<void>(const VerifiedSheet());
      case PdpSheetId.placeBid:
        await _custom();
    }
  }

  void _tap(PdpSheetId id) => unawaited(_openSheet(id));

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final top = pad.top - 8; // Figma: buttons at y 54 under the status bar
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: ColoredBox(
        color: PdpC.bg,
        child: Stack(
          children: [
            Positioned.fill(
              child: SingleChildScrollView(
                controller: _scroll,
                physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _hero(),
                    const SizedBox(height: 24),
                    _titleBlock(),
                    const SizedBox(height: 32),
                    _TopBid(standing: _standing, top: _top, count: _count, onTap: () => _tap(PdpSheetId.bids)),
                    const SizedBox(height: 32),
                    _Trust(onTap: _tap),
                    const SizedBox(height: 32),
                    _Details(onTap: () => _tap(PdpSheetId.details)),
                    const SizedBox(height: 32),
                    _Condition(onTap: () => _tap(PdpSheetId.condition)),
                    const SizedBox(height: 32),
                    _Seller(onTap: _seller),
                    const SizedBox(height: 32),
                    _Rows(nextBid: _next, onTap: _tap),
                    const SizedBox(height: 32),
                    _ReturnsPayments(onTap: () => _tap(PdpSheetId.returns)),
                    const SizedBox(height: 32),
                    _OneTapAway(onTap: _whatsApp),
                    const SizedBox(height: 32),
                    const _Similar(),
                    const SizedBox(height: 32),
                    _Report(onTap: () => _tap(PdpSheetId.report)),
                    SizedBox(height: _standing == PdpStanding.none ? 140 : 190),
                  ],
                ),
              ),
            ),
            // The bar behind the header buttons turns white once the photo has scrolled away.
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: top + 50,
              child: IgnorePointer(
                child: AnimatedOpacity(
                  duration: VMotion.fast,
                  opacity: _barOn ? 1 : 0,
                  child: const ColoredBox(color: PdpC.bg),
                ),
              ),
            ),
            Positioned(left: 16, right: 16, top: top, child: _topBar(context)),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _BidBar(
                standing: _standing,
                mine: _mine,
                top: _top,
                next: _next,
                onCustom: () => _tap(PdpSheetId.placeBid),
                onSlide: () => _bid(_next),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _topBar(BuildContext context) => Row(
    children: [
      PdpCircle(icon: '$pdpA/ic_back.svg', onTap: () => Navigator.of(context).maybePop()),
      const Spacer(),
      PdpCircle(icon: '$pdpA/ic_share.svg', onTap: _share),
      const SizedBox(width: 8),
      Pressable(
        onTap: () {
          HapticFeedback.lightImpact();
          setState(() => _liked = !_liked);
        },
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 13),
          decoration: BoxDecoration(color: PdpC.bg2, borderRadius: BorderRadius.circular(40)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSwitcher(
                duration: VMotion.fast,
                transitionBuilder: (c, a) => FadeTransition(
                  opacity: a,
                  child: SlideTransition(position: Tween(begin: const Offset(0, 0.4), end: Offset.zero).animate(a), child: c),
                ),
                child: Text(_liked ? '28' : '27', key: ValueKey(_liked), style: onest(13)),
              ),
              const SizedBox(width: 6),
              TweenAnimationBuilder<double>(
                  key: ValueKey(_liked),
                  tween: Tween(begin: _liked ? 0.6 : 1, end: 1),
                  duration: const Duration(milliseconds: 420),
                  curve: const ElasticOutCurve(0.6),
                  builder: (_, s, c) => Transform.scale(scale: s, child: c),
                  child: _liked
                      ? const VSvg('assets/vingo/home/ic_heart_filled.svg', size: 18)
                      : const VSvg('$pdpA/ic_heart.svg', size: 18),
              ),
            ],
          ),
        ),
      ),
    ],
  );

  /// 402 × 400, full width, cropped to fill; swipes one photo at a time; tap → viewer.
  Widget _hero() {
    final photos = _photos;
    return SizedBox(
      height: 400,
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: _viewer,
              child: PageView.builder(
                controller: _pages,
                itemCount: photos.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (_, i) => Image.asset(photos[i].asset, fit: BoxFit.cover),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 362,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(color: PdpC.dotsBg, borderRadius: BorderRadius.circular(22)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < photos.length; i++) ...[
                      if (i > 0) const SizedBox(width: 5),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        width: i == _page ? 20 : 6,
                        height: 6,
                        decoration: BoxDecoration(color: i == _page ? PdpC.bg : PdpC.dot, borderRadius: BorderRadius.circular(6)),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _titleBlock() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Column(
      children: [
        Text(_title, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: pjs(24, FontWeight.w600, h: 29 / 24, ls: -0.48)),
        const SizedBox(height: 4),
        Text(_subtitle, textAlign: TextAlign.center, style: man(14)),
        const SizedBox(height: 4 + 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.price ?? '₹7,999', style: pjs(20, FontWeight.w700, h: 24 / 20, ls: -0.4)),
            if ((widget.was ?? '₹59,900').isNotEmpty) ...[
              const SizedBox(width: 7.5),
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Text(
                  widget.was ?? '₹59,900',
                  style: pjs(15, FontWeight.w500, c: PdpC.text3, h: 18 / 15).copyWith(decoration: TextDecoration.lineThrough, decorationColor: PdpC.text3),
                ),
              ),
            ],
          ],
        ),
      ],
    ),
  );
}

class _TopBid extends StatelessWidget {
  const _TopBid({required this.standing, required this.top, required this.count, required this.onTap});
  final PdpStanding standing;
  final int top, count;
  final VoidCallback onTap;

  Widget _avatar(String l, Color c) => Container(
    width: 28,
    height: 28,
    decoration: BoxDecoration(color: c, shape: BoxShape.circle, border: Border.all(color: PdpC.bg, width: 2)),
    alignment: Alignment.center,
    child: Text(l, style: VFont.onest(10, FontWeight.w600, PdpC.ink, height: 1.3)),
  );

  @override
  Widget build(BuildContext context) {
    final (label, line, a) = switch (standing) {
      PdpStanding.none => ('Top bid', '$count bids, ${((top - _ask) * 100 / _ask).round()}% over ask', 'SNM'),
      PdpStanding.leading => ('Your bid leads', '$count bids, you’re #1', 'ANM'),
      PdpStanding.outbid => ('Top bid', '$count bids, you’re #2', 'NAM'),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        height: 157,
        padding: const EdgeInsets.only(top: 28),
        decoration: const BoxDecoration(border: Border.symmetric(horizontal: BorderSide(color: PdpC.line))),
        child: Column(
          children: [
            SizedBox(height: 20, child: Text(label, style: man(14))),
            AnimatedSwitcher(
              duration: VMotion.base,
              transitionBuilder: (c, an) => FadeTransition(
                opacity: an,
                child: SlideTransition(position: Tween(begin: const Offset(0, 0.3), end: Offset.zero).animate(an), child: c),
              ),
              child: Text(inr(top), key: ValueKey(top), style: pjs(34, FontWeight.w700, h: 41 / 34, ls: -2)),
            ),
            const SizedBox(height: 10),
            Pressable(
              onTap: onTap,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 68,
                    height: 28,
                    child: Stack(
                      children: [
                        Positioned(left: 40, child: _avatar(a[2], PdpC.avatarM)),
                        Positioned(left: 20, child: _avatar(a[1], PdpC.avatarN)),
                        Positioned(left: 0, child: _avatar(a[0], VC.yellow500)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(line, style: onest(14)),
                  const SizedBox(width: 8),
                  const VSvg('$pdpA/ic_chevron_14.svg', size: 14),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Trust extends StatelessWidget {
  const _Trust({required this.onTap});
  final void Function(PdpSheetId) onTap;

  Widget _item(String art, String title, String sub, PdpSheetId id) => Expanded(
    child: Pressable(
      onTap: () => onTap(id),
      child: Column(
        children: [
          Art3d(art),
          const SizedBox(height: 8),
          Text(title, style: pjs(14, FontWeight.w600)),
          const SizedBox(height: 1),
          Text(sub, style: man(12)),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _item('$pdpArt/i3d_truck.png', 'By Friday', 'Free delivery', PdpSheetId.delivery),
        _item('$pdpArt/i3d_check.png', 'Verified', '24 sold, 4.8', PdpSheetId.verified),
        _item('$pdpArt/i3d_ret.png', 'Full refund', 'For 3 days', PdpSheetId.returns),
      ],
    ),
  );
}

Widget _sectionTitle(String t) => Text(t, style: pdpTitleM);

class _Details extends StatelessWidget {
  const _Details({required this.onTap});
  final VoidCallback onTap;

  static const _cells = [
    ('91%', 'Battery'), ('128 GB', 'Storage'), ('2021', 'Launched'),
    ('Works', 'Face ID'), ('None', 'Repairs'), ('Yes', 'Original box'),
  ];

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    scale: 0.99,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: _sectionTitle('Details')),
              Row(
                children: [
                  Text('Read more', style: onest(13, c: PdpC.text2)),
                  const SizedBox(width: 2),
                  const VSvg('$pdpA/ic_read_more.svg', size: 14),
                ],
              ),
            ],
          ),
          SizedBox(
            height: 130,
            child: LayoutBuilder(
              builder: (_, c) {
                final colW = 112.0, step = (c.maxWidth - colW) / 2;
                return Stack(
                  children: [
                    for (var i = 0; i < _cells.length; i++)
                      Positioned(
                        left: step * (i % 3),
                        top: i < 3 ? 16 : 83,
                        width: colW,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_cells[i].$1, style: pjs(24, FontWeight.w700, h: 29 / 24, ls: -0.5)),
                            SizedBox(height: 18, child: Text(_cells[i].$2, style: man(13))),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}

class _Condition extends StatelessWidget {
  const _Condition({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionTitle('Condition'),
        const SizedBox(height: 14),
        Pressable(
          onTap: onTap,
          scale: 0.98,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Image.asset('$pdpA/condition.jpg', height: 180, fit: BoxFit.cover),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 20, child: Text('One light scuff', style: pjs(16, FontWeight.w600))),
                  const SizedBox(height: 1),
                  Text('Lower corner', style: man(14)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text('8 checks passed', style: onest(13, c: PdpC.success)),
          ],
        ),
      ],
    ),
  );
}

class _Seller extends StatelessWidget {
  const _Seller({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    scale: 0.98,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          SizedBox(
            width: 60,
            height: 58,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                ClipOval(child: Image.asset('$pdpA/seller.jpg', width: 56, height: 56, fit: BoxFit.cover)),
                const Positioned(left: 39, top: 38, child: VSvg('$pdpA/ic_verified.svg', size: 20)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Mustafa Khan', style: pjs(17, FontWeight.w600, h: 20 / 17)),
                const SizedBox(height: 1),
                Text('Active 5 minutes ago', style: man(13)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          const VSvg('$pdpA/ic_chevron_18.svg', size: 18),
        ],
      ),
    ),
  );
}

class _Rows extends StatelessWidget {
  const _Rows({required this.nextBid, required this.onTap});
  final int nextBid;
  final void Function(PdpSheetId) onTap;

  @override
  Widget build(BuildContext context) {
    final rows = [
      ('Delivery and returns', 'Indiranagar', PdpSheetId.delivery),
      ('Price breakdown', inr(nextBid), PdpSheetId.price),
      ('Reviews', '4.8 from 19', PdpSheetId.reviews),
      ('How bidding works', '', PdpSheetId.howBidding),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++)
            Pressable(
              onTap: () => onTap(rows[i].$3),
              scale: 0.98,
              child: Container(
                height: 60,
                decoration: BoxDecoration(
                  color: PdpC.bg,
                  border: i < rows.length - 1 ? const Border(bottom: BorderSide(color: PdpC.line)) : null,
                ),
                child: Row(
                  children: [
                    Expanded(child: Text(rows[i].$1, style: pjs(16, FontWeight.w600))),
                    if (rows[i].$2.isNotEmpty) Text(rows[i].$2, style: man(14)),
                    const SizedBox(width: 6),
                    const VSvg('$pdpA/ic_chevron_16.svg', size: 16),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// PDP/Returns & Payments (3099:3463). The card opens Returns (13).
class _ReturnsPayments extends StatelessWidget {
  const _ReturnsPayments({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final title = geist(15, FontWeight.w500);
    final line = geist(13, FontWeight.w400, c: PdpC.geistMuted);
    Widget row(String icon, String t, Widget below, {bool chevron = false}) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        VSvg(icon, size: 24),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Text(t, style: title), const SizedBox(height: 4), below],
          ),
        ),
        if (chevron) const VSvg('$pdpA/ic_chevron_card.svg', size: 16),
      ],
    );
    const div = SizedBox(height: 1, child: ColoredBox(color: PdpC.cardLine));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sectionTitle('Returns & Payments'),
          const SizedBox(height: 14),
          Pressable(
            onTap: onTap,
            scale: 0.98,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: PdpC.bg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: PdpC.cardLine),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  row('$pdpA/ic_return_24.svg', 'Return it if you don’t like it',
                      Text('You can also return it if it doesn’t match the description.', style: line), chevron: true),
                  const SizedBox(height: 16),
                  div,
                  const SizedBox(height: 16),
                  row(
                    '$pdpA/ic_wallet_24.svg',
                    'Pay securely',
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text('Payments powered by', style: geist(13, FontWeight.w400)),
                            const SizedBox(width: 8),
                            const VSvg('$pdpArt/pay_razorpay.svg', height: 16),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Row(
                          children: [
                            VSvg('$pdpArt/pay_cred.svg', size: 14),
                            SizedBox(width: 9.3),
                            VSvg('$pdpArt/pay_gpay.svg', height: 10.8),
                            SizedBox(width: 9.3),
                            VSvg('$pdpArt/pay_visa.svg', size: 18.3),
                            SizedBox(width: 9.3),
                            VSvg('$pdpArt/pay_mastercard.svg', height: 13.3),
                            SizedBox(width: 9.3),
                            VSvg('$pdpArt/pay_phonepe.svg', size: 14.8),
                            SizedBox(width: 9.3),
                            VSvg('$pdpArt/pay_paytm.svg', size: 20),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  div,
                  const SizedBox(height: 16),
                  row('$pdpA/ic_shield_24.svg', 'You pay only if the seller accepts',
                      Text('Nothing is charged until your bid is accepted.', style: line)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// PDP/Seller one tap away (3099:3465): mint card, WhatsApp button.
class _OneTapAway extends StatelessWidget {
  const _OneTapAway({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: PdpC.mint, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(color: PdpC.bg, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: const VSvg('$pdpA/ic_whatsapp_24.svg', size: 24),
            ),
          ),
          const SizedBox(height: 16),
          Text('The seller is one tap away', style: pdpTitleM),
          const SizedBox(height: 6),
          Text('Ask about the listing. Our AI assistant replies instantly, with answers from the person who owns it.', style: man(14)),
          const SizedBox(height: 16),
          Pressable(
            onTap: onTap,
            scale: 0.98,
            child: Container(
              height: 48,
              decoration: BoxDecoration(color: PdpC.ink, borderRadius: BorderRadius.circular(48)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const VSvg('$pdpA/ic_whatsapp_20_white.svg', size: 20),
                  const SizedBox(width: 8),
                  Text('Chat on WhatsApp', style: onest(15, c: PdpC.bg)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text('Opens WhatsApp with this listing attached.', style: man(12)),
        ],
      ),
    ),
  );
}

class _Similar extends StatelessWidget {
  const _Similar();

  static const _items = [
    ('Galaxy S21', '₹19,500', '$pdpA/similar_1.jpg'),
    ('ThinkPad', '₹24,000', '$pdpA/similar_2.jpg'),
    ('Apple Watch', '₹16,000', '$pdpA/similar_3.jpg'),
  ];

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: _sectionTitle('Similar items')),
      const SizedBox(height: 14),
      SizedBox(
        height: 206,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          physics: const BouncingScrollPhysics(),
          itemCount: _items.length,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (context, i) {
            final it = _items[i];
            return Pressable(
              onTap: () => openGeneralPdp(context, title: it.$1, price: it.$2, was: '', photo: it.$3),
              child: SizedBox(
                width: 160,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.asset(it.$3, width: 160, height: 160, fit: BoxFit.cover)),
                    const SizedBox(height: 8),
                    Text(it.$1, style: pjs(14, FontWeight.w600)),
                    const SizedBox(height: 1),
                    Text(it.$2, style: pjs(15, FontWeight.w700)),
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

class _Report extends StatelessWidget {
  const _Report({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Center(
    child: Pressable(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const VSvg('$pdpA/ic_flag.svg', size: 16),
          const SizedBox(width: 6),
          Text('Report listing', style: onest(13, c: PdpC.text2)),
        ],
      ),
    ),
  );
}

/// Bid bar (3077:26900; 24 / 25 with the status pill): always on screen, 30 above the bottom.
/// Green pill when you lead, yellow when you are outbid.
class _BidBar extends StatelessWidget {
  const _BidBar({
    required this.standing,
    required this.mine,
    required this.top,
    required this.next,
    required this.onCustom,
    required this.onSlide,
  });
  final PdpStanding standing;
  final int? mine;
  final int top, next;
  final VoidCallback onCustom;
  final Future<void> Function() onSlide;

  @override
  Widget build(BuildContext context) {
    final status = standing != PdpStanding.none;
    return AnimatedContainer(
      duration: VMotion.slow,
      curve: VMotion.out,
      height: status ? 174 : 124,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const [Color(0x00FFFFFF), PdpC.bg],
          stops: [0, status ? 0.16 : 0.45],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 30),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (status) ...[
            _Pill(standing: standing, mine: mine ?? 0, top: top, next: next),
            const SizedBox(height: 10),
          ],
          Row(
            children: [
              Pressable(
                onTap: onCustom,
                child: Container(
                  width: 117,
                  height: 60,
                  padding: const EdgeInsets.only(left: 14, right: 16),
                  decoration: BoxDecoration(color: PdpC.bg, borderRadius: BorderRadius.circular(30), boxShadow: pdpBarShadow),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const VSvg('$pdpA/ic_sliders.svg', size: 20),
                      const SizedBox(width: 8),
                      Text('Custom', style: onest(16)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SlideToConfirm(
                  key: ValueKey(next),
                  label: 'Slide to bid ${inr(next)}',
                  shadows: pdpBarShadow,
                  onConfirmed: onSlide,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.standing, required this.mine, required this.top, required this.next});
  final PdpStanding standing;
  final int mine, top, next;

  @override
  Widget build(BuildContext context) {
    final lead = standing == PdpStanding.leading;
    final color = lead ? VC.green500 : VC.yellow500;
    final text = lead ? 'You’re leading · hold on' : '${inr(top - mine)} behind · bid ${inr(next)}';
    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(end: color),
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeInOut,
      builder: (_, c, child) => Gloss(color: c ?? color, radius: 18, height: 36, padding: const EdgeInsets.only(left: 4, right: 14), child: child),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: const BoxDecoration(color: PdpC.bg, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Text(lead ? '#1' : '#2', style: man(11, c: PdpC.ink, w: FontWeight.w700)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 380),
              child: Align(
                key: ValueKey(text),
                alignment: Alignment.centerLeft,
                child: Text(text, maxLines: 1, style: man(13, c: PdpC.ink, w: FontWeight.w700)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
