import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';

import '../theme.dart';
import 'primitives.dart';

/// Web preview = an iPhone 16 Pro: 402 × 874 points, 62 pt status bar (dynamic island) and a
/// 34 pt home-indicator inset, so layouts get exactly the safe areas they get on the device.
/// On iOS / Android this is a pass-through and the real safe areas apply.
class DeviceFrame extends StatelessWidget {
  const DeviceFrame({super.key, required this.child, this.bare = false});
  final Widget child;
  final bool bare;

  static const top = 62.0, bottom = 34.0;

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) return child;
    final size = MediaQuery.sizeOf(context);
    // Opened in a phone's browser (or added to its Home Screen): fill the real screen, no frame.
    if (!bare && size.shortestSide < 500) return child;
    final scale = [1.0, (size.height - 40) / VFrame.height, (size.width - 40) / VFrame.width].reduce((a, b) => a < b ? a : b);
    final screen = SizedBox(
      width: VFrame.width,
      height: VFrame.height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(bare ? 0 : 55),
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(
            size: const Size(VFrame.width, VFrame.height),
            padding: const EdgeInsets.only(top: top, bottom: bottom),
            viewPadding: const EdgeInsets.only(top: top, bottom: bottom),
          ),
          child: Stack(
            children: [
              Positioned.fill(child: child),
              const Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: top,
                child: IgnorePointer(child: _StatusBar()),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 8,
                child: IgnorePointer(
                  child: Center(
                    child: Container(
                      width: 139,
                      height: 5,
                      decoration: BoxDecoration(color: VC.ink, borderRadius: BorderRadius.circular(100)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (bare) return Align(alignment: Alignment.topLeft, child: screen);
    return ColoredBox(
      color: VTheme.pick(const Color(0xFFE9E9EE), const Color(0xFF242428)), // web page around the phone (dark: night/200)
      child: Center(
        child: Transform.scale(
          scale: scale,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(55),
              boxShadow: const [
                BoxShadow(color: Color(0x2E000000), offset: Offset(0, 24), blurRadius: 68),
                BoxShadow(color: Color(0xFF111111), spreadRadius: 11),
              ],
            ),
            child: screen,
          ),
        ),
      ),
    );
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar();

  @override
  Widget build(BuildContext context) {
    // Status bar text turns white in dark mode; the icons are recoloured to match (null = as drawn).
    final icons = VTheme.dark ? VC.ink : null;
    return Stack(
      children: [
        // Dynamic island
        Positioned(
          top: 11,
          left: (VFrame.width - 126) / 2,
          width: 126,
          height: 37,
          child: DecoratedBox(
            decoration: BoxDecoration(color: const Color(0xFF000000), borderRadius: BorderRadius.circular(20)),
          ),
        ),
        Positioned(
          left: 0,
          top: 0,
          width: 150,
          height: 59,
          child: Center(child: Text('9:41', style: VFont.pjs(17, FontWeight.w600, VC.ink))),
        ),
        Positioned(
          right: 0,
          top: 0,
          width: 150,
          height: 59,
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                VSvg('assets/vingo/header/sys_signal.svg', width: 18, height: 12, color: icons),
                const SizedBox(width: 6),
                VSvg('assets/vingo/header/sys_wifi.svg', width: 16, height: 12, color: icons),
                const SizedBox(width: 6),
                VSvg('assets/vingo/header/sys_battery.svg', width: 26, height: 13, color: icons),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
