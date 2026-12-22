import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../widgets/primitives.dart';
import 'auction.dart';
import 'bid_models.dart';
import 'bid_tokens.dart';
import 'dark_paint.dart';

/// Standing colour: green #1, yellow #2, red further back.
Color standingColor(BidStanding s) => switch (s) {
  BidStanding.winning => VC.green500,
  BidStanding.outbid => VC.yellow500,
  BidStanding.behind => BidC.red500,
  BidStanding.none => VC.white,
};

/// "Bids" block of the PDP (Figma 1553:30799 / 33557 / 33876 / 34195): header with Live pill,
/// the leader tile, divider, ranks 2–5 (or 2–4 · ··· · You), "Show all N bids".
/// Rows are keyed by bidder and glide to their new rank when the order changes.
class BidsSection extends StatefulWidget {
  const BidsSection({super.key, required this.auction});
  final Auction auction;

  @override
  State<BidsSection> createState() => _BidsSectionState();
}

class _BidsSectionState extends State<BidsSection> {
  bool _expanded = false;
  Map<String, double> _lastTops = {};

  /// Where the leader tile sits relative to the list (tile 58 + 14 + divider + 14 above it).
  static const double _leaderPark = -78;

  static const _move = Duration(milliseconds: 520);
  static const Curve _curve = Cubic(0.22, 1, 0.36, 1);

  @override
  Widget build(BuildContext context) {
    final a = widget.auction;
    final ranked = a.ranked;
    final leader = ranked.first;
    final standing = a.standing;
    final leadLine = leader.who.isYou
        ? 'You’re leading at ${inr(leader.amount)}'
        : '${leader.who.name} is leading at ${inr(leader.amount)}';

    // ── list layout ──
    final rest = ranked.skip(1).toList();
    final myRank = a.myRank;
    final collapsedWithGap = !_expanded && myRank != null && myRank > 5;
    final visible = <BidEntry>[];
    if (_expanded) {
      visible.addAll(rest);
    } else if (collapsedWithGap) {
      visible.addAll(rest.take(3));
    } else {
      visible.addAll(rest.take(4));
    }
    if (collapsedWithGap) visible.add(a.mine!);

    final tops = <String, double>{};
    var y = 0.0;
    double? dotsY;
    for (final (i, e) in visible.indexed) {
      if (i > 0) y += 12;
      if (collapsedWithGap && e.who.isYou) {
        dotsY = y;
        y += 18 + 12;
      }
      tops[e.who.id] = y;
      y += e.who.isYou ? 53 : 38;
    }
    final listHeight = y;

    // Rows that climb are painted last so they pass over everyone else.
    final order = [...Bidders.all]..sort((x, y) {
      double climb(Bidder b) => (tops[b.id] ?? -78) - (_lastTops[b.id] ?? tops[b.id] ?? 0);
      return climb(y).compareTo(climb(x));
    });
    final rows = <Widget>[];
    for (final b in order) {
      final entry = ranked.where((e) => e.who.id == b.id).firstOrNull;
      final rank = entry == null ? 0 : ranked.indexOf(entry) + 1;
      final shown = tops.containsKey(b.id);
      // Hidden rows park where they'd come from: the leader in the leader tile above the
      // divider (so a new #1 rises all the way into it and the old one drops out of it),
      // others below the list.
      final top = tops[b.id] ?? (rank == 1 ? _leaderPark : listHeight + 10);
      rows.add(
        _LiftRow(
          key: ValueKey(b.id),
          top: top,
          visible: shown,
          child: entry == null
              ? const SizedBox(height: 38)
              : _RankRow(entry: entry, rank: rank, standing: standing),
        ),
      );
    }
    _lastTops = {for (final b in Bidders.all) b.id: tops[b.id] ?? (b.id == leader.who.id ? _leaderPark : listHeight + 10)};
    rows.add(
      AnimatedPositioned(
        key: const ValueKey('dots'),
        duration: _move,
        curve: _curve,
        left: 0,
        top: dotsY ?? listHeight - 18,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 220),
          opacity: dotsY == null ? 0 : 1,
          child: Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text('···', style: VFont.manrope(13, FontWeight.w700, BidC.text3)),
          ),
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _FadeText('${a.count} bids placed', style: BidText.heading),
                  const SizedBox(height: 2),
                  _FadeText(leadLine, style: BidText.caption),
                ],
              ),
            ),
            const _LivePill(),
          ],
        ),
        const SizedBox(height: 14),
        AnimatedSize(
          duration: _move,
          curve: _curve,
          alignment: Alignment.topCenter,
          child: AnimatedSwitcher(
            duration: _LiftRow.duration,
            reverseDuration: const Duration(milliseconds: 420),
            // The new #1 lands once the climbing row reaches the tile; the old one sinks away first.
            switchInCurve: const Interval(0.5, 0.95, curve: Curves.easeOutBack),
            switchOutCurve: const Cubic(0.4, 0, 1, 1),
            layoutBuilder: (current, previous) =>
                Stack(alignment: Alignment.topCenter, children: [...previous, ?current]),
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: ScaleTransition(scale: Tween(begin: 0.86, end: 1.0).animate(anim), child: child),
            ),
            child: _LeaderTile(key: ValueKey(leader.who.id), entry: leader),
          ),
        ),
        const SizedBox(height: 14),
        const BidDivider(),
        const SizedBox(height: 14),
        AnimatedContainer(
          duration: _move,
          curve: _curve,
          height: listHeight,
          child: Stack(clipBehavior: Clip.none, children: rows),
        ),
        const SizedBox(height: 14),
        Align(
          alignment: Alignment.centerLeft,
          child: Pressable(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_expanded ? 'Show fewer bids' : 'Show all ${a.count} bids', style: BidText.captionStrong),
                const SizedBox(width: 4),
                AnimatedRotation(
                  turns: _expanded ? -0.25 : 0.25,
                  duration: const Duration(milliseconds: 280),
                  curve: _curve,
                  child: VSvg(BidAssets.chevron14, size: 14, color: darkTint(DarkInk.night900)),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Text that cross-fades (with a 6 pt rise) when its content changes.
class _FadeText extends StatelessWidget {
  const _FadeText(this.text, {required this.style});
  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: const Duration(milliseconds: 320),
    layoutBuilder: (current, previous) => Stack(alignment: Alignment.centerLeft, children: [...previous, ?current]),
    transitionBuilder: (child, anim) => FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, 0.25), end: Offset.zero).animate(anim),
        child: child,
      ),
    ),
    child: Text(text, key: ValueKey(text), style: style, maxLines: 1),
  );
}

/// Red "Live" pill with a softly pulsing dot.
class _LivePill extends StatefulWidget {
  const _LivePill();
  @override
  State<_LivePill> createState() => _LivePillState();
}

class _LivePillState extends State<_LivePill> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))
    ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  static Color get _dot => VTheme.pick(BidC.red500, DarkInk.accentRed);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 5, 12, 5),
      decoration: VTheme.dark
          ? DarkHue.red.pillBox(degrees: 122.6)
          : BoxDecoration(color: BidC.red100, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 7,
            height: 7,
            child: AnimatedBuilder(
              animation: _c,
              builder: (_, _) {
                final t = _c.value;
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Expanding halo
                    Positioned.fill(
                      child: Transform.scale(
                        scale: 1 + t * 1.2,
                        child: Opacity(
                          opacity: (1 - t) * 0.45,
                          child: DecoratedBox(
                            decoration: BoxDecoration(color: _dot, shape: BoxShape.circle),
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: _dot, shape: BoxShape.circle),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(width: 6),
          Text('Live', style: VTheme.dark ? BidText.captionStrong.copyWith(color: DarkHue.red.soft) : BidText.captionStrong),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar(this.who, {required this.size, required this.style});
  final Bidder who;
  final double size;
  final TextStyle style;

  /// Dark: each bidder's colour becomes its hue's disc recipe, initials `soft/hue` (2711:5451).
  static DarkHue _hue(Bidder b) => switch (b.id) {
    'uday' => DarkHue.green,
    'kavya' => DarkHue.pink,
    'rohan' => DarkHue.purple,
    'aisha' => DarkHue.orange,
    _ => DarkHue.blue,
  };

  @override
  Widget build(BuildContext context) {
    if (VTheme.dark) {
      final h = _hue(who);
      return Container(
        width: size,
        height: size,
        decoration: who.isYou
            ? const BoxDecoration(shape: BoxShape.circle, color: DarkInk.accentYellow)
            : h.discBox(),
        alignment: Alignment.center,
        // Your initial: text/on-light-colour on the yellow disc.
        child: Text(who.initials, style: style.copyWith(color: who.isYou ? VC.onLightColour : h.soft)),
      );
    }
    return _light();
  }

  Widget _light() => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: who.isYou ? VC.yellow500 : null,
      gradient: who.isYou
          ? null
          : LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [who.from, who.to],
              stops: const [0.0833, 0.9167],
            ),
    ),
    alignment: Alignment.center,
    child: Text(who.initials, style: style),
  );
}

/// Leader tile: 56 avatar + yellow crown badge, name, "On the throne · held 2m", amount.
/// When it's you, the tile sits in a green-bordered card (Figma 14 "Tile You").
class _LeaderTile extends StatelessWidget {
  const _LeaderTile({super.key, required this.entry});
  final BidEntry entry;

  @override
  Widget build(BuildContext context) {
    final you = entry.who.isYou;
    final row = Row(
      children: [
        SizedBox(
          width: 58,
          height: 58,
          child: Stack(
            children: [
              _Avatar(entry.who, size: 56, style: BidText.bodySmallStrong),
              Positioned(
                left: 38,
                top: 38,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: VTheme.pick(VC.yellow500, DarkInk.accentYellow), // rank-tile/crown-bg
                    shape: BoxShape.circle,
                    border: Border.all(color: VTheme.pick(VC.white, DarkInk.night100), width: 2), // crown-stroke
                  ),
                  alignment: Alignment.center,
                  child: const VSvg(BidAssets.trophy, size: 11),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(entry.who.name, style: BidText.bodyMediumStrong),
              const SizedBox(height: 2),
              Text('On the throne · ${heldFor(entry.since)}', style: BidText.caption),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            RollingAmount(value: entry.amount, style: BidText.title),
            Text('started at ₹1', style: BidText.caption),
          ],
        ),
      ],
    );
    if (!you) return row;
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
      decoration: BoxDecoration(
        color: VTheme.pick(VC.white, DarkInk.night100), // rank-tile/bg
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: VTheme.pick(VC.green500, DarkInk.accentGreen), width: 1.5),
        boxShadow: VTheme.pick(const [
          BoxShadow(color: Color(0x380ACE82), offset: Offset(0, 6), blurRadius: 9),
        ], DarkInk.elevation3),
      ),
      child: row,
    );
  }
}

/// Ranks 2+: rank, 34 avatar, name, amount. Your row gets a coloured card (yellow #2, red #3+).
class _RankRow extends StatelessWidget {
  const _RankRow({required this.entry, required this.rank, required this.standing});
  final BidEntry entry;
  final int rank;
  final BidStanding standing;

  @override
  Widget build(BuildContext context) {
    final you = entry.who.isYou;
    final row = Row(
      children: [
        SizedBox(
          width: 18,
          child: Text('$rank', style: VFont.manrope(13, FontWeight.w700, you ? VC.ink : BidC.text3), maxLines: 1),
        ),
        const SizedBox(width: 12),
        _Avatar(entry.who, size: 34, style: BidText.captionStrong),
        const SizedBox(width: 12),
        Expanded(child: Text(entry.who.name, style: BidText.bodySmallStrong, maxLines: 1)),
        const SizedBox(width: 12),
        Text(inr(entry.amount), style: VFont.manrope(13, FontWeight.w700, you ? VC.ink : VC.text2)),
      ],
    );
    if (!you) return Padding(padding: const EdgeInsets.symmetric(vertical: 2), child: row);
    final c = standing == BidStanding.outbid
        ? VTheme.pick(VC.yellow500, DarkInk.accentYellow)
        : VTheme.pick(BidC.red500, DarkInk.accentRed);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 320),
      padding: const EdgeInsets.fromLTRB(10, 8, 12, 8),
      decoration: BoxDecoration(
        color: VTheme.pick(VC.white, DarkInk.night100), // rank-tile/bg
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c, width: 1.5),
        boxShadow: VTheme.dark
            ? DarkInk.elevation3
            : [
                BoxShadow(
                  color: c.withValues(alpha: 0x38 / 255),
                  offset: const Offset(0, 6),
                  blurRadius: 9,
                ),
              ],
      ),
      child: row,
    );
  }
}

/// ₹ amount that counts to its new value (Indian grouping kept while rolling).
class RollingAmount extends StatefulWidget {
  const RollingAmount({super.key, required this.value, required this.style, this.from});
  final int value;
  final int? from;
  final TextStyle style;

  @override
  State<RollingAmount> createState() => _RollingAmountState();
}

class _RollingAmountState extends State<RollingAmount> {
  late final int _start = widget.from ?? widget.value;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: _start.toDouble(), end: widget.value.toDouble()),
      duration: const Duration(milliseconds: 700),
      curve: const Cubic(0.22, 1, 0.36, 1),
      builder: (_, v, _) => Text(inr(v.round()), style: widget.style, maxLines: 1),
    );
  }
}

/// "Top bid right now ₹816 · Started at ₹1 / Listed yesterday" — or, once you've bid,
/// "Your bid · #1 of 93 ₹836" with "49 bids left · Withdraw" under it.
class BidSummary extends StatelessWidget {
  const BidSummary({super.key, required this.auction, required this.onWithdraw});
  final Auction auction;
  final VoidCallback onWithdraw;

  @override
  Widget build(BuildContext context) {
    final mine = auction.mine;
    final label = mine == null ? 'Top bid right now' : 'Your bid · #${auction.myRank} of ${auction.count}';
    final amount = mine?.amount ?? auction.topBid;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _FadeText(label, style: VFont.manrope(12, FontWeight.w700, VC.text2)),
                  RollingAmount(value: amount, style: BidText.display),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Started at ₹1', style: BidText.bodySmallStrong),
                  Text('Listed yesterday', style: BidText.caption),
                ],
              ),
            ),
          ],
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 360),
          curve: const Cubic(0.22, 1, 0.36, 1),
          alignment: Alignment.topLeft,
          child: mine == null
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Row(
                    children: [
                      Text('${math.max(0, auction.bidsLeft)} bids left  ·', style: BidText.caption),
                      const SizedBox(width: 6),
                      Pressable(
                        onTap: onWithdraw,
                        child: Text(
                          'Withdraw',
                          style: VFont.manrope(
                            12,
                            FontWeight.w700,
                            VC.text2,
                          ).copyWith(decoration: TextDecoration.underline, decorationColor: VC.text2),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}


/// A leaderboard row that moves with drama. Climbing: it lifts off the list as a raised white
/// card (scale 1.08, deep shadow), rises with an overshoot, then settles back down. Dropping:
/// it waits a beat, sinks slightly and slides down. Rows that leave the list fade at the end of
/// their move; rows that join fade in at the start.
class _LiftRow extends StatefulWidget {
  const _LiftRow({super.key, required this.top, required this.visible, required this.child});
  final double top;
  final bool visible;
  final Widget child;

  static const duration = Duration(milliseconds: 1250);

  @override
  State<_LiftRow> createState() => _LiftRowState();
}

class _LiftRowState extends State<_LiftRow> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: _LiftRow.duration, value: 1);
  late double _from = widget.top, _to = widget.top;
  late double _fromOpacity = widget.visible ? 1 : 0;
  bool _up = false;

  static const _lift = Interval(0, 0.2, curve: Curves.easeOutCubic);
  static const _rise = Interval(0.12, 0.78, curve: Cubic(0.5, 0, 0.25, 1.22)); // ease-in-out + overshoot
  static const _settle = Interval(0.7, 1, curve: Curves.easeOutBack);
  static const _drop = Interval(0.22, 0.86, curve: Cubic(0.45, 0, 0.2, 1.06));

  double get _y {
    final t = _c.value;
    return _from + (_to - _from) * (_up ? _rise : _drop).transform(t);
  }

  @override
  void didUpdateWidget(_LiftRow old) {
    super.didUpdateWidget(old);
    if (widget.top != old.top || widget.visible != old.visible) {
      _fromOpacity = _opacity;
      _from = _y;
      _to = widget.top;
      _up = _to < _from - 1;
      _c.forward(from: 0);
    }
  }

  double get _opacity {
    final t = _c.value;
    final target = widget.visible ? 1.0 : 0.0;
    if (_fromOpacity == target) return target;
    // Leaving: hold until the move is nearly done. Joining: appear early.
    final k = widget.visible
        ? const Interval(0.15, 0.4).transform(t)
        : const Interval(0.72, 0.95).transform(t);
    return _fromOpacity + (target - _fromOpacity) * k;
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final t = _c.value;
        final moving = _from != _to;
        // Elevation: 0 → 1 while lifting, back to 0 while settling (climbers only).
        final e = moving && _up ? _lift.transform(t) * (1 - _settle.transform(t)).clamp(0.0, 1.0) : 0.0;
        // Droppers dip a touch mid-move.
        final dip = moving && !_up ? math.sin(math.pi * _drop.transform(t).clamp(0.0, 1.0)) : 0.0;
        final scale = 1 + 0.08 * e - 0.03 * dip;
        return Positioned(
          left: 0,
          right: 0,
          top: _y,
          child: IgnorePointer(
            ignoring: !widget.visible,
            child: Opacity(
              opacity: _opacity.clamp(0.0, 1.0),
              child: Transform.scale(
                scale: scale,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    if (e > 0.001)
                      Positioned(
                        left: -10,
                        right: -10,
                        top: -6,
                        bottom: -6,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: VC.white.withValues(alpha: e),
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF000000).withValues(alpha: 0.20 * e),
                                offset: Offset(0, 14 * e),
                                blurRadius: 28 * e,
                              ),
                              BoxShadow(
                                color: const Color(0xFF000000).withValues(alpha: 0.08 * e),
                                offset: Offset(0, 2 * e),
                                blurRadius: 6 * e,
                              ),
                            ],
                          ),
                        ),
                      ),
                    child!,
                  ],
                ),
              ),
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}
