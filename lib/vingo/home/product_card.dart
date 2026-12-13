import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../widgets/cue.dart';
import '../widgets/primitives.dart';
import 'home_data.dart';
import 'home_style.dart';

/// Home/Product card (Figma 930:983): 177 wide on a 402 screen, photo 196 tall r20 with the
/// glass wishlist (top-right) and the solid condition chip (bottom-left), then title → price +
/// struck-through new price → "Save ₹X" · rating · distance.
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
      onTap: widget.onTap ?? () {},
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
                  Positioned(top: 10, right: 10, child: _Wishlist(on: _wished, onTap: () => setState(() => _wished = !_wished))),
                  Positioned(left: 10, bottom: 10, child: _SolidChip(p.condition)),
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
          Row(
            children: [
              Text(p.save, style: VFont.pjs(12, FontWeight.w700, VC.sale)),
              const SizedBox(width: 6),
              Text('·', style: VFont.pjs(12, FontWeight.w500, HC.grey250)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  p.meta,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: VFont.pjs(12, FontWeight.w500, HC.grey550),
                ),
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
                child: VSvg(on ? HA.heartFilled : HA.heart, key: ValueKey(on), size: 18),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Condition chip on product photos: 22 tall, solid grade colour, white 6 px dot + Bold 11 label.
class _SolidChip extends StatelessWidget {
  const _SolidChip(this.condition);
  final Condition condition;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 22,
      padding: const EdgeInsets.only(left: 8, right: 9),
      decoration: BoxDecoration(color: condition.color, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(color: VC.white, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(condition.label, style: VFont.pjs(11, FontWeight.w700, VC.white)),
        ],
      ),
    );
  }
}

/// Home/Condition chip (981:1959) for recent cards: tinted background, coloured dot + Bold 10.
class TintChip extends StatelessWidget {
  const TintChip(this.condition, {super.key});
  final Condition condition;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 3, 7, 3),
      decoration: BoxDecoration(color: condition.tint, borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: condition.color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(condition.label, style: VFont.pjs(10, FontWeight.w700, condition.color)),
        ],
      ),
    );
  }
}
