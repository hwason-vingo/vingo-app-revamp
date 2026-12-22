import 'dart:ui' show ImageFilter;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTextField;
import 'package:flutter/services.dart' show TextInputAction;
import 'package:flutter/widgets.dart';

import '../shell/bottom_nav.dart';
import '../theme.dart';
import '../widgets/primitives.dart';
import 'category_data.dart';
import 'category_rail.dart';
import 'category_style.dart';
import 'filter_card.dart' show kCatLabel, kCatMeta;
import 'quick_chips.dart' show ChipFilter;
import 'quick_chips_search.dart';
import 'results_page.dart';

/// Figma "Pets" page (2470:216): 01 · Touch points (Live pets card 2471:218, Live pets sheet
/// 2471:219) and 02 · Flow (search "puppy" 2471:225 · Pets category 2471:370 · consent sheet open
/// 2471:315). Entering the pet flow — a pet search or the Pets category — shows the card first;
/// "View live pets" opens the consent sheet; only "Yes, I agree" opens the live pets listing.

const _kPetAssets = 'assets/vingo/pets';

CategoryDef get _pets => categoryNamed('Pets')!;

// Pets/Live pets sheet colours (2471:219) — light-only; dark (2744:242) icon tiles use the cyan
// sweep below. Grabber, divider, strokes and the policy link come from [CatC].
const _ruleTile = Color(0xFFE6F7F3);

/// Dark icon tile (2744:251): start/cyan → deep/cyan/950 → 900 → 700 at 106.7°, rim/cyan 12 % stroke.
const _ruleTileDark = CssGradient(
  angle: 106.7,
  colors: [Color(0xFF0C1B1E), Color(0xFF112830), Color(0xFF1A3F4F), Color(0xFF2A7497)],
  stops: [0.0808, 0.3323, 0.6258, 0.9192],
);

/// Search terms that are about live animals → the Live pets card leads the results.
const kPetTerms = {
  'pet', 'pets', 'puppy', 'puppies', 'dog', 'dogs', 'kitten', 'kittens', 'cat', 'cats', 'parrot', 'parrots',
  'bird', 'birds', 'rabbit', 'rabbits', 'bunny', 'hamster', 'hamsters', 'fish', 'turtle', 'guinea pig',
  'budgie', 'cockatiel', 'labrador', 'retriever', 'beagle', 'pug', 'persian', 'live animals',
};

bool isPetQuery(String q) {
  final s = q.trim().toLowerCase();
  if (s.isEmpty) return false;
  if (kPetTerms.contains(s)) return true;
  return s.split(RegExp(r'\s+')).any(kPetTerms.contains);
}

/// The whole flow behind the card CTA: consent sheet → (agree) live pets listing.
Future<void> openLivePets(BuildContext context) async {
  final agreed = await showLivePetsSheet(context);
  if (agreed == true && context.mounted) await pushPage(context, const LivePetsPage());
}

// ───────────────────────────── Pets/Live pets card ─────────────────────────────

/// Pets/Live pets card (2471:218): 370 × 384, radius 28; photo, tint wash, glass "Live pets" chip,
/// eyebrow + 30 px title, glass tags, CTA + care note.
///
/// Dark (2744:216): tint/pets under the photo, the wash plus the cyan sweep (scrim from the bottom
/// left, theme into the top right), a lit rim/cyan stroke (12 → 30 → 95 %), canvas-72 chip, eyebrow
/// in eyebrow/pets, solid bg/primary tags and the bg/action CTA.
class LivePetsCard extends StatelessWidget {
  const LivePetsCard({super.key});

  static const height = 384.0;

  @override
  Widget build(BuildContext context) {
    final c = _pets.colors;
    final dark = VTheme.dark;
    return SizedBox(
      height: height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            Positioned.fill(child: ColoredBox(color: VTheme.pick(VC.white, c.tint))),
            // Photo: 166.67 % × 128.21 % of the card at (−50 %, −25.64 %).
            Positioned.fill(
              child: LayoutBuilder(
                builder: (_, k) => Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    Positioned(
                      left: -0.5 * k.maxWidth,
                      top: -0.2564 * k.maxHeight,
                      width: 1.6667 * k.maxWidth,
                      height: 1.2821 * k.maxHeight,
                      child: Image.asset('$_kPetAssets/card_dog.png', fit: BoxFit.fill),
                    ),
                  ],
                ),
              ),
            ),
            // Wash · tint/pets 97 % → 93 % @52 → 45 % @68 → 0 % @82 (bottom → top).
            if (!dark)
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [c.tint.withValues(alpha: 0.97), c.tint.withValues(alpha: 0.93), c.tint.withValues(alpha: 0.45), c.tint.withValues(alpha: 0)],
                      stops: const [0, 0.52, 0.68, 0.82],
                    ),
                  ),
                ),
              )
            else ...[
              // Dark wash · tint/pets 100 → 96 @50 → 40 @62 → 0 @74 (bottom → top), then the sweep:
              // scrim/pets 95 → 55 → 0 % from the bottom left, theme/pets into the top right.
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [c.tint, c.tint.withValues(alpha: 0.96), c.tint.withValues(alpha: 0.4), c.tint.withValues(alpha: 0)],
                      stops: const [0, 0.5, 0.62, 0.74],
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: CssGradient(
                      angle: 59.97,
                      colors: [c.scrim.withValues(alpha: 0.95), c.scrim.withValues(alpha: 0.55), c.scrim.withValues(alpha: 0)],
                      stops: const [0, 0.2551, 0.4464],
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: CssGradient(angle: 133.94, colors: [c.theme.withValues(alpha: 0), c.theme], stops: const [0.5, 1]),
                  ),
                ),
              ),
            ],
            Positioned(
              left: 16,
              top: 16,
              child: _Glass(
                fill: VTheme.pick(VC.white.withValues(alpha: 0.8), const Color(0xB80F0F11)), // dark: veil/canvas-72
                padding: const EdgeInsets.fromLTRB(10, 6, 12, 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    VSvg('$_kPetAssets/paw.svg', size: 14, color: VC.ink),
                    const SizedBox(width: 6),
                    Text('Live pets', style: VFont.onest(12, FontWeight.w600, VC.ink, height: null)),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              top: 180,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'VERIFIED BREEDERS · 18+ ONLY',
                    style: VFont.onest(11, FontWeight.w600, VTheme.pick(VC.text2, c.eyebrow), height: null, ls: 0.44),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    width: 300,
                    child: Text('Meet your new best friend', style: VFont.pjs(30, FontWeight.w700, VC.ink, height: 36 / 30, ls: -0.6)),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      for (final (i, t) in const ['Puppies', 'Kittens', 'Birds', '+4'].indexed) ...[
                        if (i > 0) const SizedBox(width: 6),
                        _Glass(
                          fill: VC.white,
                          border: true,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          child: Text(t, style: VFont.geist(12, FontWeight.w500, VC.ink, height: 16 / 12)),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Pressable(
                        scale: 0.96,
                        onTap: () => openLivePets(context),
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(16, 11, 14, 11),
                          decoration: BoxDecoration(color: VTheme.pick(c.scrim, VC.ink), borderRadius: BorderRadius.circular(999)),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('View live pets', style: VFont.onest(14, FontWeight.w600, VC.white, height: null)),
                              const SizedBox(width: 6),
                              VSvg('$_kPetAssets/arrow_right.svg', size: 14, color: VTheme.pick(null, VC.white)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Pets need lifelong care. Please buy responsibly.',
                          style: VFont.manrope(12, FontWeight.w500, VC.slate700, height: 16 / 12),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Dark: the lit rim — rim/cyan 12 % → 30 % @55 → 95 % (top left → bottom right).
            if (dark)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: GradientRimPainter(
                      radius: 28,
                      gradient: CssGradient(
                        colors: [c.rim.withValues(alpha: 0.12), c.rim.withValues(alpha: 0.3), c.rim.withValues(alpha: 0.95)],
                        stops: const [0, 0.55, 1],
                      ),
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

class _Glass extends StatelessWidget {
  const _Glass({required this.child, required this.fill, required this.padding, this.border = false});
  final Widget child;
  final Color fill;
  final EdgeInsets padding;
  final bool border;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(999),
            border: border ? Border.all(color: VC.white) : null,
          ),
          child: child,
        ),
      ),
    );
  }
}

// ───────────────────────────── Pets/Live pets sheet ─────────────────────────────

/// Opens the consent sheet; resolves `true` on "Yes, I agree", `null` on Cancel / scrim / back.
/// Motion: the scrim fades in while the sheet rises 420 ms on the ease-out curve; it falls back
/// in 280 ms. Drag the sheet down to dismiss.
Future<bool?> showLivePetsSheet(BuildContext context) => Navigator.of(context).push<bool>(_LivePetsSheetRoute());

class _LivePetsSheetRoute extends PopupRoute<bool> {
  @override
  Color? get barrierColor => CatC.scrim;
  @override
  bool get barrierDismissible => true;
  @override
  String? get barrierLabel => 'Dismiss';
  @override
  Duration get transitionDuration => VMotion.slow;
  @override
  Duration get reverseTransitionDuration => VMotion.base;

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) =>
      const Align(alignment: Alignment.bottomCenter, child: LivePetsSheet());

  @override
  Widget buildTransitions(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) {
    final a = CurvedAnimation(parent: animation, curve: VMotion.out, reverseCurve: VMotion.inOut);
    return SlideTransition(position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(a), child: child);
  }
}

/// Pets/Live pets sheet (2471:219): white, 28 top radii, 36 × 5 grabber, header, divider, three
/// rules (44 icon tiles), note + policy link, "Yes, I agree" / Cancel (52 tall), 34 bottom.
class LivePetsSheet extends StatefulWidget {
  const LivePetsSheet({super.key});

  @override
  State<LivePetsSheet> createState() => _LivePetsSheetState();
}

class _LivePetsSheetState extends State<LivePetsSheet> {
  double _drag = 0;

  static const _rules = [
    ('paw', 'You’re 18+ and ready to care for a pet for its whole life: food, vet visits, time and space.'),
    ('verified', 'You’ll buy only from Vingo-verified breeders and sellers, and never resell or gift a pet without the new owner’s consent.'),
    ('health', 'You’ll meet the pet and check its vaccination and health records before you pay.'),
  ];

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final scrim = _pets.colors.scrim;
    return GestureDetector(
      onVerticalDragUpdate: (d) => setState(() => _drag = (_drag + d.delta.dy).clamp(0, 600)),
      onVerticalDragEnd: (d) {
        if (_drag > 120 || d.velocity.pixelsPerSecond.dy > 700) {
          Navigator.of(context).pop();
        } else {
          setState(() => _drag = 0);
        }
      },
      child: AnimatedContainer(
        duration: _drag == 0 ? VMotion.fast : Duration.zero,
        curve: VMotion.out,
        transform: Matrix4.translationValues(0, _drag, 0),
        width: VFrame.width,
        padding: EdgeInsets.only(bottom: bottom > 34 ? bottom : 34),
        decoration: BoxDecoration(
          color: CatC.sheet,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: VTheme.pick(null, VShadow.darkElevation4),
        ),
        child: CustomPaint(
          // Dark/Elevation 4: bright top hairline (transparent in light).
          foregroundPainter: TopEdgePainter(color: VEdge.floating, radius: const BorderRadius.vertical(top: Radius.circular(28))),
          child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 6),
              child: Center(
                child: Container(
                  width: 36,
                  height: 5,
                  decoration: BoxDecoration(color: CatC.grabber, borderRadius: BorderRadius.circular(3)),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Before you meet them…', style: VFont.pjs(22, FontWeight.w600, kCatLabel, height: 28 / 22)),
                  const SizedBox(height: 6),
                  Text(
                    'You’re about to see live animals. Please confirm that:',
                    style: VFont.manrope(14, FontWeight.w500, kCatMeta, height: 20 / 14),
                  ),
                ],
              ),
            ),
            SizedBox(height: 1, child: ColoredBox(color: CatC.divider)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Column(
                children: [
                  for (final (i, r) in _rules.indexed) ...[
                    if (i > 0) const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          alignment: Alignment.center,
                          decoration: VTheme.dark
                              ? BoxDecoration(
                                  gradient: _ruleTileDark,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: _pets.colors.rim.withValues(alpha: 0.12)),
                                )
                              : BoxDecoration(color: _ruleTile, borderRadius: BorderRadius.circular(14)),
                          child: VSvg('$_kPetAssets/${r.$1}.svg', size: 22, color: VTheme.pick(null, CatC.accent)),
                        ),
                        const SizedBox(width: 14),
                        Expanded(child: Text(r.$2, style: VFont.manrope(15, FontWeight.w500, kCatLabel, height: 21 / 15))),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'We may suspend accounts that break our animal-welfare rules.',
                    style: VFont.manrope(13, FontWeight.w400, kCatMeta, height: 18 / 13),
                  ),
                  const SizedBox(height: 12),
                  Pressable(
                    scale: 0.97,
                    onTap: () {},
                    child: Text('Read terms & animal-welfare policy', style: VFont.onest(14, FontWeight.w600, CatC.accent, height: null)),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Pressable(
                    scale: 0.98,
                    onTap: () => Navigator.of(context).pop(true),
                    child: Container(
                      height: 52,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: VTheme.pick(scrim, VC.ink), borderRadius: BorderRadius.circular(999)),
                      child: Text('Yes, I agree', style: VFont.onest(16, FontWeight.w600, VC.white, height: null)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Pressable(
                    scale: 0.98,
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      height: 52,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: CatC.secondaryFill,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: CatC.sheetStroke, width: 1.5),
                      ),
                      child: Text('Cancel', style: VFont.onest(16, FontWeight.w600, kCatLabel, height: null)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }
}

// ───────────────────────────── Live pets listing ─────────────────────────────

/// Shown only after "Yes, I agree": Pets › Live Animals results (Category/Results page, §05).
class LivePetsPage extends StatelessWidget {
  const LivePetsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final subs = _pets.subs;
    final i = subs.indexWhere((s) => s.label == 'Live Animals');
    return CategoryResultsPage(category: _pets, sub: i < 0 ? 0 : i);
  }
}

// ───────────────────────────── Search results ─────────────────────────────

/// Search · "puppy" · Live pets card (2471:225): pets-tint canvas (200, fades out), search field
/// (back · query · clear) at y 59, "Showing results for “q”" at y 135, the Live pets card at
/// y 177 for pet queries, then the "Related pet supplies" rail 28 below. Opened from the home
/// search bar; with no [query] the field is focused and empty.
///
/// Any other query shows the Quick chips search results ([ChipsSearchBody]); the optional
/// [chips], [hint], [scroll] and [openSheet] start it in a given state (debug deep links).
class SearchPage extends StatefulWidget {
  const SearchPage({super.key, this.query = '', this.chips, this.hint, this.scroll = 0, this.openSheet = false});
  final String query;
  final ChipFilter? chips;
  final bool? hint;
  final double scroll;
  final bool openSheet;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  late final _ctl = TextEditingController(text: widget.query);
  final _focus = FocusNode();
  late String _q = widget.query;

  @override
  void initState() {
    super.initState();
    if (widget.query.isEmpty) WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  @override
  void dispose() {
    _ctl.dispose();
    _focus.dispose();
    BottomNav.collapsed.value = false;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final pet = isPetQuery(_q);
    final c = _pets.colors;
    final q = _q.trim();
    final chips = q.isNotEmpty && !pet;
    return ColoredBox(
      color: VC.white,
      child: Stack(
        children: [
          if (chips)
            Positioned.fill(
              child: ChipsSearchBody(
                key: ValueKey(q.toLowerCase()),
                query: q,
                field: _field(context),
                initial: widget.chips,
                hint: widget.hint,
                initialScroll: widget.scroll,
                openSheet: widget.openSheet,
              ),
            ),
          if (!chips) Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 200,
            child: AnimatedOpacity(
              opacity: pet ? 1 : 0,
              duration: VMotion.theme,
              child: VTheme.dark
                  // Dark (2744:463): pets sweep scrim → tint 50 % → theme at 109.5°, fading into
                  // bg/primary 0 → 30 → 58 → 88 → 100 % (0 · 42 · 65 · 82 · 96 %).
                  ? DecoratedBox(
                      decoration: BoxDecoration(gradient: catGlow(c.scrim, c.tint, c.theme, mid: 0.5, angle: 109.53)),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              VC.white.withValues(alpha: 0),
                              VC.white.withValues(alpha: 0.3),
                              VC.white.withValues(alpha: 0.58),
                              VC.white.withValues(alpha: 0.88),
                              VC.white,
                            ],
                            stops: const [0, 0.42, 0.65, 0.82, 0.96],
                          ),
                        ),
                      ),
                    )
                  : DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [c.theme, c.theme.withValues(alpha: 0x8c / 255), c.theme.withValues(alpha: 0)],
                          stops: const [0, 0.55, 1],
                        ),
                      ),
                    ),
            ),
          ),
          if (!chips) Positioned.fill(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
              padding: EdgeInsets.only(top: pad.top + 12, bottom: 104 + pad.bottom),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: _field(context)),
                  if (q.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text('Showing results for “$q”', style: VFont.pjs(20, FontWeight.w600, kCatLabel, height: 1.25)),
                    ),
                    const SizedBox(height: 17),
                    if (pet) ...[
                      Entrance(
                        key: const ValueKey('live-pets-card'),
                        child: const Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: LivePetsCard()),
                      ),
                      const SizedBox(height: 28),
                      CategoryRail(rail: CatRailSpec('Related pet supplies', _pets.rails.first.items)),
                    ],
                  ],
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: BottomNav(
              active: NavTab.home,
              onChange: (_) => Navigator.of(context).popUntil((r) => r.isFirst),
              bottomInset: (pad.bottom - BottomNav.bottomGap).clamp(0, 100),
            ),
          ),
        ],
      ),
    );
  }

  /// Search field (2471:241): white pill 52 tall, 16 side padding, gap 12, search shadow.
  /// Dark (2744:465): header/search/bg, veil white-10 stroke, Dark/Elevation 2 + top hairline.
  Widget _field(BuildContext context) {
    final dark = VTheme.dark;
    final field = Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: CatC.field,
        borderRadius: BorderRadius.all(Radius.circular(999)),
        boxShadow: VShadow.search,
      ),
      // Inside stroke: drawn over the field so the layout keeps its 16 px padding.
      foregroundDecoration: dark
          ? BoxDecoration(border: Border.all(color: VEdge.photo), borderRadius: const BorderRadius.all(Radius.circular(999)))
          : null,
      child: Row(
        children: [
          Pressable(
            scale: 0.9,
            onTap: () => Navigator.of(context).maybePop(),
            child: VSvg('$_kPetAssets/arrow_left.svg', size: 20, color: VTheme.pick(null, kCatLabel)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: CupertinoTextField(
              controller: _ctl,
              focusNode: _focus,
              placeholder: 'Search for puppy, kitten, parrot…',
              placeholderStyle: VFont.pjs(15, FontWeight.w500, VC.text3),
              style: VFont.pjs(15, FontWeight.w500, kCatLabel),
              decoration: null,
              padding: EdgeInsets.zero,
              cursorColor: kCatLabel,
              textInputAction: TextInputAction.search,
              onChanged: (v) {
                // Live results once the term is a pet term; otherwise wait for submit.
                setState(() {
                  if (isPetQuery(v) || v.trim().isEmpty) _q = v;
                });
              },
              onSubmitted: (v) => setState(() => _q = v),
            ),
          ),
          if (_ctl.text.isNotEmpty) ...[
            const SizedBox(width: 12),
            Pressable(
              scale: 0.9,
              onTap: () => setState(() {
                _ctl.clear();
                _q = '';
                _focus.requestFocus();
              }),
              child: VSvg('$_kPetAssets/close.svg', size: 18, color: VTheme.pick(null, CatC.iconSecondary)),
            ),
          ],
        ],
      ),
    );
    if (!dark) return field;
    return CustomPaint(foregroundPainter: TopEdgePainter(color: VEdge.search, radius: BorderRadius.circular(999)), child: field);
  }
}
