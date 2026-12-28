import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../widgets/primitives.dart';
import 'pdp_kit.dart';

/// Full-screen pages the general PDP pushes: 03/04 Photo viewer and 15/16 Seller profile.

// ── 03 Photo viewer (3098:741) / 04 Photo viewer · flaw (3098:769) ─────────
class PdpPhoto {
  const PdpPhoto(this.asset, this.title, this.line);
  final String asset, title, line;
}

/// X (40, top 54) and "3 of 5"; photo 402 × 520 at y 118; caption at 658; 56 thumbnails at 744,
/// 12 apart, the current one ringed in ink. Swipe or tap a thumbnail to move.
class PhotoViewerPage extends StatefulWidget {
  const PhotoViewerPage({super.key, required this.photos, this.initial = 0});
  final List<PdpPhoto> photos;
  final int initial;

  @override
  State<PhotoViewerPage> createState() => _PhotoViewerPageState();
}

class _PhotoViewerPageState extends State<PhotoViewerPage> {
  late int _i = widget.initial;
  late final PageController _pc = PageController(initialPage: widget.initial);

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top - 8;
    final p = widget.photos[_i];
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: ColoredBox(
        color: PdpC.bg,
        child: Column(
          children: [
            SizedBox(height: top),
            SizedBox(
              height: 40,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    PdpCircle(icon: '$pdpA/ic_close.svg', onTap: () => Navigator.of(context).maybePop()),
                    Expanded(
                      child: Text('${_i + 1} of ${widget.photos.length}', textAlign: TextAlign.center, style: pjs(14, FontWeight.w600)),
                    ),
                    const SizedBox(width: 40),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              flex: 520,
              child: PageView.builder(
                controller: _pc,
                itemCount: widget.photos.length,
                onPageChanged: (i) => setState(() => _i = i),
                itemBuilder: (_, i) => Image.asset(widget.photos[i].asset, fit: BoxFit.cover, width: double.infinity),
              ),
            ),
            const SizedBox(height: 20),
            AnimatedSwitcher(
              duration: VMotion.fast,
              child: Column(
                key: ValueKey(_i),
                children: [
                  SizedBox(height: 20, child: Text(p.title, style: pjs(16, FontWeight.w600))),
                  SizedBox(height: 20, child: Text(p.line, style: man(13))),
                ],
              ),
            ),
            const Spacer(flex: 46),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < widget.photos.length; i++) ...[
                  if (i > 0) const SizedBox(width: 12),
                  Pressable(
                    onTap: () => _pc.animateToPage(i, duration: VMotion.slow, curve: VMotion.out),
                    child: AnimatedContainer(
                      duration: VMotion.fast,
                      width: 56,
                      height: 56,
                      padding: EdgeInsets.all(i == _i ? 3 : 0),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: i == _i ? PdpC.ink : const Color(0x00000000), width: 2),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(i == _i ? 9 : 12),
                        child: Image.asset(widget.photos[i].asset, fit: BoxFit.cover, width: 56, height: 56),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const Spacer(flex: 74),
          ],
        ),
      ),
    );
  }
}

// ── 15 Seller profile (3098:797) / 16 Seller profile · Reviews (3098:918) ──
class SellerProfilePage extends StatefulWidget {
  const SellerProfilePage({super.key, this.reviews = false, required this.onWhatsApp, required this.onShare, required this.onItem});
  final bool reviews;
  final VoidCallback onWhatsApp, onShare;
  final void Function(BuildContext context, ({String title, String price, String bids, String photo}) item) onItem;

  static const items = [
    (title: 'Apple iPhone 13', price: '₹7,999', bids: '12 bids', photo: '$pdpA/shop_iphone.jpg'),
    (title: 'Apple Watch SE', price: '₹16,000', bids: '4 bids', photo: '$pdpA/shop_watch.jpg'),
    (title: 'Sony a6000', price: '₹28,500', bids: '7 bids', photo: '$pdpA/shop_camera.jpg'),
    (title: 'PS Vita Slim', price: '₹9,000', bids: '3 bids', photo: '$pdpA/shop_vita.jpg'),
    (title: 'Gaming keyboard', price: '₹3,200', bids: '2 bids', photo: '$pdpA/shop_keyboard.jpg'),
    (title: 'ThinkPad X1', price: '₹24,000', bids: '5 bids', photo: '$pdpA/shop_thinkpad.jpg'),
  ];

  @override
  State<SellerProfilePage> createState() => _SellerProfilePageState();
}

class _SellerProfilePageState extends State<SellerProfilePage> {
  late int _tab = widget.reviews ? 2 : 0;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top - 8;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: ColoredBox(
        color: PdpC.bg,
        child: Stack(
          children: [
            Positioned.fill(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                padding: EdgeInsets.fromLTRB(20, top + 50, 20, 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(child: ClipOval(child: Image.asset('$pdpA/seller.jpg', width: 88, height: 88, fit: BoxFit.cover))),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Mustafa Khan', style: pjs(24, FontWeight.w700, ls: -0.5)),
                        const SizedBox(width: 6),
                        const VSvg('$pdpA/ic_verified.svg', size: 20),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text('Indiranagar, Bengaluru · joined Jun 2026', textAlign: TextAlign.center, style: man(13)),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        for (final s in const [('4.8', 'Rating'), ('24', 'Sold'), ('1 day', 'Accepts in')])
                          Expanded(
                            child: Column(
                              children: [
                                Text(s.$1, style: pjs(20, FontWeight.w700, ls: -0.4)),
                                Text(s.$2, style: man(12)),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Pressable(
                      onTap: widget.onWhatsApp,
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
                    const SizedBox(height: 14),
                    _tabs(),
                    const SizedBox(height: 20),
                    AnimatedSwitcher(
                      duration: VMotion.base,
                      child: KeyedSubtree(key: ValueKey(_tab), child: _body(context)),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              top: top,
              child: Row(
                children: [
                  PdpCircle(icon: '$pdpA/ic_back.svg', onTap: () => Navigator.of(context).maybePop()),
                  const Spacer(),
                  PdpCircle(icon: '$pdpA/ic_share.svg', onTap: widget.onShare),
                  const SizedBox(width: 8),
                  PdpCircle(icon: '$pdpA/ic_more.svg', onTap: () {}),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabs() => SizedBox(
    height: 44,
    child: LayoutBuilder(
      builder: (_, c) {
        final w = c.maxWidth / 3;
        return Stack(
          children: [
            const Positioned(left: 0, right: 0, bottom: 0, child: SizedBox(height: 1, child: ColoredBox(color: PdpC.line))),
            AnimatedPositioned(
              duration: VMotion.base,
              curve: VMotion.out,
              left: w * _tab,
              width: w,
              bottom: 0,
              height: 2,
              child: const ColoredBox(color: PdpC.ink),
            ),
            Row(
              children: [
                for (final (i, t) in const ['Selling 6', 'Sold 24', 'Reviews 19'].indexed)
                  Expanded(
                    child: Pressable(
                      onTap: () => setState(() => _tab = i),
                      scale: 1,
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: VMotion.fast,
                          style: onest(14, c: i == _tab ? PdpC.ink : PdpC.text3),
                          child: Text(t),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    ),
  );

  Widget _body(BuildContext context) {
    switch (_tab) {
      case 2:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const PdpRatingSummary(),
            const SizedBox(height: 8),
            for (var i = 0; i < pdpReviews.length; i++) PdpReview(r: pdpReviews[i], last: i == pdpReviews.length - 1),
          ],
        );
      case 1:
        // "Sold" is not designed yet (PDP chat): an empty state in the page's style.
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 48),
          child: Column(
            children: [
              const Art3d('$pdpArt/i3d_check.png', size: 56),
              const SizedBox(height: 12),
              Text('24 items sold', style: pjs(16, FontWeight.w600)),
              const SizedBox(height: 2),
              Text('Sold items show up here soon.', style: man(13)),
            ],
          ),
        );
      default:
        final items = SellerProfilePage.items;
        return LayoutBuilder(
          builder: (_, c) {
            final w = (c.maxWidth - 12) / 2;
            return Wrap(
              spacing: 12,
              runSpacing: 20,
              children: [
                for (final it in items)
                  Pressable(
                    onTap: () => widget.onItem(context, it),
                    scale: 0.97,
                    child: SizedBox(
                      width: w,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Image.asset(it.photo, width: w, height: w * 175 / 175, fit: BoxFit.cover),
                          ),
                          const SizedBox(height: 10),
                          Text(it.title, style: pjs(14, FontWeight.w600)),
                          Text(it.price, style: pjs(15, FontWeight.w700)),
                          Text(it.bids, style: man(12)),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        );
    }
  }
}
