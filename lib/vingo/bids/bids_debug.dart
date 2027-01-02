import 'package:flutter/widgets.dart';

import '../shell/bottom_nav.dart';
import '../widgets/primitives.dart';
import 'bids_chat.dart';
import 'bids_kit.dart';
import 'bids_list.dart';
import 'bids_order.dart';

// Bids (mock) — `?page=bids-…` deep links for QA screenshots, one per Figma frame
// (page "Bids" 3379:2372). See docs/VINGO_FINAL.md.

final Map<String, Widget Function(BuildContext)> bidsDebugPages = {
  // List 2
  'bids': (_) => const _ListPage(ListState.normal), // 3402:763
  'bids-outbid-away': (_) => const _ListPage(ListState.outbid), // 3423:1541
  'bids-pay-now': (_) => const _ListPage(ListState.payNow), // 3423:1653
  'bids-last-minutes': (_) => const _ListPage(ListState.lastMinutes), // 3423:1767
  'bids-found-home': (_) => const _ListPage(ListState.foundHome), // 3423:1881
  'bids-empty': (_) => const _ListPage(ListState.empty), // 3423:2029
  // Chat (Flow 2, Wait, Bid, Away, Pay, Order)
  for (final s in ChatStage.values) 'bids-chat-${_kebab(s.name)}': (_) => BidsChatScreen(stage: s),
  'bids-chat-pay-fails': (_) => const BidsChatScreen(stage: ChatStage.agreed, payFails: true), // drive 3420:2903 by tapping
  // Order
  'bids-payment': (_) => _payment(), // 3427:1889
  'bids-paying': (_) => _payment(paying: true), // 3427:2005
  'bids-its-yours': (_) => const ItsYoursScreen(saved: 4948, autoClose: false), // 3427:2128
  // Lock-screen alerts (debug only)
  'bids-alert-outbid': (_) => const LockAlert(tone: BidTone.blue, title: 'You’re ₹500 behind on the PS5', body: 'Bid ₹35,500 to get back in front. You’d still save ₹4,500.', open: ChatStage.backInChat), // 3420:1480
  'bids-alert-agreed': (_) => const LockAlert(tone: BidTone.green, title: 'Farhan said yes to ₹35,500', body: 'Pay in 15 minutes and delivery and quality check are free.', open: ChatStage.agreed), // 3420:2302
  'bids-alert-two-minutes': (_) => const LockAlert(tone: BidTone.rose, title: '2 minutes left on your PS5', body: 'Pay now and save ₹448 on delivery and quality check.', open: ChatStage.lastMinutes), // 3420:2424
};

String _kebab(String camel) => camel.replaceAllMapped(RegExp('[A-Z]'), (m) => '-${m[0]!.toLowerCase()}');

Widget _payment({bool paying = false}) => PaymentScreen(
  amount: 35500,
  off: 4500,
  seconds: 11 * 60 + 42,
  sellerName: 'Farhan',
  product: bidAsset('ps5.jpg'),
  seller: bidAsset('farhan.jpg'),
  paying: paying,
);

/// A list state with the bottom nav, as the tab shows it.
class _ListPage extends StatelessWidget {
  const _ListPage(this.state);
  final ListState state;
  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Stack(
      children: [
        Positioned.fill(child: BidsListScreen(state: state)),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: BottomNav(active: NavTab.bids, onChange: (_) => Navigator.of(context).maybePop(), bottomInset: (bottom - BottomNav.bottomGap).clamp(0, 100)),
        ),
      ],
    );
  }
}

/// Lock-screen alert (debug page only): tap the notification to open the chat.
class LockAlert extends StatelessWidget {
  const LockAlert({super.key, required this.tone, required this.title, required this.body, required this.open});
  final BidTone tone;
  final String title, body;
  final ChatStage open;
  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top - 47;
    return ColoredBox(
      color: BC.white,
      child: Stack(
        children: [
          BidWash(tone: tone),
          Positioned(
            left: 0,
            right: 0,
            top: top + 110,
            child: Column(
              children: [
                Text('Saturday 2 January', style: bMan(18, w: FontWeight.w500)),
                Text('9:41', style: bPjs(76, w: FontWeight.w700)),
              ],
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            top: top + 562,
            child: Pressable(
              scale: 0.98,
              onTap: () => pushPage(context, BidsChatScreen(stage: open)),
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
                decoration: BoxDecoration(
                  color: const Color(0xF2FFFFFF),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [BoxShadow(color: Color(0x1F0B2A4A), blurRadius: 24, offset: Offset(0, 8))],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.asset(bidAsset('ps5.jpg'), width: 38, height: 38, fit: BoxFit.cover)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [Expanded(child: Text(title, style: bMan(15, w: FontWeight.w700))), Text('now', style: bMan(13, c: BC.text2))]),
                          const SizedBox(height: 2),
                          Text(body, style: bMan(14, c: BC.text2)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
