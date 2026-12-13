/// Figma: "Profile · buying, with switch" (18:2). Shared by both modes; the pill flips the mode.
library;

import 'package:flutter/widgets.dart';

import '../../app/chrome.dart';
import '../../app/nav.dart';
import '../../app/types.dart';
import '../../assets/images.dart';
import '../../components/components.dart';
import '../../theme/theme.dart';
import 'data.dart';

class _Tile extends StatelessWidget {
  const _Tile(this.label, this.object);
  final String label;
  final Object3d object;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: 171,
      height: 140,
      decoration: BoxDecoration(color: c.bgPrimary, borderRadius: BorderRadius.circular(Radii.xl), boxShadow: shadow(Elevation.card)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Radii.xl),
        child: ColoredBox(
          color: c.bgPrimary,
          child: Stack(alignment: Alignment.topCenter, children: [
            Padding(padding: const EdgeInsets.only(top: 4), child: MultiplyImage(object.asset, width: 84, height: 94.5)),
            Positioned(top: 106, child: VText(label, variant: T.bodyMediumStrong)),
          ]),
        ),
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final chrome = Chrome.of(context);
    final nav = Nav.of(context);
    final selling = nav.state.mode == Mode.selling;
    return Stack(fit: StackFit.expand, children: [
      VScroll(
        padding: EdgeInsets.only(top: chrome.top + 12, bottom: chrome.tabBar + 96, left: 24, right: 24),
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 354,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: gapped(20, [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const VText('Profile', variant: T.titleXL),
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.borderDefault)),
                  alignment: Alignment.center,
                  child: VIcon('bell', size: 20, color: c.iconPrimary),
                ),
              ]),
              const SellerCard(name: Profile.name, tagline: Profile.tagline, avatar: Avatar.arjun, stats: Profile.stats),
              const Row(children: [_Tile('Past purchases', Object3d.laptop), SizedBox(width: 12), _Tile('Saved searches', Object3d.phone)]),
              ClipRRect(
                borderRadius: BorderRadius.circular(Radii.xl),
                child: Container(
                  width: 354,
                  height: 112,
                  color: c.surfacePeach,
                  child: Stack(children: [
                    const Positioned(left: 20, top: 20, width: 220, child: VText(Profile.promoTitle, variant: T.bodyLargeStrong)),
                    Positioned(
                      left: 20,
                      top: 46,
                      width: 220,
                      child: VText(Profile.promoBody, variant: T.bodySmall, color: c.textSecondary),
                    ),
                    Positioned(left: 246, top: 4, child: MultiplyImage(Object3d.camera.asset, width: 100, height: 112.5)),
                  ]),
                ),
              ),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                for (final (icon, label) in Profile.rows) ListRow(label: label, iconName: icon),
              ]),
            ])),
          ),
        ),
      ),
      Positioned(
        left: 0,
        right: 0,
        bottom: chrome.tabBar + 20,
        child: Center(
          child: ModeSwitch(
            label: selling ? 'Switch to buying' : 'Switch to selling',
            onPress: () => nav.switchMode(selling ? Mode.buying : Mode.selling),
          ),
        ),
      ),
    ]);
  }
}
