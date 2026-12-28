import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../widgets/cue.dart';
import '../widgets/edge.dart';
import '../pdp/general_pdp.dart';
import '../widgets/primitives.dart';
import 'home_data.dart';
import 'home_style.dart';

/// Home/Product card (Figma 930:983): 177 wide on a 402 screen, photo 196 tall r20 with the
/// glass wishlist (top-right) and the glass condition chip (bottom-left), then title → price +
/// struck-through new price → "Save ₹X" + "% off" pill, 4 px apart, all left-aligned.
///
/// Since the 19 Dec handoff the feed uses the app's rail card ([RailCard], "Because you viewed …");
/// this grid card stays as the alternative layout (Picked for you, 930:984).
class ProductCard extends StatefulWidget {
  const ProductCard({super.key, required this.product, this.onTap});
  final Product product;
  final VoidCallback? onTap;

  static const double photoHeight = 196;

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool _wished = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    return Pressable(
      onTap: widget.onTap ?? () => openGeneralPdp(context, title: widget.product.title, subtitle: widget.product.condition.label, price: widget.product.price, was: widget.product.was, photo: widget.product.photo),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: ProductCard.photoHeight,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(p.photo, fit: BoxFit.cover),
                  if (VTheme.dark) const PhotoEdge(radius: 20),
                  Positioned(top: 10, right: 10, child: _Wishlist(on: _wished, onTap: () => setState(() => _wished = !_wished))),
                  Positioned(left: 10, bottom: 10, child: GlassChip(p.condition)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            p.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: VFont.pjs(14, FontWeight.w600, HC.grey875, height: 18 / 14),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(p.price, style: VFont.pjs(17, FontWeight.w800, HC.grey875)),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  p.was,
                  maxLines: 1,
                  overflow: TextOverflow.clip,
                  style: VFont.pjs(12, FontWeight.w500, HC.grey450).copyWith(
                    decoration: TextDecoration.lineThrough,
                    decorationColor: HC.grey450,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          // Savings row (Dec 18): "Save ₹X" + "% off" pill — rating and distance were dropped.
          Row(
            children: [
              Flexible(
                child: Text(
                  p.save,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: VFont.pjs(12, FontWeight.w700, VC.sale),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: HC.offPillBg, borderRadius: BorderRadius.circular(999)),
                child: Text(p.offLabel, style: VFont.pjs(10, FontWeight.w700, VC.sale)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 32 px glass circle (white @88 % + background blur), 18 px heart. Turning it on fills the heart
/// (#FF4C36) with a pop cue.
class _Wishlist extends StatelessWidget {
  const _Wishlist({required this.on, required this.onTap});
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      scale: 0.88,
      onTap: onTap,
      child: ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
          child: Container(
            width: 32,
            height: 32,
            color: HC.wishlistBg,
            alignment: Alignment.center,
            child: Cue(
              kind: CueKind.pop,
              active: on,
              child: AnimatedSwitcher(
                duration: VMotion.fast,
                switchInCurve: VMotion.out,
                transitionBuilder: (c, a) => FadeTransition(
                  opacity: a,
                  child: ScaleTransition(scale: Tween(begin: 0.6, end: 1.0).animate(a), child: c),
                ),
                child: VSvg(on ? HA.heartFilled : HA.heart, key: ValueKey(on), size: 18, color: on ? HC.heartOnTint : HC.icon),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Glass condition chip (Dec 18): ink @32 % over a 4 px background blur, 1 px white @28 % rim,
/// condition-coloured 6 px dot, white Bold label. Product cards: 22 tall, label 11, padding 8 / 9,
/// fully round. Recent cards (Home/Condition chip 981:1959): label 10, padding 6 / 3 / 7, r12.
class GlassChip extends StatelessWidget {
  const GlassChip(this.condition, {super.key, this.small = false});
  final Condition condition;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(small ? 12 : 999);
    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4), // Home/Glass blur (radius 8 → σ 4)
        child: Container(
          height: small ? null : 22,
          padding: small ? const EdgeInsets.fromLTRB(6, 3, 7, 3) : const EdgeInsets.only(left: 8, right: 9),
          decoration: BoxDecoration(
            color: HC.glassFill,
            border: Border.all(color: HC.glassRim),
            borderRadius: radius,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(color: condition.dot, shape: BoxShape.circle),
              ),
              const SizedBox(width: 5),
              Text(condition.label, style: VFont.pjs(small ? 10 : 11, FontWeight.w700, VC.onColour)),
            ],
          ),
        ),
      ),
    );
  }
}
