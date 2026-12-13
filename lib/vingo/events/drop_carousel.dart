import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../widgets/primitives.dart';
import 'drop_card.dart';
import 'events_data.dart';
import 'events_ui.dart';

/// "Drops of this week": title row + coverflow carousel (Figma 1553:30040 / 1558:30138, frame
/// y 288 → 750, i.e. body y 11 → 473).
///
/// Geometry from Figma: the centre card is 260 × 367.467 at x 71; neighbours are the same card at
/// 211 / 260 = 0.8115 scale with their centres ±249.5 px away (x −154 and 345), so they sit 35 px
/// lower at the top (377 vs 342) and peek in from both edges. Scale and photo parallax follow the
/// drag continuously; release snaps to a page with a selection haptic.
class DropsOfTheWeek extends StatefulWidget {
  const DropsOfTheWeek({
    super.key,
    required this.drops,
    required this.clock,
    required this.reminded,
    required this.onBell,
    required this.onOpen,
  });
  final List<Drop> drops;
  final EventsClock clock;
  final Set<String> reminded;
  final ValueChanged<Drop> onBell, onOpen;

  @override
  State<DropsOfTheWeek> createState() => _DropsOfTheWeekState();
}

class _DropsOfTheWeekState extends State<DropsOfTheWeek> {
  static const _pitch = 249.5; // centre-to-centre distance of neighbouring cards
  static const _sideScale = 211 / DropCard.w; // 0.8115
  static const _cardTop = 342.094 - 326; // card top inside the carousel band (band starts under the 38 px title row)
  static const _band = 750 - 326.0; // title row bottom (288 + 38) → "Previous drops" header (750)

  PageController? _pc;
  int _page = kInitialDrop;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final fraction = _pitch / MediaQuery.sizeOf(context).width;
    if (_pc == null || (_pc!.viewportFraction - fraction).abs() > 1e-4) {
      final old = _pc;
      _pc = PageController(viewportFraction: fraction, initialPage: _page);
      if (old != null) WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    }
  }

  @override
  void dispose() {
    _pc?.dispose();
    super.dispose();
  }

  void _goTo(int i) => _pc!.animateToPage(i, duration: const Duration(milliseconds: 520), curve: VMotion.out);

  void _next() => _goTo((_page + 1) % widget.drops.length);

  double get _pageValue {
    final pc = _pc!;
    if (pc.hasClients && pc.position.hasContentDimensions && pc.position.hasPixels) return pc.page ?? _page.toDouble();
    return _page.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final pc = _pc!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 38,
          child: SectionHeader(
            title: 'Drops of this week',
            trailing: ArrowButton(onTap: _next),
          ),
        ),
        SizedBox(
          height: _band,
          child: ScrollConfiguration(
            // Let a mouse drag the carousel too (web preview / desktop review).
            behavior: ScrollConfiguration.of(context).copyWith(dragDevices: PointerDeviceKind.values.toSet(), scrollbars: false),
            child: PageView.builder(
              controller: pc,
              clipBehavior: Clip.none,
              physics: const PageScrollPhysics(parent: BouncingScrollPhysics()),
              itemCount: widget.drops.length,
              onPageChanged: (i) {
                _page = i;
                HapticFeedback.selectionClick();
              },
              itemBuilder: (_, i) => AnimatedBuilder(
                animation: pc,
                builder: (_, _) {
                  final d = i - _pageValue; // signed distance from the centre, in pages
                  final a = d.abs().clamp(0.0, 1.0);
                  final scale = 1 - (1 - _sideScale) * a;
                  final fade = (2 - d.abs()).clamp(0.0, 1.0); // cards beyond the neighbours fade out
                  final centred = d.abs() < .5;
                  final drop = widget.drops[i];
                  Widget card = DropCard(
                    drop: drop,
                    clock: widget.clock,
                    parallax: d,
                    reminded: widget.reminded.contains(drop.id),
                    onBell: () => widget.onBell(drop),
                    onBid: () => widget.onOpen(drop),
                  );
                  if (fade < 1) card = Opacity(opacity: fade, child: card);
                  return Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(top: _cardTop),
                      child: OverflowBox(
                        minWidth: DropCard.w,
                        maxWidth: DropCard.w,
                        minHeight: DropCard.h,
                        maxHeight: DropCard.h,
                        child: Transform.scale(
                          scale: scale,
                          child: Pressable(
                            scale: 0.98,
                            haptic: !centred,
                            onTap: () {
                              if (!centred) return _goTo(i);
                              if (isLive(drop, widget.clock)) widget.onOpen(drop);
                            },
                            child: card,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}
