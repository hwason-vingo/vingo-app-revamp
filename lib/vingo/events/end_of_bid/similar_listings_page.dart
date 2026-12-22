import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/widgets.dart';

import '../../bid/bid_models.dart';
import '../../bid/dark_paint.dart';
import '../../home/home_data.dart' show Product;
import '../../home/product_card.dart';
import '../../theme.dart';
import '../../widgets/cue.dart';
import '../../widgets/primitives.dart';
import '../events_ui.dart' show showEventsToast;
import 'eob_data.dart';

const _ev = 'assets/vingo/events';

/// "Similar listings · See all" (1718:1328, spec 1762:1657): buy-now listings like the drop that
/// just ended. Blush wash, back / search, "Still want one?", the ended lot with a "Remind me"
/// toggle, filter chips, count + sort, and a 2-column grid of Home product cards.
class SimilarListingsPage extends StatefulWidget {
  const SimilarListingsPage({super.key});

  @override
  State<SimilarListingsPage> createState() => _SimilarListingsPageState();
}

enum _Sort { lowest, newest, rated }

class _SimilarListingsPageState extends State<SimilarListingsPage> {
  static const _filters = ['All', '1:64', 'Sealed', 'Loose', 'Under ₹1,000', 'JDM'];
  String _filter = 'All';
  _Sort _sort = _Sort.lowest;
  bool _sorted = false; // the Figma order until the sort is changed
  bool _remind = false;

  List<SimilarListing> get _items {
    final list = kSimilarListings.where((s) => switch (_filter) {
      'Sealed' => s.sealed,
      'Loose' => !s.sealed,
      'Under ₹1,000' => s.price < 1000,
      'JDM' => s.jdm,
      _ => true,
    }).toList();
    if (!_sorted) return list;
    switch (_sort) {
      case _Sort.lowest:
        list.sort((a, b) => a.price.compareTo(b.price));
      case _Sort.newest:
        list.sort((a, b) => a.newest.compareTo(b.newest));
      case _Sort.rated:
        list.sort((a, b) => b.rating.compareTo(a.rating));
    }
    return list;
  }

  /// Figma copy says "24 available now" for the full catalogue; filters narrow it proportionally.
  int get _available => _filter == 'All' ? 24 : (24 * _items.length / kSimilarListings.length).round();

  String get _sortLabel => switch (_sort) {
    _Sort.lowest => 'Lowest price',
    _Sort.newest => 'Newest',
    _Sort.rated => 'Best rated',
  };

  static Product _product(SimilarListing s) => Product(
    title: s.title,
    photo: s.image,
    price: inr(s.price),
    was: inr(s.was),
    save: 'Save ${inr(s.save)}',
    condition: s.condition,
  );

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final dy = top - 62;
    final items = _items;

    final rows = <Widget>[];
    for (var r = 0; r * 2 < items.length; r++) {
      if (r > 0) rows.add(const SizedBox(height: 24));
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _card(items[r * 2])),
            const SizedBox(width: 16),
            Expanded(child: r * 2 + 1 < items.length ? _card(items[r * 2 + 1]) : const SizedBox()),
          ],
        ),
      );
    }

    return ColoredBox(
      color: VC.white,
      child: Stack(
        children: [
          // Blush wash (402 × 260).
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 260 + dy,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  // events/see-all/blush: deep/red/900 100 % → 0 in dark.
                  colors: VTheme.pick(const [Color(0x8CFFCFC6), Color(0x00FFCFC6)], const [Color(0xFF5F272A), Color(0x005F272A)]),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context).copyWith(dragDevices: PointerDeviceKind.values.toSet()),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                padding: EdgeInsets.only(top: 78 + dy, bottom: bottom + 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Row(
                        children: [
                          Pressable(
                            onTap: () => Navigator.of(context).maybePop(),
                            scale: 0.9,
                            child: VSvg('$_ev/see_back.svg', size: 24, color: darkTint(DarkInk.night900)),
                          ),
                          const Spacer(),
                          Pressable(onTap: () {}, scale: 0.9, child: VSvg('$_ev/see_search.svg', size: 24, color: darkTint(DarkInk.night900))),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Still want one?', style: VFont.titleLarge),
                          const SizedBox(height: 5),
                          Text(
                            'Cars like the Datsun 240Z, ready to buy now.',
                            style: VFont.manrope(14, FontWeight.w500, VC.text2),
                          ),
                          const SizedBox(height: 20),
                          _context(),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 36,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        itemCount: _filters.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (_, i) => _chip(_filters[i]),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Row(
                        children: [
                          Text('$_available available now', style: VFont.manrope(13, FontWeight.w500, VC.text2)),
                          const Spacer(),
                          Pressable(
                            onTap: () => setState(() {
                              _sorted = true;
                              _sort = _Sort.values[(_sort.index + 1) % _Sort.values.length];
                            }),
                            child: Row(
                              children: [
                                VSvg('$_ev/see_ic_swap.svg', size: 16, color: darkTint(DarkInk.night900)),
                                const SizedBox(width: 6),
                                Text(_sortLabel, style: VFont.bodySmallStrong),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: AnimatedSwitcher(
                        duration: VMotion.base,
                        switchInCurve: VMotion.out,
                        child: Column(key: ValueKey('$_filter$_sort'), children: rows),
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

  Widget _card(SimilarListing s) => ProductCard(product: _product(s));

  Widget _chip(String label) {
    final on = label == _filter;
    return Pressable(
      onTap: () => setState(() => _filter = label),
      child: AnimatedContainer(
        duration: VMotion.fast,
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: on ? VC.ink : VC.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: on ? VC.ink : VTheme.pick(const Color(0xFFD1D1D1), DarkInk.night600)),
        ),
        child: Text(label, style: VFont.onest(14, FontWeight.w500, on ? VC.white : VC.ink)),
      ),
    );
  }

  /// The drop that just ended + Remind me (bell fills when on).
  Widget _context() => Container(
    height: 64,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    decoration: BoxDecoration(color: VC.bg2, borderRadius: BorderRadius.circular(16)),
    child: Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.asset(kEobItem.image, width: 44, height: 44, fit: BoxFit.cover),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Datsun 240Z ’71 · 1:64', maxLines: 1, overflow: TextOverflow.ellipsis, style: VFont.bodySmallStrong),
              Text('Went for ₹1,240', style: VFont.manrope(12, FontWeight.w500, VC.text2)),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Pressable(
          onTap: () {
            setState(() => _remind = !_remind);
            if (_remind) showEventsToast(context, 'We’ll remind you when one drops');
          },
          child: Row(
            children: [
              Cue(
                kind: CueKind.wobble,
                active: _remind,
                child: VSvg('$_ev/see_ic_bell.svg', size: 16, color: darkTint(DarkInk.night900)),
              ),
              const SizedBox(width: 6),
              Text(_remind ? 'Reminder on' : 'Remind me', style: VFont.onest(14, FontWeight.w600, VC.ink)),
            ],
          ),
        ),
      ],
    ),
  );
}
