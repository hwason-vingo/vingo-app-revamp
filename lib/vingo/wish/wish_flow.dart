import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTextField;
import 'package:flutter/services.dart' show HapticFeedback, TextInputAction, LengthLimitingTextInputFormatter;
import 'package:flutter/widgets.dart';

import '../shell/header.dart';
import '../theme.dart';
import '../widgets/primitives.dart';
import 'wish_sheet.dart';
import 'wish_style.dart';

enum WishPhase { prompt, running }

/// State of the "Make a wish" Orb flow. Owned by the Home feed (so the typed wish survives hub and
/// tab switches); drives both the backdrop behind the header ([WishBackdrop]) and the stage above
/// the feed ([WishStage]) from one timeline.
///
/// prompt ──send──▶ running (gather → think ×3 → open) ──▶ results sheet ──close / swipe──▶ prompt
///   ▲                 │ leave the hub, leave the tab, system back                (wish kept)
///   └─────────────────┘ cancel (wish kept)
class WishFlow extends ChangeNotifier {
  WishFlow({required TickerProvider vsync})
    : timeline = AnimationController(vsync: vsync, duration: const Duration(milliseconds: WishT.total)),
      loop = AnimationController(vsync: vsync, duration: const Duration(seconds: 8)),
      promptIn = AnimationController(vsync: vsync, duration: const Duration(milliseconds: 520), value: 1),
      nudge = AnimationController(vsync: vsync, duration: const Duration(milliseconds: 420)) {
    timeline.addListener(_onTick);
    text.addListener(notifyListeners);
  }

  /// Send → sheet, in ms (see [WishT]).
  final AnimationController timeline;

  /// Ambient 8 s loop: aura drift, swirl, thinking-icon micro motion. Runs only while the hub shows.
  final AnimationController loop;

  /// Hero + wish dialog coming back after a cancel or after the sheet closes.
  final AnimationController promptIn;

  /// Empty send: the dialog shakes once.
  final AnimationController nudge;

  final text = TextEditingController();
  final focus = FocusNode();

  WishPhase phase = WishPhase.prompt;

  /// The wish the current / last results are for.
  String wish = '';
  bool sheetOpen = false;
  bool _sheetFired = false;
  bool _frozen = false;

  /// Set by [WishStage]: opens the results sheet over the whole app.
  void Function(WishSheetRoute route)? openSheet;

  /// QA: open a given sheet state.
  void openSheetWith(WishSheetRoute route) => openSheet?.call(route);

  double get ms => timeline.value * WishT.total;
  bool get canSend => text.text.trim().isNotEmpty && phase == WishPhase.prompt;

  void _onTick() {
    if (_frozen || _sheetFired || phase != WishPhase.running) return;
    if (ms >= WishT.sheetAt) {
      _sheetFired = true;
      sheetOpen = true;
      openSheet?.call(WishSheetRoute(wish: wish));
    }
  }

  void send() {
    if (phase != WishPhase.prompt) return;
    if (!canSend) {
      nudge.forward(from: 0);
      focus.requestFocus();
      return;
    }
    HapticFeedback.lightImpact();
    wish = text.text.trim().replaceAll(RegExp(r'\s+'), ' ');
    focus.unfocus();
    phase = WishPhase.running;
    _sheetFired = false;
    _frozen = false;
    promptIn.value = 1;
    timeline.forward(from: 0);
    notifyListeners();
  }

  /// Stop a running search and bring the prompt back (the typed wish stays in the dialog).
  void cancel() {
    if (phase != WishPhase.running || sheetOpen) return;
    _backToPrompt();
  }

  /// The results sheet closed (X, swipe down, tap above it, system back).
  void sheetClosed() {
    sheetOpen = false;
    _backToPrompt();
  }

  void _backToPrompt() {
    timeline.stop();
    timeline.value = 0;
    phase = WishPhase.prompt;
    _frozen = false;
    promptIn.forward(from: 0);
    notifyListeners();
  }

  /// The hub (or the For You tab) became visible / hidden.
  void setActive(bool on) {
    if (on) {
      if (!loop.isAnimating) loop.repeat();
    } else {
      loop.stop();
      focus.unfocus();
      cancel();
    }
  }

  /// QA deep links: hold the flow at [atMs] ms after send (no sheet push).
  void freezeAt(int atMs, {String? withWish}) {
    if (withWish != null) text.text = withWish;
    wish = text.text.trim();
    phase = WishPhase.running;
    _frozen = true;
    _sheetFired = true;
    timeline.value = atMs / WishT.total;
    notifyListeners();
  }

  @override
  void dispose() {
    timeline.dispose();
    loop.dispose();
    promptIn.dispose();
    nudge.dispose();
    text.dispose();
    focus.dispose();
    super.dispose();
  }
}

/// Where the Orb sits on this screen. Figma places it on a 402 × 874 frame (header 277 tall, wish
/// dialog top 690); on other screens the hero / ball keep their place relative to the middle of the
/// space between the header and the dialog, and the dialog keeps its gap above the nav.
class WishLayout {
  WishLayout(BuildContext context) {
    final mq = MediaQuery.of(context);
    size = mq.size;
    final headerBottom = HomeHeader.heightFor(1, mq.padding.top);
    pillBottomRest = 124 + math.max(0.0, mq.padding.bottom - 34);
    final pillTop = size.height - pillBottomRest - 60;
    dy = (headerBottom + pillTop) / 2 - (277 + 690) / 2;
    dx = (size.width - VFrame.width) / 2;
    keyboard = mq.viewInsets.bottom;
  }
  late final Size size;
  late final double dx, dy, pillBottomRest, keyboard;

  /// Wish dialog bottom: above the nav, or 12 px above the keyboard when it is open.
  double get pillBottom => math.max(pillBottomRest, keyboard + 12);
  Offset get auraCentre => Offset(201 + dx, 470 + dy);
  Offset get ballCentre => Offset(201 + dx, 410 + dy);
}

// ── Backdrop (behind the header) ─────────────────────────────────────────

/// Page gradient + the aura (four soft blobs). Lives behind the header, whose canvas is clear on this
/// hub; gathers into the ball on send and opens back out when the results are ready.
class WishBackdrop extends StatelessWidget {
  const WishBackdrop({super.key, required this.flow});
  final WishFlow flow;

  @override
  Widget build(BuildContext context) {
    final l = WishLayout(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: WishC.page,
          stops: WishC.pageStops,
        ),
      ),
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _AuraPainter(flow, l.auraCentre, l.ballCentre, WishC.auraOpacity),
        ),
      ),
    );
  }
}

class _AuraPainter extends CustomPainter {
  _AuraPainter(this.flow, this.centre, this.ball, this.alpha) : super(repaint: Listenable.merge([flow.timeline, flow.loop]));
  final WishFlow flow;
  final Offset centre, ball;
  final double alpha;

  // (centre offset from the aura centre, radii, colour, blur sigma) — Figma "Aura" 520 × 560, blur 110 / 80.
  static const _blobs = [
    (Offset(-20, -60), Size(130, 130), WishC.violet, 55.0),
    (Offset(120, -5), Size(120, 135), WishC.sky, 55.0),
    (Offset(10, 120), Size(140, 110), WishC.amber, 55.0),
    (Offset(30, 20), Size(80, 80), WishC.rose, 40.0),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final ms = flow.ms;
    final g = WishT.p(ms, WishT.gather, WishT.exp);
    final o = WishT.p(ms, WishT.open, WishT.soft);
    // Gather: 1 → 0.44, centre moves up to the ball, fades through the second half.
    // Open: back out from the ball to full size.
    final k = ms >= WishT.open.$1 ? 1 - o : g;
    final scale = 1 - 0.56 * k;
    final fade = ms >= WishT.open.$1 ? math.min(1.0, o * 1.6) : (1 - ((g - 0.5) * 2).clamp(0.0, 1.0));
    if (fade <= 0) return;
    final at = Offset.lerp(centre, ball, k)!;
    final ph = flow.loop.value * 2 * math.pi;
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.scale(scale);
    for (var i = 0; i < _blobs.length; i++) {
      final (off, r, c, blur) = _blobs[i];
      // Idle drift: each blob wanders ≤ 10 px on its own phase (seamless over the 8 s loop).
      final d = Offset(10 * math.sin(ph + i * 1.7), 8 * math.cos(ph * 2 + i));
      final paint = Paint()
        ..color = c.withValues(alpha: alpha * fade)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur);
      canvas.drawOval(Rect.fromCenter(center: off + d, width: r.width * 2, height: r.height * 2), paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_AuraPainter old) => old.centre != centre || old.ball != ball || old.alpha != alpha;
}

// ── Stage (above the feed) ───────────────────────────────────────────────

/// Hero, wish dialog, ball and thinking steps. Only the dialog (and, with the keyboard up, the
/// tap-away layer) takes touches, so the header above stays fully interactive.
class WishStage extends StatefulWidget {
  const WishStage({super.key, required this.flow});
  final WishFlow flow;

  @override
  State<WishStage> createState() => _WishStageState();
}

class _WishStageState extends State<WishStage> {
  WishFlow get flow => widget.flow;
  bool? _visible;

  @override
  void initState() {
    super.initState();
    flow.openSheet = _openSheet;
    flow.addListener(_changed);
    flow.focus.addListener(_changed);
  }

  @override
  void didUpdateWidget(WishStage old) {
    super.didUpdateWidget(old);
    flow.openSheet = _openSheet;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The For You tab hides behind another tab (IndexedStack): pause like leaving the hub.
    final v = Visibility.of(context);
    if (v != _visible) {
      _visible = v;
      WidgetsBinding.instance.addPostFrameCallback((_) => flow.setActive(v));
    }
  }

  @override
  void dispose() {
    flow.removeListener(_changed);
    flow.focus.removeListener(_changed);
    if (flow.openSheet == _openSheet) flow.openSheet = null;
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  void _openSheet(WishSheetRoute route) {
    if (!mounted) return;
    Navigator.of(context).push(route).whenComplete(flow.sheetClosed);
  }

  @override
  Widget build(BuildContext context) {
    final l = WishLayout(context);
    final running = flow.phase == WishPhase.running;
    return PopScope(
      canPop: !running,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) flow.cancel();
      },
      child: Stack(
        children: [
          // Keyboard up: a tap anywhere else puts it away.
          if (flow.focus.hasFocus)
            Positioned.fill(
              child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: flow.focus.unfocus),
            ),
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: Listenable.merge([flow.timeline, flow.loop, flow.promptIn]),
                builder: (context, _) => _WishScene(l: l, flow: flow),
              ),
            ),
          ),
          // Wish dialog.
          AnimatedPositioned(
            duration: const Duration(milliseconds: 260),
            curve: VMotion.out,
            left: 24 + l.dx,
            right: 24 + l.dx,
            bottom: l.pillBottom,
            height: 60,
            child: AnimatedBuilder(
              animation: Listenable.merge([flow.timeline, flow.promptIn, flow.nudge]),
              builder: (context, child) {
                final out = WishT.p(flow.ms, WishT.uiOut, WishT.smooth);
                final back = VMotion.out.transform(flow.promptIn.value);
                final shake = math.sin(flow.nudge.value * math.pi * 5) * 8 * (1 - flow.nudge.value);
                final o = (1 - out) * back;
                return IgnorePointer(
                  ignoring: running,
                  child: Opacity(
                    opacity: o.clamp(0.0, 1.0),
                    child: Transform.translate(offset: Offset(shake, 16 * out + 16 * (1 - back)), child: child),
                  ),
                );
              },
              child: _WishDialog(flow: flow),
            ),
          ),
        ],
      ),
    );
  }
}

/// Hero text, ball and steps for the current timeline position (all non-interactive).
class _WishScene extends StatelessWidget {
  const _WishScene({required this.l, required this.flow});
  final WishLayout l;
  final WishFlow flow;

  @override
  Widget build(BuildContext context) {
    final ms = flow.ms;
    final out = WishT.p(ms, WishT.uiOut, WishT.smooth);
    final back = VMotion.out.transform(flow.promptIn.value);
    final heroO = ((1 - out) * back).clamp(0.0, 1.0);
    final heroDy = -10 * out + 12 * (1 - back);

    // Ball: springs in from 0.42 while the aura gathers; opens to 1.5 and fades as it melts back.
    final bIn = WishT.p(ms, WishT.ballIn, WishT.spring);
    final bO = WishT.p(ms, WishT.open, WishT.soft);
    final ballScale = ms >= WishT.open.$1 ? 1 + 0.5 * bO : 0.42 + 0.58 * bIn;
    final ballOpacity = ms < WishT.ballIn.$1
        ? 0.0
        : ms >= WishT.open.$1
        ? 1 - bO
        : ((ms - WishT.ballIn.$1) / 300).clamp(0.0, 1.0);

    final stepsO = WishT.p(ms, WishT.stepsIn, WishT.soft) * (1 - WishT.p(ms, WishT.stepsOut, WishT.smooth));
    final stepsDy = 10 * (1 - WishT.p(ms, WishT.stepsIn, WishT.soft));
    final c = l.ballCentre;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (heroO > 0)
          Positioned(
            left: 0,
            right: 0,
            top: 428 + l.dy + heroDy,
            child: Opacity(
              opacity: heroO,
              child: Column(
                children: [
                  Text(
                    'What do you wish for?',
                    textAlign: TextAlign.center,
                    style: VFont.pjs(24, FontWeight.w600, VC.ink, height: 1.2, ls: -0.48),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tell us, and we’ll find it nearby',
                    textAlign: TextAlign.center,
                    style: VFont.manrope(14, FontWeight.w500, VC.text2),
                  ),
                ],
              ),
            ),
          ),
        if (ballOpacity > 0)
          Positioned(
            left: c.dx - 108,
            top: c.dy - 108,
            width: 216,
            height: 216,
            child: Opacity(
              opacity: ballOpacity.clamp(0.0, 1.0),
              child: Transform.scale(scale: ballScale, child: WishBall(spin: flow.loop.value)),
            ),
          ),
        if (stepsO > 0)
          Positioned(
            left: l.dx + 80,
            top: c.dy + 152 + stepsDy,
            child: Opacity(
              opacity: stepsO.clamp(0.0, 1.0),
              child: WishSteps(ms: ms, loop: flow.loop.value),
            ),
          ),
      ],
    );
  }
}

/// The wish dialog (Figma "Wish dialog": 354 × 60 glass pill, 3D sparkle, text, 44 px send).
class _WishDialog extends StatelessWidget {
  const _WishDialog({required this.flow});
  final WishFlow flow;

  @override
  Widget build(BuildContext context) {
    final can = flow.text.text.trim().isNotEmpty;
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(30), boxShadow: WishC.glassShadow),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            decoration: BoxDecoration(
              color: WishC.glassFill,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: WishC.glassRim),
            ),
            padding: const EdgeInsets.only(left: 14, right: 7),
            child: Row(
              children: [
                Image.asset(VTheme.art3d('assets/vingo/wish/sparkle.png'), width: 24, height: 24),
                const SizedBox(width: 10),
                Expanded(
                  child: CupertinoTextField(
                    controller: flow.text,
                    focusNode: flow.focus,
                    placeholder: 'I wish for…',
                    placeholderStyle: VFont.manrope(14, FontWeight.w500, VC.text3),
                    style: VFont.manrope(14, FontWeight.w500, VC.ink),
                    decoration: null,
                    padding: EdgeInsets.zero,
                    cursorColor: WishC.iris,
                    textInputAction: TextInputAction.send,
                    inputFormatters: [LengthLimitingTextInputFormatter(140)],
                    onSubmitted: (_) => flow.send(),
                  ),
                ),
                const SizedBox(width: 8),
                Pressable(
                  scale: 0.9,
                  onTap: flow.send,
                  child: AnimatedOpacity(
                    duration: VMotion.fast,
                    opacity: can ? 1 : 0.3,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(color: VC.ink, shape: BoxShape.circle),
                      alignment: Alignment.center,
                      child: CustomPaint(size: const Size(18, 18), painter: _ArrowUp(VC.white)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ArrowUp extends CustomPainter {
  _ArrowUp(this.c);
  final Color c;
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      Path()
        ..moveTo(9, 14)
        ..lineTo(9, 4)
        ..moveTo(13.5, 8.5)
        ..lineTo(9, 4)
        ..lineTo(4.5, 8.5),
      p,
    );
  }

  @override
  bool shouldRepaint(_ArrowUp old) => old.c != c;
}

// ── Ball ─────────────────────────────────────────────────────────────────

/// "Wish ball" 216: pearl body, a slowly turning swirl of the four aura colours, white inner glow.
class WishBall extends StatelessWidget {
  const WishBall({super.key, required this.spin});
  final double spin;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      boxShadow: [BoxShadow(color: WishC.ballShadow, offset: const Offset(0, 24), blurRadius: 60)],
    ),
    child: ClipOval(child: CustomPaint(size: const Size(216, 216), painter: _BallPainter(spin))),
  );
}

class _BallPainter extends CustomPainter {
  _BallPainter(this.spin);
  final double spin;

  // Swirl blobs in ball coordinates (Figma "Swirl", blur 19.44).
  static const _blobs = [
    (Offset(72.6, 79.5), Size(60.5, 60.5), WishC.violet),
    (Offset(152.1, 102.8), Size(55.3, 64.8), WishC.sky),
    (Offset(95.9, 150.3), Size(64.8, 53.6), WishC.amber),
    (Offset(114.9, 111.5), Size(32, 32), WishC.rose),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final c = Offset(r, r);
    canvas.drawCircle(c, r, Paint()..color = WishC.ballBody);
    canvas.save();
    canvas.translate(r, r);
    canvas.rotate(spin * 2 * math.pi);
    canvas.translate(-r, -r);
    final ph = spin * 2 * math.pi;
    for (var i = 0; i < _blobs.length; i++) {
      final (o, s, col) = _blobs[i];
      final d = Offset(6 * math.sin(ph * 2 + i * 1.3), 6 * math.cos(ph * 3 + i));
      canvas.drawOval(
        Rect.fromCenter(center: o + d, width: s.width * 2, height: s.height * 2),
        Paint()
          ..color = col.withValues(alpha: VTheme.pick(1.0, 0.85))
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 19.44),
      );
    }
    canvas.restore();
    // Inner glow (inset 0 0 38 5 white).
    canvas.drawCircle(
      c,
      r + 6,
      Paint()
        ..color = WishC.ballGlow
        ..style = PaintingStyle.stroke
        ..strokeWidth = 22
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
    );
  }

  @override
  bool shouldRepaint(_BallPainter old) => old.spin != spin;
}

// ── Thinking steps ───────────────────────────────────────────────────────

enum _Icon { sparkle, search, tag }

/// Three steps, 44 px apart: pending (icon 35 %, text 45 %), active (micro-animated icon, text 100 %),
/// done (check pops in, text 65 %).
class WishSteps extends StatelessWidget {
  const WishSteps({super.key, required this.ms, required this.loop});
  final double ms, loop;

  static const labels = ['Understanding your wish', 'Scanning 18,240 listings nearby', 'Matching condition & price'];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 320,
      height: 116,
      child: Stack(
        children: [
          for (var i = 0; i < WishT.steps; i++) Positioned(left: 0, top: 44.0 * i, child: _row(i)),
        ],
      ),
    );
  }

  Widget _row(int i) {
    final start = WishT.stepStart + WishT.stepLen * i, end = start + WishT.stepLen;
    final act = ((ms - start) / 250).clamp(0.0, 1.0); // pending → active
    final done = ((ms - end) / 250).clamp(0.0, 1.0); // active → done
    final pop = WishT.spring.transform(((ms - end) / WishT.checkPop).clamp(0.0, 1.0));
    final textO = done > 0 ? 1 - 0.35 * done : 0.45 + 0.55 * act;
    final iconO = (0.35 + 0.65 * act) * (1 - done);
    final active = act > 0 && done < 1;
    final t = loop * 2 * math.pi;
    final icon = _Icon.values[i];
    var tr = Matrix4.identity();
    if (active) {
      switch (icon) {
        case _Icon.sparkle: // pulse + turn
          final s = 1 + 0.12 * math.sin(t * 6);
          tr = Matrix4.identity()
            ..translateByDouble(12, 12, 0, 1)
            ..rotateZ(t * 2)
            ..scaleByDouble(s, s, 1, 1)
            ..translateByDouble(-12, -12, 0, 1);
        case _Icon.search: // small circular sweep
          tr = Matrix4.translationValues(2.5 * math.cos(t * 5), 2.5 * math.sin(t * 5), 0);
        case _Icon.tag: // ±14° swing
          final a = 14 * math.pi / 180 * math.sin(t * 5);
          tr = Matrix4.identity()
            ..translateByDouble(12, 12, 0, 1)
            ..rotateZ(a)
            ..translateByDouble(-12, -12, 0, 1);
      }
    }
    return SizedBox(
      width: 320,
      height: 28,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 2,
            width: 24,
            height: 24,
            child: Stack(
              children: [
                if (iconO > 0)
                  Opacity(
                    opacity: iconO,
                    child: Transform(
                      transform: tr,
                      child: CustomPaint(size: const Size(24, 24), painter: _StepIcon(icon, WishC.iris)),
                    ),
                  ),
                if (done > 0)
                  Opacity(
                    opacity: done,
                    child: Transform.scale(
                      scale: 0.4 + 0.6 * pop,
                      child: CustomPaint(size: const Size(24, 24), painter: _StepIcon(null, WishC.iris)),
                    ),
                  ),
              ],
            ),
          ),
          Positioned(
            left: 36,
            top: 4,
            child: Opacity(
              opacity: textO.clamp(0.0, 1.0),
              child: Text(labels[i], style: VFont.manrope(14, FontWeight.w500, VC.ink)),
            ),
          ),
        ],
      ),
    );
  }
}

/// 24 px stroke icons from the Figma step rows (stroke 1.75, round caps). `null` = check.
class _StepIcon extends CustomPainter {
  _StepIcon(this.icon, this.c);
  final _Icon? icon;
  final Color c;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.75
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    switch (icon) {
      case null:
        canvas.drawPath(
          Path()
            ..moveTo(20, 6)
            ..lineTo(9, 17)
            ..lineTo(4, 12),
          p,
        );
      case _Icon.sparkle:
        canvas.drawPath(
          Path()
            ..moveTo(12, 3.5)
            ..lineTo(13.8, 9)
            ..lineTo(19.5, 10.5)
            ..lineTo(13.8, 12.3)
            ..lineTo(12, 18)
            ..lineTo(10.2, 12.3)
            ..lineTo(4.5, 10.5)
            ..lineTo(10.2, 9)
            ..close()
            ..moveTo(18.5, 16)
            ..lineTo(18.5, 20)
            ..moveTo(16.5, 18)
            ..lineTo(20.5, 18),
          p,
        );
      case _Icon.search:
        canvas.drawCircle(const Offset(11, 11), 7, p);
        canvas.drawLine(const Offset(20, 20), const Offset(16.4, 16.4), p);
      case _Icon.tag:
        canvas.drawPath(
          Path()
            ..moveTo(3, 12)
            ..lineTo(3, 4.5)
            ..arcToPoint(const Offset(4.5, 3), radius: const Radius.circular(1.5))
            ..lineTo(12, 3)
            ..lineTo(21, 12)
            ..lineTo(12, 21)
            ..close(),
          p,
        );
        canvas.drawCircle(const Offset(7.5, 7.5), 1.5, p);
    }
  }

  @override
  bool shouldRepaint(_StepIcon old) => old.icon != icon || old.c != c;
}
