import 'package:flutter/widgets.dart';

import '../theme/theme.dart';
import '../ui/motion.dart';

/// Dimmed backdrop (token bg/scrim). Tap to dismiss.
class Scrim extends StatelessWidget {
  const Scrim({super.key, this.onPress, this.child});
  final VoidCallback? onPress;
  final Widget? child;

  @override
  Widget build(BuildContext context) => Stack(fit: StackFit.expand, children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onPress ?? () {},
          child: ColoredBox(color: context.colors.bgScrim),
        ),
        ?child,
      ]);
}

/// Bottom sheet (Figma "Sheet", radius/sheet 32 on top corners, Elevation/4).
/// Slides up on mount: 280 ms, ease-out cubic.
class BottomSheet extends StatefulWidget {
  const BottomSheet({super.key, required this.height, this.onDismiss, required this.child});
  final double height;
  final VoidCallback? onDismiss;
  final Widget child;

  @override
  State<BottomSheet> createState() => _BottomSheetState();
}

class _BottomSheetState extends State<BottomSheet> with SingleTickerProviderStateMixin {
  late final AnimationController _t =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 280))..forward();
  late final Animation<double> _y = CurvedAnimation(parent: _t, curve: const EaseOutCubicExact());

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scrim(
      onPress: widget.onDismiss,
      child: Stack(children: [
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: widget.height,
          child: AnimatedBuilder(
            animation: _y,
            builder: (context, child) =>
                Transform.translate(offset: Offset(0, widget.height * (1 - _y.value)), child: child),
            child: Container(
              decoration: BoxDecoration(
                color: c.bgPrimary,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(Radii.sheet)),
                boxShadow: shadow(Elevation.sheet),
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(Radii.sheet)),
                child: widget.child,
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
