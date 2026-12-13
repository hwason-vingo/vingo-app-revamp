import 'package:flutter/widgets.dart';

import '../../app/chrome.dart';
import '../../app/nav.dart';
import '../../app/types.dart';
import '../../assets/images.dart';
import '../../components/components.dart';
import '../../theme/theme.dart';
import 'data.dart';
import 'parts.dart';

/// Border drawn on top of a rounded tile (selection ring).
Widget _ring(double radius, double width, Color color) => Positioned.fill(
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: color, width: width),
          ),
        ),
      ),
    );

Widget _check(BuildContext context, {required double size, required double icon, required double left, required double top}) {
  final c = context.colors;
  return Positioned(
    left: left,
    top: top,
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: c.bgInverse, borderRadius: BorderRadius.circular(size / 2)),
      alignment: Alignment.center,
      child: VIcon('check', size: icon, color: c.iconInverse),
    ),
  );
}

// Figma "03 What brings you here" 13:107. NOTE: the Figma frame is at 21% opacity (looks like a
// leftover in the file); built at full opacity. Selection cards: buy / sell / both.
class IntentScreen extends StatefulWidget {
  const IntentScreen({super.key});
  @override
  State<IntentScreen> createState() => _IntentScreenState();
}

class _IntentScreenState extends State<IntentScreen> {
  UserIntent _intent = flow.intent;

  void _choose(UserIntent k) => setState(() {
        flow.intent = k;
        _intent = k;
      });

  @override
  Widget build(BuildContext context) {
    final nav = Nav.of(context);
    final c = context.colors;
    final ch = Chrome.of(context);
    return ScreenFrame(
      child: Stack(children: [
        ...stepHeader(context, step: 1, onBack: () => nav.go(S.login), onSkip: () => nav.go(S.interests)),
        heading(context,
            title: 'What brings you to Vingo?', subtitle: 'This only decides where you land. Switch any time from Profile.'),
        Positioned(
          left: 24,
          right: 24,
          top: ch.y(244),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: gapped(16, [
              for (final o in intentOptions)
                Tap(
                  onPress: () => _choose(o.key),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(Radii.xl),
                    child: Container(
                      height: 128,
                      color: c.bgPrimary,
                      child: Stack(children: [
                        Positioned(left: 20, top: 22, child: VText(o.title, variant: T.titleSmall)),
                        Positioned(
                          left: 20,
                          top: 52,
                          width: 190,
                          child: VText(o.body, variant: T.bodySmall, color: c.textSecondary),
                        ),
                        Positioned(
                          left: 234,
                          top: 8,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(Radii.lg),
                            child: Container(
                              width: 112,
                              height: 112,
                              color: c.surface(o.surface),
                              child: Stack(children: [
                                Positioned(left: 4, top: 20, child: MultiplyImage(o.art.$1.asset, width: 76, height: 85.5)),
                                Positioned(left: 48, top: 40, child: MultiplyImage(o.art.$2.asset, width: 64, height: 72)),
                              ]),
                            ),
                          ),
                        ),
                        if (o.key == _intent) _check(context, size: 24, icon: 14, left: 314, top: 16),
                        // border drawn on top (2px strong when selected, 1px default otherwise)
                        _ring(Radii.xl, o.key == _intent ? 2 : 1, o.key == _intent ? c.borderStrong : c.borderDefault),
                      ]),
                    ),
                  ),
                ),
            ]),
          ),
        ),
        bottomBlock(
          context,
          bottomEdge: 824,
          child: VButton(label: 'Continue', variant: ButtonVariant.dark, fullWidth: true, onPress: () => nav.go(S.interests)),
        ),
      ]),
    );
  }
}

/// Footer: "N picked" + Continue (Figma 13:225: 112 tall, top hairline).
Widget _pickFooter(BuildContext context,
    {required int count, required VoidCallback onContinue, required double height, required double textTop, required double btnTop}) {
  final c = context.colors;
  final bottom = Chrome.of(context).bottom;
  return Positioned(
    left: 0,
    right: 0,
    bottom: 0,
    height: height - 34 + bottom,
    child: Container(
      decoration: BoxDecoration(color: c.bgPrimary, border: Border(top: BorderSide(color: c.borderSubtle))),
      child: Stack(children: [
        Positioned(left: 24, top: textTop, child: VText('$count picked', variant: T.bodyMediumStrong)),
        Positioned(
          right: 24,
          top: btnTop,
          child: VButton(
            label: 'Continue',
            variant: ButtonVariant.dark,
            disabled: count < interestsMin,
            onPress: onContinue,
          ),
        ),
      ]),
    ),
  );
}

mixin _Selection<W extends StatefulWidget> on State<W> {
  List<String> picked = [...interestsPickedDefault];
  void toggle(String k) =>
      setState(() => picked = picked.contains(k) ? picked.where((x) => x != k).toList() : [...picked, k]);
}

// Figma "04 Pick interests" 13:156 (3D-object tiles, multi-select).
class InterestsScreen extends StatefulWidget {
  const InterestsScreen({super.key});
  @override
  State<InterestsScreen> createState() => _InterestsScreenState();
}

class _InterestsScreenState extends State<InterestsScreen> with _Selection {
  @override
  Widget build(BuildContext context) {
    final nav = Nav.of(context);
    final c = context.colors;
    final ch = Chrome.of(context);
    void go() => nav.go(S.area);
    return ScreenFrame(
      child: Stack(children: [
        ...stepHeader(context, step: 2, onBack: () => nav.go(S.intent), onSkip: go),
        heading(context, title: "Pick what you're into", subtitle: "We'll put these first on Explore. Choose 3 or more."),
        for (var i = 0; i < interests.length; i++)
          Positioned(
            left: 24.0 + (i % 3) * 122,
            top: ch.y(230.0 + (i ~/ 3) * 150),
            width: 110,
            child: Tap(
              onPress: () => toggle(interests[i].key),
              child: Column(children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(Radii.lg),
                  child: Container(
                    width: 110,
                    height: 104,
                    color: c.surface(interests[i].surface),
                    child: Stack(children: [
                      Positioned(left: 15, top: 6, child: MultiplyImage(interests[i].art.asset, width: 80, height: 90)),
                      if (picked.contains(interests[i].key)) _check(context, size: 22, icon: 12, left: 82, top: 6),
                      if (picked.contains(interests[i].key)) _ring(Radii.lg, 2, c.borderStrong),
                    ]),
                  ),
                ),
                const SizedBox(height: 8),
                VText(interests[i].label, variant: T.bodySmallStrong),
              ]),
            ),
          ),
        // "More" tile
        Positioned(
          left: 24.0 + 2 * 122,
          top: ch.y(230.0 + 2 * 150),
          width: 110,
          child: Column(children: [
            Container(
              width: 110,
              height: 104,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Radii.lg),
                border: Border.all(color: c.borderDefault),
              ),
              alignment: Alignment.center,
              child: VIcon('grid', size: 28, color: c.iconSecondary),
            ),
            const SizedBox(height: 8),
            const VText('More', variant: T.bodySmallStrong),
          ]),
        ),
        _pickFooter(context, count: picked.length, onContinue: go, height: 112, textTop: 29, btnTop: 13),
      ]),
    );
  }
}

// Figma "C · 03 Pick interests" 41:180 (variant C: photo tiles, brand selection ring, 2-segment progress).
class InterestsScreenC extends StatefulWidget {
  const InterestsScreenC({super.key});
  @override
  State<InterestsScreenC> createState() => _InterestsScreenCState();
}

class _InterestsScreenCState extends State<InterestsScreenC> with _Selection {
  @override
  Widget build(BuildContext context) {
    final nav = Nav.of(context);
    final c = context.colors;
    final ch = Chrome.of(context);
    void go() => nav.go(S.areaC);
    return ScreenFrame(
      child: Stack(children: [
        ...stepHeaderC(context, filled: 1, onBack: () => nav.go(S.loginC), onSkip: go),
        heading(context, title: "Pick what you're into", subtitle: "We'll put these first on Explore. Choose 3 or more."),
        for (var i = 0; i < interests.length; i++)
          Positioned(
            left: 24.0 + (i % 3) * 122,
            top: ch.y(208.0 + (i ~/ 3) * 146),
            width: 110,
            child: Tap(
              onPress: () => toggle(interests[i].key),
              child: Column(children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: SizedBox(
                    width: 110,
                    height: 110,
                    child: Stack(children: [
                      Img(interests[i].photo.asset, width: 110, height: 110, fit: BoxFit.cover),
                      if (picked.contains(interests[i].key)) _ring(20, 2.5, c.borderBrand),
                      if (picked.contains(interests[i].key)) _check(context, size: 22, icon: 12, left: 82, top: 6),
                    ]),
                  ),
                ),
                const SizedBox(height: 8),
                VText(interests[i].label, variant: T.bodySmallStrong),
              ]),
            ),
          ),
        Positioned(
          left: 24.0 + 2 * 122,
          top: ch.y(208.0 + 2 * 146),
          width: 110,
          child: Column(children: [
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(color: c.bgSecondary, borderRadius: BorderRadius.circular(20)),
              alignment: Alignment.center,
              child: VIcon('grid', size: 24, color: c.iconSecondary),
            ),
            const SizedBox(height: 8),
            const VText('More', variant: T.bodySmallStrong),
          ]),
        ),
        _pickFooter(context, count: picked.length, onContinue: go, height: 136, textTop: 37, btnTop: 23),
      ]),
    );
  }
}
