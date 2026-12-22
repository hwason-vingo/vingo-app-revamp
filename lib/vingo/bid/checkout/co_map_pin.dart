import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../theme.dart';
import '../../widgets/primitives.dart';
import '../dark_paint.dart';
import 'checkout_data.dart';
import 'checkout_flow.dart';
import 'co_widgets.dart';

/// 10 Map pin (1553:33087): full-page map under a fixed centre pin. Dragging pans the map; the
/// pin lifts while the map moves and drops with a small bounce when it settles.
class MapPinPage extends StatefulWidget {
  const MapPinPage({super.key, required this.session});
  final CheckoutSession session;

  @override
  State<MapPinPage> createState() => _MapPinPageState();
}

class _MapPinPageState extends State<MapPinPage> with TickerProviderStateMixin {
  static const _pan = SpringDescription(mass: 1, stiffness: 180, damping: 26.8); // ≈ critically damped glide
  static const _liftUp = SpringDescription(mass: 1, stiffness: 520, damping: 34);
  static const _drop = SpringDescription(mass: 1, stiffness: 620, damping: 15); // small bounce on landing
  static const _limit = Offset(260, 340);

  late final AnimationController _x = AnimationController.unbounded(vsync: this);
  late final AnimationController _y = AnimationController.unbounded(vsync: this);
  late final AnimationController _lift = AnimationController.unbounded(vsync: this);
  late CoLocality _place = widget.session.locality;
  bool _moving = false;
  int _gen = 0;

  Offset get _offset => Offset(_x.value, _y.value);

  @override
  void dispose() {
    _x.dispose();
    _y.dispose();
    _lift.dispose();
    super.dispose();
  }

  void _liftPin() {
    _lift.animateWith(SpringSimulation(_liftUp, _lift.value, 1, _lift.velocity));
    if (!_moving) setState(() => _moving = true);
  }

  void _dropPin() {
    HapticFeedback.lightImpact();
    _lift.animateWith(SpringSimulation(_drop, _lift.value, 0, _lift.velocity));
    setState(() {
      _moving = false;
      _place = _localityFor(_offset);
    });
  }

  CoLocality _localityFor(Offset o) {
    if (o.distance < 36) return coCurrentLocation;
    final cell = (o.dx / 140).round() * 7 + (o.dy / 140).round() * 3;
    return coNearby[1 + cell.abs() % (coNearby.length - 1)];
  }

  double _clamp(double v, double lim) => v.clamp(-lim, lim);

  void _glideTo(Offset target, Offset velocity) {
    final g = ++_gen;
    _x.animateWith(SpringSimulation(_pan, _x.value, target.dx, velocity.dx));
    _y.animateWith(SpringSimulation(_pan, _y.value, target.dy, velocity.dy)).whenCompleteOrCancel(() {
      if (mounted && g == _gen) _dropPin();
    });
  }

  void _onPanStart(DragStartDetails _) {
    _gen++;
    _x.stop();
    _y.stop();
    HapticFeedback.selectionClick();
    _liftPin();
  }

  void _onPanUpdate(DragUpdateDetails d) {
    _x.value = _clamp(_x.value + d.delta.dx, _limit.dx);
    _y.value = _clamp(_y.value + d.delta.dy, _limit.dy);
  }

  void _onPanEnd(DragEndDetails d) {
    final v = d.velocity.pixelsPerSecond;
    final target = Offset(_clamp(_x.value + v.dx * 0.12, _limit.dx), _clamp(_y.value + v.dy * 0.12, _limit.dy));
    _glideTo(target, v);
  }

  void _recenter() {
    _liftPin();
    _glideTo(Offset.zero, Offset.zero);
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final sheetH = 236 - 34 + bottom;
    const pinR = 22.0, pinStem = 26.0;
    final pinH = CoMapPin.heightFor(pinR, pinStem, 6);
    return ColoredBox(
      color: VC.white,
      child: Stack(
        children: [
          // Map (pans under the fixed pin).
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanStart: _onPanStart,
              onPanUpdate: _onPanUpdate,
              onPanEnd: _onPanEnd,
              child: AnimatedBuilder(
                animation: Listenable.merge([_x, _y]),
                builder: (context, _) => CustomPaint(
                  painter: CoMapPainter(offset: _offset.translate(0, MediaQuery.paddingOf(context).top - 62)),
                ),
              ),
            ),
          ),
          // Pin: head centre (201, 387), stem tip y 431, ground shadow to y 437.
          Positioned(
            left: 201 - (pinR * 2 + 20) / 2,
            top: coY(context, 365),
            height: pinH,
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _lift,
                builder: (context, _) => CoMapPin(headRadius: pinR, stem: pinStem, lift: _lift.value),
              ),
            ),
          ),
          // "Your order will be delivered here" tip — steps aside while the map moves.
          Positioned(
            left: 0,
            right: 0,
            top: coY(context, 289),
            child: IgnorePointer(
              child: Center(
                child: AnimatedOpacity(
                  duration: VMotion.fast,
                  opacity: _moving ? 0 : 1,
                  child: AnimatedSlide(
                    duration: VMotion.base,
                    curve: VMotion.out,
                    offset: _moving ? const Offset(0, -0.25) : Offset.zero,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: _chrome,
                        borderRadius: BorderRadius.circular(14),
                        border: _edge,
                        boxShadow: _float,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(CoCopy.tipTitle, style: VFont.manrope(12, FontWeight.w700, VC.ink)),
                          const SizedBox(height: 2),
                          Text(CoCopy.tipLine, style: VFont.manrope(12, FontWeight.w500, VC.text2)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Top bar: back + search pill (200 wide, as in Figma).
          Positioned(
            left: 16,
            top: coY(context, 56),
            child: Row(
              children: [
                CoRoundButton(size: 44, floating: true, onTap: () => Navigator.of(context).maybePop()),
                const SizedBox(width: 10),
                Container(
                  width: 200,
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  clipBehavior: Clip.hardEdge,
                  decoration: BoxDecoration(
                    color: _chrome,
                    borderRadius: BorderRadius.circular(999),
                    border: _edge,
                    boxShadow: _float,
                  ),
                  child: Row(
                    children: [
                      VSvg(CoAsset.pin, size: 16, color: VTheme.pick(CoC.icon3, DarkInk.night900)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          CoCopy.search,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.clip,
                          style: VFont.manrope(13, FontWeight.w500, CoC.text3),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // "Use current location" pill, 16 above the sheet.
          Positioned(
            left: 0,
            right: 0,
            bottom: sheetH + 16.2,
            child: Center(
              child: Pressable(
                onTap: _recenter,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(12, 9, 14, 9),
                  decoration: BoxDecoration(
                    color: _chrome,
                    borderRadius: BorderRadius.circular(999),
                    border: _edge,
                    boxShadow: _float,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      VSvg(CoAsset.pin, size: 14, color: darkTint(DarkInk.night900)),
                      const SizedBox(width: 6),
                      Text(CoCopy.useCurrentPill, style: VFont.manrope(12, FontWeight.w700, VC.ink)),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Sheet (y 638, h 236, r 28).
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: sheetH,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 26, 20, 0),
              decoration: BoxDecoration(
                color: VTheme.pick(VC.white, DarkInk.night100), // sheet/bg
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                boxShadow: VTheme.pick(coFloating, DarkInk.elevation4),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedSwitcher(
                    duration: VMotion.base,
                    switchInCurve: VMotion.out,
                    transitionBuilder: (child, a) => FadeTransition(
                      opacity: a,
                      child: SlideTransition(
                        position: Tween(begin: const Offset(0, 0.15), end: Offset.zero).animate(a),
                        child: child,
                      ),
                    ),
                    layoutBuilder: (current, previous) => Stack(
                      alignment: Alignment.topLeft,
                      children: [...previous, ?current],
                    ),
                    child: Column(
                      key: ValueKey(_place.area),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Co3D(CoAsset.pin3d),
                            const SizedBox(width: 10),
                            Text(_place.area, style: VFont.pjs(20, FontWeight.w600, VC.ink, height: 1.2, ls: -0.4)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(_place.line, style: VFont.manrope(13, FontWeight.w500, VC.text2)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 26), // 6 + 14 spacer + 6
                  CoButton(
                    label: CoCopy.confirm,
                    enabled: !_moving,
                    onTap: () => widget.session.confirmLocation(context, _place),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Map chrome (search pill, tip, "Use current location"): white floating in light; dark sheet
// fill night/100 with a night/400 edge and Dark/Elevation 3.
Color get _chrome => VTheme.pick(VC.white, DarkInk.night100);
BoxBorder? get _edge => VTheme.dark ? Border.all(color: DarkInk.night400) : null;
List<BoxShadow> get _float => VTheme.pick(coFloating, DarkInk.elevation3);
