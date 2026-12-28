import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../widgets/gloss.dart';
import '../widgets/primitives.dart';

/// General product page (Figma "Dev handoff PDP" 3077:26696, frame "PDP iPhone" 3077:26697).
///
/// Opened by every product card outside Explore and the Events / Drops live drops (those keep
/// their own pages). It is a mock: the copy is the Figma mock content, with the tapped product's
/// title, price and photo swapped in when the card provides them.
///
/// Light only. The handoff has no dark frame, so the page is pinned light: every colour below is
/// a const Figma light value (not a VC getter), the system bar stays dark-on-light and the 3D icons
/// use the light set (they sit on white). Do not add dark values until a dark frame exists.
class GeneralPdpScreen extends StatefulWidget {
  const GeneralPdpScreen({super.key, this.title, this.subtitle, this.price, this.was, this.photo});

  /// Shown instead of the mock "Apple iPhone 13" / "128 GB · Starlight · Like new" / ₹7,999 / ₹59,900.
  final String? title, subtitle, price, was;

  /// Asset shown as the first hero photo instead of the mock iPhone.
  final String? photo;

  @override
  State<GeneralPdpScreen> createState() => _GeneralPdpScreenState();
}

/// Opens the general PDP (Cupertino push: back button and edge swipe return to the caller).
Future<void> openGeneralPdp(BuildContext context, {String? title, String? subtitle, String? price, String? was, String? photo}) =>
    pushPage(context, GeneralPdpScreen(title: title, subtitle: subtitle, price: price, was: was, photo: photo));

// ── Pinned light tokens (Figma vg/color/* light values) ────────────────────
abstract final class _C {
  static const bg = Color(0xFFFFFFFF); // bg/primary
  static const ink = Color(0xFF1A1A1A); // text/primary, bg/inverse
  static const text2 = Color(0xFF5E5E5E); // text/secondary
  static const text3 = Color(0xFF8C8C8C); // text/tertiary
  static const line = Color(0xFFEDEDED); // collector-box border
  static const dot = Color(0xFFD5D5D5);
  static const success = Color(0xFF008A05); // feedback/success/600
  static const avatarN = Color(0xFFE4E4E4);
  static const avatarM = Color(0xFFEFEFEF);
}

const _a = 'assets/vingo/pdp';
const _art = 'assets/vingo/bid'; // Vingo 3D/Light/* (3057:4797), light twin only — the page is pinned light.

const _btnShadow = [
  BoxShadow(color: Color(0x0D000000), offset: Offset(0, 2), blurRadius: 3),
  BoxShadow(color: Color(0x14000000), offset: Offset(0, 6), blurRadius: 10),
];
const _barShadow = [
  BoxShadow(color: Color(0x0F1A1A1A), offset: Offset(0, 2), blurRadius: 6),
  BoxShadow(color: Color(0x1F1A1A1A), offset: Offset(0, 10), blurRadius: 28),
];

TextStyle _pjs(double s, FontWeight w, {Color c = _C.ink, double? h, double? ls}) => VFont.pjs(s, w, c, height: h, ls: ls);
TextStyle _man(double s, {Color c = _C.text2, double h = 1.4}) => VFont.manrope(s, FontWeight.w500, c, height: h);
TextStyle _onest(double s, {Color c = _C.ink}) => VFont.onest(s, FontWeight.w600, c);

class _GeneralPdpScreenState extends State<GeneralPdpScreen> {
  int _page = 0;
  bool _liked = false;

  List<String> get _photos => [widget.photo ?? '$_a/hero.jpg', '$_a/condition.jpg', '$_a/hero.jpg', '$_a/similar_1.jpg', '$_a/similar_2.jpg'];

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final top = pad.top - 8; // Figma: buttons at y 54 under the status bar
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: ColoredBox(
        color: _C.bg,
        child: Stack(
          children: [
            Positioned.fill(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: top + 56),
                    _hero(),
                    const SizedBox(height: 24),
                    _titleBlock(),
                    const SizedBox(height: 32),
                    const _TopBid(),
                    const SizedBox(height: 32),
                    const _Trust(),
                    const SizedBox(height: 32),
                    const _Details(),
                    const SizedBox(height: 32),
                    const _Condition(),
                    const SizedBox(height: 32),
                    const _Seller(),
                    const SizedBox(height: 32),
                    const _Rows(),
                    const SizedBox(height: 32),
                    const _Similar(),
                    const SizedBox(height: 32),
                    const _Report(),
                    const SizedBox(height: 140),
                  ],
                ),
              ),
            ),
            Positioned(left: 16, right: 16, top: top, child: _topBar(context)),
            const Positioned(left: 0, right: 0, bottom: 0, child: _BidBar()),
          ],
        ),
      ),
    );
  }

  Widget _circle(String icon, VoidCallback onTap) => Pressable(
    onTap: onTap,
    child: Container(
      width: 40,
      height: 40,
      decoration: const BoxDecoration(color: _C.bg, shape: BoxShape.circle, boxShadow: _btnShadow),
      alignment: Alignment.center,
      child: VSvg(icon, size: 18),
    ),
  );

  Widget _topBar(BuildContext context) => Row(
    children: [
      _circle('$_a/ic_back.svg', () => Navigator.of(context).maybePop()),
      const Spacer(),
      _circle('$_a/ic_share.svg', () {}),
      const SizedBox(width: 8),
      Pressable(
        onTap: () => setState(() => _liked = !_liked),
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 13),
          decoration: BoxDecoration(color: _C.bg, borderRadius: BorderRadius.circular(40), boxShadow: _btnShadow),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_liked ? '28' : '27', style: _onest(13)),
              const SizedBox(width: 6),
              _liked
                  ? const VSvg('assets/vingo/home/ic_heart_filled.svg', size: 18)
                  : const VSvg('$_a/ic_heart.svg', size: 18),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _hero() {
    final photos = _photos;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: AspectRatio(
            aspectRatio: 370 / 420,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(32),
              child: PageView.builder(
                itemCount: photos.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (_, i) => Image.asset(photos[i], fit: BoxFit.cover),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < photos.length; i++) ...[
              if (i > 0) const SizedBox(width: 5),
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                width: i == _page ? 20 : 6,
                height: 6,
                decoration: BoxDecoration(color: i == _page ? _C.ink : _C.dot, borderRadius: BorderRadius.circular(6)),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _titleBlock() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Column(
      children: [
        Text(widget.title ?? 'Apple iPhone 13',
            textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: _pjs(24, FontWeight.w600, h: 29 / 24, ls: -0.48)),
        const SizedBox(height: 4),
        Text(widget.subtitle ?? '128 GB · Starlight · Like new', textAlign: TextAlign.center, style: _man(14)),
        const SizedBox(height: 4 + 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.price ?? '₹7,999', style: _pjs(20, FontWeight.w700, h: 24 / 20, ls: -0.4)),
            if ((widget.was ?? '₹59,900').isNotEmpty) ...[
              const SizedBox(width: 7.5),
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Text(
                  widget.was ?? '₹59,900',
                  style: _pjs(15, FontWeight.w500, c: _C.text3, h: 18 / 15).copyWith(decoration: TextDecoration.lineThrough, decorationColor: _C.text3),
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
  const _TopBid();

  Widget _avatar(String l, Color c) => Container(
    width: 28,
    height: 28,
    decoration: BoxDecoration(color: c, shape: BoxShape.circle, border: Border.all(color: _C.bg, width: 2)),
    alignment: Alignment.center,
    child: Text(l, style: VFont.onest(10, FontWeight.w600, _C.ink, height: 1.3)),
  );

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Container(
      height: 157,
      padding: const EdgeInsets.only(top: 28),
      decoration: const BoxDecoration(border: Border.symmetric(horizontal: BorderSide(color: _C.line))),
      child: Column(
        children: [
          SizedBox(height: 20, child: Text('Top bid', style: _man(14))),
          Text('₹10,735', style: _pjs(34, FontWeight.w700, h: 41 / 34, ls: -2)),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 68,
                height: 28,
                child: Stack(
                  children: [
                    Positioned(left: 40, child: _avatar('M', _C.avatarM)),
                    Positioned(left: 20, child: _avatar('N', _C.avatarN)),
                    Positioned(left: 0, child: _avatar('S', VC.yellow500)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text('12 bids, 34% over ask', style: _onest(14)),
              const SizedBox(width: 8),
              const VSvg('$_a/ic_chevron_14.svg', size: 14),
            ],
          ),
        ],
      ),
    ),
  );
}

class _Trust extends StatelessWidget {
  const _Trust();

  Widget _item(String art, String title, String sub) => Expanded(
    child: Column(
      children: [
        Image.asset(art, width: 32, height: 32, fit: BoxFit.contain, filterQuality: FilterQuality.medium),
        const SizedBox(height: 8),
        Text(title, style: _pjs(14, FontWeight.w600)),
        const SizedBox(height: 1),
        Text(sub, style: _man(12)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _item('$_art/i3d_truck.png', 'By Friday', 'Free delivery'),
        _item('$_art/i3d_check.png', 'Verified', '24 sold, 4.8'),
        _item('$_art/i3d_ret.png', 'Full refund', 'For 3 days'),
      ],
    ),
  );
}

Widget _sectionTitle(String t) => Text(t, style: _pjs(20, FontWeight.w600, h: 1.2, ls: -0.4));

class _Details extends StatelessWidget {
  const _Details();

  static const _cells = [
    ('91%', 'Battery'), ('128 GB', 'Storage'), ('2021', 'Launched'),
    ('Works', 'Face ID'), ('None', 'Repairs'), ('Yes', 'Original box'),
  ];

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: _sectionTitle('Details')),
            Pressable(
              onTap: () {},
              child: Row(
                children: [
                  Text('Read more', style: _onest(13, c: _C.text2)),
                  const SizedBox(width: 2),
                  const VSvg('$_a/ic_read_more.svg', size: 14),
                ],
              ),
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
                          Text(_cells[i].$1, style: _pjs(24, FontWeight.w700, h: 29 / 24, ls: -0.5)),
                          SizedBox(height: 18, child: Text(_cells[i].$2, style: _man(13))),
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
  );
}

class _Condition extends StatelessWidget {
  const _Condition();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionTitle('Condition'),
        const SizedBox(height: 14),
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Image.asset('$_a/condition.jpg', height: 180, fit: BoxFit.cover),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 20, child: Text('One light scuff', style: _pjs(16, FontWeight.w600))),
                  const SizedBox(height: 1),
                  Text('Lower corner', style: _man(14)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text('8 checks passed', style: _onest(13, c: _C.success)),
          ],
        ),
      ],
    ),
  );
}

class _Seller extends StatelessWidget {
  const _Seller();

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: () {},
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
                ClipOval(child: Image.asset('$_a/seller.jpg', width: 56, height: 56, fit: BoxFit.cover)),
                const Positioned(left: 39, top: 38, child: VSvg('$_a/ic_verified.svg', size: 20)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Mustafa Khan', style: _pjs(17, FontWeight.w600, h: 20 / 17)),
                const SizedBox(height: 1),
                Text('Active 5 minutes ago', style: _man(13)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          const VSvg('$_a/ic_chevron_18.svg', size: 18),
        ],
      ),
    ),
  );
}

class _Rows extends StatelessWidget {
  const _Rows();

  static const _rows = [
    ('Delivery and returns', 'Indiranagar'),
    ('Price breakdown', '₹10,985'),
    ('Reviews', '4.8 from 19'),
    ('How bidding works', ''),
  ];

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Column(
      children: [
        for (var i = 0; i < _rows.length; i++)
          Pressable(
            onTap: () {},
            scale: 0.98,
            child: Container(
              height: 60,
              decoration: BoxDecoration(
                color: _C.bg,
                border: i < _rows.length - 1 ? const Border(bottom: BorderSide(color: _C.line)) : null,
              ),
              child: Row(
                children: [
                  Expanded(child: Text(_rows[i].$1, style: _pjs(16, FontWeight.w600))),
                  if (_rows[i].$2.isNotEmpty) Text(_rows[i].$2, style: _man(14)),
                  const SizedBox(width: 6),
                  const VSvg('$_a/ic_chevron_16.svg', size: 16),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}

class _Similar extends StatelessWidget {
  const _Similar();

  static const _items = [
    ('Galaxy S21', '₹19,500', '$_a/similar_1.jpg'),
    ('ThinkPad', '₹24,000', '$_a/similar_2.jpg'),
    ('Apple Watch', '₹16,000', '$_a/similar_3.jpg'),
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
                    Text(it.$1, style: _pjs(14, FontWeight.w600)),
                    const SizedBox(height: 1),
                    Text(it.$2, style: _pjs(15, FontWeight.w700)),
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
  const _Report();

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      const VSvg('$_a/ic_flag.svg', size: 16),
      const SizedBox(width: 6),
      Text('Report listing', style: _onest(13, c: _C.text2)),
    ],
  );
}

/// Bid bar (3077:26900): white fade (transparent → white at 45 %), Custom button + Slide to bid.
class _BidBar extends StatelessWidget {
  const _BidBar();

  @override
  Widget build(BuildContext context) => Container(
    height: 124,
    padding: const EdgeInsets.fromLTRB(16, 34, 16, 30),
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0x00FFFFFF), _C.bg],
        stops: [0, 0.45],
      ),
    ),
    child: Row(
      children: [
        Pressable(
          onTap: () {},
          child: Container(
            width: 117,
            height: 60,
            padding: const EdgeInsets.only(left: 14, right: 16),
            decoration: BoxDecoration(color: _C.bg, borderRadius: BorderRadius.circular(30), boxShadow: _barShadow),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const VSvg('$_a/ic_sliders.svg', size: 20),
                const SizedBox(width: 8),
                Text('Custom', style: _onest(16)),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: SlideToConfirm(label: 'Slide to bid ₹10,985', shadows: _barShadow, onConfirmed: () async {}),
        ),
      ],
    ),
  );
}
