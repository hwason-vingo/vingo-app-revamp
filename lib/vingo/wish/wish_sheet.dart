import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/physics.dart' show SpringDescription, SpringSimulation;
import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../widgets/primitives.dart';
import 'wish_style.dart';

/// One match in the results sheet (Figma "Wish · Orb · 11 Sheet · Match 1" 2972:9324, cards 300 × 440).
class WishMatch {
  const WishMatch(this.label, this.match, this.title, this.sub, this.price, this.condition, this.desc, this.image);
  final String label, match, title, sub, price, condition, desc, image;
}

const kWishMatches = [
  WishMatch('Best match', '96%', 'PS5 Disc Edition', 'with 2 DualSense controllers', '₹32,500', 'Like new',
      'Like new, barely used. Comes with both DualSense controllers and the original box.', 'assets/vingo/wish/card_1.jpg'),
  WishMatch('Nearest', '93%', 'PS5 Slim Disc', 'with 2 DualSense · 1 TB', '₹34,000', 'Like new',
      'Slim 1 TB, like new. Two controllers included. Seller can meet near Indiranagar metro.', 'assets/vingo/wish/card_2.jpg'),
  WishMatch('Best condition', '90%', 'PS5 Disc 825 GB', 'with 2 DualSense controllers', '₹33,800', 'Good',
      'Good condition with light wear. Two controllers, all cables and the original box.', 'assets/vingo/wish/card_3.jpg'),
  WishMatch('Just listed', '87%', 'PS5 Digital', 'with 2 DualSense controllers', '₹29,900', 'Good',
      'Digital edition at the lowest price nearby. Two controllers, works perfectly.', 'assets/vingo/wish/card_4.jpg'),
  WishMatch('Lowest price', '82%', 'PS5 Disc', 'with 2 controllers', '₹34,900', 'Fair',
      'Fair condition with visible scuffs. Two controllers, priced to sell this week.', 'assets/vingo/wish/card_5.jpg'),
];

/// The results sheet: rises over the whole app (nav included) while the ball opens into the
/// gradient. Closes with the X, a swipe down, a tap above it or system back; the Wish hub then
/// brings the prompt back with the wish still typed.
class WishSheetRoute extends PopupRoute<void> {
  WishSheetRoute({required this.wish, this.initialPage = 0, this.loaded = false, this.holdLoading = false});
  final String wish;
  final int initialPage;

  /// QA: skip the loading skeleton.
  final bool loaded;

  /// QA: stay on the loading skeleton.
  final bool holdLoading;

  @override
  Color? get barrierColor => null;
  @override
  bool get barrierDismissible => false;
  @override
  String? get barrierLabel => null;
  @override
  Duration get transitionDuration => const Duration(milliseconds: 600);
  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 380);

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) =>
      _WishSheet(route: this);
}

class _WishSheet extends StatefulWidget {
  const _WishSheet({required this.route});
  final WishSheetRoute route;

  @override
  State<_WishSheet> createState() => _WishSheetState();
}

class _WishSheetState extends State<_WishSheet> with TickerProviderStateMixin {
  /// Skeleton → content (Figma: content from 0.85 s after the sheet starts, skeleton gone by 1.35 s).
  late final AnimationController _load = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1350),
    value: widget.route.loaded ? 1 : 0,
  );
  late final AnimationController _drag = AnimationController.unbounded(vsync: this);
  late final PageController _pages = PageController(viewportFraction: 312 / VFrame.width, initialPage: widget.route.initialPage);
  late final ValueNotifier<double> _page = ValueNotifier(widget.route.initialPage.toDouble());
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    if (!widget.route.loaded && !widget.route.holdLoading) _load.forward();
    _pages.addListener(() => _page.value = _pages.page ?? _page.value);
  }

  @override
  void dispose() {
    _load.dispose();
    _drag.dispose();
    _pages.dispose();
    _page.dispose();
    super.dispose();
  }

  void _close() {
    if (_closing) return;
    _closing = true;
    Navigator.of(context).maybePop();
  }

  void _dragEnd(DragEndDetails d) {
    final v = d.primaryVelocity ?? 0;
    if (_drag.value > 120 || v > 700) {
      _close();
    } else {
      _drag.animateWith(SpringSimulation(const SpringDescription(mass: 1, stiffness: 420, damping: 32), _drag.value, 0, v / 1000));
    }
  }

  @override
  Widget build(BuildContext context) {
    final route = ModalRoute.of(context)!;
    final mq = MediaQuery.of(context);
    final top = mq.padding.top + 9; // Figma: sheet top at 56 on a 47 px status bar
    final h = mq.size.height - top;
    return AnimatedBuilder(
      animation: Listenable.merge([route.animation, _drag]),
      builder: (context, child) {
        final a = route.animation!.value;
        final rise = route.animation!.status == AnimationStatus.reverse ? Curves.easeIn.transform(a) : WishT.sheet.transform(a);
        final dy = (1 - rise) * h + math.max(0.0, _drag.value) + math.min(0.0, _drag.value) * 0.15;
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _close,
                child: ColoredBox(color: WishC.scrim.withValues(alpha: WishC.scrim.a * a.clamp(0.0, 1.0))),
              ),
            ),
            Positioned(left: 0, right: 0, top: top + dy, height: h, child: child!),
          ],
        );
      },
      child: GestureDetector(
        onVerticalDragUpdate: (d) => _drag.value += d.delta.dy,
        onVerticalDragEnd: _dragEnd,
        child: _sheet(h),
      ),
    );
  }

  Widget _sheet(double h) {
    final dark = VTheme.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [BoxShadow(color: WishC.sheetShadow, offset: const Offset(0, -8), blurRadius: 30)],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: AnimatedBuilder(
          animation: Listenable.merge([_load, _page]),
          builder: (context, _) {
            final c = WishT.p(_load.value * 1350, (850, 1350), WishT.soft);
            final page = _page.value;
            final tints = WishC.tints;
            return Stack(
              children: [
                Positioned.fill(child: ColoredBox(color: WishC.sheetBase)),
                for (var i = 0; i < tints.length; i++)
                  if (c * (1 - (page - i).abs()).clamp(0.0, 1.0) > 0)
                    Positioned.fill(
                      child: Opacity(
                        opacity: c * (1 - (page - i).abs()).clamp(0.0, 1.0),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: tints[i],
                              stops: const [0, 0.55, 1],
                            ),
                          ),
                        ),
                      ),
                    ),
                // Sheen behind the carousel.
                Positioned(
                  left: -40,
                  top: 140,
                  width: 480,
                  height: 420,
                  child: Opacity(
                    opacity: c,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(colors: [WishC.sheen, WishC.sheen.withValues(alpha: 0)]),
                      ),
                    ),
                  ),
                ),
                if (c < 1) Positioned.fill(child: Opacity(opacity: 1 - c, child: _Skeleton(h: h))),
                if (c > 0) ..._content(c, page, h),
                Positioned(left: 16, top: 16, child: _CloseButton(onTap: _close, dark: dark)),
              ],
            );
          },
        ),
      ),
    );
  }

  List<Widget> _content(double c, double page, double h) {
    final rise = 14 * (1 - c);
    final active = page.round().clamp(0, kWishMatches.length - 1);
    return [
      Positioned(
        left: 0,
        right: 0,
        top: 62 + rise,
        child: Opacity(
          opacity: c,
          child: Column(
            children: [
              Text('Your wish, granted', textAlign: TextAlign.center, style: VFont.pjs(24, FontWeight.w600, VC.ink, height: 1.2, ls: -0.48)),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 56),
                child: Text(
                  widget.route.wish,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: VFont.manrope(14, FontWeight.w500, VC.text2),
                ),
              ),
            ],
          ),
        ),
      ),
      Positioned(
        left: 0,
        right: 0,
        top: 146 + rise * 1.6,
        height: 440,
        child: Opacity(
          opacity: c,
          child: PageView.builder(
            controller: _pages,
            clipBehavior: Clip.none,
            itemCount: kWishMatches.length,
            itemBuilder: (_, i) => Center(child: _MatchCard(m: kWishMatches[i])),
          ),
        ),
      ),
      // Dots.
      Positioned(
        left: 0,
        right: 0,
        top: 606,
        height: 6,
        child: Opacity(
          opacity: c,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < kWishMatches.length; i++)
                Container(
                  width: 6,
                  height: 6,
                  margin: EdgeInsets.only(left: i == 0 ? 0 : 7),
                  decoration: BoxDecoration(
                    color: VC.ink.withValues(alpha: 0.2 + 0.65 * (1 - (page - i).abs()).clamp(0.0, 1.0)),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
            ],
          ),
        ),
      ),
      // Description, cross-fading with the swipe.
      Positioned(
        left: 48,
        right: 48,
        top: 630,
        child: Opacity(
          opacity: c,
          child: Stack(
            children: [
              for (var i = 0; i < kWishMatches.length; i++)
                if ((page - i).abs() < 1)
                  Opacity(
                    opacity: (1 - (page - i).abs()).clamp(0.0, 1.0),
                    child: SizedBox(
                      width: double.infinity,
                      child: Text(
                        kWishMatches[i].desc,
                        textAlign: TextAlign.center,
                        style: VFont.manrope(14, FontWeight.w500, VC.text2),
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
      Positioned(
        left: 24,
        right: 24,
        bottom: math.max(34.0, h - 784),
        height: 56,
        child: Opacity(
          opacity: c,
          child: _GlassButton(label: 'View deal', semantic: kWishMatches[active].title),
        ),
      ),
    ];
  }
}

/// Loading skeleton (Figma frame 10 "Sheet loading" 2972:9128).
class _Skeleton extends StatelessWidget {
  const _Skeleton({required this.h});
  final double h;

  @override
  Widget build(BuildContext context) {
    final col = WishC.skeleton;
    Widget r(double l, double t, double w, double hh, double rad) => Positioned(
      left: l,
      top: t,
      width: w,
      height: hh,
      child: DecoratedBox(decoration: BoxDecoration(color: col, borderRadius: BorderRadius.circular(rad))),
    );
    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        r(111, 66, 180, 22, 11),
        r(121, 100, 160, 14, 7),
        r(51, 146, 300, 440, 28),
        r(363, 166, 300, 400, 28),
        r(-261, 166, 300, 400, 28),
        r(171, 606, 60, 6, 3),
        r(56, 634, 290, 12, 6),
        r(86, 654, 230, 12, 6),
        Positioned(
          left: 24,
          right: 24,
          bottom: math.max(34.0, h - 784),
          height: 56,
          child: DecoratedBox(decoration: BoxDecoration(color: col, borderRadius: BorderRadius.circular(28))),
        ),
      ],
    );
  }
}

class _MatchCard extends StatelessWidget {
  const _MatchCard({required this.m});
  final WishMatch m;

  @override
  Widget build(BuildContext context) {
    final photo = Image.asset(m.image, fit: BoxFit.cover, width: 300, height: 440);
    return Container(
      width: 300,
      height: 440,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: [BoxShadow(color: WishC.cardShadow, offset: const Offset(0, 20), blurRadius: 44)],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            photo,
            // Progressive blur: the photo blurs (13) toward the bottom, under the text.
            ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (r) => const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x00FFFFFF), Color(0x00FFFFFF), Color(0xFFFFFFFF)],
                stops: [0, 0.55, 0.82],
              ).createShader(r),
              child: ImageFiltered(imageFilter: ui.ImageFilter.blur(sigmaX: 13, sigmaY: 13, tileMode: TileMode.clamp), child: photo),
            ),
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: WishC.tone,
                    stops: WishC.toneStops,
                  ),
                ),
              ),
            ),
            Positioned(left: 14, top: 14, child: _Chip(m.label)),
            Positioned(right: 14, top: 14, child: _Chip(m.match, minWidth: 54)),
            Positioned(
              left: 0,
              right: 0,
              top: 342,
              child: Column(
                children: [
                  Text(m.title, textAlign: TextAlign.center, style: VFont.onest(18, FontWeight.w600, VC.onColour)),
                  const SizedBox(height: 2),
                  Text(m.sub, textAlign: TextAlign.center, style: VFont.manrope(14, FontWeight.w500, const Color(0xCCFFFFFF))),
                  const SizedBox(height: 12),
                  Text('${m.price}  ·  ${m.condition}', textAlign: TextAlign.center, style: VFont.manrope(14, FontWeight.w700, const Color(0xF2FFFFFF))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.text, {this.minWidth = 0});
  final String text;
  final double minWidth;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(14),
    child: BackdropFilter(
      filter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
      child: Container(
        height: 28,
        constraints: BoxConstraints(minWidth: minWidth),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        color: WishC.cardChip,
        child: Text(text, style: VFont.manrope(12, FontWeight.w700, VC.onColour)),
      ),
    ),
  );
}

class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.onTap, required this.dark});
  final VoidCallback onTap;
  final bool dark;

  @override
  Widget build(BuildContext context) => Pressable(
    scale: 0.9,
    onTap: onTap,
    child: Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: VTheme.pick(const Color(0xB3FFFFFF), const Color(0xCC1C1C21)),
        shape: BoxShape.circle,
        border: Border.all(color: WishC.glassRim),
        boxShadow: [BoxShadow(color: VTheme.pick(const Color(0x1F7A6BB8), const Color(0x66000000)), offset: const Offset(0, 4), blurRadius: 6)],
      ),
      alignment: Alignment.center,
      child: CustomPaint(size: const Size(14, 14), painter: _XPainter(VC.ink)),
    ),
  );
}

class _XPainter extends CustomPainter {
  _XPainter(this.c);
  final Color c;
  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = c
      ..strokeWidth = 1.75
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(2, 2), Offset(s.width - 2, s.height - 2), p);
    canvas.drawLine(Offset(s.width - 2, 2), Offset(2, s.height - 2), p);
  }

  @override
  bool shouldRepaint(_XPainter old) => old.c != c;
}

/// Figma "View deal": 56 px glass pill (Glass/Floating), Label/Button.
class _GlassButton extends StatelessWidget {
  const _GlassButton({required this.label, required this.semantic});
  final String label, semantic;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '$label: $semantic',
    child: Pressable(
      onTap: () {},
      child: DecoratedBox(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(28), boxShadow: WishC.glassShadow),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
            child: Container(
              decoration: BoxDecoration(
                color: WishC.glassFillStrong,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: WishC.glassRim),
              ),
              alignment: Alignment.center,
              child: Text(label, style: VFont.onest(16, FontWeight.w600, VC.ink)),
            ),
          ),
        ),
      ),
    ),
  );
}
