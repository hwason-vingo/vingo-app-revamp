import 'package:flutter/widgets.dart';

import '../bid/pdp_screen.dart';
import '../widgets/primitives.dart';
import 'drop_card.dart' show isLive, opensLeft;
import 'drop_carousel.dart';
import 'end_of_bid/similar_listings_page.dart';
import 'events_data.dart';
import 'events_ui.dart';
import 'previous_drops.dart';

/// Events hub body under "Header · Events selected" (Figma "Bid flow · 01 Home" 1553:30040,
/// "01b Home · Drop live" 1558:30138, "02 Home · Full scroll" 1553:30155). Frame y − 277 = body y.
///
///   11   "Drops of this week" + arrow (38)
///   49   coverflow band (424; centre card top at 65)
///   473  "Previous drops" + See all (29)
///   521  2 × 2 grid (560)
class EventsBody extends StatefulWidget {
  const EventsBody({super.key});

  @override
  State<EventsBody> createState() => _EventsBodyState();
}

class _EventsBodyState extends State<EventsBody> {
  final _clock = EventsClock();
  final _reminded = <String>{};

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  void _toggleBell(Drop d) => setState(() => _reminded.contains(d.id) ? _reminded.remove(d.id) : _reminded.add(d.id));

  /// Live drop → its PDP; upcoming drop → the "02b · Opens soon" PDP counting down to opening.
  void _open(Drop d) {
    if (!isLive(d, _clock)) {
      pushPage(context, BidPdpScreen(product: d.bidProduct, opensIn: opensLeft(d, _clock)));
      return;
    }
    pushPage(context, d.product != null
        ? const BidPdpScreen(initialState: BidDemo.winning)
        : BidPdpScreen(product: d.bidProduct, initialState: BidDemo.winning));
  }

  @override
  Widget build(BuildContext context) {
    return EventsBackdrop(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 11),
          DropsOfTheWeek(drops: kDrops, clock: _clock, reminded: _reminded, onBell: _toggleBell, onOpen: _open),
          SizedBox(
            height: 29,
            child: SectionHeader(
              title: 'Previous drops',
              trailing: SeeAll(onTap: () => pushPage(context, const SimilarListingsPage())),
            ),
          ),
          const SizedBox(height: 19),
          const PreviousDropsGrid(drops: kPreviousDrops),
          // Figma: grid ends 130 px above the frame bottom; the feed adds nav clearance + inset (126).
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}
