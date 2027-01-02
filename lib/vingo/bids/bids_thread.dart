import 'package:flutter/widgets.dart';

import '../widgets/primitives.dart';
import 'bids_kit.dart';

// Bids (mock) — the messages of a chat. Every part of the thread is one message; the card is a
// message too (it comes after the last bubble and scrolls with the thread).

int _ids = 0;

sealed class Msg {
  Msg() : id = ++_ids;
  final int id;
}

/// Seller bubble: optional price title ("₹38,500") over the text.
class SellerSays extends Msg {
  SellerSays(this.text, {this.price});
  final String text;
  final int? price;
}

class SellerPhoto extends Msg {
  SellerPhoto(this.image, this.caption);
  final String image, caption;
}

/// The seller's listing photos at the top of a first chat (Farhan: 212 + two 144s; Meera: one 362).
class ListingPhotos extends Msg {
  ListingPhotos(this.images);
  final List<String> images;
}

class MyPrice extends Msg {
  MyPrice(this.price, {this.sub, this.pending = false});
  final int price;
  final String? sub;
  final bool pending;
}

class MyText extends Msg {
  MyText(this.text);
  final String text;
}

/// Seller photo + bars + "Farhan is typing".
class Thinking extends Msg {
  Thinking(this.text);
  final String text;
}

/// Centred small label ("Sent", "Tuesday", "While you were away").
class Label extends Msg {
  Label(this.text);
  final String text;
}

class Similar extends Msg {
  Similar(this.bid);
  final int bid;
}

class AddressChoices extends Msg {}

class Rating extends Msg {}

/// The card message. [CardMsg.kind] picks the layout; the live values live in the chat state.
enum CardKind { bid, take, pay, delivery, door, delivered, quality }

class CardMsg extends Msg {
  CardMsg(this.kind);
  final CardKind kind;
}

// ── Bubbles ──────────────────────────────────────────────────────────────────────────────────

const _sellerRadius = BorderRadius.only(topLeft: Radius.circular(22), topRight: Radius.circular(22), bottomRight: Radius.circular(22), bottomLeft: Radius.circular(8));
const _myRadius = BorderRadius.only(topLeft: Radius.circular(22), topRight: Radius.circular(22), bottomRight: Radius.circular(8), bottomLeft: Radius.circular(22));
const _softShadow = [
  BoxShadow(color: Color(0x0F0B2A4A), blurRadius: 14, offset: Offset(0, 4)),
  BoxShadow(color: Color(0x290B2A4A), blurRadius: 1),
];

class SellerBubble extends StatelessWidget {
  const SellerBubble({super.key, this.text, this.price, this.child, this.padding = const EdgeInsets.fromLTRB(16, 11, 16, 12)});
  final String? text;
  final int? price;
  final Widget? child;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: Container(
      constraints: const BoxConstraints(maxWidth: 282),
      padding: padding,
      decoration: const BoxDecoration(color: BC.white, borderRadius: _sellerRadius, boxShadow: _softShadow),
      child: child ??
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (price != null) ...[Text(rupees(price!), style: bPjs(20)), const SizedBox(height: 2)],
              Text(text!, style: bMan(14)),
            ],
          ),
    ),
  );
}

class MyBubble extends StatelessWidget {
  const MyBubble({super.key, this.price, this.sub, this.text, this.pending = false});
  final int? price;
  final String? sub, text;
  final bool pending;
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerRight,
    child: Opacity(
      opacity: pending ? 0.5 : 1,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 282),
        decoration: const BoxDecoration(
          borderRadius: _myRadius,
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [BC.myTop, BC.myBottom]),
          boxShadow: [BoxShadow(color: Color(0x141B8FE8), blurRadius: 10, offset: Offset(0, 4))],
        ),
        child: CustomPaint(
          foregroundPainter: const InnerGlowPainter(_myRadius, glow: 0.6, rim: 0.5),
          child: Padding(
            padding: text != null ? const EdgeInsets.fromLTRB(16, 11, 16, 12) : const EdgeInsets.fromLTRB(16, 9, 16, 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (price != null) Text(rupees(price!), style: bPjs(22)),
                if (text != null) Text(text!, style: bMan(14)),
                if (sub != null) Text(sub!, style: bMan(12, c: BC.text2)),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class ThinkingBubble extends StatelessWidget {
  const ThinkingBubble({super.key, required this.text, required this.seller});
  final String text, seller;
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: Container(
      height: 44,
      padding: const EdgeInsets.fromLTRB(10, 0, 18, 0),
      decoration: BoxDecoration(color: BC.white, borderRadius: BorderRadius.circular(22), boxShadow: _softShadow),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Face(seller, size: 24),
          const SizedBox(width: 10),
          const ThinkingBars(),
          const SizedBox(width: 10),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: Text(text, key: ValueKey(text), style: bMan(14)),
          ),
        ],
      ),
    ),
  );
}

class PhotoBubble extends StatelessWidget {
  const PhotoBubble({super.key, required this.image, required this.caption});
  final String image, caption;
  @override
  Widget build(BuildContext context) => SellerBubble(
    padding: const EdgeInsets.fromLTRB(6, 6, 6, 11),
    child: SizedBox(
      width: 200,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(borderRadius: BorderRadius.circular(18), child: Image.asset(image, width: 200, height: 118, fit: BoxFit.cover)),
          const SizedBox(height: 9),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Text(caption, style: bMan(14))),
        ],
      ),
    ),
  );
}

class CenterLabel extends StatelessWidget {
  const CenterLabel(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Center(child: Text(text, style: bMan(12, c: BC.text2))),
  );
}

class ListingPhotosView extends StatelessWidget {
  const ListingPhotosView({super.key, required this.images});
  final List<String> images;
  @override
  Widget build(BuildContext context) {
    if (images.length == 1) {
      return Container(
        height: 240,
        decoration: BoxDecoration(color: const Color(0xFFE9E6F7), borderRadius: BorderRadius.circular(24)),
        clipBehavior: Clip.antiAlias,
        child: Image.asset(images.first, fit: BoxFit.cover, width: double.infinity),
      );
    }
    return Row(
      children: [
        ClipRRect(borderRadius: BorderRadius.circular(24), child: Image.asset(images[0], width: 212, height: 186, fit: BoxFit.cover)),
        const SizedBox(width: 6),
        Column(
          children: [
            ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.asset(images[1], width: 144, height: 90, fit: BoxFit.cover)),
            const SizedBox(height: 6),
            ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.asset(images[2], width: 144, height: 90, fit: BoxFit.cover)),
          ],
        ),
      ],
    );
  }
}

/// Similar products, labelled against the last bid ("₹500 under your bid"). Bleeds to the edges.
class SimilarRail extends StatelessWidget {
  const SimilarRail({super.key, required this.bid, this.onOpen});
  final int bid;
  final ValueChanged<int>? onOpen;
  static const items = [
    (title: 'PS5, like new', price: 35000, image: 'like_new.jpg', seller: 'meera.jpg'),
    (title: 'PS5 with headset', price: 36500, image: 'headset.jpg', seller: 'dev.jpg'),
    (title: 'Gaming PC', price: 34000, image: 'gaming_pc.jpg', seller: 'farhan.jpg'),
  ];
  @override
  Widget build(BuildContext context) => Transform.translate(
    offset: const Offset(-20, 0),
    child: SizedBox(
      width: 402,
      height: 248,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final it = items[i];
          final d = bid - it.price;
          final label = d == 0 ? 'Same as your bid' : d > 0 ? '${rupees(d)} under your bid' : '${rupees(-d)} over your bid';
          return Pressable(
            onTap: onOpen == null ? null : () => onOpen!(i),
            child: SizedBox(
              width: 170,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      Container(
                        width: 170,
                        height: 170,
                        decoration: BoxDecoration(color: const Color(0xFFE9E6F7), borderRadius: BorderRadius.circular(24)),
                        clipBehavior: Clip.antiAlias,
                        child: Image.asset(bidAsset(it.image), fit: BoxFit.cover),
                      ),
                      Positioned(right: 10, bottom: 10, child: Face(bidAsset(it.seller), size: 28, ring: 2)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(it.title, style: bMan(14)),
                  Text(rupees(it.price), style: bPjs(15, w: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(label, style: bMan(13, w: d >= 0 ? FontWeight.w700 : FontWeight.w500, c: d >= 0 ? BC.saving : BC.text2)),
                ],
              ),
            ),
          );
        },
      ),
    ),
  );
}

/// "Where should it go?" — only when no address is saved.
class AddressChips extends StatelessWidget {
  const AddressChips({super.key, required this.onPick});
  final ValueChanged<String> onPick;
  @override
  Widget build(BuildContext context) {
    Widget chip(String icon, String label, {bool pick = true}) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Pressable(
        onTap: () => onPick(label),
        child: Container(
          height: 40,
          padding: const EdgeInsets.fromLTRB(14, 0, 16, 0),
          decoration: BoxDecoration(color: BC.white, borderRadius: BorderRadius.circular(20), boxShadow: _softShadow),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [VSvg(icon, size: 16), const SizedBox(width: 8), Text(label, style: bMan(14, w: FontWeight.w600))],
          ),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        chip('assets/vingo/nav/house_light.svg', 'Home, HSR Layout'),
        chip('assets/vingo/bid/co_ic_pin.svg', 'Work, Koramangala'),
        chip('assets/vingo/bid/co_ic_plus.svg', 'New address'),
      ],
    );
  }
}

class RatingBubble extends StatefulWidget {
  const RatingBubble({super.key});
  @override
  State<RatingBubble> createState() => _RatingBubbleState();
}

class _RatingBubbleState extends State<RatingBubble> {
  int _stars = 0;
  @override
  Widget build(BuildContext context) => SellerBubble(
    padding: const EdgeInsets.fromLTRB(16, 11, 16, 14),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('How was it with me?', style: bMan(14)),
        const SizedBox(height: 10),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 1; i <= 5; i++)
              Pressable(
                onTap: () => setState(() => _stars = i),
                child: Padding(
                  padding: EdgeInsets.only(right: i < 5 ? 12 : 0),
                  child: VSvg('assets/vingo/bid/ph_star_fill.svg', size: 22, color: i <= _stars ? const Color(0xFFFFB800) : const Color(0xFFCFD4D2)),
                ),
              ),
          ],
        ),
      ],
    ),
  );
}
