import 'package:flutter/widgets.dart';

import 'tokens.dart';

export 'tokens.dart';

enum Scheme { light, dark }

/// Theme scope (light / dark Vingo tokens). Nestable: the Home header pins its own scheme.
class VTheme extends InheritedWidget {
  const VTheme({super.key, required this.scheme, required this.setScheme, required super.child});

  final Scheme scheme;
  final ValueChanged<Scheme> setScheme;

  VColors get colors => scheme == Scheme.dark ? darkColors : lightColors;
  bool get isDark => scheme == Scheme.dark;

  static VTheme of(BuildContext context) {
    final t = context.dependOnInheritedWidgetOfExactType<VTheme>();
    assert(t != null, 'VTheme.of() called outside a ThemeProvider');
    return t!;
  }

  @override
  bool updateShouldNotify(VTheme old) => old.scheme != scheme;
}

/// Owns the scheme state. `initial` null → follow the system brightness at launch.
class ThemeProvider extends StatefulWidget {
  const ThemeProvider({super.key, this.initial, required this.child});
  final Scheme? initial;
  final Widget child;

  @override
  State<ThemeProvider> createState() => _ThemeProviderState();
}

class _ThemeProviderState extends State<ThemeProvider> {
  Scheme? _scheme;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scheme ??= widget.initial ??
        (MediaQuery.platformBrightnessOf(context) == Brightness.dark ? Scheme.dark : Scheme.light);
  }

  @override
  Widget build(BuildContext context) =>
      VTheme(scheme: _scheme!, setScheme: (s) => setState(() => _scheme = s), child: widget.child);
}

extension VThemeX on BuildContext {
  VColors get colors => VTheme.of(this).colors;
}
