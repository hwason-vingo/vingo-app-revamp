import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../widgets/cue.dart';
import '../widgets/gloss.dart';
import '../widgets/primitives.dart';
import 'bid_bar.dart';
import 'bid_tokens.dart';
import 'dark_paint.dart';

const _b = 'assets/vingo/bid';

/// "Bid flow · 02b PDP · Opens soon" (2117:3078): the Bids block before the drop opens —
/// "Opens today at 8:00 PM", the Events/PDP status chip (2116:3285), a "No bids yet" tile and the
/// "Starting bid ₹1" summary.
class OpensSoonSection extends StatelessWidget {
  const OpensSoonSection({super.key, this.opensAt = '8:00 PM'});
  final String opensAt;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Opens today at $opensAt', style: BidText.heading),
                  const SizedBox(height: 2),
                  Text('Bidding starts at ₹1 · highest bid wins', style: BidText.caption),
                ],
              ),
            ),
            const PdpStatusChip(),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(color: VTheme.pick(VC.bg2, DarkInk.night200), shape: BoxShape.circle),
              alignment: Alignment.center,
              child: const Icon3d(BidAssets.i3dGavel, size: 30),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('No bids yet', style: BidText.bodyMediumStrong),
                  const SizedBox(height: 2),
                  Text('Be the first when it opens', style: BidText.caption),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('₹1', style: BidText.title),
                Text('starting bid', style: BidText.caption),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Starting bid', style: VFont.manrope(12, FontWeight.w700, VC.text2)),
                  Text('₹1', style: BidText.display),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Opens $opensAt', style: BidText.bodySmallStrong),
                  Text('Listed yesterday', style: BidText.caption),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Events/PDP status chip · Opens soon: #F2F2F2 pill, clock 14 + Manrope Bold 12.
class PdpStatusChip extends StatelessWidget {
  const PdpStatusChip({super.key, this.label = 'Opens soon'});
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(10, 5, 12, 5),
    decoration: BoxDecoration(color: VTheme.pick(VC.bg2, DarkInk.night200), borderRadius: BorderRadius.circular(999)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        VSvg('$_b/os_clock14.svg', size: 14, color: darkTint(DarkInk.night900)),
        const SizedBox(width: 6),
        Text(label, style: BidText.captionStrong),
      ],
    ),
  );
}

/// "Events/Bid bar · Opens soon": white fade, watching pill (3D eye, "1,240 collectors are
/// watching this drop"), Remind me toggle (2116:3210) and the yellow countdown pill. When the
/// countdown hits zero [onOpen] fires and the PDP swaps in the live bid bar.
class OpensSoonBar extends StatefulWidget {
  const OpensSoonBar({super.key, required this.opensAt, required this.onOpen, this.watching = 1240});
  final DateTime opensAt;
  final VoidCallback onOpen;
  final int watching;

  @override
  State<OpensSoonBar> createState() => _OpensSoonBarState();
}

class _OpensSoonBarState extends State<OpensSoonBar> {
  Timer? _t;
  bool _remind = false;
  bool _opened = false;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {});
      if (!_opened && _left == Duration.zero) {
        _opened = true;
        HapticFeedback.mediumImpact();
        widget.onOpen();
      }
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  Duration get _left {
    final d = widget.opensAt.difference(DateTime.now());
    return d.isNegative ? Duration.zero : d;
  }

  String get _label {
    final l = _left;
    String two(int v) => v.toString().padLeft(2, '0');
    if (l.inHours >= 1) return '${two(l.inHours)}:${two(l.inMinutes % 60)}:${two(l.inSeconds % 60)}';
    return '${two(l.inMinutes)}:${two(l.inSeconds % 60)}';
  }

  String _count(int v) {
    final s = v.toString();
    return s.length > 3 ? '${s.substring(0, s.length - 3)},${s.substring(s.length - 3)}' : s;
  }

  @override
  Widget build(BuildContext context) {
    final bottom = BidBottomBar.barBottom(context);
    final on = _remind;
    return SizedBox(
      height: math.max(BidBottomBar.fadeHeight, bottom + 176),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: BidBottomBar.fadeHeight,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [VC.white.withAlpha(0x00), VC.white.withAlpha(0x59), VC.white.withAlpha(0xB3), VC.white.withAlpha(0xEB), VC.white, VC.white],
                    stops: [0, 0.15, 0.30, 0.42, 0.55, 1],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: bottom + 60 + 10,
            height: 36,
            child: Container(
              padding: const EdgeInsets.only(left: 4, right: 14),
              // Dark: the status pill's grey hue recipe.
              decoration: VTheme.dark
                  ? DarkHue.grey.pillBox(radius: 18, degrees: 162, shadows: DarkInk.pillDrop)
                  : const BoxDecoration(
                      color: Color(0xFFFFFFFF),
                      borderRadius: BorderRadius.all(Radius.circular(18)),
                      boxShadow: [
                        BoxShadow(color: Color(0x1F1A1A1A), offset: Offset(0, 10), blurRadius: 14),
                        BoxShadow(color: Color(0x0F1A1A1A), offset: Offset(0, 2), blurRadius: 3),
                      ],
                    ),
              child: Row(
                children: [
                  const Icon3d(BidAssets.i3dEye, size: 28),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${_count(widget.watching)} collectors are watching this drop',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: VTheme.dark ? BidText.bodySmallStrong.copyWith(color: DarkHue.grey.soft) : BidText.bodySmallStrong,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: bottom,
            height: 60,
            child: Row(
              children: [
                Pressable(
                  onTap: () => setState(() => _remind = !_remind),
                  child: AnimatedContainer(
                    duration: VMotion.fast,
                    height: 60,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: on ? VC.ink : VTheme.pick(VC.white, DarkInk.night200),
                      borderRadius: BorderRadius.circular(30),
                      border: VTheme.dark ? Border.all(color: DarkInk.veilWhite10) : null,
                      boxShadow: VTheme.pick(VShadow.navBar, DarkInk.elevation3),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Cue(
                          kind: CueKind.wobble,
                          active: on,
                          child: VSvg('$_b/os_bell20.svg', size: 20, color: on ? VC.white : darkTint(DarkInk.night900)),
                        ),
                        const SizedBox(width: 8),
                        Text(on ? 'Reminder on' : 'Remind me', style: VFont.onest(16, FontWeight.w600, on ? VC.white : VC.ink)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  // Dark: yellow hue sweep, soft/yellow label, Dark/Elevation 3.
                  child: Gloss(
                    color: VC.yellow100,
                    gradient: VTheme.dark ? DarkHue.yellow.pill(102) : null,
                    rim: VTheme.dark ? DarkHue.yellow.edge : null,
                    sheen: VTheme.pick(0.32, 0),
                    insetShadows: VTheme.dark ? Gloss.darkLip : null,
                    shadows: VTheme.dark ? DarkInk.elevation3 : const [],
                    radius: 30,
                    height: 60,
                    padding: const EdgeInsets.only(left: 4, right: 8),
                    child: Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: const BoxDecoration(color: VC.onColour, shape: BoxShape.circle),
                          alignment: Alignment.center,
                          child: const VSvg('$_b/os_clock20.svg', size: 20),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Opens in $_label',
                              style: VTheme.dark ? BidText.button.copyWith(color: DarkHue.yellow.soft) : BidText.button,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
