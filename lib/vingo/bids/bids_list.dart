import 'package:flutter/widgets.dart';

import '../widgets/primitives.dart';
import 'bids_chat.dart';
import 'bids_kit.dart';

// Bids (mock) — the Bids tab (List 2): 3402:763 default · 3423:1541 outbid while away ·
// 3423:1653 pay now · 3423:1767 last minutes · 3423:1881 found a home · 3423:2029 empty.
// Every row shows a status; only the single most urgent bid becomes the coloured card on top.
// Rows are SCRIPTED demo data. TODO(before launch): statuses and countdowns from real data.

enum ListState { normal, outbid, payNow, lastMinutes, foundHome, empty }

enum _Status { turn, waiting, agreed, done }

class _Row {
  const _Row(this.title, this.line, this.price, this.status, this.product, this.seller, {this.kind = _Status.waiting, this.lineStrong = false, this.thinking = false, this.statusColor = BC.text2});
  final String title, line, price, status, product, seller;
  final _Status kind;
  final bool lineStrong, thinking;
  final Color statusColor;
}

class BidsListScreen extends StatefulWidget {
  const BidsListScreen({super.key, this.state = ListState.normal, this.bottomPadding = 100});
  final ListState state;
  final double bottomPadding;
  @override
  State<BidsListScreen> createState() => _BidsListScreenState();
}

class _BidsListScreenState extends State<BidsListScreen> {
  int _filter = 0;
  static const _filters = ['All', 'Your turn', 'Waiting', 'Agreed'];

  List<_Row> get _rows {
    const rest = [
      _Row('Titan Classic', 'Dev is away till 9 am', '₹3,200', 'Highest bid', 'watch.jpg', 'dev.jpg', statusColor: BC.saving),
      _Row('Guitar amp', 'Arrives Tuesday', '₹4,500', 'Saved ₹1,500', 'amp.jpg', 'meera.jpg', kind: _Status.agreed, statusColor: BC.saving),
      _Row('White sneakers', '3 more near ₹1,800', '₹1,800', 'Found a home', 'shoe.jpg', 'dev.jpg', kind: _Status.done),
    ];
    if (widget.state == ListState.normal) {
      return const [
        _Row('PS5', 'Farhan’s turn to reply', '₹34,000', 'Thinking', 'ps5.jpg', 'farhan.jpg', lineStrong: true, thinking: true, statusColor: BC.ink),
        _Row('Fujifilm X-T30', 'Someone bid ₹54,000', '₹52,500', '₹1,500 behind', 'cam.jpg', 'meera.jpg', kind: _Status.turn, lineStrong: true, statusColor: BC.behind),
        _Row('DJI Mini 3', 'Pay now, delivery is free', '₹29,500', '11:42 left', 'drone.jpg', 'farhan.jpg', kind: _Status.turn, statusColor: BC.urgent),
        ...rest,
      ];
    }
    return const [
      _Row('Fujifilm X-T30', 'You: ₹54,500', '₹54,500', 'Highest bid', 'cam.jpg', 'meera.jpg', statusColor: BC.saving),
      _Row('DJI Mini 3', 'Farhan is thinking it over', '₹29,500', 'Thinking', 'drone.jpg', 'farhan.jpg', thinking: true, statusColor: BC.ink),
      ...rest,
    ];
  }

  void _open(ChatStage s) => pushPage(context, BidsChatScreen(stage: s));

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top - 47;
    final s = widget.state;
    final tone = switch (s) {
      ListState.payNow => BidTone.green,
      ListState.lastMinutes => BidTone.rose,
      _ => BidTone.blue,
    };
    final kinds = [null, _Status.turn, _Status.waiting, _Status.agreed];
    final rows = _rows.where((r) => _filter == 0 || r.kind == kinds[_filter]).toList();
    return ColoredBox(
      color: BC.white,
      child: Stack(
        children: [
          BidWash(tone: tone),
          Positioned.fill(
            child: ListView(
              padding: EdgeInsets.fromLTRB(20, top + 60, 20, widget.bottomPadding + 40),
              children: [
                Row(
                  children: [
                    Expanded(child: Text('Bids', style: bPjs(28))),
                    Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(color: Color(0xDBFFFFFF), shape: BoxShape.circle, boxShadow: [BoxShadow(color: Color(0x120B2A4A), blurRadius: 14, offset: Offset(0, 4))]),
                      alignment: Alignment.center,
                      child: VSvg(bidAsset('ic_search.svg'), size: 20),
                    ),
                  ],
                ),
                if (s == ListState.empty)
                  _Empty(height: MediaQuery.sizeOf(context).height - top - 60 - 40 - widget.bottomPadding - 60)
                else ...[
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      for (var i = 0; i < _filters.length; i++) ...[
                        if (i > 0) const SizedBox(width: 8),
                        Pressable(
                          onTap: () => setState(() => _filter = i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: i == _filter ? BC.white : BC.chipIdle,
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: i == _filter ? const [BoxShadow(color: Color(0x140B2A4A), blurRadius: 10, offset: Offset(0, 3))] : null,
                            ),
                            child: Text(
                              _filters[i],
                              style: VFontPjs.pill(i == _filter),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (s != ListState.normal) ...[const SizedBox(height: 32), _TopCard(state: s, onTap: () => _open(_stageFor(s)))],
                  SizedBox(height: s == ListState.normal ? 32 : 22),
                  for (final r in rows) ...[
                    _RowView(row: r, onTap: r.title == 'PS5' ? () => _open(ChatStage.fromList) : null),
                    const SizedBox(height: 22),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  static ChatStage _stageFor(ListState s) => switch (s) {
    ListState.outbid => ChatStage.backInChat,
    ListState.payNow => ChatStage.agreed,
    ListState.lastMinutes => ChatStage.lastMinutes,
    ListState.foundHome => ChatStage.foundHome,
    _ => ChatStage.firstBid,
  };
}

abstract final class VFontPjs {
  static TextStyle pill(bool on) => bPjs(14, w: on ? FontWeight.w600 : FontWeight.w400, c: on ? BC.ink : BC.text2, ls: 0).copyWith(height: 20 / 14);
}

class _RowView extends StatelessWidget {
  const _RowView({required this.row, this.onTap});
  final _Row row;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final body = Row(
      children: [
        ProductFace(product: bidAsset(row.product), seller: bidAsset(row.seller)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(row.title, style: bOnest(15)),
              const SizedBox(height: 4),
              Text(row.line, style: bMan(14, c: row.lineStrong ? BC.ink : BC.text2), maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(row.price, style: bPjs(15, w: FontWeight.w700)),
            const SizedBox(height: 5),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (row.thinking) ...[const ThinkingBars(count: 5, gap: 2), const SizedBox(width: 6)],
                Text(row.status, style: bMan(13, w: FontWeight.w700, c: row.statusColor)),
              ],
            ),
          ],
        ),
      ],
    );
    return onTap == null ? body : Pressable(scale: 0.98, onTap: onTap, child: body);
  }
}

/// The single most urgent bid, as the coloured card on top.
class _TopCard extends StatelessWidget {
  const _TopCard({required this.state, required this.onTap});
  final ListState state;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final (tone, l1, c1, l2, button) = switch (state) {
      ListState.outbid => (BidTone.amber, '₹500 behind', BC.behind, 'Still ₹4,500 off', '₹35,500'),
      ListState.payNow => (BidTone.green, '11:42', BC.urgent, 'Free delivery', 'Pay now'),
      ListState.lastMinutes => (BidTone.rose, '1:58', BC.urgent, 'Then ₹448 more', 'Pay now'),
      _ => (BidTone.blue, 'Found a new home', BC.ink, '3 near ₹35,500', 'See them'),
    };
    const r = BorderRadius.all(Radius.circular(28));
    return Pressable(
      scale: 0.98,
      onTap: onTap,
      child: BidCardShell(
        tone: tone,
        width: 362,
        radius: r,
        padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
        child: Row(
          children: [
            ProductFace(product: bidAsset('ps5.jpg'), seller: bidAsset('farhan.jpg')),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('PS5', style: bOnest(15)),
                  const SizedBox(height: 2),
                  Text(l1, style: bMan(13, w: FontWeight.w700, c: c1)),
                  Text(l2, style: bMan(13, c: BC.text2)),
                ],
              ),
            ),
            Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(color: BC.ink, borderRadius: BorderRadius.circular(22)),
              alignment: Alignment.center,
              child: Text(button, style: button.startsWith('₹') ? bPjs(15, w: FontWeight.w700, c: BC.white) : bOnest(14, c: BC.white)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.height});
  final double height;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        VSvg('assets/vingo/common/ic_gavel.svg', size: 28, color: BC.ink),
        const SizedBox(height: 12),
        Text('Your first bid starts here', style: bOnest(18)),
        const SizedBox(height: 16),
        Pressable(
          onTap: () => Navigator.of(context).maybePop(),
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(color: BC.ink, borderRadius: BorderRadius.circular(22)),
            alignment: Alignment.center,
            child: Text('Explore', style: bOnest(14, c: BC.white)),
          ),
        ),
      ],
    ),
  );
}
