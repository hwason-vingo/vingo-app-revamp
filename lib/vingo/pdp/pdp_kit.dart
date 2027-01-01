import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../widgets/primitives.dart';

/// Shared pieces of the general PDP (Figma "Dev handoff PDP" 3077:26696, v3 · 31 Dec 2026):
/// pinned light tokens, text styles, the bottom-sheet route and sheet scaffold, buttons, the
/// slider and small rows.
///
/// Light only. The handoff has no dark frame, so every colour here is a const Figma light value
/// (not a VC getter) and the pages keep their light look when the app is in dark mode.

// ── Pinned light tokens (Figma vg/color/* light values) ────────────────────
abstract final class PdpC {
  static const bg = Color(0xFFFFFFFF); // bg/primary
  static const ink = Color(0xFF1A1A1A); // text/primary
  static const text2 = Color(0xFF5E5E5E); // text/secondary
  static const text3 = Color(0xFF8C8C8C);
  static const blue = Color(0xFF31A7FE); // brand/blue/500, surface/block/blue
  static const blue600 = Color(0xFF2889D0); // brand/blue/600 (saving, links)
  static const blue200 = Color(0xFF83CAFE); // brand/blue/200
  static const tint = Color(0xFFC1E5FF); // surface/tint/blue
  static const blue50 = Color(0xFFE6F1FF); // tint/blue-50 (secondary buttons, close)
  static const cardLine = Color(0xFFCDEAFF); // review card border
  static const wash = Color(0xFFCCEAFF); // bid card wash (top)
  static const line = Color(0xFFEDEDED);
  static const dot = Color(0x331A1A1A);
  static const star = Color(0xFFFFB800);
  static const scrim = Color(0x731A1A1A); // bg/inverse @ 45 %
  static const skeleton = Color(0xFFE6F1FF);
}

const pdpA = 'assets/vingo/pdp';
const pdpV = 'assets/vingo/pdp/v3';

/// Vingo 3D / Light (soft glow set) used on the PDP.
abstract final class PdpArt {
  static const gavel = '$pdpV/i3d_gavel.png';
  static const check = '$pdpV/i3d_check.png';
  static const truck = '$pdpV/i3d_truck.png';
  static const shield = '$pdpV/i3d_shield.png';
  static const returns = '$pdpV/i3d_returns.png';
  static const securePay = '$pdpV/i3d_securepay.png';
  static const home = '$pdpV/i3d_home.png';
  static const package = '$pdpV/i3d_package.png';
  static const pin = '$pdpV/i3d_pin.png';
  static const handshake = '$pdpV/i3d_handshake.png';
  static const stateGone = 'assets/vingo/states/3d_gone.png';
  static const stateAlert = 'assets/vingo/states/3d_alert.png';
  static const stateBid = 'assets/vingo/states/3d_bid.png';
  static const stateLocation = 'assets/vingo/states/3d_location.png';
  static const statePayment = 'assets/vingo/states/3d_payment.png';
}

TextStyle pjs(double s, FontWeight w, {Color c = PdpC.ink, double? h, double? ls}) => VFont.pjs(s, w, c, height: h, ls: ls);
TextStyle man(double s, {Color c = PdpC.text2, double h = 1.4, FontWeight w = FontWeight.w500}) => VFont.manrope(s, w, c, height: h);
TextStyle onest(double s, {Color c = PdpC.ink, double h = 1.2}) => VFont.onest(s, FontWeight.w600, c, height: h);

/// Section titles on the page (20 semibold, −2 %), matched to the Events PDP.
TextStyle get pdpTitleL => pjs(20, FontWeight.w600, h: 1.2, ls: -0.4);

/// Title/Large (24 semibold, −2 %) — product name and sheet titles.
TextStyle get pdpTitleXL => pjs(24, FontWeight.w600, h: 1.2, ls: -0.48);

/// Big amount (48 bold, −2 %): price, your bid.
TextStyle pdpAmount([double s = 48]) => pjs(s, FontWeight.w700, h: 1.2, ls: -s * 0.02);

String pdpRs(int v) {
  final s = v.toString();
  if (s.length <= 3) return '₹$s';
  final last3 = s.substring(s.length - 3);
  var rest = s.substring(0, s.length - 3);
  final parts = <String>[];
  while (rest.length > 2) {
    parts.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) parts.insert(0, rest);
  return '₹${parts.join(',')},$last3';
}

/// Round header / close button. Header: 40, frosted white with a soft shadow; sheets: 36 blue-50.
class PdpCircle extends StatelessWidget {
  const PdpCircle({super.key, required this.icon, required this.onTap, this.size = 40, this.iconSize = 18, this.frosted = false});
  final String icon;
  final VoidCallback onTap;
  final double size, iconSize;
  final bool frosted;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: frosted ? const Color(0xC7FFFFFF) : PdpC.blue50,
        shape: BoxShape.circle,
        border: frosted ? Border.all(color: PdpC.bg) : null,
        boxShadow: frosted ? const [BoxShadow(color: Color(0x14000000), offset: Offset(0, 4), blurRadius: 14)] : null,
      ),
      alignment: Alignment.center,
      child: VSvg(icon, size: iconSize, color: PdpC.ink),
    ),
  );
}

/// 56 pill (sheets and pages). Primary: blue with white Onest 16; secondary: blue-50 with ink.
class PdpButton extends StatelessWidget {
  const PdpButton({super.key, required this.label, required this.onTap, this.secondary = false, this.enabled = true, this.height = 56, this.fontSize = 16, this.icon});
  final String label;
  final VoidCallback onTap;
  final bool secondary, enabled;
  final double height, fontSize;
  final String? icon;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: enabled ? onTap : null,
    scale: 0.97,
    child: AnimatedOpacity(
      duration: VMotion.fast,
      opacity: enabled ? 1 : 0.5,
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(color: secondary ? PdpC.blue50 : PdpC.blue, borderRadius: BorderRadius.circular(height)),
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[VSvg(icon!, size: 20, color: secondary ? PdpC.ink : PdpC.bg), const SizedBox(width: 8)],
            Text(label, style: onest(fontSize, c: secondary ? PdpC.ink : PdpC.bg)),
          ],
        ),
      ),
    ),
  );
}

/// Two buttons side by side (secondary hugs its label, primary fills): "Withdraw · Raise your bid".
class PdpButtonPair extends StatelessWidget {
  const PdpButtonPair({super.key, required this.secondary, required this.onSecondary, required this.primary, required this.onPrimary});
  final String secondary, primary;
  final VoidCallback onSecondary, onPrimary;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(flex: 4, child: PdpButton(label: secondary, secondary: true, onTap: onSecondary)),
      const SizedBox(width: 10),
      Expanded(flex: 6, child: PdpButton(label: primary, onTap: onPrimary)),
    ],
  );
}

/// PDP/Slider (3312:14669): 60 high, knob 52, 4 inside. The knob follows the finger, the label
/// fades, a light tap from the phone at 82 %. Let go earlier and it springs back; a tap nudges it.
class PdpSlider extends StatefulWidget {
  const PdpSlider({super.key, required this.label, required this.onDone, this.height = 60});
  final String label;
  final Future<void> Function() onDone;
  final double height;

  @override
  State<PdpSlider> createState() => _PdpSliderState();
}

class _PdpSliderState extends State<PdpSlider> with SingleTickerProviderStateMixin {
  late final AnimationController _x = AnimationController.unbounded(vsync: this);
  static const _spring = SpringDescription(mass: 1, stiffness: 420, damping: 30);
  bool _busy = false;
  double _w = 250;

  double get _knob => widget.height - 8;
  double get _travel => (_w - 8 - _knob).clamp(1.0, double.infinity);

  @override
  void dispose() {
    _x.dispose();
    super.dispose();
  }

  Future<void> _release(double v) async {
    if (_x.value >= 0.82) {
      _busy = true;
      HapticFeedback.mediumImpact();
      await _x.animateTo(1, duration: const Duration(milliseconds: 160), curve: Curves.easeOut);
      await widget.onDone();
      if (!mounted) return;
      _x.animateWith(SpringSimulation(_spring, _x.value, 0, 0));
      _busy = false;
    } else {
      _x.animateWith(SpringSimulation(_spring, _x.value, 0, v / _travel));
    }
  }

  Future<void> _nudge() async {
    if (_busy) return;
    HapticFeedback.selectionClick();
    await _x.animateTo(0.18, duration: const Duration(milliseconds: 180), curve: Curves.easeOut);
    if (mounted) _x.animateWith(SpringSimulation(_spring, _x.value, 0, 0));
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      _w = c.maxWidth;
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _nudge,
        onHorizontalDragStart: (_) => _x.stop(),
        onHorizontalDragUpdate: (d) {
          if (_busy) return;
          final before = _x.value;
          _x.value = (_x.value + d.delta.dx / _travel).clamp(0.0, 1.0);
          if (before < 0.82 && _x.value >= 0.82) HapticFeedback.lightImpact();
        },
        onHorizontalDragEnd: (d) => _busy ? null : _release(d.velocity.pixelsPerSecond.dx),
        child: AnimatedBuilder(
          animation: _x,
          builder: (_, _) {
            final p = _x.value.clamp(0.0, 1.0);
            final kx = p * _travel;
            return Container(
              height: widget.height,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(color: PdpC.blue, borderRadius: BorderRadius.circular(widget.height)),
              child: Stack(
                children: [
                  // Label, centred in the space right of the knob; fades as the knob travels.
                  Positioned.fill(
                    left: _knob,
                    child: Opacity(
                      opacity: (1 - p * 1.6).clamp(0.0, 1.0),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 14),
                          child: Text(widget.label, maxLines: 1, style: onest(16, c: PdpC.bg)),
                        ),
                      ),
                    ),
                  ),
                  // Trail behind the knob (white @32 %).
                  if (p > 0)
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      width: kx + _knob,
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: const Color(0x52FFFFFF), borderRadius: BorderRadius.circular(_knob)),
                      ),
                    ),
                  Positioned(
                    left: kx,
                    top: 0,
                    width: _knob,
                    height: _knob,
                    child: Container(
                      decoration: const BoxDecoration(color: PdpC.bg, shape: BoxShape.circle),
                      alignment: Alignment.center,
                      child: VSvg('$pdpV/ic_slider_arrow.svg', size: widget.height / 3, color: PdpC.ink),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );
    },
  );
}

// ── Bottom sheet route ─────────────────────────────────────────────────────
/// Opens [child] as a PDP sheet: 32 top corners, 40 × 5 handle, 45 % ink behind. Closes by the
/// cross, a swipe down or a tap outside. Tall sheets stop 88 below the top and scroll inside.
Future<T?> showPdpSheet<T>(BuildContext context, Widget child) =>
    Navigator.of(context).push<T>(_PdpSheetRoute<T>(child));

const _spring = SpringDescription(mass: 1, stiffness: 300, damping: 30);
const _enter = Duration(milliseconds: 520);

class _SpringCurve extends Curve {
  const _SpringCurve();
  @override
  double transformInternal(double t) => SpringSimulation(_spring, 0, 1, 0).x(t * _enter.inMicroseconds / 1e6);
}

class _PdpSheetRoute<T> extends PopupRoute<T> {
  _PdpSheetRoute(this.child);
  final Widget child;

  @override
  Color? get barrierColor => null;
  @override
  bool get barrierDismissible => false;
  @override
  String? get barrierLabel => null;
  @override
  Duration get transitionDuration => _enter;
  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 260);

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) =>
      _SheetHost(animation: animation, child: child);
}

class _SheetHost extends StatefulWidget {
  const _SheetHost({required this.animation, required this.child});
  final Animation<double> animation;
  final Widget child;

  @override
  State<_SheetHost> createState() => _SheetHostState();
}

class _SheetHostState extends State<_SheetHost> with SingleTickerProviderStateMixin {
  late final AnimationController _drag = AnimationController.unbounded(vsync: this, value: 0);
  late final Animation<double> _pos = CurvedAnimation(
    parent: widget.animation,
    curve: const _SpringCurve(),
    reverseCurve: const Cubic(0.4, 0, 1, 1).flipped,
  );
  final _key = GlobalKey();
  bool _closing = false;

  double get _h => _key.currentContext?.size?.height ?? 400;

  void _close() {
    if (_closing) return;
    _closing = true;
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _drag.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final maxH = mq.size.height - 88; // tall sheets stop 88 below the top of the screen
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: AnimatedBuilder(
        animation: Listenable.merge([_pos, _drag]),
        builder: (context, child) {
          final h = _h;
          final drag = _drag.value.clamp(0.0, double.infinity);
          final dy = (1 - _pos.value) * (h + 40) + drag;
          final scrim = (widget.animation.value * (1 - drag / h)).clamp(0.0, 1.0);
          return Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _close,
                  child: Opacity(opacity: scrim, child: const ColoredBox(color: PdpC.scrim)),
                ),
              ),
              Positioned(left: 0, right: 0, bottom: 0, child: Transform.translate(offset: Offset(0, dy), child: child)),
            ],
          );
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onVerticalDragStart: (_) => _drag.stop(),
          onVerticalDragUpdate: (d) {
            final v = _drag.value + d.delta.dy;
            _drag.value = v < 0 ? v * 0.5 : v;
          },
          onVerticalDragEnd: (d) {
            final vy = d.velocity.pixelsPerSecond.dy;
            if (_drag.value > _h * 0.3 || vy > 700) {
              _close();
            } else {
              _drag.animateWith(SpringSimulation(_spring, _drag.value, 0, vy));
            }
          },
          child: ConstrainedBox(
            key: _key,
            constraints: BoxConstraints(maxHeight: maxH),
            child: Container(
              decoration: const BoxDecoration(
                color: PdpC.bg,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // Extra white below so the spring overshoot never shows a gap.
                  const Positioned(left: 0, right: 0, bottom: -60, height: 60, child: ColoredBox(color: PdpC.bg)),
                  MediaQuery.removePadding(context: context, removeTop: true, child: _SheetClose(onClose: _close, child: widget.child)),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 8,
                    child: Center(
                      child: Container(
                        width: 40,
                        height: 5,
                        decoration: BoxDecoration(color: PdpC.ink, borderRadius: BorderRadius.circular(3)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Lets sheet bodies close their own sheet (X / Got it) with the route's exit motion.
class _SheetClose extends InheritedWidget {
  const _SheetClose({required this.onClose, required super.child});
  final VoidCallback onClose;
  @override
  bool updateShouldNotify(_SheetClose old) => false;
}

/// Closes the PDP sheet that contains [context].
void closePdpSheet(BuildContext context) {
  final c = context.getInheritedWidgetOfExactType<_SheetClose>();
  if (c != null) {
    c.onClose();
  } else {
    Navigator.of(context).maybePop();
  }
}

/// Sheet layout: 8 top + 40 × 5 handle, header row 58 (14 top), 20 sides, 34 bottom. Header = title (24) + subtitle (13) and a 36 blue-50
/// close button; [body] scrolls when the sheet hits its max height; [footer] stays pinned.
class PdpSheet extends StatelessWidget {
  const PdpSheet({super.key, this.title, this.subtitle, required this.body, this.footer, this.headerGap = 12, this.bottom = 34, this.subtitleColor});
  final String? title;
  final String? subtitle;
  final Widget body;
  final Widget? footer;
  final double headerGap, bottom;
  final Color? subtitleColor;

  @override
  Widget build(BuildContext context) {
    final safe = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 27, 20, bottom + safe * 0.3),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: title == null
                    ? const SizedBox(height: 36)
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title!, style: pdpTitleXL),
                          if (subtitle != null) ...[
                            const SizedBox(height: 2),
                            Text(subtitle!, style: man(13, c: subtitleColor ?? PdpC.text2)),
                          ],
                        ],
                      ),
              ),
              const SizedBox(width: 8),
              PdpCircle(icon: '$pdpA/ic_close.svg', size: 36, iconSize: 16.2, onTap: () => closePdpSheet(context)),
            ],
          ),
          Flexible(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.only(top: headerGap),
              child: body,
            ),
          ),
          if (footer != null) ...[const SizedBox(height: 14), footer!],
        ],
      ),
    );
  }
}

/// 3D art from the Vingo 3D light set.
class Art3d extends StatelessWidget {
  const Art3d(this.asset, {super.key, this.size = 32});
  final String asset;
  final double size;
  @override
  Widget build(BuildContext context) =>
      Image.asset(asset, width: size, height: size, fit: BoxFit.contain, filterQuality: FilterQuality.medium);
}

/// 3D art in a 36 blue-wash disc (steps in How bidding works, What happens next…).
class PdpArtDisc extends StatelessWidget {
  const PdpArtDisc(this.asset, {super.key, this.size = 36});
  final String asset;
  final double size;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [PdpC.tint, PdpC.blue50]),
    ),
    alignment: Alignment.center,
    child: Art3d(asset, size: size * 0.615),
  );
}

/// 40 rounded tile with the blue wash behind a 26 3D icon (Vingo checks it first, Pay online…).
class PdpArtTile extends StatelessWidget {
  const PdpArtTile(this.asset, {super.key, this.size = 40, this.art = 25.7, this.radius = 14.3});
  final String asset;
  final double size, art, radius;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: PdpC.tint, width: 0.71),
      gradient: const LinearGradient(begin: Alignment(-0.3, -1), end: Alignment(0.3, 1), colors: [PdpC.tint, PdpC.blue50]),
    ),
    alignment: Alignment.center,
    child: Art3d(asset, size: art),
  );
}

/// Step list with a thin connector between the discs (How bidding works, What happens next…).
class PdpSteps extends StatelessWidget {
  const PdpSteps({super.key, required this.steps, this.gap = 14});
  final List<(String art, String title, String line)> steps;
  final double gap;
  @override
  Widget build(BuildContext context) => Stack(
    children: [
      // 2 surface/tint/blue connector behind the discs (17 from the left, 18 below the top).
      const Positioned(left: 17, top: 18, bottom: 18, width: 2, child: DecoratedBox(decoration: BoxDecoration(color: PdpC.tint, borderRadius: BorderRadius.all(Radius.circular(4))))),
      Column(
        children: [
          for (var i = 0; i < steps.length; i++)
            Padding(
              padding: EdgeInsets.only(bottom: i == steps.length - 1 ? 0 : gap),
              child: PdpRow(lead: PdpArtDisc(steps[i].$1), title: steps[i].$2, line: steps[i].$3),
            ),
        ],
      ),
    ],
  );
}

/// Lead + title (Onest 16) + line (Manrope 14) + optional trailing.
class PdpRow extends StatelessWidget {
  const PdpRow({super.key, required this.lead, required this.title, this.line, this.trailing, this.gap = 11, this.onTap, this.titleSize = 14, this.lineSize = 13});
  final Widget lead;
  final String title;
  final String? line;
  final Widget? trailing;
  final double gap, titleSize, lineSize;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final row = Row(
      children: [
        lead,
        SizedBox(width: gap),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: onest(titleSize)),
              if (line != null) ...[const SizedBox(height: 1), Text(line!, style: man(lineSize))],
            ],
          ),
        ),
        ?trailing,
      ],
    );
    return onTap == null ? row : Pressable(onTap: onTap, scale: 0.98, child: row);
  }
}

/// 22 blue check disc with a white tick (condition and verified lists).
class PdpTick extends StatelessWidget {
  const PdpTick({super.key, this.size = 24});
  final double size;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: const BoxDecoration(color: PdpC.blue, shape: BoxShape.circle),
    alignment: Alignment.center,
    child: VSvg('$pdpV/ic_tick.svg', size: size / 2, color: PdpC.bg),
  );
}

/// Five 16 stars.
class PdpStars extends StatelessWidget {
  const PdpStars({super.key, this.size = 16, this.gap = 2});
  final double size, gap;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < 5; i++) Padding(padding: EdgeInsets.only(right: i == 4 ? 0 : gap), child: VSvg('$pdpV/ic_star.svg', size: size)),
    ],
  );
}

/// Thin 1 px rule with [pad] above and below.
class PdpRule extends StatelessWidget {
  const PdpRule({super.key, this.pad = 16});
  final double pad;
  @override
  Widget build(BuildContext context) =>
      Padding(padding: EdgeInsets.symmetric(vertical: pad), child: const SizedBox(height: 1, child: ColoredBox(color: PdpC.line)));
}

/// 48 product thumb + name + line (sheet headers: Place a bid, Withdraw, Ask Farhan…).
class PdpProductLine extends StatelessWidget {
  const PdpProductLine({super.key, required this.photo, required this.title, required this.line});
  final String photo, title, line;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      ClipRRect(borderRadius: BorderRadius.circular(11.67), child: Image.asset(photo, width: 40, height: 40, fit: BoxFit.cover)),
      const SizedBox(width: 9),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: onest(14)),
            const SizedBox(height: 1),
            Text(line, style: man(12)),
          ],
        ),
      ),
    ],
  );
}

/// Small dark toast above the bid bar (share fallback, report sent…).
void showPdpToast(BuildContext context, String text) {
  final overlay = Overlay.maybeOf(context);
  if (overlay == null) return;
  late OverlayEntry e;
  e = OverlayEntry(
    builder: (_) => _Toast(text: text, onDone: () => e.remove()),
  );
  overlay.insert(e);
}

class _Toast extends StatefulWidget {
  const _Toast({required this.text, required this.onDone});
  final String text;
  final VoidCallback onDone;
  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: VMotion.base)..forward();

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 2200), () async {
      if (!mounted) return;
      await _c.reverse();
      widget.onDone();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Positioned(
    left: 24,
    right: 24,
    bottom: 140,
    child: IgnorePointer(
      child: FadeTransition(
        opacity: _c,
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(color: PdpC.ink, borderRadius: BorderRadius.circular(14)),
            child: Text(widget.text, style: man(13, c: PdpC.bg, w: FontWeight.w600)),
          ),
        ),
      ),
    ),
  );
}

/// A white box with a thin outline and Figma-style inner shadows painted under its content
/// (PDP/Bid card: 1.5 brand/blue/200 + inset 0 0 22 #C2E5FF 75 %; review cards: 1 #CDEAFF +
/// inset 0 −1 2 #83CAFE 35 %, inset 0 0 30 #C1E5FF 62 %).
class PdpGlowBox extends StatelessWidget {
  const PdpGlowBox({
    super.key,
    required this.radius,
    required this.line,
    required this.lineWidth,
    required this.glows,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.width,
    this.height,
  });
  final double radius, lineWidth;
  final Color line;
  final List<BoxShadow> glows;
  final EdgeInsets padding;
  final double? width, height;
  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: height,
    child: CustomPaint(
      painter: _GlowPainter(radius, line, lineWidth, glows),
      child: Padding(padding: padding, child: child),
    ),
  );
}

class _GlowPainter extends CustomPainter {
  _GlowPainter(this.radius, this.line, this.lineWidth, this.glows);
  final double radius, lineWidth;
  final Color line;
  final List<BoxShadow> glows;

  @override
  void paint(Canvas canvas, Size size) {
    final rr = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius));
    canvas.drawRRect(rr, Paint()..color = PdpC.bg);
    for (final g in glows) {
      canvas.save();
      canvas.clipRRect(rr);
      final pad = g.blurRadius * 2 + g.offset.distance + 4;
      final hole = rr.deflate(g.spreadRadius).shift(g.offset);
      final path = Path()
        ..fillType = PathFillType.evenOdd
        ..addRect((Offset.zero & size).inflate(pad))
        ..addRRect(hole);
      canvas.drawPath(
        path,
        Paint()
          ..color = g.color
          ..maskFilter = g.blurRadius > 0 ? MaskFilter.blur(BlurStyle.normal, g.blurRadius / 2) : null,
      );
      canvas.restore();
    }
    canvas.drawRRect(
      rr.deflate(lineWidth / 2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = lineWidth
        ..color = line,
    );
  }

  @override
  bool shouldRepaint(_GlowPainter o) => o.radius != radius || o.line != line || o.glows != glows;
}
