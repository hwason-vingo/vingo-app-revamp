import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';

import '../components/components.dart';
import '../theme/theme.dart';

/// Figma frames are 402 × 874 and include a drawn status bar + home indicator.
/// - Web preview: we draw them (fake chrome) so the frame matches Figma exactly.
/// - iOS / Android: the OS draws them; we only reserve the real safe-area insets.
const bool kFakeChrome = kIsWeb;

class Chrome {
  const Chrome({required this.fake, required this.top, required this.tabBar, required this.bottom});
  final bool fake;

  /// Space above content (status bar). 62 in Figma.
  final double top;

  /// Space the tab bar occupies at the bottom (83 in Figma).
  final double tabBar;

  /// Home-indicator zone for screens without a tab bar (34 in Figma).
  final double bottom;

  static Chrome of(BuildContext context) {
    final insets = MediaQuery.viewPaddingOf(context);
    return Chrome(
      fake: kFakeChrome,
      top: kFakeChrome ? VLayout.statusBarHeight : (insets.top > 20 ? insets.top : 20),
      tabBar: kFakeChrome ? VLayout.tabBarHeight : 49 + insets.bottom,
      bottom: kFakeChrome ? VLayout.homeIndicatorHeight : insets.bottom,
    );
  }

  /// Figma y measured from frame top (content below the 62px status bar) → real position.
  double y(double figmaY) => top + figmaY - VLayout.statusBarHeight;

  /// Distance from the bottom edge for an element whose Figma bottom edge is `figmaBottom`.
  double b(double figmaBottom) => bottom + (VLayout.frameHeight - VLayout.homeIndicatorHeight - figmaBottom);
}

/// Full-screen page wrapper: background + status bar + home indicator. Children fill the frame
/// and add `Chrome.of(context).top` / `.bottom` padding themselves where Figma content starts below the bar.
class ScreenFrame extends StatelessWidget {
  const ScreenFrame({
    super.key,
    required this.child,
    this.statusBar = StatusBarStyle.dark,
    this.background,
    this.homeIndicator = true,
  });
  final Widget child;
  final StatusBarStyle statusBar;
  final Color? background;

  /// Draw the home indicator (Figma frames without a tab bar). Default true.
  final bool homeIndicator;

  @override
  Widget build(BuildContext context) => ClipRect(
        child: ColoredBox(
          color: background ?? context.colors.bgPrimary,
          child: Stack(fit: StackFit.expand, children: [
            child,
            if (kFakeChrome)
              Positioned(top: 0, left: 0, right: 0, child: FakeStatusBar(style: statusBar)),
            if (kFakeChrome && homeIndicator) const Positioned(bottom: 0, left: 0, right: 0, child: HomeIndicator()),
          ]),
        ),
      );
}

/// Vertical scroll view without a scrollbar (RN `showsVerticalScrollIndicator={false}`),
/// with the platform's native overscroll (iOS bounce / Android stretch) like RN's ScrollView.
class VScroll extends StatelessWidget {
  const VScroll({super.key, required this.child, this.padding = EdgeInsets.zero, this.controller, this.horizontal = false, this.clip = true});
  final Widget child;
  final EdgeInsets padding;
  final ScrollController? controller;
  final bool horizontal;
  final bool clip;

  @override
  Widget build(BuildContext context) => ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: SingleChildScrollView(
          controller: controller,
          scrollDirection: horizontal ? Axis.horizontal : Axis.vertical,
          padding: padding,
          clipBehavior: clip ? Clip.hardEdge : Clip.none,
          child: child,
        ),
      );
}
