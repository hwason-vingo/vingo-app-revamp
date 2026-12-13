// Figma: "Trust card" (15:322) — 354x148 white card, copy + Learn how button + watch illustration + verified icon.
import 'package:flutter/widgets.dart';

import '../../assets/images.dart';
import '../../components/components.dart';
import '../../theme/theme.dart';

class TrustCard extends StatelessWidget {
  const TrustCard({super.key, this.onPress});
  final VoidCallback? onPress;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: 354,
      height: 148,
      decoration: BoxDecoration(color: c.bgPrimary, borderRadius: BorderRadius.circular(Radii.xl), boxShadow: shadow(Elevation.card)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Radii.xl),
        child: ColoredBox(
          color: c.bgPrimary,
          child: Stack(children: [
            const Positioned(
              left: 24,
              top: 24,
              width: 200,
              child: VText('Every item is re-verified by Vingo before it ships', variant: T.bodyLargeStrong),
            ),
            Positioned(
              left: 24,
              top: 92,
              child: VButton(label: 'Learn how', variant: ButtonVariant.tertiary, size: ButtonSize.small, onPress: onPress),
            ),
            Positioned(left: 228, top: 14, child: MultiplyImage(Object3d.watch.asset, width: 112, height: 126)),
            Positioned(left: 300, top: 96, child: VIcon('verified', size: 28, color: c.iconBrand)),
          ]),
        ),
      ),
    );
  }
}
