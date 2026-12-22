import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../widgets/primitives.dart';
import 'bid_models.dart';
import 'bid_tokens.dart';
import 'dark_paint.dart';

/// The static part of the PDP below the bids (Figma 04 Full scroll, 1553:30592 from "Guaranteed
/// by Vingo" down to "Similar items"). Each child is one row of the 16-gap content column.
List<Widget> pdpInfoSections(BuildContext context, BidProduct product) => [
  const BidDivider(),
  const Column(children: [_Guaranteed(), SizedBox(height: 8), _VerificationRail()]),
  const BidDivider(),
  const _FunctionalVideo(),
  const BidDivider(),
  Text('Product details', style: BidText.heading),
  const _ProductDetails(),
  const BidDivider(),
  Text('Meet the seller', style: BidText.heading),
  const _Seller(),
  const BidDivider(),
  const _DeliveryDetails(),
  const BidDivider(),
  const _ReturnsPayments(),
  const BidDivider(),
  const _ChatWithSeller(),
  const BidDivider(),
  Text('Similar items', style: BidText.heading),
  const _SimilarItems(),
];

/// PDP/Guaranteed by Vingo (2080:2516): 362 card, radius 20, 1px border/default, padding 20, gap 24.
/// The Figma background is a "Color wash" shader (cream #FFF4BF · #FAFBFC · mint #B5F0F0 at 45 %);
/// Flutter has no WebGPU shader runtime, so it is rendered as the same three colours in a static
/// gradient. Path: 4 steps joined by a 1.5 dashed connector; the current step (re-verify) is a
/// 60 success-surface circle with Elevation/2 and an ink label.
class _Guaranteed extends StatelessWidget {
  const _Guaranteed();

  @override
  Widget build(BuildContext context) {
    const steps = [
      (BidAssets.phReceipt, 'Order confirmed'),
      (BidAssets.phTruck, 'Seller ships to Vingo'),
      (BidAssets.phShieldCheck, 'Our team re-verifies it'),
      (BidAssets.phPackage, 'Vingo ships to you'),
    ];
    const current = 2;
    return Container(
      height: 230,
      clipBehavior: Clip.antiAlias,
      decoration: VTheme.dark
          // Dark: night/100 → bg/trust-subtle sweep (the colour-wash shader is off), border/default.
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: DarkInk.night400),
              gradient: cssGradient(138.3, const [DarkInk.night100, Color(0xFF0F2E1C)], const [0.083333, 0.916667]),
            )
          : BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: BidC.cardBorder),
              color: VC.white,
            ),
      child: Stack(
        children: [
          if (!VTheme.dark)
            Positioned.fill(
            child: Opacity(
              opacity: 0.45,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFFFF4BF), Color(0xFFFAFBFC), Color(0xFFB5F0F0)],
                    stops: [0, 0.5, 1],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 88),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Guaranteed by Vingo',
                        style: VFont.pjs(20, FontWeight.w600, BidC.cardInk, height: 1.1, ls: -0.4),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Every item is verified by our team before it reaches you.',
                        style: VFont.geist(13, FontWeight.w400, BidC.cardMuted, height: 1.4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 100,
                  child: Stack(
                    children: [
                      Positioned(
                        left: 35.13,
                        right: 35.13,
                        top: 29.25,
                        height: 1.5,
                        child: VSvg(BidAssets.qcConnector, width: 222.75, height: 1.5, color: darkTint(DarkInk.night400)),
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (final (i, s) in steps.indexed) ...[
                            if (i > 0) const SizedBox(width: 4),
                            Expanded(
                              child: _QcStep(icon: s.$1, label: s.$2, current: i == current),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QcStep extends StatelessWidget {
  const _QcStep({required this.icon, required this.label, required this.current});
  final String icon, label;
  final bool current;

  static const _shadow = [
    BoxShadow(color: Color(0x14171B24), offset: Offset(0, 8), blurRadius: 20),
    BoxShadow(color: Color(0x0A171B24), offset: Offset(0, 2), blurRadius: 4),
  ];

  @override
  Widget build(BuildContext context) {
    final d = current ? 60.0 : 52.0;
    return Column(
      mainAxisAlignment: current ? MainAxisAlignment.start : MainAxisAlignment.end,
      children: [
        Container(
          width: d,
          height: d,
          alignment: Alignment.center,
          decoration: VTheme.dark
              ? (current
                    ? DarkHue.green.discBox(shadows: _shadow)
                    : BoxDecoration(
                        shape: BoxShape.circle,
                        color: DarkInk.night200,
                        border: Border.all(color: DarkInk.night400),
                      ))
              : BoxDecoration(
                  shape: BoxShape.circle,
                  color: current ? BidC.successSurface : VC.white,
                  border: Border.all(color: BidC.cardBorder, width: current ? 2 : 1),
                  boxShadow: current ? _shadow : null,
                ),
          child: VSvg(icon, size: current ? 24 : 20, color: darkTint(current ? DarkInk.accentGreen : DarkInk.night900)),
        ),
        SizedBox(height: current ? 12 : 16),
        Text(
          label,
          textAlign: TextAlign.center,
          style: VFont.geist(12, FontWeight.w500, current ? BidC.cardInk : BidC.cardMuted, height: 1.2),
        ),
      ],
    );
  }
}

/// PDP/Verification rail (2080:2541): 64 high, #ECE4FB, radius 10, padding 8 (right 4), gap 8.
class _VerificationRail extends StatelessWidget {
  const _VerificationRail();

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: () {},
      child: Container(
        height: 64,
        padding: const EdgeInsets.fromLTRB(8, 8, 4, 8),
        decoration: VTheme.dark
            ? DarkHue.purple.pillBox(radius: 10, degrees: 149.8)
            : BoxDecoration(color: BidC.verifyBg, borderRadius: BorderRadius.circular(10)),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(BidAssets.verifyThumb, width: 48, height: 48, fit: BoxFit.cover),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'See our Verification Process',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VFont.geist(14, FontWeight.w500, BidC.verifyTitle, height: 1.3),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Every Collectible, Authenticated',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VFont.geist(13, FontWeight.w400, VTheme.pick(BidC.cardMuted, DarkHue.purple.soft), height: 1.3),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            VSvg(BidAssets.phCaretRight, size: 20, color: darkTint(DarkInk.night700)),
          ],
        ),
      ),
    );
  }
}

/// PDP/Functional video (2153:3408): heading → 12 → 362 × 272 poster, radius 12, cover; centred
/// 56 play and top-right 36 fullscreen buttons (black 40 % + 6 blur, white icons). No video
/// player is bundled, so the poster is static.
class _FunctionalVideo extends StatelessWidget {
  const _FunctionalVideo();

  static Widget _control(double d, String icon, double s) => ClipRRect(
    borderRadius: BorderRadius.circular(d / 2),
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
      child: Container(
        width: d,
        height: d,
        color: BidC.videoControl,
        alignment: Alignment.center,
        child: VSvg(icon, size: s),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Functional video', style: BidText.heading),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: 272,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                LayoutBuilder(
                  // Figma crop: 116.28 % × 213.62 % of the frame, offset −8.14 % / −50.4 %.
                  builder: (context, c) => Stack(
                    children: [
                      Positioned(
                        left: -0.0814 * c.maxWidth,
                        top: -0.504 * c.maxHeight,
                        width: 1.1628 * c.maxWidth,
                        height: 2.1362 * c.maxHeight,
                        child: Image.asset(BidAssets.functionalVideo, fit: BoxFit.fill),
                      ),
                    ],
                  ),
                ),
                Center(child: _control(56, BidAssets.phPlay, 24)),
                Positioned(top: 12, right: 12, child: _control(36, BidAssets.phCornersOut, 18)),
              ],
            ),
          ),
        ),
      ],
    );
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
                      border: i < _facts[_tab].length - 1 ? Border(bottom: BorderSide(color: BidC.border)) : null,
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

/// Meet the seller card (2023:41142): white, radius 16, Elevation/1, padding 16, gap 12; 100 avatar
/// (blue/surface, initials PJS 24 blue/on-surface); name PJS 24 → rating (star 20 + Geist 16) →
/// CalendarBlank 20 + "On Vingo, since Jun 2026" (Geist 14 text/secondary).
class _Seller extends StatelessWidget {
  const _Seller();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: VTheme.pick(VC.white, DarkInk.night100),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Color(0x0F171B24), offset: Offset(0, 2), blurRadius: 4),
          BoxShadow(color: Color(0x0A171B24), offset: Offset(0, 1), blurRadius: 1),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 100,
            height: 100,
            alignment: Alignment.center,
            decoration: VTheme.dark
                ? BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: DarkHue.blue.edge),
                    gradient: cssGradient(135, [
                      DarkHue.blue.start,
                      DarkHue.blue.deep950,
                      DarkHue.blue.deep900,
                      DarkHue.blue.deep900,
                    ], const [0, .3, .65, 1]),
                  )
                : BoxDecoration(color: VC.blue100, shape: BoxShape.circle),
            child: Text('AM', style: VFont.pjs(24, FontWeight.w600, BidC.sellerAvatarText, height: 28 / 24, ls: -0.48)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Aarav Mehta',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: VFont.pjs(24, FontWeight.w400, BidC.cardInk, height: 32 / 24, ls: -0.48),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    VSvg(BidAssets.phStar, size: 20, color: darkTint(DarkInk.accentYellow)),
                    const SizedBox(width: 4),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: '4.8 ', style: VFont.geist(16, FontWeight.w500, BidC.cardInk, height: 1.5)),
                          TextSpan(
                            text: '(34 reviews)',
                            style: VFont.geist(16, FontWeight.w400, BidC.cardInk, height: 1.5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    VSvg(BidAssets.phCalendar, size: 20, color: darkTint(DarkInk.night900)),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'On Vingo, since Jun 2026',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: VFont.geist(14, FontWeight.w400, BidC.cardMuted, height: 18 / 14),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// helpCardQuestions (2023:41221): mint card (#B5F0D9, radius 20, padding 24, gap 16) with a soft
/// white glow, WhatsApp chip, "Questions before you bid?", body, dark "Chat on WhatsApp" button
/// and caption. (Figma sets the body in Geist; the app bundles Manrope for body copy.)
class _ChatWithSeller extends StatelessWidget {
  const _ChatWithSeller();

  static Color get _ink => VTheme.pick(const Color(0xFF171B24), DarkInk.night900);
  static Color get _muted => VTheme.pick(const Color(0xFF5A616F), DarkInk.night700);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: ColoredBox(
        color: VTheme.pick(VC.green100, DarkHue.green.deep950),
        child: Stack(
          children: [
            Positioned(
              left: -130,
              top: 97 - 150,
              width: 300,
              height: 300,
              child: Opacity(
                opacity: 0.8,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: VTheme.pick(
                        const [Color(0x99FFFFFF), Color(0x00FFFFFF)],
                        [DarkHue.green.deep900.withAlpha(0x99), DarkHue.green.deep900.withAlpha(0)],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(color: VTheme.pick(VC.white, DarkInk.night200), shape: BoxShape.circle),
                    alignment: Alignment.center,
                    child: VSvg('assets/vingo/bid/help_whatsapp.svg', size: 24, color: darkTint(DarkInk.night900)),
                  ),
                  const SizedBox(height: 16),
                  Text('Questions before you bid?', style: VFont.pjs(20, FontWeight.w600, _ink, height: 1.1, ls: -0.4)),
                  const SizedBox(height: 16),
                  Text(
                    'Chat with the Vingo team about this item. We reply within minutes.',
                    style: VFont.manrope(15, FontWeight.w400, _muted, height: 1.4),
                  ),
                  const SizedBox(height: 16),
                  Pressable(
                    onTap: () {},
                    scale: 0.98,
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(color: _ink, borderRadius: BorderRadius.circular(999)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          VSvg('assets/vingo/bid/help_whatsapp_white.svg', size: 20, color: darkTint(DarkInk.night50)),
                          const SizedBox(width: 8),
                          Text(
                            'Chat on WhatsApp',
                            style: VFont.manrope(16, FontWeight.w600, VTheme.pick(const Color(0xFFFAFBFC), DarkInk.night50)),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Opens WhatsApp with this listing attached.', style: VFont.manrope(11, FontWeight.w500, _muted)),
                ],
              ),
            ),
          ],
        ),
      ),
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

/// Condition chip under the photo (2023:41109): pill, 1px functional/info-200, padding 12 × 6,
/// 16 icon + 4 gap + "Like new" (Plus Jakarta Sans Medium 12/16, brand/blue/accent).
class ConditionChip extends StatelessWidget {
  const ConditionChip({super.key, this.label = 'Like new'});
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    // Dark: blue pill recipe (2711:5444) with soft/blue label and accent/blue icon.
    decoration: VTheme.dark
        ? DarkHue.blue.pillBox(degrees: 134.24)
        : BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: BidC.infoBorder),
          ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        VSvg(BidAssets.condition, size: 16, color: darkTint(const Color(0xFF9DC1FF))),
        const SizedBox(width: 4),
        Text(label, style: VFont.pjs(12, FontWeight.w500, VTheme.pick(BidC.blueAccent, DarkHue.blue.soft), height: 16 / 12)),
      ],
    ),
  );
}

/// Delivery Details (2023:41088): heading, then two 36-high rows 8 apart — the address on a
/// lavender wash (radius 8, CaretDown rotated to point right) and "₹249 Free Delivery by Vingo"
/// on a mint → off-white gradient (left corners rounded).
class _DeliveryDetails extends StatelessWidget {
  const _DeliveryDetails();

  static TextStyle get _body => VFont.geist(14, FontWeight.w400, BidC.cardInk, height: 18 / 14);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Delivery Details', style: VFont.pjs(20, FontWeight.w600, BidC.cardInk, height: 28 / 20)),
        const SizedBox(height: 16),
        Pressable(
          onTap: () {},
          scale: 0.98,
          child: Container(
            height: 36,
            padding: const EdgeInsets.all(8),
            decoration: VTheme.dark
                ? DarkHue.purple.pillBox(radius: 8, degrees: 161.08)
                : BoxDecoration(color: BidC.addressBg, borderRadius: BorderRadius.circular(8)),
            child: Row(
              children: [
                VSvg(BidAssets.mapPin, size: 20, color: darkTint(DarkInk.night900)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Knarayanpura, 7th Street, 560077',
                    style: VTheme.dark ? _body.copyWith(color: DarkHue.purple.soft) : _body,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                RotatedBox(quarterTurns: 3, child: VSvg(BidAssets.caretDown, size: 16, color: darkTint(DarkInk.night900))),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 36,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.horizontal(left: Radius.circular(8)),
            gradient: LinearGradient(colors: [BidC.deliveryFrom, BidC.deliveryTo]),
          ),
          child: Row(
            children: [
              VSvg(BidAssets.motorcycle, size: 20, color: darkTint(DarkInk.night900)),
              const SizedBox(width: 8),
              Text.rich(
                TextSpan(
                  style: _body,
                  children: [
                    TextSpan(
                      text: '₹249',
                      style: TextStyle(decoration: TextDecoration.lineThrough, decorationColor: BidC.cardInk),
                    ),
                    const TextSpan(text: ' Free Delivery by Vingo'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Returns & Payments (2023:40860): Onest SemiBold 16 heading, 16 gap, then a white card
/// (1px border/default, radius 20, padding 16, gap 16) with three rows divided by 1px rules.
class _ReturnsPayments extends StatelessWidget {
  const _ReturnsPayments();

  static TextStyle get _title => VFont.geist(15, FontWeight.w500, BidC.cardInk, height: 1.4);
  static TextStyle get _desc => VFont.geist(13, FontWeight.w400, BidC.cardMuted, height: 1.4);

  static Widget _row({required String icon, required String title, required Widget body, Widget? trailing}) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      VSvg(icon, size: 24, color: darkTint(DarkInk.night900)),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [Text(title, style: _title), const SizedBox(height: 4), body],
        ),
      ),
      if (trailing != null) ...[const SizedBox(width: 12), trailing],
    ],
  );

  /// Dark-mode logo variant (dark ink → text/primary), same file otherwise.
  static String _dk(String asset) => VTheme.dark ? asset.replaceFirst('.svg', '_dark.svg') : asset;

  static Widget get _rule =>
      SizedBox(height: 1, width: double.infinity, child: ColoredBox(color: VTheme.pick(BidC.cardBorder, DarkInk.night400)));

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Returns & Payments', style: VFont.onest(16, FontWeight.w600, BidC.cardInk, height: 1.3)),
      const SizedBox(height: 16),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: VTheme.pick(VC.white, DarkInk.night100),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: VTheme.pick(BidC.cardBorder, DarkInk.night400)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Pressable(
              onTap: () {}, // → return policies
              scale: 0.98,
              child: _row(
                icon: BidAssets.handCoins,
                title: 'Your money is protected',
                body: Text('If the item isn’t as described, return it within 3 days for a full refund.', style: _desc),
                trailing: VSvg(BidAssets.caretRight16, size: 16, color: darkTint(DarkInk.night900)),
              ),
            ),
            const SizedBox(height: 16),
            _rule,
            const SizedBox(height: 16),
            _row(
              icon: BidAssets.wallet,
              title: 'Pay securely',
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('Payments powered by', style: _desc.copyWith(color: BidC.cardInk)),
                      const SizedBox(width: 8),
                      VSvg(_dk(BidAssets.razorpay), width: 74.11, height: 16),
                    ],
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: 20,
                    child: Row(
                      children: [
                        VSvg(_dk(BidAssets.payCred), size: 14.11),
                        const SizedBox(width: 9.33),
                        VSvg(_dk(BidAssets.payGpay), width: 27.19, height: 10.83),
                        const SizedBox(width: 9.33),
                        VSvg(_dk(BidAssets.payVisa), size: 18.33),
                        SizedBox(width: 9.33),
                        const VSvg(BidAssets.payMastercard, width: 17.15, height: 13.33),
                        const SizedBox(width: 9.33),
                        const VSvg(BidAssets.payPhonepe, size: 14.83),
                        const SizedBox(width: 9.33),
                        VSvg(_dk(BidAssets.payPaytm), size: 20),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _rule,
            const SizedBox(height: 16),
            _row(
              icon: BidAssets.shieldCheck24,
              title: 'You pay only if the seller accepts',
              body: Text('Nothing is charged until your bid is accepted.', style: _desc),
            ),
          ],
        ),
      ),
    ],
  );
}
