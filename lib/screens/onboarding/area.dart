// Figma "05 Your area" 13:231 and "C · 04 Your area" 41:182 (variant C: taller map with photo pins).
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../app/chrome.dart';
import '../../app/nav.dart';
import '../../app/types.dart';
import '../../assets/images.dart';
import '../../components/components.dart';
import '../../theme/theme.dart';
import 'data.dart';
import 'parts.dart';

/// 05 Your area — dashed delivery-radius disc (13:264), 170 × 170 @2x.
const _areaRadius = 'assets/images/onboarding-area-radius.png';

/// C · 04 Your area — dashed radius ring (46:532), 220 × 220 @2x.
const _areaRing = 'assets/images/onboarding-area-ring.png';

/// Pincode field (Figma 13:270): real text input, label above.
Widget _pincodeField(BuildContext context, {required String value, required ValueChanged<String> onChange, required double top}) {
  final c = context.colors;
  return Positioned(
    left: 24,
    right: 24,
    top: top,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border.all(color: c.borderDefault),
        borderRadius: BorderRadius.circular(Radii.md),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        VText('Pincode', variant: T.captionRegular, color: c.textSecondary),
        const SizedBox(height: 2),
        BareTextField(value: value, onChanged: onChange, semanticLabel: 'Pincode'),
      ]),
    ),
  );
}

Widget _deliveryChip(BuildContext context, {required double left, required double top}) {
  final c = context.colors;
  return Positioned(
    left: left,
    top: top,
    child: Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: c.bgPrimary,
        borderRadius: BorderRadius.circular(Radii.full),
        boxShadow: shadow(Elevation.card),
      ),
      alignment: Alignment.center,
      child: const VText('Delivery in 5 km · by tomorrow', variant: T.captionStrong),
    ),
  );
}

class _HomePin extends StatelessWidget {
  const _HomePin();
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: c.bgInverse,
        borderRadius: BorderRadius.circular(24),
        boxShadow: shadow(Elevation.floating),
      ),
      alignment: Alignment.center,
      child: VIcon('home', size: 22, color: c.iconInverse),
    );
  }
}

Widget _useLocation(BuildContext context, {required double top, required VoidCallback onPress}) {
  final c = context.colors;
  return Positioned(
    left: 24,
    top: top,
    child: Row(children: [
      VIcon('pin', size: 20, color: c.iconPrimary),
      const SizedBox(width: 8),
      TextLink(label: 'Use my current location', onPress: onPress),
    ]),
  );
}

/// 05 map: roads (rotated white bars, centres computed from the Figma bounding boxes) + park.
class _MapAPainter extends CustomPainter {
  _MapAPainter(this.road);
  final Color road;

  void _bar(Canvas canvas, double cx, double cy, double w, double h, double deg) {
    canvas.save();
    canvas.translate(cx, cy);
    canvas.rotate(deg * math.pi / 180);
    canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: w, height: h), Paint()..color = road);
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    _bar(canvas, 187.26, 124.18, 420, 10, 8);
    _bar(canvas, 189.27, 172.03, 420, 8, -6);
    _bar(canvas, 158.16, 135.46, 10, 320, -12);
    _bar(canvas, 226.15, 138.26, 8, 320, 10);
    _bar(canvas, 178.19, -29.48, 420, 5, -20);
    canvas.drawOval(Rect.fromCenter(center: const Offset(75, 185), width: 110, height: 70), Paint()..color = mapParkGreen);
  }

  @override
  bool shouldRepaint(_MapAPainter old) => old.road != road;
}

/// C · 04 map: water, block, four roads.
class _MapCPainter extends CustomPainter {
  _MapCPainter(this.c);
  final VColors c;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawOval(Rect.fromCenter(center: const Offset(35, 260), width: 150, height: 100), Paint()..color = c.surfaceSky);
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(236, -24, 150, 100), const Radius.circular(24)),
      Paint()..color = c.surfaceSun,
    );
    final road = Paint()..color = c.bgPrimary;
    canvas.drawRect(const Rect.fromLTWH(-10, 92, 374, 14), road);
    canvas.drawRect(const Rect.fromLTWH(-10, 220, 374, 10), road);
    canvas.drawRect(const Rect.fromLTWH(100, -10, 12, 320), road);
    canvas.drawRect(const Rect.fromLTWH(254, -10, 16, 320), road);
  }

  @override
  bool shouldRepaint(_MapCPainter old) => old.c != c;
}

// ── 05 ────────────────────────────────────────────────────────────────────────
class AreaScreen extends StatefulWidget {
  const AreaScreen({super.key});
  @override
  State<AreaScreen> createState() => _AreaScreenState();
}

class _AreaScreenState extends State<AreaScreen> {
  String _pin = pincodeDefault;

  @override
  Widget build(BuildContext context) {
    final nav = Nav.of(context);
    final c = context.colors;
    final ch = Chrome.of(context);
    void next() => nav.go(S.practice);
    return ScreenFrame(
      child: Stack(children: [
        ...stepHeader(context, step: 3, onBack: () => nav.go(S.interests), onSkip: next),
        heading(context,
            title: 'Where should we deliver?',
            subtitle: "We show what's near you first and promise delivery by tomorrow where we can."),
        Positioned(
          left: 24,
          top: ch.y(250),
          width: 354,
          height: 260,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(Radii.xl),
            child: ColoredBox(
              color: c.surfaceMint,
              child: Stack(children: [
                Positioned.fill(child: CustomPaint(painter: _MapAPainter(c.bgPrimary))),
                const Positioned(left: 92, top: 45, child: Img(_areaRadius, width: 170, height: 170)),
                const Positioned(left: 153, top: 106, child: _HomePin()),
                _deliveryChip(context, left: 79, top: 212),
              ]),
            ),
          ),
        ),
        _pincodeField(context, value: _pin, onChange: (v) => setState(() => _pin = v), top: ch.y(530)),
        _useLocation(context, top: ch.y(616), onPress: () => setState(() => _pin = pincodeDefault)),
        bottomBlock(
          context,
          bottomEdge: 824,
          child: VButton(label: 'Continue', variant: ButtonVariant.dark, fullWidth: true, onPress: next),
        ),
      ]),
    );
  }
}

// ── C · 04 ────────────────────────────────────────────────────────────────────
class _Pin {
  const _Pin(this.photo, this.x, this.y, this.size);
  final Photo photo;
  final double x, y, size;
}

const _pins = [
  _Pin(Photo.phone, 238, 292, 44),
  _Pin(Photo.watch, 112, 318, 44),
  _Pin(Photo.headphones, 268, 404, 44),
  _Pin(Photo.camera, 118, 418, 44),
  _Pin(Photo.console, 322, 262, 32),
  _Pin(Photo.laptop, 48, 250, 32),
  _Pin(Photo.guitar, 330, 470, 32),
  _Pin(Photo.sneakers, 52, 470, 32),
];

class AreaScreenC extends StatefulWidget {
  const AreaScreenC({super.key});
  @override
  State<AreaScreenC> createState() => _AreaScreenCState();
}

class _AreaScreenCState extends State<AreaScreenC> {
  String _pin = pincodeDefault;

  @override
  Widget build(BuildContext context) {
    final nav = Nav.of(context);
    final c = context.colors;
    final ch = Chrome.of(context);
    void next() => nav.go(S.explore);
    return ScreenFrame(
      child: Stack(children: [
        ...stepHeaderC(context, filled: 2, onBack: () => nav.go(S.interestsC), onSkip: next),
        heading(context,
            title: 'Where should we deliver?',
            subtitle: "We show what's near you first and promise delivery by tomorrow where we can."),
        // map 354 × 300
        Positioned(
          left: 24,
          top: ch.y(226),
          width: 354,
          height: 300,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: ColoredBox(color: c.surfaceMint, child: CustomPaint(painter: _MapCPainter(c))),
          ),
        ),
        Positioned(
          left: 91,
          top: ch.y(266),
          width: 220,
          height: 220,
          child: IgnorePointer(
            child: Opacity(
              opacity: 0.12,
              child: DecoratedBox(decoration: BoxDecoration(color: c.bgBrand, shape: BoxShape.circle)),
            ),
          ),
        ),
        Positioned(left: 91, top: ch.y(266), child: const Img(_areaRing, width: 220, height: 220)),
        for (final p in _pins)
          Positioned(
            left: p.x,
            top: ch.y(p.y),
            child: Opacity(
              opacity: p.size == 32 ? 0.75 : 1,
              child: Container(
                width: p.size,
                height: p.size,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(p.size / 2),
                  border: Border.all(color: c.bgPrimary, width: 3),
                  boxShadow: shadow(Elevation.card),
                ),
                child: Img(p.photo.asset, width: p.size - 6, height: p.size - 6, fit: BoxFit.cover),
              ),
            ),
          ),
        Positioned(left: 177, top: ch.y(352), child: const _HomePin()),
        _deliveryChip(context, left: 103, top: ch.y(488)),
        _pincodeField(context, value: _pin, onChange: (v) => setState(() => _pin = v), top: ch.y(546)),
        _useLocation(context, top: ch.y(630), onPress: () => setState(() => _pin = pincodeDefault)),
        bottomBlock(
          context,
          bottomEdge: 824,
          child: VButton(label: 'Start exploring', variant: ButtonVariant.dark, fullWidth: true, onPress: next),
        ),
      ]),
    );
  }
}
