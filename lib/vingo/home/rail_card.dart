import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../widgets/cue.dart';
import '../widgets/edge.dart';
import '../pdp/general_pdp.dart';
import '../widgets/primitives.dart';
import 'home_style.dart';

/// Content of one [RailCard] (Figma "Home/Rail card" 2056:3708 component properties).
///
/// * [name] — Item name · [seller] — Seller name · [condition] — Condition line ("Like new", "Used", …)
/// * [price] — Price · [was] — Revised price (struck through; `null` hides it)
/// * [likes] — wishlist count shown in the pill; `null` hides the pill (Wishlist count switch)
/// * [wishlisted] — State=Wishlisted (filled red heart) · [sold] — State=Sold (faded photo, "Sold" tab)
/// * [trending] — Trending badge switch · [verified] — Seller badge switch
/// * [drop] — "Drop of the day" tag under the price; one item a day, never a whole rail
@immutable
class RailItem {
  const RailItem({
    required this.name,
    required this.photo,
    required this.seller,
    required this.condition,
    required this.price,
    this.was,
    this.likes = 1,
    this.wishlisted = false,
    this.trending = true,
    this.verified = true,
    this.sold = false,
    this.drop = false,
  });

  final String name, photo, seller, condition, price;
  final String? was;
  final int? likes;
  final bool wishlisted, trending, verified, sold, drop;
}

/// Home/Rail card (Figma 2056:3708, section "04b · App product card (rail)").
///
/// The live app's product card on the Vingo design system: 148 × 148 photo (r16, #F2F2F2 behind)
/// with a white "Trending" tab in the top-left corner and a white likes pill (count + 16 px heart)
/// 8 px from the top-right; then, 8 below, item name (SemiBold 14 / 18) → seller + solid blue
/// Verified tag (#31A7FE, white seal + Bold 11) → condition (Medium 12 #5E5E5E) → price
/// (ExtraBold 15 / 20) with the struck-through original (Medium 12 #8C8C8C), 4 px apart.
/// 148 × 240 overall. Sold: white 50 % scrim on the photo, "Sold" tab in ink, name in #5E5E5E.
///
/// Dark (04b, 2695:11469): photo gets the veil/white-10 hairline; Trending tab and likes pill are the
/// night/50 canvas; heart outline #F5F5F7, filled #F19B9A; the Verified tag keeps its blue with an
/// inverse (#0F0F11) seal and label; the Sold scrim fades the photo toward the canvas.
///
/// With [RailItem.drop] the [DropTag] sits 6 px under the price and the card grows by [dropRow].
///
/// Taps spring the card down ([Pressable]); the likes pill toggles the wishlist (count ±1, heart
/// fills red with a pop cue). Reused by Categories (lib/vingo/category) — keep the API stable.
class RailCard extends StatelessWidget {
  const RailCard({super.key, required this.item, this.onTap, this.onWishlist, this.fill = false, this.photoSize});

  /// Grid use: stretch to the column width (square photo) instead of the 148 px rail size.
  final bool fill;

  /// With [fill]: keep the photo at this size while the text column takes the full width
  /// (More Finds grid, 2486:20147: 179 wide cards with 148 photos).
  final double? photoSize;

  final RailItem item;
  final VoidCallback? onTap;

  /// Called with the new wishlist state when the likes pill is tapped.
  final ValueChanged<bool>? onWishlist;

  static const double width = 148, photo = 148, height = 240, dropRow = 26;

  @override
  Widget build(BuildContext context) => fill
      ? LayoutBuilder(builder: (context, c) => _card(context, c.maxWidth))
      : _card(context, width);

  Widget _card(BuildContext context, double width) {
    final photo = photoSize ?? width, height = RailCard.height - RailCard.photo + photo + (item.drop ? dropRow : 0);
    final it = item;
    return Pressable(
      onTap: onTap ?? () => openGeneralPdp(context, title: it.name, subtitle: '${it.condition} · ${it.seller}', price: it.price, was: it.was ?? '', photo: it.photo),
      child: SizedBox(
        width: width,
        height: height,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: photo,
              height: photo,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ColoredBox(color: VC.bg2, child: Image.asset(it.photo, fit: BoxFit.cover)),
                    if (it.sold) ColoredBox(color: VC.white.withAlpha(0x80)), // Sold scrim: page colour @50 %
                    if (VTheme.dark) const PhotoEdge(radius: 16),
                    if (it.trending || it.sold)
                      Positioned(left: 0, top: 0, child: _CornerTab(sold: it.sold)),
                    if (it.likes != null)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: _LikesPill(likes: it.likes!, wishlisted: it.wishlisted, onChanged: onWishlist),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              it.name,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: VFont.pjs(14, FontWeight.w600, it.sold ? VC.text2 : VC.ink, height: 18 / 14),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Flexible(
                  child: Text(
                    it.seller,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: VFont.pjs(13, FontWeight.w500, VC.ink),
                  ),
                ),
                if (it.verified) ...[const SizedBox(width: 6), const VerifiedTag()],
              ],
            ),
            const SizedBox(height: 4),
            Text(it.condition, maxLines: 1, softWrap: false, style: VFont.pjs(12, FontWeight.w500, VC.text2)),
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(it.price, style: VFont.pjs(15, FontWeight.w800, VC.ink, height: 20 / 15)),
                if (it.was != null) ...[
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      it.was!,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.clip,
                      style: VFont.pjs(12, FontWeight.w500, HC.textTertiary).copyWith(
                        decoration: TextDecoration.lineThrough,
                        decorationColor: HC.textTertiary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            if (it.drop) ...[const SizedBox(height: 6), const DropTag()],
          ],
        ),
      ),
    );
  }
}

/// "Drop of the day" tag (04b · Drop tag): 20 px pill, padding 8 / 3, Bold 11. Light: brand/yellow/100
/// with ink; dark: deep/purple/800 with brand/yellow/500, so it stands off the canvas (the violet 950
/// tint used for large surfaces disappears at this size).
class DropTag extends StatelessWidget {
  const DropTag({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 20,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: HC.dropBg, borderRadius: BorderRadius.circular(999)),
      child: Text('Drop of the day', style: VFont.pjs(11, FontWeight.w700, HC.dropFg)),
    );
  }
}

/// Seller badge (2056:3656): solid Vingo blue pill, 13 px white seal + "Verified" Bold 11 white,
/// padding 3 / 8 / 3 / 6, gap 4.
class VerifiedTag extends StatelessWidget {
  const VerifiedTag({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 3, 8, 3),
      decoration: BoxDecoration(color: HC.blue500, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          VSvg(HA.verifiedWhite, size: 13, color: VTheme.dark ? VC.white : null), // dark: text/inverse
          const SizedBox(width: 4),
          Text('Verified', style: VFont.pjs(11, FontWeight.w700, VC.white)),
        ],
      ),
    );
  }
}

/// Trending badge (2056:3646): white tab tucked into the photo corner (r16 top-left, r12
/// bottom-right), padding 10 / 5, Bold 11 #00681C — "Sold" in ink on sold cards.
class _CornerTab extends StatelessWidget {
  const _CornerTab({required this.sold});
  final bool sold;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: VC.white,
        borderRadius: BorderRadius.only(topLeft: Radius.circular(16), bottomRight: Radius.circular(12)),
      ),
      child: Text(sold ? 'Sold' : 'Trending', style: VFont.pjs(11, FontWeight.w700, sold ? VC.ink : HC.textTrust)),
    );
  }
}

/// Wishlist pill (2056:3648): white, padding 8 / 4, gap 4, count SemiBold 12 + 16 px heart.
class _LikesPill extends StatefulWidget {
  const _LikesPill({required this.likes, required this.wishlisted, this.onChanged});
  final int likes;
  final bool wishlisted;
  final ValueChanged<bool>? onChanged;

  @override
  State<_LikesPill> createState() => _LikesPillState();
}

class _LikesPillState extends State<_LikesPill> {
  late bool _on = widget.wishlisted;

  int get _count => widget.likes + (_on == widget.wishlisted ? 0 : (_on ? 1 : -1));

  void _toggle() {
    setState(() => _on = !_on);
    widget.onChanged?.call(_on);
  }

  @override
  Widget build(BuildContext context) {
    return Pressable(
      scale: 0.88,
      onTap: _toggle,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(color: VC.white, borderRadius: BorderRadius.circular(999)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // The count rolls: the old number slides up and out as the new one rises in.
            AnimatedSwitcher(
              duration: VMotion.fast,
              switchInCurve: VMotion.out,
              transitionBuilder: (c, a) => ClipRect(
                child: FadeTransition(
                  opacity: a,
                  child: SlideTransition(
                    position: Tween(begin: Offset(0, c.key == ValueKey(_count) ? 0.6 : -0.6), end: Offset.zero).animate(a),
                    child: c,
                  ),
                ),
              ),
              child: Text('$_count', key: ValueKey(_count), style: VFont.pjs(12, FontWeight.w600, VC.ink)),
            ),
            const SizedBox(width: 4),
            Cue(
              kind: CueKind.pop,
              active: _on,
              child: AnimatedSwitcher(
                duration: VMotion.fast,
                switchInCurve: VMotion.out,
                transitionBuilder: (c, a) => FadeTransition(
                  opacity: a,
                  child: ScaleTransition(scale: Tween(begin: 0.6, end: 1.0).animate(a), child: c),
                ),
                child: VSvg(_on ? HA.heartFilled : HA.heart, key: ValueKey(_on), size: 16, color: _on ? HC.heartOnTint : HC.icon),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Home/Section · Because you viewed (2056:3729): title Bold 20 / 26 #1A1A1A (wraps to two lines)
/// with "View more" Bold 13 #5E5E5E + 14 px arrow (4 px down, 4 px gap) on the right, then 16 px
/// below a horizontal rail of [RailCard]s — 16 px inset, 12 px gap, iOS bounce.
class RailSection extends StatelessWidget {
  const RailSection({super.key, required this.title, required this.items, this.linkLabel = 'View more', this.onMore});

  final String title, linkLabel;
  final List<RailItem> items;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: HL.railX),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(title, style: VFont.pjs(20, FontWeight.w700, VC.ink, height: 26 / 20))),
              Pressable(
                onTap: onMore ?? () {},
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(linkLabel, style: VFont.pjs(13, FontWeight.w700, VC.text2)),
                      const SizedBox(width: 4),
                      VSvg(HA.arrow14, size: 14, color: VC.text2),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          clipBehavior: Clip.none,
          padding: const EdgeInsets.symmetric(horizontal: HL.railX),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(width: 12),
                RailCard(key: ValueKey('${items[i].name}#$i'), item: items[i]),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
