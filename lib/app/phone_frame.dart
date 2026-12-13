import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';

import '../theme/theme.dart';

/// Web preview: the app is shown inside a 402 × 874 device frame (the exact size of every
/// Figma frame), scaled down to fit short windows. `?bare=1` removes the bezel (used by
/// tool/shot.mjs for pixel diffs). `side` is rendered outside the device (top-left of page).
/// iOS / Android: pass-through so the app fills the real screen.
class PhoneFrame extends StatelessWidget {
  const PhoneFrame({super.key, required this.child, this.side, this.bare = false});
  final Widget child;
  final Widget? side;
  final bool bare;

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) return child;
    final size = MediaQuery.sizeOf(context);
    final scale = [1.0, (size.height - 32) / VLayout.frameHeight, (size.width - 32) / VLayout.frameWidth]
        .reduce((a, b) => a < b ? a : b);
    final device = Container(
      width: VLayout.frameWidth,
      height: VLayout.frameHeight,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: bare ? null : BorderRadius.circular(48),
      ),
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(
          size: const Size(VLayout.frameWidth, VLayout.frameHeight),
          padding: EdgeInsets.zero,
          viewPadding: EdgeInsets.zero,
        ),
        child: child,
      ),
    );
    return ColoredBox(
      color: bare ? const Color(0xFFFFFFFF) : const Color(0xFFE9E9EE),
      child: Stack(children: [
        Center(
          child: Transform.scale(
            scale: scale,
            child: bare
                ? device
                : DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(48),
                      boxShadow: const [
                        BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.18), offset: Offset(0, 24), blurRadius: 68.4),
                        BoxShadow(color: Color(0xFF111111), spreadRadius: 10),
                      ],
                    ),
                    child: device,
                  ),
          ),
        ),
        if (!bare && side != null) Positioned(top: 12, left: 12, child: side!),
      ]),
    );
  }
}
