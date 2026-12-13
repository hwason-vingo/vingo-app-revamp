import 'package:flutter/widgets.dart';

import '../components/components.dart';
import 'types.dart';

/// Navigation state. `base` = onboarding / tab screen id, `stack` = pushed pages, `layer` = sheet/overlay.
@immutable
class NavState {
  const NavState({required this.base, this.stack = const [], this.layer, this.mode = Mode.buying, this.tab = TabId.explore});
  final String base;
  final List<String> stack;
  final String? layer;
  final Mode mode;
  final TabId tab;

  NavState copyWith({String? base, List<String>? stack, String? layer, bool clearLayer = false, Mode? mode, TabId? tab}) =>
      NavState(
        base: base ?? this.base,
        stack: stack ?? this.stack,
        layer: clearLayer ? null : (layer ?? this.layer),
        mode: mode ?? this.mode,
        tab: tab ?? this.tab,
      );
}

typedef ScreenLookup = ScreenDef? Function(String id);

/// Tiny deterministic navigator (no routes) so the gallery can open ANY screen directly.
class NavController extends ChangeNotifier {
  NavController({required this.lookup, required String initial}) : _state = _seed(initial, lookup);

  final ScreenLookup lookup;
  NavState _state;
  NavState get state => _state;

  void _set(NavState s) {
    _state = s;
    notifyListeners();
  }

  /// Push a page (kind stack), open a sheet/overlay, or switch tab / onboarding step by id.
  void go(String id) {
    final d = lookup(id);
    if (d == null) return;
    final s = _state;
    switch (d.kind) {
      case ScreenKind.onboarding:
        _set(s.copyWith(base: id, stack: const [], clearLayer: true));
      case ScreenKind.tab:
        _set(s.copyWith(base: id, stack: const [], clearLayer: true, mode: d.mode ?? s.mode, tab: d.tab ?? s.tab));
      case ScreenKind.stack:
        _set(s.copyWith(stack: [...s.stack, id], clearLayer: true));
      case ScreenKind.sheet:
      case ScreenKind.overlay:
        _set(s.copyWith(layer: id));
    }
  }

  void back() {
    final s = _state;
    _set(s.layer != null
        ? s.copyWith(clearLayer: true)
        : s.copyWith(stack: s.stack.isEmpty ? const [] : s.stack.sublist(0, s.stack.length - 1)));
  }

  /// Close sheet/overlay only.
  void closeLayer() => _set(_state.copyWith(clearLayer: true));

  /// Switch tab inside the current mode (keeps mode).
  void goTab(TabId tab) => _set(_state.copyWith(base: S.forTab(tab), tab: tab, stack: const [], clearLayer: true));

  void setMode(Mode m) => _set(_state.copyWith(mode: m));

  /// Switch mode AND land on that mode's first tab (Explore / Today).
  void switchMode(Mode m) => _set(_state.copyWith(
        mode: m,
        stack: const [],
        clearLayer: true,
        base: m == Mode.buying ? S.explore : S.today,
        tab: m == Mode.buying ? TabId.explore : TabId.today,
      ));

  /// Replace everything with a gallery-chosen screen.
  void reset(String id) => _set(_seed(id, lookup));

  static NavState _seed(String id, ScreenLookup lookup) {
    final d = lookup(id);
    final mode = d?.mode ?? Mode.buying;
    final base = NavState(
      base: S.explore,
      mode: mode,
      tab: d?.tab ?? (mode == Mode.buying ? TabId.explore : TabId.today),
    );
    if (d == null) return base;
    if (d.behind != null && (d.kind == ScreenKind.sheet || d.kind == ScreenKind.overlay)) {
      final behind = _seed(d.behind!, lookup);
      return NavState(base: behind.base, stack: behind.stack, layer: id, mode: behind.mode, tab: behind.tab);
    }
    return switch (d.kind) {
      ScreenKind.onboarding || ScreenKind.tab => NavState(base: id, mode: base.mode, tab: base.tab),
      ScreenKind.stack => NavState(base: base.base, stack: [id], mode: base.mode, tab: base.tab),
      _ => NavState(base: base.base, layer: id, mode: base.mode, tab: base.tab),
    };
  }
}

/// `Nav.of(context)` — the navigator (rebuilds dependents on every state change, like the React context).
class Nav extends InheritedNotifier<NavController> {
  const Nav({super.key, required NavController controller, required super.child}) : super(notifier: controller);

  static NavController of(BuildContext context) {
    final n = context.dependOnInheritedWidgetOfExactType<Nav>();
    assert(n != null, 'Nav.of() called outside <Nav>');
    return n!.notifier!;
  }
}
