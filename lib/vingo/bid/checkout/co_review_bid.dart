import 'package:flutter/widgets.dart';

import '../../theme.dart';
import '../../widgets/gloss.dart';
import '../../widgets/primitives.dart';
import '../bid_models.dart';
import '../dark_paint.dart';
import 'checkout_data.dart';
import 'checkout_flow.dart';
import 'co_widgets.dart';

/// 12 Review your bid (1553:33243): product, amount (+ Edit), delivery, price breakdown and the
/// shared "Slide to place bid" control.
class ReviewBidPage extends StatefulWidget {
  const ReviewBidPage({super.key, required this.session});
  final CheckoutSession session;

  @override
  State<ReviewBidPage> createState() => _ReviewBidPageState();
}

class _ReviewBidPageState extends State<ReviewBidPage> {
  // Horizontal drag distance on the slider, used to fade the trailing ››› hint.
  double _dragDx = 0;
  bool _placing = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.session;
    final p = s.product;
    final a = s.address ?? coDemoAddress;
    final amount = inr(s.amount);
    final heading = VFont.pjs(20, FontWeight.w600, VC.ink, height: 1.2, ls: -0.4);
    final small = VFont.manrope(13, FontWeight.w500, VC.text2);
    final smallStrong = VFont.manrope(13, FontWeight.w700, VC.ink);
    return PopScope(
      canPop: !_placing,
      child: ColoredBox(
        color: VC.white,
        child: Stack(
          children: [
            Positioned.fill(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 140),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CoAppBar(title: CoCopy.reviewTitle, onBack: _placing ? () {} : null),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 38, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CoThumb(p.image, size: 64, radius: 16),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(p.title, style: VFont.manrope(14, FontWeight.w700, VC.ink)),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${p.eventLabel} · ${p.endsIn}',
                                      style: VFont.manrope(12, FontWeight.w500, VC.text2),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(CoCopy.yourBid, style: VFont.manrope(12, FontWeight.w700, VC.text2)),
                                    Text(amount, style: VFont.pjs(34, FontWeight.w700, VC.ink, height: 1.2, ls: -0.68)),
                                  ],
                                ),
                              ),
                              Pressable(
                                onTap: _placing ? null : () => s.editAmount(context),
                                child: Text(
                                  CoCopy.edit,
                                  style: VFont.manrope(12, FontWeight.w700, VC.ink).copyWith(
                                    decoration: TextDecoration.underline,
                                    decorationColor: VC.ink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          const CoDivider(),
                          const SizedBox(height: 18),
                          Text(CoCopy.delivery, style: heading),
                          const SizedBox(height: 18),
                          CoInfoRow(
                            icon: const Co3D(CoAsset.pin3d),
                            title: '${CoCopy.deliverTo} · ${a.label}',
                            subtitle: a.full,
                            chevron: true,
                            onTap: _placing ? null : () => Navigator.of(context).maybePop(),
                          ),
                          const SizedBox(height: 18),
                          const CoInfoRow(
                            icon: Co3D(CoAsset.truck3d),
                            title: CoCopy.pickupTitle,
                            subtitle: CoCopy.pickupLine,
                          ),
                          const SizedBox(height: 18),
                          const CoDivider(),
                          const SizedBox(height: 18),
                          Text(CoCopy.priceBreakdown, style: heading),
                          const SizedBox(height: 18),
                          _Line(left: Text(CoCopy.yourBid, style: small), right: Text(amount, style: smallStrong)),
                          const SizedBox(height: 18),
                          _Line(
                            left: Text(CoCopy.delivery, style: small),
                            right: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  inr(coDeliveryFee),
                                  style: VFont.manrope(13, FontWeight.w500, CoC.text3).copyWith(
                                    decoration: TextDecoration.lineThrough,
                                    decorationColor: CoC.text3,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(CoCopy.free, style: smallStrong),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          _Line(
                            left: Text(CoCopy.total, style: VFont.manrope(14, FontWeight.w700, VC.ink)),
                            right: Text(amount, style: heading),
                          ),
                          const SizedBox(height: 18),
                          const CoInfoRow(
                            icon: Co3D(CoAsset.shield3d),
                            title: CoCopy.acceptTitle,
                            subtitle: CoCopy.acceptLine,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: CoBottomBar(
                above: 10,
                child: Listener(
                  onPointerDown: (_) => _dragDx = 0,
                  onPointerMove: (e) => setState(() => _dragDx = (_dragDx + e.delta.dx).clamp(0, 400)),
                  onPointerUp: (_) => setState(() => _dragDx = 0),
                  onPointerCancel: (_) => setState(() => _dragDx = 0),
                  child: Stack(
                    children: [
                      SlideToConfirm(
                        label: CoCopy.slide,
                        doneLabel: CoCopy.placing,
                        glossy: false,
                        labelInset: 16,
                        onConfirmed: () async {
                          setState(() => _placing = true);
                          await s.placeBid(context);
                        },
                      ),
                      // Figma's trailing ››› hint (25 / 50 / 85 % ink), 20 from the right edge.
                      Positioned(
                        right: 20,
                        top: 0,
                        bottom: 0,
                        child: IgnorePointer(
                          child: Center(child: AnimatedOpacity(
                            duration: _dragDx == 0 && !_placing ? VMotion.base : const Duration(milliseconds: 60),
                            opacity: _placing ? 0 : (1 - _dragDx / 50).clamp(0.0, 1.0),
                            child: const _Chevrons(),
                          )),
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
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.left, required this.right});
  final Widget left, right;
  @override
  Widget build(BuildContext context) =>
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.center, children: [left, right]);
}

/// Three overlapping chevrons (−6 px), opacity 0.25 / 0.5 / 0.85, gently pulsing left → right.
class _Chevrons extends StatefulWidget {
  const _Chevrons();
  @override
  State<_Chevrons> createState() => _ChevronsState();
}

class _ChevronsState extends State<_Chevrons> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))
    ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const base = [0.25, 0.5, 0.85];
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        return SizedBox(
          width: 36,
          height: 16,
          child: Stack(
            children: [
              for (var i = 0; i < 3; i++)
                Positioned(
                  left: 10.0 * i,
                  child: Opacity(
                    opacity: (base[i] + 0.15 * _wave(_c.value, i)).clamp(0.0, 1.0),
                    child: VSvg(CoAsset.chevron, size: 16, color: darkTint(VC.onLightColour)),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  // A soft highlight travelling across the three chevrons.
  double _wave(double t, int i) {
    final d = ((t * 4) - i).abs();
    return d < 1 ? 1 - d : 0;
  }
}
