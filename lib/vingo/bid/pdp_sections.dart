import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../widgets/primitives.dart';
import 'bid_models.dart';
import 'bid_tokens.dart';

/// The static part of the PDP below the bids (Figma 04 Full scroll, 1553:30592 from "Guaranteed
/// by Vingo" down to "Similar items"). Each child is one row of the 16-gap content column.
List<Widget> pdpInfoSections(BuildContext context, BidProduct product) => [
  const BidDivider(),
  Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Guaranteed by Vingo', style: BidText.heading),
      const SizedBox(height: 4),
      Text('Every item is verified by our team before it reaches you.', style: BidText.bodySmall),
    ],
  ),
  const _TrustStory(),
  _InfoRow(
    icon: BidAssets.i3dEye,
    title: 'See our verification process',
    body: 'Every collectible, authenticated',
    chevron: true,
    onTap: () {},
  ),
  const BidDivider(),
  Text('Product details', style: BidText.heading),
  const _ProductDetails(),
  const BidDivider(),
  Text('Meet the seller', style: BidText.heading),
  const _Seller(),
  const BidDivider(),
  Text('Delivery', style: BidText.heading),
  _InfoRow(
    icon: BidAssets.i3dPin,
    title: 'Gayathri Complex, Sri Balaji Monarca, Gunjur Rd…',
    body: 'Bengaluru 560035',
    chevron: true,
    onTap: () {},
  ),
  Row(
    children: [
      const Icon3d(BidAssets.i3dTruck),
      const SizedBox(width: 14),
      Text(
        '₹249',
        style: VFont.manrope(
          13,
          FontWeight.w500,
          BidC.text3,
        ).copyWith(decoration: TextDecoration.lineThrough, decorationColor: BidC.text3),
      ),
      const SizedBox(width: 14),
      Text('Free delivery by Vingo', style: BidText.bodySmallStrong),
    ],
  ),
  const BidDivider(),
  Text('Returns & payments', style: BidText.heading),
  _InfoRow(
    icon: BidAssets.i3dRet,
    title: 'Return it if you don’t like it',
    body: 'You can also return it if it doesn’t match the description.',
    chevron: true,
    onTap: () {},
  ),
  const _InfoRow(
    icon: BidAssets.i3dCard,
    title: 'Pay securely',
    body: 'Payments powered by Razorpay · UPI, cards, wallets',
  ),
  const _InfoRow(
    icon: BidAssets.i3dCheck,
    title: 'You pay only if the seller accepts',
    body: 'Nothing is charged until your bid is accepted.',
  ),
  const BidDivider(),
  const _ChatWithSeller(),
  const BidDivider(),
  Text('Similar items', style: BidText.heading),
  const _SimilarItems(),
];

/// Four steps: Order confirmed → Vingo picks up from seller → Our team re-verifies it → Vingo ships to you.
class _TrustStory extends StatelessWidget {
  const _TrustStory();

  @override
  Widget build(BuildContext context) {
    const steps = [
      (BidAssets.i3dCheck, 'Order confirmed'),
      (BidAssets.i3dTruck, 'Vingo picks up from seller'),
      (BidAssets.i3dShield, 'Our team re-verifies it'),
      (BidAssets.i3dPin, 'Vingo ships to you'),
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, s) in steps.indexed) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: Column(
              children: [
                Icon3d(s.$1),
                const SizedBox(height: 6),
                Text(s.$2, style: BidText.caption, textAlign: TextAlign.center),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// 32 3D icon · title (13 bold) + body (12) · optional muted chevron.
class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.title, required this.body, this.chevron = false, this.onTap});
  final String icon, title, body;
  final bool chevron;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon3d(icon),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: BidText.bodySmallStrong),
              const SizedBox(height: 2),
              Text(body, style: BidText.caption),
            ],
          ),
        ),
        if (chevron) ...[const SizedBox(width: 14), const VSvg(BidAssets.chevronMuted, size: 16)],
      ],
    );
    return onTap == null ? row : Pressable(onTap: onTap, scale: 0.98, child: row);
  }
}

/// Condition / Details / Specifications tabs (22 gap, 28 × 2 ink indicator gliding under the
/// selected label) and their fact rows.
class _ProductDetails extends StatefulWidget {
  const _ProductDetails();
  @override
  State<_ProductDetails> createState() => _ProductDetailsState();
}

class _ProductDetailsState extends State<_ProductDetails> {
  int _tab = 0;
  final _keys = List.generate(3, (_) => GlobalKey());
  final _rowKey = GlobalKey();
  double _x = 17.5; // indicator left (Figma: centred under "Condition")
  bool _measured = false;

  static const _tabs = ['Condition', 'Details', 'Specifications'];
  static const _facts = [
    [('Box / card condition', 'Mint'), ('Packaging', 'Sealed on card / in box')],
    [('Brand', 'Hot Wheels'), ('Series', 'HW J-Imports · 4/10'), ('Scale', '1:64')],
    [('Model', 'Datsun 240Z'), ('Colour', 'Pink, cherry-blossom livery'), ('Card number', '62/250')],
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure(animate: false));
  }

  void _measure({bool animate = true}) {
    final row = _rowKey.currentContext?.findRenderObject() as RenderBox?;
    final tab = _keys[_tab].currentContext?.findRenderObject() as RenderBox?;
    if (row == null || tab == null || !mounted) return;
    final left = tab.localToGlobal(Offset.zero, ancestor: row).dx;
    setState(() {
      _x = left + tab.size.width / 2 - 14;
      _measured = animate;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          key: _rowKey,
          height: 26,
          child: Stack(
            children: [
              Row(
                children: [
                  for (final (i, t) in _tabs.indexed) ...[
                    if (i > 0) const SizedBox(width: 22),
                    Pressable(
                      key: _keys[i],
                      onTap: () {
                        setState(() => _tab = i);
                        WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
                      },
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 200),
                          style: VFont.manrope(13, FontWeight.w700, i == _tab ? VC.ink : BidC.text3),
                          child: Text(t),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              AnimatedPositioned(
                duration: _measured ? const Duration(milliseconds: 360) : Duration.zero,
                curve: const Cubic(0.22, 1, 0.36, 1),
                left: _x,
                top: 24,
                child: Container(
                  width: 28,
                  height: 2,
                  decoration: BoxDecoration(color: VC.ink, borderRadius: BorderRadius.circular(1)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AnimatedSize(
          duration: const Duration(milliseconds: 320),
          curve: const Cubic(0.22, 1, 0.36, 1),
          alignment: Alignment.topCenter,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            layoutBuilder: (current, previous) =>
                Stack(alignment: Alignment.topCenter, children: [...previous, ?current]),
            child: Column(
              key: ValueKey(_tab),
              children: [
                for (final (i, f) in _facts[_tab].indexed)
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      border: i < _facts[_tab].length - 1 ? const Border(bottom: BorderSide(color: BidC.border)) : null,
                    ),
                    child: Row(
                      children: [
                        Text(f.$1, style: BidText.bodySmall),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(f.$2, style: BidText.bodySmallStrong, textAlign: TextAlign.right, maxLines: 1),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Seller extends StatelessWidget {
  const _Seller();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(color: VC.ink, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: Text('vingo', style: VFont.manrope(12, FontWeight.w700, VC.white)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Vingo Team', style: BidText.bodyMediumStrong),
                  const SizedBox(width: 4),
                  const VSvg(BidAssets.verified, size: 14),
                ],
              ),
              const SizedBox(height: 2),
              Text('★ 5.0 (9 reviews) · On Vingo since Jul 2026', style: BidText.caption, maxLines: 1),
            ],
          ),
        ),
      ],
    );
  }
}

class _ChatWithSeller extends StatelessWidget {
  const _ChatWithSeller();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('The seller is one tap away', style: BidText.card),
        const SizedBox(height: 10),
        Text(
          'Ask about the listing — our AI-powered assistant replies instantly, with answers from the person who owns it.',
          style: BidText.bodySmall,
        ),
        const SizedBox(height: 10),
        Pressable(
          onTap: () {},
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(color: VC.ink, borderRadius: BorderRadius.circular(999)),
            child: Text('Chat on WhatsApp', style: VFont.manrope(12, FontWeight.w700, VC.white)),
          ),
        ),
        const SizedBox(height: 10),
        Text('Opens WhatsApp with this listing attached.', style: VFont.manrope(12, FontWeight.w500, BidC.text3)),
      ],
    );
  }
}

class _SimilarItems extends StatelessWidget {
  const _SimilarItems();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, img) in BidAssets.similar.indexed) ...[
          if (i > 0) const SizedBox(width: 12),
          Pressable(
            onTap: () {},
            child: SizedBox(
              width: 112,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      color: VC.bg2,
                      width: 112,
                      height: 120,
                      child: Image.asset(img, fit: BoxFit.cover),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Hot Wheels & Die-cast combo',
                    style: BidText.captionStrong,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text('₹625', style: BidText.bodySmallStrong),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
