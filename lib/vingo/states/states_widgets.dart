/// The failure-state building blocks — Figma "05 · Failure components" (light 2687:3987, dark
/// 2738:48934): States/Message, CTA, Page actions, Notice, Bid bar locked, Inline retry, Load more,
/// Photo fallback, Page background and Failure sheet.
///
/// Pick by how much broke: one photo → [StPhotoFallback]; one section → [StInlineRetry]; the next
/// page of a list → [StLoadMore]; the whole screen → [StMessage] (+ [StPageActions]); a tap that
/// moved money or a bid → [StFailureSheet]; the connection → [StNotice] / [StBidBarLocked].
///
/// Copy rules: dark buttons for browsing and app-wide failures, yellow for drops, bids and payment.
/// "Try again" holds the CTA in Loading for at least 600 ms so it never flickers.
library;

import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../widgets/primitives.dart';
import 'states_tokens.dart';

bool _reduceMotion(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

// ── Spinner ──────────────────────────────────────────────────────────────
/// Icon/spinner: one turn every 900 ms, linear. Keeps turning under Reduce Motion (it is the only
/// sign that something is happening).
class StSpinner extends StatefulWidget {
  const StSpinner({super.key, this.size = StSize.spinner, required this.color});
  final double size;
  final Color color;

  @override
  State<StSpinner> createState() => _StSpinnerState();
}

class _StSpinnerState extends State<StSpinner> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: StMotion.spin)..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RotationTransition(
    turns: _c,
    child: VSvg(widget.size <= 18 ? StAsset.spinner18 : StAsset.spinner20, size: widget.size, color: widget.color),
  );
}

// ── Busy (Try again ≥ 600 ms) ────────────────────────────────────────────
/// Runs [action] and reports busy for at least [StMotion.minLoading].
Future<void> stHoldBusy(Future<void> Function()? action) =>
    Future.wait([if (action != null) action(), Future<void>.delayed(StMotion.minLoading)]);

mixin _Busy<T extends StatefulWidget> on State<T> {
  bool busy = false;

  Future<void> runBusy(Future<void> Function()? action) async {
    if (busy) return;
    setState(() => busy = true);
    await stHoldBusy(action);
    if (mounted) setState(() => busy = false);
  }
}

// ── CTA ──────────────────────────────────────────────────────────────────
enum StTone { dark, yellow }

/// States/CTA (2684:224): 362 × 56 pill, Onest SemiBold 16. Tone Dark = bg/action (#1A1A1A / #F5F5F7);
/// Yellow = cta/primary (#FFDA2A + floating shadow; dark: accent → soft yellow gradient). Loading
/// shows a 20 px spinner 10 px before the label.
///
/// [onTap] runs while the CTA shows Loading (at least 600 ms). [loading] forces the Loading state.
class StCta extends StatefulWidget {
  const StCta({
    super.key,
    required this.label,
    this.tone = StTone.dark,
    this.loading = false,
    this.loadingLabel,
    this.onTap,
    this.onPressed,
    this.width = StSize.ctaWidth,
  });
  final String label;
  final String? loadingLabel;
  final StTone tone;
  final bool loading;
  final Future<void> Function()? onTap;

  /// For a CTA that navigates instead of retrying: no Loading state.
  final VoidCallback? onPressed;
  final double? width;

  @override
  State<StCta> createState() => _StCtaState();
}

class _StCtaState extends State<StCta> with _Busy {
  @override
  Widget build(BuildContext context) {
    final yellow = widget.tone == StTone.yellow;
    final dark = VTheme.dark;
    final fg = yellow ? StC.ctaYellowFg : StC.actionFg;
    final on = widget.loading || busy;
    const radius = BorderRadius.all(Radius.circular(999));
    final label = on ? (widget.loadingLabel ?? _loadingFor(widget.label)) : widget.label;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Pressable(
        scale: 0.97,
        onTap: on ? null : (widget.onPressed ?? () => runBusy(widget.onTap)),
        child: _maybeEdge(
          yellow,
          Container(
            width: widget.width,
            height: StSize.ctaHeight,
            decoration: BoxDecoration(
              color: yellow ? (dark ? null : StC.ctaYellow) : StC.actionBg,
              gradient: yellow && dark ? stCtaYellowDark : null,
              borderRadius: radius,
              boxShadow: yellow ? StShadow.floating : null,
            ),
            alignment: Alignment.center,
            child: AnimatedSwitcher(
              duration: VMotion.fast,
              child: Row(
                key: ValueKey(on),
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (on) ...[StSpinner(color: fg), const SizedBox(width: 10)],
                  Text(label, style: VFont.onest(16, FontWeight.w600, fg)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static Widget _maybeEdge(bool on, Widget child) =>
      on ? StTopEdge(radius: const BorderRadius.all(Radius.circular(999)), child: child) : child;

  static String _loadingFor(String label) => switch (label) {
    'Try again' => 'Trying again…',
    'Check again' => 'Checking…',
    _ => label,
  };
}

/// Button Primary (Medium 48 / Small 36) inside a section message or Inline retry: bg/action, Onest
/// SemiBold. While its action runs (≥ 600 ms) the label gives way to a spinner, keeping the width.
class StButton extends StatefulWidget {
  const StButton({super.key, required this.label, this.onTap, this.small = false});
  final String label;
  final bool small;
  final Future<void> Function()? onTap;

  @override
  State<StButton> createState() => _StButtonState();
}

class _StButtonState extends State<StButton> with _Busy {
  @override
  Widget build(BuildContext context) {
    final s = widget.small;
    final fg = StC.actionFg;
    return Semantics(
      button: true,
      label: widget.label,
      excludeSemantics: true,
      child: Pressable(
        scale: 0.95,
        onTap: busy ? null : () => runBusy(widget.onTap),
        child: Container(
          height: s ? 36 : 48,
          padding: EdgeInsets.symmetric(horizontal: s ? 16 : 20),
          decoration: BoxDecoration(color: StC.actionBg, borderRadius: BorderRadius.circular(999)),
          alignment: Alignment.center,
          child: Stack(
            alignment: Alignment.center,
            children: [
              AnimatedOpacity(
                opacity: busy ? 0 : 1,
                duration: VMotion.fast,
                child: Text(widget.label, style: VFont.onest(s ? 14 : 16, FontWeight.w600, fg)),
              ),
              if (busy) StSpinner(size: 18, color: fg),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Page actions ─────────────────────────────────────────────────────────
/// States/Page actions (2684:225): CTA, then an optional text link 18 below (Onest SemiBold 16,
/// message/link) with a 44 pt tall hit area; side padding 20. Sits with its top at y 744.
class StPageActions extends StatelessWidget {
  const StPageActions({super.key, required this.cta, this.link, this.onLink});
  final StCta cta;
  final String? link;
  final VoidCallback? onLink;

  /// Text line height (16 × 1.2) and the extra hit area around it.
  static const _line = 19.2, _slop = (StSize.linkHit - _line) / 2;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: StSize.padX),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          cta,
          if (link != null) ...[
            const SizedBox(height: StSize.linkGap - _slop),
            Semantics(
              button: true,
              child: Pressable(
                scale: 0.96,
                onTap: onLink ?? () {},
                child: SizedBox(
                  height: StSize.linkHit,
                  child: Center(
                    widthFactor: 1,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(link!, style: VFont.onest(16, FontWeight.w600, StC.link)),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Message ──────────────────────────────────────────────────────────────
enum StMessageSize { page, section }

/// States/Message (2684:243). Page: 200 art → 24 → Title/XL (PJS SemiBold 28/1.2, −2 %, 342 wide) →
/// 8 → Body (Manrope Medium 16/24, 306 wide). Section: 120 art → 24 → PJS SemiBold 20/1.2 → 8 →
/// Manrope Medium 14/1.4 → 24 → Button Primary Medium. Padding x 20, centred.
///
/// Motion: the art fades in and rises 12 over 420 ms; the text (and button) follow 60 ms later.
/// Reduce Motion: fade only. The art is decorative; the title is a header for screen readers.
class StMessage extends StatelessWidget {
  const StMessage({
    super.key,
    required this.art,
    required this.title,
    required this.body,
    this.size = StMessageSize.page,
    this.button,
    this.onButton,
  });
  final String art, title, body;
  final StMessageSize size;
  final String? button;
  final Future<void> Function()? onButton;

  @override
  Widget build(BuildContext context) {
    final page = size == StMessageSize.page;
    final dy = _reduceMotion(context) ? 0.0 : 12.0;
    final artSize = page ? StSize.artPage : StSize.artSection;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: StSize.padX),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Entrance(
            dy: dy,
            duration: VMotion.slow,
            child: ExcludeSemantics(
              child: Image.asset(VTheme.art3d(art), width: artSize, height: artSize, fit: BoxFit.contain, filterQuality: FilterQuality.medium),
            ),
          ),
          const SizedBox(height: StSize.gapArt),
          Entrance(
            dy: dy,
            delay: StMotion.textDelay,
            duration: VMotion.slow,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: page ? StSize.titleWidth : StSize.bodyWidth,
                  child: Semantics(
                    header: true,
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      style: VFont.pjs(page ? 28 : 20, FontWeight.w600, StC.title, height: 1.2, ls: page ? -0.56 : -0.4),
                    ),
                  ),
                ),
                const SizedBox(height: StSize.gapText),
                SizedBox(
                  width: StSize.bodyWidth,
                  child: Text(
                    body,
                    textAlign: TextAlign.center,
                    style: page
                        ? VFont.manrope(16, FontWeight.w500, StC.body, height: 24 / 16)
                        : VFont.manrope(14, FontWeight.w500, StC.body),
                  ),
                ),
                if (!page && button != null) ...[
                  const SizedBox(height: StSize.gapArt),
                  StButton(label: button!, onTap: onButton),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Notice ───────────────────────────────────────────────────────────────
enum StNoticeStatus { offline, backOnline, reconnecting, error }

/// States/Notice (2684:302): 370 × 56 pill floating 8 above the nav pill (16 above the home
/// indicator without a nav), 16 from the edges. 36 px icon chip (18 px icon) → 10 → title (Manrope
/// Bold 13) over body (Manrope Medium 12) → "Retry" (Offline, Error). Only one at a time; Offline wins.
class StNotice extends StatelessWidget {
  const StNotice({super.key, required this.status, this.body, this.onRetry});
  final StNoticeStatus status;

  /// Overrides the default second line (e.g. "Showing what we saved at 9:12").
  final String? body;
  final VoidCallback? onRetry;

  static String titleFor(StNoticeStatus s) => switch (s) {
    StNoticeStatus.offline => 'You’re offline',
    StNoticeStatus.backOnline => 'Back online',
    StNoticeStatus.reconnecting => 'Reconnecting…',
    StNoticeStatus.error => 'That didn’t save',
  };

  static String bodyFor(StNoticeStatus s) => switch (s) {
    StNoticeStatus.offline => 'Showing what we saved earlier',
    StNoticeStatus.backOnline => 'Everything is up to date',
    StNoticeStatus.reconnecting => 'Prices may be a few seconds old',
    StNoticeStatus.error => 'Check your connection and try again',
  };

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (status) {
      StNoticeStatus.offline => (StC.offlineIconBg, StC.offlineIconFg),
      StNoticeStatus.backOnline => (StC.onlineIconBg, StC.onlineIconFg),
      StNoticeStatus.reconnecting => (StC.liveIconBg, StC.liveIconFg),
      StNoticeStatus.error => (StC.errorIconBg, StC.errorIconFg),
    };
    final icon = switch (status) {
      StNoticeStatus.offline => VSvg(StAsset.wifiOff18, size: 18, color: fg),
      StNoticeStatus.backOnline => VSvg(StAsset.wifi18, size: 18, color: fg),
      StNoticeStatus.reconnecting => StSpinner(size: 18, color: fg),
      StNoticeStatus.error => VSvg(StAsset.alert18, size: 18, color: fg),
    };
    final retry = status == StNoticeStatus.offline || status == StNoticeStatus.error;
    const radius = BorderRadius.all(Radius.circular(999));
    return Semantics(
      liveRegion: true,
      container: true,
      child: StTopEdge(
        radius: radius,
        child: Container(
          height: StSize.noticeHeight,
          padding: const EdgeInsets.symmetric(horizontal: StSize.noticePadX),
          decoration: BoxDecoration(
            color: StC.noticeBg,
            borderRadius: radius,
            border: VTheme.dark ? Border.all(color: StC.veil) : null,
            boxShadow: StShadow.floating,
          ),
          child: Row(
            children: [
              Container(
                width: StSize.noticeChip,
                height: StSize.noticeChip,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                child: ExcludeSemantics(child: icon),
              ),
              const SizedBox(width: StSize.noticeGap),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titleFor(status), maxLines: 1, softWrap: false, style: VFont.manrope(13, FontWeight.w700, StC.title)),
                    Text(
                      body ?? bodyFor(status),
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      style: VFont.manrope(12, FontWeight.w500, StC.body),
                    ),
                  ],
                ),
              ),
              if (retry)
                Semantics(
                  button: true,
                  child: Pressable(
                    scale: 0.94,
                    onTap: onRetry ?? () {},
                    child: SizedBox(
                      height: StSize.linkHit,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Center(widthFactor: 1, child: Text('Retry', style: VFont.manrope(13, FontWeight.w700, StC.title))),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shows and hides a [StNotice] (or anything floating): slides up 24 and fades in, 280 ms
/// ease-out; reverses on hide. Reduce Motion: fade only.
class StNoticeSlot extends StatefulWidget {
  const StNoticeSlot({super.key, required this.visible, required this.child});
  final bool visible;
  final Widget child;

  @override
  State<StNoticeSlot> createState() => _StNoticeSlotState();
}

class _StNoticeSlotState extends State<StNoticeSlot> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: StMotion.noticeIn);
  late final Animation<double> _a = CurvedAnimation(parent: _c, curve: Curves.easeOut);

  @override
  void initState() {
    super.initState();
    if (widget.visible) _c.forward();
  }

  @override
  void didUpdateWidget(StNoticeSlot old) {
    super.didUpdateWidget(old);
    if (old.visible != widget.visible) widget.visible ? _c.forward() : _c.reverse();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rise = _reduceMotion(context) ? 0.0 : StMotion.noticeRise;
    return AnimatedBuilder(
      animation: _a,
      builder: (_, child) => _a.value == 0
          ? const SizedBox.shrink()
          : IgnorePointer(
              ignoring: !widget.visible,
              child: Opacity(
                opacity: _a.value,
                child: Transform.translate(offset: Offset(0, rise * (1 - _a.value)), child: child),
              ),
            ),
      child: widget.child,
    );
  }
}

// ── Bid bar locked ───────────────────────────────────────────────────────
enum StBidLock { reconnecting, checking }

/// States/Bid bar locked (2684:328): replaces the live-drop bid bar while the price or a bid is
/// unknown, so nobody can bid twice. A status pill (h36, notice surface, 18 px warning icon, Manrope
/// Bold 13) over a locked slider (h60, bid-locked/bg, 20 px spinner, Onest SemiBold 16); gap 10.
class StBidBarLocked extends StatelessWidget {
  const StBidBarLocked({super.key, required this.state, this.lastSeen = '₹816', this.amount = '₹836'});
  final StBidLock state;
  final String lastSeen, amount;

  @override
  Widget build(BuildContext context) {
    final checking = state == StBidLock.checking;
    const radius = BorderRadius.all(Radius.circular(999));
    final edge = VTheme.dark ? Border.all(color: StC.veil) : null;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StTopEdge(
            radius: radius,
            child: Container(
              height: 36,
              padding: const EdgeInsets.only(left: 12, right: 14),
              decoration: BoxDecoration(color: StC.noticeBg, borderRadius: radius, border: edge, boxShadow: StShadow.floating),
              child: Row(
                children: [
                  VSvg(checking ? StAsset.clock18 : StAsset.wifiOff18, size: 18, color: StC.lockedStatusIcon),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      checking ? 'Your $amount bid is on its way' : 'Connection lost · last seen $lastSeen',
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      style: VFont.manrope(13, FontWeight.w700, StC.title),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            height: 60,
            decoration: BoxDecoration(color: StC.lockedBg, borderRadius: radius, border: edge),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                StSpinner(color: StC.lockedFg),
                const SizedBox(width: 10),
                Text(checking ? 'Checking your bid…' : 'Reconnecting…', style: VFont.onest(16, FontWeight.w600, StC.lockedFg)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Inline retry ─────────────────────────────────────────────────────────
/// States/Inline retry (2684:244): one section failed; the section title stays and this card
/// replaces its content. 370 wide, padding 16, gap 12, radius 20, inline/bg; 44 px icon circle
/// (22 px alert) → title (Manrope Bold 14) over body (Manrope Medium 12) → small "Retry" button.
class StInlineRetry extends StatelessWidget {
  const StInlineRetry({
    super.key,
    this.title = 'Couldn’t load this section',
    this.body = 'Everything else is up to date.',
    this.onRetry,
  });
  final String title, body;
  final Future<void> Function()? onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: StC.inlineBg, borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: StC.inlineIconBg, shape: BoxShape.circle),
            child: ExcludeSemantics(child: VSvg(StAsset.alert22, size: 22, color: StC.inlineIconFg)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: VFont.manrope(14, FontWeight.w700, StC.title)),
                const SizedBox(height: 2),
                Text(body, style: VFont.manrope(12, FontWeight.w500, StC.body)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          StButton(label: 'Retry', small: true, onTap: onRetry),
        ],
      ),
    );
  }
}

// ── Load more ────────────────────────────────────────────────────────────
/// States/Load more (2684:340): the next page of a list, asked for 600 pt before the end. h64,
/// centred 18 px icon → 8 → Manrope Bold 13. Failed: refresh icon + "Couldn’t load more. Tap to retry".
class StLoadMore extends StatelessWidget {
  const StLoadMore({super.key, this.failed = false, this.onRetry});
  final bool failed;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final c = StC.title;
    final row = SizedBox(
      height: 64,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (failed) VSvg(StAsset.refresh18, size: 18, color: c) else StSpinner(size: 18, color: c),
          const SizedBox(width: 8),
          Text(failed ? 'Couldn’t load more. Tap to retry' : 'Loading more', style: VFont.manrope(13, FontWeight.w700, c)),
        ],
      ),
    );
    return failed ? Semantics(button: true, child: Pressable(scale: 0.97, onTap: onRetry ?? () {}, child: row)) : row;
  }
}

// ── Photo fallback ───────────────────────────────────────────────────────
enum StPhotoSize { rail, grid, hero }

/// States/Photo fallback (2684:366): photo/bg with a centred image-off icon. Rail 148² r16 (24 px
/// icon), Grid 177 × 196 r20 (28 px), Hero 402 × 400 square-cornered (40 px + "Photo didn’t load.
/// Tap to retry"). Tapping retries.
class StPhotoFallback extends StatelessWidget {
  const StPhotoFallback({super.key, this.size = StPhotoSize.rail, this.width, this.height, this.onRetry});
  final StPhotoSize size;
  final double? width, height;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final (w, h, r, icon, asset) = switch (size) {
      StPhotoSize.rail => (148.0, 148.0, StSize.cardRadius, 24.0, StAsset.imageOff24),
      StPhotoSize.grid => (177.0, 196.0, StSize.photoRadius, 28.0, StAsset.imageOff28),
      StPhotoSize.hero => (402.0, 400.0, 0.0, 40.0, StAsset.imageOff40),
    };
    return Semantics(
      button: onRetry != null,
      label: 'Photo didn’t load. Tap to retry',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onRetry,
        child: Container(
          width: width ?? w,
          height: height ?? h,
          decoration: BoxDecoration(color: StC.photoBg, borderRadius: BorderRadius.circular(r)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              VSvg(asset, size: icon, color: StC.photoIcon),
              if (size == StPhotoSize.hero) ...[
                const SizedBox(height: 8),
                Text('Photo didn’t load. Tap to retry', style: VFont.manrope(13, FontWeight.w700, StC.body)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ── Page background ──────────────────────────────────────────────────────
enum StWash { purple, yellow }

/// States/Page background (2685:5260): the Home (purple) or Drops (yellow) header wash, fading into
/// page/bg by y 371. Light: wash + white 0 / 35 / 75 / 95 / 100 % at 0 / 45 / 70 / 88 / 100.
/// Dark: the dark-page gradients (deep purple, or the yellow Drops sweep) fading into #0F0F11.
class StPageBackground extends StatelessWidget {
  const StPageBackground({super.key, this.wash = StWash.purple, this.child});
  final StWash wash;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final dy = MediaQuery.paddingOf(context).top - 62;
    return ColoredBox(
      color: StC.pageBg,
      child: Stack(
        children: [
          Positioned(left: 0, right: 0, top: 0, height: StSize.wash + dy.clamp(0, 100), child: StWashBox(wash: wash)),
          ?child,
        ],
      ),
    );
  }
}

/// Just the wash block of [StPageBackground] (fills its box).
class StWashBox extends StatelessWidget {
  const StWashBox({super.key, this.wash = StWash.purple});
  final StWash wash;

  @override
  Widget build(BuildContext context) {
    final bg = StC.pageBg;
    final List<Gradient> layers;
    if (!VTheme.dark) {
      layers = [
        stFade(bg, const [0, 0.35, 0.75, 0.95, 1], const [0, 0.45, 0.70, 0.88, 1]),
      ];
    } else if (wash == StWash.purple) {
      layers = [stFade(bg, const [0, 0.30, 0.58, 0.88, 1], const [0, 0.42, 0.65, 0.82, 0.93])];
    } else {
      layers = [
        stFade(bg, const [0, 0.10, 0.75, 1], const [0, 0.35, 0.70, 1]),
        stFade(bg, const [0, 0.30, 0.55, 0.86, 1], const [0, 0.45, 0.70, 0.88, 1]),
      ];
    }
    Widget box = DecoratedBox(
      decoration: wash == StWash.yellow && VTheme.dark
          ? const BoxDecoration(
              gradient: CssLinearGradient(
                angle: 50.458,
                colors: [Color(0xFF17180A), Color(0xFF2A240C), Color(0xFF5D530E), Color(0xFF7D6912)],
                stops: [0.0797, 0.3435, 0.626, 1.0216],
              ),
            )
          : BoxDecoration(color: wash == StWash.purple ? StC.washPurple : StC.washYellow),
      child: const SizedBox.expand(),
    );
    for (final g in layers) {
      box = DecoratedBox(position: DecorationPosition.foreground, decoration: BoxDecoration(gradient: g), child: box);
    }
    return box;
  }
}

// ── Failure sheet ────────────────────────────────────────────────────────
/// States/Failure sheet (2684:367): a tap that moved money or a bid failed. Top radius 32, padding
/// 12 / 20 / 42, gap 20: grabber (40 × 5) → 148 art → title (PJS SemiBold 24/1.2) + body (Manrope
/// Medium 14/1.4) → yellow CTA → optional link (Onest SemiBold 16). The CTA repeats the exact amount.
class StFailureSheet extends StatelessWidget {
  const StFailureSheet({
    super.key,
    required this.art,
    required this.title,
    required this.body,
    required this.cta,
    this.ctaLoading = false,
    this.ctaLoadingLabel,
    this.onCta,
    this.link,
    this.onLink,
  });
  final String art, title, body, cta;
  final bool ctaLoading;
  final String? ctaLoadingLabel, link;
  final Future<void> Function()? onCta;
  final VoidCallback? onLink;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.vertical(top: Radius.circular(StSize.sheetRadius));
    return StTopEdge(
      radius: radius,
      child: Container(
        width: double.infinity,
        // With a link, its 44 pt hit area eats 12.4 of the 42 bottom padding.
        padding: EdgeInsets.fromLTRB(StSize.padX, 12, StSize.padX, link == null ? 42 : 42 - 12.4),
        decoration: BoxDecoration(color: StC.sheetBg, borderRadius: radius, boxShadow: StShadow.sheet),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 5,
              decoration: BoxDecoration(color: StC.grabber, borderRadius: BorderRadius.circular(3)),
            ),
            const SizedBox(height: 20),
            ExcludeSemantics(
              child: Image.asset(VTheme.art3d(art), width: StSize.artSheet, height: StSize.artSheet, filterQuality: FilterQuality.medium),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: StSize.titleWidth,
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: VFont.pjs(24, FontWeight.w600, StC.title, height: 1.2, ls: -0.48),
                ),
              ),
            ),
            const SizedBox(height: StSize.gapText),
            SizedBox(
              width: StSize.bodyWidth,
              child: Text(body, textAlign: TextAlign.center, style: VFont.manrope(14, FontWeight.w500, StC.body)),
            ),
            const SizedBox(height: 20),
            StCta(
              label: cta,
              tone: StTone.yellow,
              loading: ctaLoading,
              loadingLabel: ctaLoadingLabel,
              onTap: onCta,
              width: double.infinity,
            ),
            if (link != null) ...[
              const SizedBox(height: 20 - 12.4),
              Semantics(
                button: true,
                child: Pressable(
                  scale: 0.96,
                  onTap: onLink ?? () {},
                  child: SizedBox(
                    height: StSize.linkHit,
                    child: Center(
                      widthFactor: 1,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(link!, style: VFont.onest(16, FontWeight.w600, StC.link)),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Lays a [StFailureSheet] over [background]: the sheet springs up over a scrim (the checkout sheet
/// spring), and closes by dragging it down or tapping the scrim — closing never repeats the action.
/// With [lockFor], it cannot be dismissed for that long (Checking payment: 60 s).
class StSheetHost extends StatefulWidget {
  const StSheetHost({super.key, required this.background, required this.sheet, this.lockFor = Duration.zero});
  final Widget background;

  /// Builds the sheet; `close` dismisses it (for "Not now").
  final Widget Function(VoidCallback close) sheet;
  final Duration lockFor;

  @override
  State<StSheetHost> createState() => _StSheetHostState();
}

class _StSheetHostState extends State<StSheetHost> with TickerProviderStateMixin {
  static const _spring = SpringDescription(mass: 1, stiffness: 300, damping: 30); // co_sheet.dart
  late final AnimationController _open = AnimationController.unbounded(vsync: this, value: 0);
  late final AnimationController _drag = AnimationController.unbounded(vsync: this, value: 0);
  final _key = GlobalKey();
  late final DateTime _shownAt = DateTime.now();
  bool _closed = false;

  bool get _locked => DateTime.now().difference(_shownAt) < widget.lockFor;
  double get _h => _key.currentContext?.size?.height ?? 440;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _open.value = 1;
      } else {
        _open.animateWith(SpringSimulation(_spring, 0, 1, 0));
      }
    });
  }

  @override
  void dispose() {
    _open.dispose();
    _drag.dispose();
    super.dispose();
  }

  void _close() {
    if (_closed || _locked) {
      if (_locked) _drag.animateWith(SpringSimulation(_spring, _drag.value, 0, 0));
      return;
    }
    _closed = true;
    _open.animateTo(0, duration: const Duration(milliseconds: 260), curve: const Cubic(0.4, 0, 1, 1));
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: widget.background),
        Positioned.fill(
          child: AnimatedBuilder(
            animation: Listenable.merge([_open, _drag]),
            builder: (context, _) {
              final t = _open.value;
              final h = _h;
              final drag = _drag.value.clamp(0.0, double.infinity);
              final scrim = (t.clamp(0.0, 1.0) * (1 - drag / h)).clamp(0.0, 1.0);
              if (_closed && t <= 0.001) return const SizedBox.shrink();
              return Stack(
                children: [
                  Positioned.fill(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _close,
                      child: Opacity(opacity: scrim, child: ColoredBox(color: StC.scrim)),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Transform.translate(
                      offset: Offset(0, (1 - t) * (h + 40) + drag),
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onVerticalDragStart: (_) => _drag.stop(),
                        onVerticalDragUpdate: (d) {
                          final v = _drag.value + d.delta.dy;
                          // Rubber-band when pulled up past rest, or while the sheet is locked.
                          _drag.value = v < 0 || _locked ? v * 0.35 : v;
                        },
                        onVerticalDragEnd: (d) {
                          final vy = d.velocity.pixelsPerSecond.dy;
                          if (!_locked && (_drag.value > h * 0.3 || vy > 700)) {
                            _closed = true;
                            _drag.animateTo(h + 60, duration: const Duration(milliseconds: 220), curve: Curves.easeIn);
                            _open.animateTo(0, duration: const Duration(milliseconds: 260));
                          } else {
                            _drag.animateWith(SpringSimulation(_spring, _drag.value, 0, vy));
                          }
                        },
                        child: KeyedSubtree(key: _key, child: widget.sheet(_close)),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

// ── Small shared bits ────────────────────────────────────────────────────
/// Events/Back button (1763:1638): 40 px circle, header/back-bg, 18 px arrow-left.
class StBackButton extends StatelessWidget {
  const StBackButton({super.key, this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Back',
      child: Pressable(
        scale: 0.9,
        onTap: onTap ?? () => Navigator.of(context).maybePop(),
        child: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: VC.bg2, shape: BoxShape.circle),
          child: VSvg('assets/vingo/bid/ic_arrow_left.svg', size: 18, color: VC.ink),
        ),
      ),
    );
  }
}
