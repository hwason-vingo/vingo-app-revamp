// Figma: "Won · on its way" 17:445 — stack page: item header, 5-step delivery timeline, payment row.
import 'package:flutter/widgets.dart';

import '../../app/chrome.dart';
import '../../app/nav.dart';
import '../../assets/images.dart';
import '../../components/components.dart';
import '../../theme/theme.dart';
import 'data.dart';

class _Marker extends StatelessWidget {
  const _Marker(this.state);
  final StepState state;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return switch (state) {
      StepState.done => Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(color: c.bgBrand, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: VIcon('check', size: 14, color: c.iconInverse),
        ),
      StepState.current => Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(color: c.bgPrimary, shape: BoxShape.circle, border: Border.all(color: c.bgBrand, width: 2)),
          alignment: Alignment.center,
          child: Container(width: 10, height: 10, decoration: BoxDecoration(color: c.bgBrand, shape: BoxShape.circle)),
        ),
      StepState.pending => Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(color: c.bgPrimary, shape: BoxShape.circle, border: Border.all(color: c.borderDefault, width: 2)),
        ),
    };
  }
}

class WonTrackingScreen extends StatelessWidget {
  const WonTrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final nav = Nav.of(context);
    final chrome = Chrome.of(context);
    final c = context.colors;
    const steps = Won.steps;

    return ScreenFrame(
      statusBar: StatusBarStyle.dark,
      homeIndicator: true,
      child: Stack(fit: StackFit.expand, children: [
        VScroll(
          padding: EdgeInsets.only(top: chrome.top + 12, left: 24, right: 24, bottom: chrome.bottom + 56 + 16 + 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: gapped(20, [
            Align(
              alignment: Alignment.centerLeft,
              child: Tap(
                semanticLabel: 'Back',
                hitSlop: 12,
                onPress: nav.back,
                child: VIcon('arrow-left', size: 22, color: c.iconPrimary),
              ),
            ),
            Row(children: [
              Img(Photo.camera.asset, width: 96, height: 96, radius: Radii.lg),
              const SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: gapped(4, [
                  const VBadge(type: BadgeType.deal, label: Won.badge),
                  const VText(Won.title, variant: T.titleSmall),
                  VText(Won.eta, variant: T.bodySmall, color: c.textSecondary),
                ])),
              ),
            ]),
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                for (var i = 0; i < steps.length; i++)
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Column(children: [
                      _Marker(steps[i].$3),
                      if (i < steps.length - 1)
                        Container(
                          width: 2,
                          height: 44,
                          color: steps[i + 1].$3 != StepState.pending ? c.bgBrand : c.bgTertiary,
                        ),
                    ]),
                    const SizedBox(width: 16),
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        VText(
                          steps[i].$1,
                          variant: steps[i].$3 == StepState.pending ? T.bodyMedium : T.bodyMediumStrong,
                          color: steps[i].$3 == StepState.pending ? c.textSecondary : c.textPrimary,
                        ),
                        const SizedBox(height: 2),
                        VText(steps[i].$2, variant: T.bodySmall, color: c.textSecondary),
                      ]),
                    ),
                  ]),
              ]),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(border: Border.all(color: c.borderDefault), borderRadius: BorderRadius.circular(Radii.lg)),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const VText(Won.paid, variant: T.bodyMediumStrong),
                  const SizedBox(height: 2),
                  VText(Won.paidNote, variant: T.captionRegular, color: c.textSecondary),
                ]),
                Tap(onPress: () {}, child: const VText('Receipt', variant: T.bodySmallStrong, underline: true)),
              ]),
            ),
          ])),
        ),
        Positioned(
          left: 24,
          right: 24,
          bottom: chrome.bottom + 16,
          child: const VButton(label: 'Message Priya', variant: ButtonVariant.secondary, size: ButtonSize.large, fullWidth: true),
        ),
      ]),
    );
  }
}
