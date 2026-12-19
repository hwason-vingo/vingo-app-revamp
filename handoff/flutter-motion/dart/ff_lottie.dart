// Vingo · Freebie Friday · Lottie playback helpers for the files in lottie/.
//
// FfLottie plays a marker once (e.g. 'entrance'), then repeats another marker forever (e.g. 'idle'),
// honours the OS "reduce motion" setting, fires haptics on 'haptic_*' markers, and lets you
// swap the embedded demo photos for real ones.
//
// Needs: lottie: ^3.8.2 (tested with 3.8.2 on Flutter 3.50).

import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';

class FfLottie extends StatefulWidget {
  const FfLottie(
    this.asset, {
    super.key,
    this.play = 'entrance',
    this.thenLoop,
    this.reducedMotionMarker,
    this.images = const {},
    this.controller,
    this.onPlayed,
    this.fit = BoxFit.cover,
  });

  /// Path in your assets, e.g. 'assets/motion/ff_bagged_it.json'.
  final String asset;

  /// Marker played once when the composition has loaded.
  final String play;

  /// Marker repeated forever afterwards (null: hold the last frame of [play]).
  final String? thenLoop;

  /// Marker to show (still) when the OS asks for reduced motion. Null: the end of [play].
  final String? reducedMotionMarker;

  /// Replace embedded images by asset id: 'item_photo', 'similar_1', 'similar_2'.
  final Map<String, ImageProvider> images;

  /// Optional: pass your own controller to seek / skip (see [FfLottieController]).
  final FfLottieController? controller;

  /// Called once [play] has finished (or was skipped).
  final VoidCallback? onPlayed;

  final BoxFit fit;

  @override
  State<FfLottie> createState() => _FfLottieState();
}

/// Lets a parent skip the entrance ("tap anywhere to skip") or replay it.
class FfLottieController {
  _FfLottieState? _state;
  void skip() => _state?._skip();
  void replay() => _state?._replay();

  /// Plays one marker once and completes when it ends, e.g. 'dismiss' on the pay-now overlay.
  Future<void> playMarker(String name) => _state?._playMarker(name) ?? Future.value();

  /// Playhead on the composition's clock, in ms (0 before load). Use it to drive widgets in sync
  /// with the Lottie, e.g. BaggedItMotion.cardTransform(ctrl.ms) for a live card.
  double get ms {
    final s = _state;
    final comp = s?._comp;
    if (s == null || comp == null) return 0;
    return s._c.value * comp.duration.inMicroseconds / 1000;
  }

  bool get isAnimating => _state?._c.isAnimating ?? false;
}

class _FfLottieState extends State<FfLottie> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this);
  LottieComposition? _comp;
  final _hapticsFired = <String>{};
  double _last = 0;
  int _run = 0; // bumps on every start / skip, so a superseded entrance never finishes

  @override
  void initState() {
    super.initState();
    widget.controller?._state = this;
    _c.addListener(_onTick);
  }

  @override
  void dispose() {
    widget.controller?._state = null;
    _c.dispose();
    super.dispose();
  }

  Duration _span(Marker m) => _comp!.duration * (m.end - m.start);

  Future<void> _start() async {
    final run = ++_run;
    final comp = _comp!;
    final intro = comp.getMarker(widget.play)!;
    final idle = widget.thenLoop == null ? null : comp.getMarker(widget.thenLoop!);
    if (MediaQuery.disableAnimationsOf(context)) {
      _hapticsFired.add('*'); // no entrance, no haptics
      final still = widget.reducedMotionMarker == null ? null : comp.getMarker(widget.reducedMotionMarker!);
      _c.value = still?.start ?? intro.end;
      widget.onPlayed?.call();
      return;
    }
    _hapticsFired.clear();
    _c.value = intro.start;
    _last = intro.start;
    await _c.animateTo(intro.end, duration: _span(intro), curve: Curves.linear).orCancel.catchError((_) {});
    if (!mounted || run != _run) return; // skipped / replayed meanwhile
    widget.onPlayed?.call();
    if (idle != null) _loop(idle);
  }

  void _loop(Marker idle) {
    _c.value = idle.start;
    _c.repeat(min: idle.start, max: idle.end, period: _span(idle));
  }

  void _skip() {
    final comp = _comp;
    if (comp == null) return;
    final intro = comp.getMarker(widget.play)!;
    final idle = widget.thenLoop == null ? null : comp.getMarker(widget.thenLoop!);
    _run++;
    _c.stop();
    _hapticsFired.add('*'); // no haptics after a skip
    _c.value = intro.end;
    widget.onPlayed?.call();
    if (idle != null) _loop(idle);
  }

  Future<void> _playMarker(String name) async {
    final m = _comp?.getMarker(name);
    if (m == null) return;
    _run++;
    _c.stop();
    _hapticsFired.add('*');
    _c.value = m.start;
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = m.end;
      return;
    }
    await _c.animateTo(m.end, duration: _span(m), curve: Curves.linear).orCancel.catchError((_) {});
  }

  void _replay() {
    if (_comp == null) return;
    _c.stop();
    _start();
  }

  // 'haptic_success' style markers have zero length: fire when the playhead crosses them.
  void _onTick() {
    final comp = _comp;
    if (comp == null) return;
    final v = _c.value;
    if (!_hapticsFired.contains('*')) {
      for (final m in comp.markers) {
        if (!m.name.startsWith('haptic_') || _hapticsFired.contains(m.name)) continue;
        if (_last < m.start && v >= m.start) {
          _hapticsFired.add(m.name);
          HapticFeedback.mediumImpact(); // the app uses a "notification success" pattern; see README
        }
      }
    }
    _last = v;
  }

  @override
  Widget build(BuildContext context) {
    return Lottie.asset(
      widget.asset,
      controller: _c,
      fit: widget.fit,
      // Required: the files rely on layer-level opacity (groups fading as a whole).
      options: LottieOptions(enableApplyingOpacityToLayers: true),
      imageProviderFactory: (img) => widget.images[img.id],
      onLoaded: (comp) {
        _comp = comp;
        _c.duration = comp.duration;
        // lottie calls this from a microtask (never during build), also for cached compositions,
        // so start right away: a post-frame callback would wait forever on a static screen.
        if (mounted) _start();
      },
    );
  }
}
