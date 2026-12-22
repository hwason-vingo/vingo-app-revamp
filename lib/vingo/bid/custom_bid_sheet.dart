import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../widgets/primitives.dart';
import 'bid_models.dart';
import 'bid_sheet.dart';
import 'bid_tokens.dart';
import 'dark_paint.dart';

/// Opens "Place a bid" (Figma 07, 1553:32155) and resolves the chosen amount, or null.
Future<int?> showCustomBidSheet(
  BuildContext context, {
  required BidProduct product,
  required int topBid,
  required String leaderName,
  required int minBid,
}) => showVingoSheet<int>(
  context,
  (_) => CustomBidSheet(product: product, topBid: topBid, leaderName: leaderName, minBid: minBid),
);

/// Sheet body: header, product row, the big "Your bid" readout, a draggable ruler (1 pt = ₹1,
/// a tick every ₹10, a long tick every ₹60) with a selection haptic per ₹10, +₹10/+₹50/+₹100
/// chips, "Jump to top bid" and Continue.
class CustomBidSheet extends StatefulWidget {
  const CustomBidSheet({
    super.key,
    required this.product,
    required this.topBid,
    required this.leaderName,
    required this.minBid,
  });
  final BidProduct product;
  final int topBid, minBid;
  final String leaderName;

  @override
  State<CustomBidSheet> createState() => _CustomBidSheetState();
}

class _CustomBidSheetState extends State<CustomBidSheet> with SingleTickerProviderStateMixin {
  static const _step = 10;
  late final AnimationController _pos = AnimationController.unbounded(vsync: this, value: widget.minBid.toDouble())
    ..addListener(_onMove);
  late int _shown = widget.minBid;

  int get _min => widget.minBid;
  int get _max => _min < 900 ? 1000 : ((_min + 200) / 100).ceil() * 100;

  int _snap(double v) => (_min + ((v - _min) / _step).round() * _step).clamp(_min, _max);

  void _onMove() {
    final s = _snap(_pos.value);
    if (s != _shown) {
      HapticFeedback.selectionClick();
      setState(() => _shown = s);
    }
  }

  @override
  void dispose() {
    _pos.dispose();
    super.dispose();
  }

  void _springTo(int target, {double velocity = 0}) {
    _pos.animateWith(
      SpringSimulation(
        const SpringDescription(mass: 1, stiffness: 220, damping: 26),
        _pos.value,
        target.toDouble(),
        velocity,
      ),
    );
  }

  void _dragUpdate(DragUpdateDetails d) {
    _pos.stop();
    var next = _pos.value - d.delta.dx; // drag left → higher bid
    // Rubber-band past the ends.
    if (next < _min) next = _pos.value - d.delta.dx * 0.3;
    if (next > _max) next = _pos.value - d.delta.dx * 0.3;
    _pos.value = next;
  }

  void _dragEnd(DragEndDetails d) {
    final v = -d.velocity.pixelsPerSecond.dx;
    // Project the fling (iOS deceleration ≈ 0.998/ms → ~0.3 s of travel), then settle on a tick.
    final projected = _pos.value + v * 0.3;
    _springTo(_snap(projected), velocity: v);
  }

  void _add(int amount) => _springTo((_shown + amount).clamp(_min, _max));

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final above = _shown - widget.topBid;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHeader(title: 'Place a bid', subtitle: '${p.eventLabel} · ${p.endsIn}'),
        const SizedBox(height: 16),
        Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(p.image, width: 44, height: 44, fit: BoxFit.cover),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.title, style: BidText.bodySmallStrong, maxLines: 1),
                  Text('Top bid ${inr(widget.topBid)} · ${widget.leaderName}', style: BidText.caption, maxLines: 1),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            children: [
              Text('Your bid', style: VFont.manrope(12, FontWeight.w700, VC.text2)),
              _Odometer(value: _shown, style: BidText.display),
              Text('${inr(above)} above the top bid', style: BidText.caption),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragStart: (_) => _pos.stop(),
          onHorizontalDragUpdate: _dragUpdate,
          onHorizontalDragEnd: _dragEnd,
          child: SizedBox(
            height: 44,
            child: AnimatedBuilder(
              animation: _pos,
              builder: (_, _) => CustomPaint(
                size: const Size(double.infinity, 44),
                painter: _RulerPainter(value: _pos.value, origin: _min.toDouble()),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Ask price ₹1', style: BidText.caption),
            Text(inr(_shown), style: BidText.captionStrong),
            Text(inr(_max), style: BidText.caption),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            for (final (i, a) in [10, 50, 100].indexed) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: _Chip(label: '+${inr(a)}', onTap: () => _add(a)),
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),
        Pressable(
          onTap: () => _springTo(_min),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Jump to top bid · ${inr(_min)}', style: BidText.captionStrong),
              const SizedBox(width: 4),
              VSvg(BidAssets.arrowRight14, size: 14, color: darkTint(DarkInk.night900)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SheetButton(
          label: 'Continue',
          onTap: () {
            HapticFeedback.mediumImpact();
            VingoSheet.close(context, _shown);
          },
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    child: Container(
      height: 37,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: BidC.border),
      ),
      alignment: Alignment.center,
      child: Text(label, style: BidText.captionStrong),
    ),
  );
}

/// Ticks every 10 pt (= ₹10): 2 × 14 #D1D1D1, every 6th 2 × 26 ink; 4 × 40 yellow centre needle.
class _RulerPainter extends CustomPainter {
  _RulerPainter({required this.value, required this.origin});
  final double value, origin;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    // Dark: ruler/tick night/500, ruler/tick-top-bid night/700.
    final minor = Paint()..color = VTheme.pick(BidC.border, DarkInk.night500);
    final major = Paint()..color = VTheme.pick(VC.ink, DarkInk.night700);
    // x of a tick whose amount is a: cx + (a - value)
    final kFrom = ((value - cx - origin) / 10).floor() - 1;
    final kTo = ((value + cx - origin) / 10).ceil() + 1;
    for (var k = kFrom; k <= kTo; k++) {
      final x = cx + (origin + k * 10 - value);
      final isMajor = k % 6 == 0;
      final r = isMajor ? Rect.fromLTWH(x - 1, 4, 2, 26) : Rect.fromLTWH(x - 1, 10, 2, 14);
      canvas.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(1)), isMajor ? major : minor);
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(cx - 2, 0, 4, 40), const Radius.circular(2)),
      Paint()..color = VTheme.pick(VC.yellow500, DarkInk.accentYellow),
    );
  }

  @override
  bool shouldRepaint(_RulerPainter old) => old.value != value || old.origin != origin;
}

/// Amount that rolls digit-wise (each changed digit slides up/down) — used for "Your bid".
class _Odometer extends StatelessWidget {
  const _Odometer({required this.value, required this.style});
  final int value;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final s = inr(value);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [for (var i = 0; i < s.length; i++) _Digit(key: ValueKey('${s.length}-$i'), char: s[i], style: style)],
    );
  }
}

class _Digit extends StatefulWidget {
  const _Digit({super.key, required this.char, required this.style});
  final String char;
  final TextStyle style;

  @override
  State<_Digit> createState() => _DigitState();
}

class _DigitState extends State<_Digit> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
    value: 1,
  );
  late String _old = widget.char;
  bool _up = true;

  @override
  void didUpdateWidget(_Digit old) {
    super.didUpdateWidget(old);
    if (old.char != widget.char) {
      _old = old.char;
      _up = (int.tryParse(widget.char) ?? 0) >= (int.tryParse(old.char) ?? 0);
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = (widget.style.fontSize ?? 34) * (widget.style.height ?? 1.2);
    return AnimatedBuilder(
      animation: _c,
      builder: (_, _) {
        final t = const Cubic(0.22, 1, 0.36, 1).transform(_c.value);
        final dir = _up ? -1.0 : 1.0;
        return ClipRect(
          child: SizedBox(
            height: h,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                if (t < 1)
                  Transform.translate(
                    offset: Offset(0, dir * h * 0.6 * t),
                    child: Opacity(
                      opacity: 1 - t,
                      child: Text(_old, style: widget.style),
                    ),
                  ),
                Transform.translate(
                  offset: Offset(0, -dir * h * 0.6 * (1 - t)),
                  child: Opacity(
                    opacity: math.min(1, t * 1.5),
                    child: Text(widget.char, style: widget.style),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
