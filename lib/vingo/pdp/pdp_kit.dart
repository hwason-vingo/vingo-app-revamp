import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../widgets/primitives.dart';

/// Shared pieces of the general PDP (Figma "Dev handoff PDP" 3077:26696): pinned light tokens,
/// text styles, the bottom-sheet route and sheet scaffold, buttons and small rows.
///
/// Light only. The handoff has no dark frame, so every colour here is a const Figma light value
/// (not a VC getter) and the pages keep their light look when the app is in dark mode.

// ── Pinned light tokens (Figma vg/color/* light values) ────────────────────
abstract final class PdpC {
  static const bg = Color(0xFFFFFFFF); // bg/primary
  static const bg2 = Color(0xFFF2F2F2); // bg/secondary (header + close buttons)
  static const ink = Color(0xFF1A1A1A); // text/primary, bg/inverse
  static const text2 = Color(0xFF5E5E5E); // text/secondary
  static const text3 = Color(0xFF8C8C8C); // text/tertiary
  static const line = Color(0xFFEDEDED); // collector-box border
  static const line2 = Color(0xFFEBEBEB); // grey/75 (sheet rows)
  static const field = Color(0xFFD9D9D9); // input border
  static const dot = Color(0x80FFFFFF);
  static const dotsBg = Color(0x66000000);
  static const success = Color(0xFF008A05); // feedback/success/600
  static const warn = Color(0xFFE8A200);
  static const star = Color(0xFFFFB800);
  static const scrim = Color(0x731A1A1A); // bg/inverse @ 45 %
  static const mint = Color(0xFFB8F0DA); // Seller one tap away card
  static const cardLine = Color(0xFFE9ECF0); // border/default (Returns & Payments card)
  static const geistInk = Color(0xFF171B24);
  static const geistMuted = Color(0xFF5A616F);
  static const avatarN = Color(0xFFE4E4E4);
  static const avatarM = Color(0xFFEFEFEF);
}

const pdpA = 'assets/vingo/pdp';
const pdpArt = 'assets/vingo/bid'; // Vingo 3D/Light/* — light twins only, the page is pinned light.

const pdpBtnShadow = [
  BoxShadow(color: Color(0x0D000000), offset: Offset(0, 2), blurRadius: 3),
  BoxShadow(color: Color(0x14000000), offset: Offset(0, 6), blurRadius: 10),
];

/// Home/Nav bar shadow (Custom button, slide to bid).
const pdpBarShadow = [
  BoxShadow(color: Color(0x0F1A1A1A), offset: Offset(0, 2), blurRadius: 6),
  BoxShadow(color: Color(0x1F1A1A1A), offset: Offset(0, 10), blurRadius: 28),
];

TextStyle pjs(double s, FontWeight w, {Color c = PdpC.ink, double? h, double? ls}) => VFont.pjs(s, w, c, height: h, ls: ls);
TextStyle man(double s, {Color c = PdpC.text2, double h = 1.4, FontWeight w = FontWeight.w500}) => VFont.manrope(s, w, c, height: h);
TextStyle onest(double s, {Color c = PdpC.ink, double h = 1.2}) => VFont.onest(s, FontWeight.w600, c, height: h);
TextStyle geist(double s, FontWeight w, {Color c = PdpC.geistInk}) => VFont.geist(s, w, c, height: 1.4);

/// Title/Medium (20 semibold, −2 %).
TextStyle get pdpTitleM => pjs(20, FontWeight.w600, h: 1.2, ls: -0.4);

/// Title/Large (24 semibold, −2 %) — sheet titles.
TextStyle get pdpTitleL => pjs(24, FontWeight.w600, h: 1.2, ls: -0.48);

/// 40 round header button (back, share, X): bg/secondary, 18 glyph.
class PdpCircle extends StatelessWidget {
  const PdpCircle({super.key, required this.icon, required this.onTap, this.size = 40, this.iconSize = 18, this.color = PdpC.bg2});
  final String icon;
  final VoidCallback onTap;
  final double size, iconSize;
  final Color color;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: VSvg(icon, size: iconSize, color: PdpC.ink),
    ),
  );
}

/// Yellow 56 pill (sheet primary: "Got it", "Bid ₹10,985", "Send report", "Done", "Continue").
class PdpButton extends StatelessWidget {
  const PdpButton({super.key, required this.label, required this.onTap, this.outline = false, this.enabled = true});
  final String label;
  final VoidCallback onTap;
  final bool outline, enabled;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: enabled ? onTap : null,
    scale: 0.98,
    child: AnimatedOpacity(
      duration: VMotion.fast,
      opacity: enabled ? 1 : 0.5,
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: outline ? PdpC.bg : VC.yellow500,
          borderRadius: BorderRadius.circular(56),
          border: outline ? Border.all(color: PdpC.ink, width: 1.5) : null,
        ),
        alignment: Alignment.center,
        child: Text(label, style: onest(16)),
      ),
    ),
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

/// Sheet layout (3098:45): 30 top, 20 sides, 46 bottom. Header = title (24) + subtitle (12) and a
/// 36 close button; [body] scrolls when the sheet hits its max height; [footer] stays pinned.
class PdpSheet extends StatelessWidget {
  const PdpSheet({super.key, this.title, this.subtitle, required this.body, this.footer, this.headerGap = 20, this.bottom = 46});
  final String? title;
  final String? subtitle;
  final Widget body;
  final Widget? footer;
  final double headerGap, bottom;

  @override
  Widget build(BuildContext context) {
    final safe = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 30, 20, (bottom - 12 + safe * 0.4).clamp(bottom - 12, 60)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: title == null
                    ? const SizedBox(height: 36)
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title!, style: pdpTitleL),
                          if (subtitle != null) ...[
                            const SizedBox(height: 2),
                            Text(subtitle!, style: man(12)),
                          ],
                        ],
                      ),
              ),
              const SizedBox(width: 12),
              PdpCircle(icon: '$pdpA/ic_close.svg', size: 36, onTap: () => closePdpSheet(context)),
            ],
          ),
          Flexible(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.only(top: headerGap),
              child: body,
            ),
          ),
          if (footer != null) ...[const SizedBox(height: 20), footer!],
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

/// Icon + title + line row used in the sheets (How bidding works, Returns, Verified seller…).
class PdpIconRow extends StatelessWidget {
  const PdpIconRow({super.key, required this.art, required this.title, required this.line, this.trailing, this.artSize = 32});
  final String art, title, line;
  final Widget? trailing;
  final double artSize;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Art3d(art, size: artSize),
      const SizedBox(width: 14),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: man(14, c: PdpC.ink, w: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(line, style: man(13)),
          ],
        ),
      ),
      ?trailing,
    ],
  );
}

/// Five 12 stars.
class PdpStars extends StatelessWidget {
  const PdpStars({super.key, this.size = 12, this.gap = 2});
  final double size, gap;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < 5; i++) ...[
        if (i > 0) SizedBox(width: gap),
        VSvg('$pdpArt/ph_star_fill.svg', size: size, color: PdpC.star),
      ],
    ],
  );
}

/// 4.8 · stars · "19 reviews" with the 5…1 distribution bars (Reviews sheet, seller profile).
class PdpRatingSummary extends StatelessWidget {
  const PdpRatingSummary({super.key});
  static const _fill = [0.84, 0.1, 0.05, 0.0, 0.0];

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('4.8', style: pjs(48, FontWeight.w700, h: 1.0, ls: -1.5)),
          const SizedBox(height: 6),
          const PdpStars(size: 11),
          const SizedBox(height: 4),
          Text('19 reviews', style: man(12)),
        ],
      ),
      const SizedBox(width: 24),
      Expanded(
        child: Column(
          children: [
            for (var i = 0; i < 5; i++)
              Padding(
                padding: EdgeInsets.only(top: i == 0 ? 0 : 7),
                child: Row(
                  children: [
                    SizedBox(width: 14, child: Text('${5 - i}', style: man(11, c: PdpC.ink, w: FontWeight.w600))),
                    Expanded(
                      child: Container(
                        height: 6,
                        decoration: BoxDecoration(color: const Color(0xFFEFEFEF), borderRadius: BorderRadius.circular(3)),
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: _fill[i],
                          child: Container(
                            decoration: BoxDecoration(color: PdpC.star, borderRadius: BorderRadius.circular(3)),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ],
  );
}

/// One review (avatar, name, what they bought, stars, text) with a divider under all but the last.
class PdpReview extends StatelessWidget {
  const PdpReview({super.key, required this.r, this.last = false});
  final ({String name, String bought, String text, String photo}) r;
  final bool last;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.only(top: 18, bottom: last ? 0 : 18),
    decoration: BoxDecoration(border: last ? null : const Border(bottom: BorderSide(color: PdpC.line))),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            ClipOval(child: Image.asset(r.photo, width: 36, height: 36, fit: BoxFit.cover)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.name, style: man(14, c: PdpC.ink, w: FontWeight.w700)),
                  Text(r.bought, style: man(12)),
                ],
              ),
            ),
            const PdpStars(size: 11, gap: 3),
          ],
        ),
        const SizedBox(height: 12),
        Text(r.text, style: man(14, c: PdpC.ink)),
      ],
    ),
  );
}

const pdpReviews = [
  (name: 'Aditi', bought: 'Bought an iPhone 12, Nov 2026', text: 'Exactly as described. Packed well, and quick with answers.', photo: '$pdpA/rev_aditi.jpg'),
  (name: 'Kabir', bought: 'Bought AirPods, Oct 2026', text: 'Quick to accept and the bill was in the box.', photo: '$pdpA/rev_kabir.jpg'),
  (name: 'Tara', bought: 'Bought an iPad, Sep 2026', text: 'Battery was as shown. Smooth pickup too.', photo: '$pdpA/rev_tara.jpg'),
];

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
