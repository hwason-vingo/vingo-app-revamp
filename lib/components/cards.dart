import 'dart:async';

import 'package:flutter/widgets.dart';

import '../assets/images.dart';
import '../icons/icon.dart';
import '../theme/theme.dart';
import '../ui/primitives.dart';
import 'basics.dart';

// ── Listing Card ───────────────────────────────────────────────────────────
// Figma: Listing Card (8:90) — Size=Rail/Type=Buy now (8:16, 164x232), Rail/Auction (8:28),
// Full/Buy now (8:42, 354x424), Full/Auction (8:65).
enum ListingCardSize { rail, full }

enum ListingType { buyNow, auction }

String formatCountdown(int ms) {
  final total = (ms / 60000).floor().clamp(0, 1 << 31);
  final d = total ~/ 1440;
  final h = (total % 1440) ~/ 60;
  final m = total % 60;
  if (d > 0) return '${d}d ${h}h';
  if (h > 0) return '${h}h ${m}m';
  return '${m}m';
}

/// Listing data as drawn in Figma (shared by feeds, rails and grids).
class Listing {
  const Listing({
    this.type = ListingType.buyNow,
    required this.title,
    required this.meta,
    required this.price,
    required this.priceNote,
    required this.image,
    this.badge,
    this.hideBadge = false,
    this.countdown,
  });
  final ListingType type;
  final String title, meta, price, priceNote;
  final Photo image;
  final BadgeType? badge;
  final bool hideBadge;
  final String? countdown;
}

class ListingCard extends StatefulWidget {
  const ListingCard({
    super.key,
    this.size = ListingCardSize.rail,
    this.type = ListingType.buyNow,
    this.title = 'iPhone 15 Pro, 256 GB',
    this.meta = 'Like new · Indiranagar',
    this.price = '₹62,000',
    this.priceNote = '★ 4.9',
    this.image = Photo.phone,
    this.badge,
    this.hideBadge = false,
    this.badgeLabel,
    this.countdown = '2h 14m',
    this.endsAt,
    this.rating = '4.92 (52)',
    this.pages = 5,
    this.pageIndex = 0,
    this.saved = false,
    this.onToggleSave,
    this.onPress,
    this.width,
  });

  ListingCard.from(Listing l, {Key? key, VoidCallback? onPress})
      : this(
          key: key,
          type: l.type,
          title: l.title,
          meta: l.meta,
          price: l.price,
          priceNote: l.priceNote,
          image: l.image,
          badge: l.badge,
          hideBadge: l.hideBadge,
          countdown: l.countdown ?? '2h 14m',
          onPress: onPress,
        );

  final ListingCardSize size;
  final ListingType type;
  final String title;

  /// Condition · area line.
  final String meta;
  final String price;

  /// Text after the price: "★ 4.9" (Buy now) or "12 bids" (Auction).
  final String priceNote;
  final Photo image;

  /// Photo badge. Defaults: Verified for Buy now, Live for Auction.
  final BadgeType? badge;
  final bool hideBadge;

  /// Overrides the badge label. Live badges default to `LIVE · <countdown>`.
  final String? badgeLabel;

  /// Static countdown text for Live/Ending badges, e.g. "2h 14m".
  final String countdown;

  /// When the auction ends; when set the countdown ticks live (every 30s).
  final DateTime? endsAt;

  /// Full size only.
  final String rating;
  final int pages, pageIndex;
  final bool saved;
  final VoidCallback? onToggleSave;
  final VoidCallback? onPress;

  /// Full size: width (default 354; `double.infinity` = fill the parent like RN `width: '100%'`).
  final double? width;

  @override
  State<ListingCard> createState() => _ListingCardState();
}

class _ListingCardState extends State<ListingCard> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _arm();
  }

  @override
  void didUpdateWidget(ListingCard old) {
    super.didUpdateWidget(old);
    if (old.endsAt != widget.endsAt) _arm();
  }

  void _arm() {
    _timer?.cancel();
    if (widget.endsAt != null) {
      _timer = Timer.periodic(const Duration(seconds: 30), (_) => setState(() {}));
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final c = context.colors;
    final full = w.size == ListingCardSize.full;
    final time = w.endsAt == null
        ? w.countdown
        : formatCountdown(w.endsAt!.difference(DateTime.now()).inMilliseconds);
    final badgeType = w.hideBadge ? null : (w.badge ?? (w.type == ListingType.auction ? BadgeType.live : BadgeType.verified));
    final label = w.badgeLabel ??
        (badgeType == BadgeType.live
            ? 'LIVE · $time'
            : badgeType == BadgeType.ending
                ? 'Ends in $time'
                : null);
    final inset = full ? 14.0 : 10.0;
    final heart = full ? 26.0 : 22.0;
    return LayoutBuilder(builder: (context, box) {
    final fill = w.width == double.infinity && box.hasBoundedWidth;
    final cardW = full ? (fill ? box.maxWidth : (w.width == double.infinity ? 354.0 : (w.width ?? 354.0))) : 164.0;

    final photo = ClipRRect(
      borderRadius: BorderRadius.circular(full ? Radii.xl : Radii.lg),
      child: SizedBox(
        width: cardW,
        height: full ? 336 : 164,
        child: Stack(children: [
          Positioned.fill(child: Img(w.image.asset, fit: BoxFit.cover)),
          if (badgeType != null) Positioned(left: inset, top: inset, child: VBadge(type: badgeType, label: label)),
          Positioned(
            right: inset,
            top: inset,
            child: Tap(
              onPress: w.onToggleSave,
              hitSlop: 8,
              child: VIcon('heart', size: heart, color: w.saved ? c.iconLive : Neutral.n0),
            ),
          ),
          if (full)
            Positioned(
              top: 316,
              left: 0,
              right: 0,
              height: 7,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: gapped(6, [
                  for (var i = 0; i < w.pages; i++)
                    Opacity(
                      opacity: i == w.pageIndex ? 1 : 0.6,
                      child: Container(
                        width: i == w.pageIndex ? 7 : 6,
                        height: i == w.pageIndex ? 7 : 6,
                        decoration: BoxDecoration(color: Neutral.n0, borderRadius: BorderRadius.circular(4)),
                      ),
                    ),
                ], horizontal: true),
              ),
            ),
        ]),
      ),
    );

    final Widget text = full
        ? Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Flexible(child: VText(w.title, variant: T.bodyLargeStrong, maxLines: 1)),
              const SizedBox(width: 8),
              Row(mainAxisSize: MainAxisSize.min, children: [
                VIcon('star', size: 12, color: c.iconPrimary),
                const SizedBox(width: 4),
                VText(w.rating, variant: T.bodyMedium),
              ]),
            ]),
            const SizedBox(height: 2),
            VText(w.meta, variant: T.bodyMedium, color: c.textSecondary, maxLines: 1),
            const SizedBox(height: 2),
            Padding(padding: const EdgeInsets.only(top: 4), child: _priceRow(w.price, w.priceNote, T.bodyLargeStrong, T.bodyMedium, c)),
          ])
        : Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            VText(w.title, variant: T.bodySmallStrong, maxLines: 1),
            const SizedBox(height: 2),
            VText(w.meta, variant: T.captionRegular, color: c.textSecondary, maxLines: 1),
            const SizedBox(height: 2),
            Padding(
                padding: const EdgeInsets.only(top: 2),
                child: _priceRow(w.price, w.priceNote, T.bodySmallStrong, T.captionRegular, c)),
          ]);

    return Tap(
      onPress: w.onPress,
      button: w.onPress != null,
      child: SizedBox(
        width: cardW,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          photo,
          SizedBox(height: full ? 12 : 10),
          text,
        ]),
      ),
    );
    });
  }

  Widget _priceRow(String price, String note, VType pv, VType nv, VColors c) => Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          VText(price, variant: pv),
          const SizedBox(width: 4),
          Flexible(child: VText(note, variant: nv, color: c.textSecondary)),
        ],
      );
}

// ── Category Tab ───────────────────────────────────────────────────────────
// Figma: Category Tab (6:69) — Default 6:63 / Selected 6:66.
class CategoryTab extends StatelessWidget {
  const CategoryTab({super.key, required this.label, this.icon, this.selected = false, this.onPress, this.padLeft = 6, this.padRight = 16});
  final String label;

  /// 3D icon.
  final Object3d? icon;
  final bool selected;
  final VoidCallback? onPress;
  final double padLeft, padRight;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Tap(
      onPress: onPress,
      child: Container(
        height: 44,
        padding: EdgeInsets.only(left: padLeft, right: padRight),
        decoration: BoxDecoration(
          color: selected ? c.bgTertiary : c.bgPrimary,
          borderRadius: BorderRadius.circular(Radii.full),
          border: selected ? Border.all(color: c.borderDefault) : null,
          boxShadow: selected ? null : shadow(Elevation.card),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: gapped(6, [
          if (icon != null) Img(icon!.asset, width: 32, height: 32, fit: BoxFit.contain),
          VText(label, variant: T.labelChip, color: selected ? c.textPrimary : c.textSecondary),
        ], horizontal: true)),
      ),
    );
  }
}

// ── Category Tile ──────────────────────────────────────────────────────────
// Figma: Category Tile (8:99) — Size=Small 8:91 (78x102), Size=Large 8:95 (112x136).
enum CategoryTileSize { small, large }

class CategoryTile extends StatelessWidget {
  const CategoryTile({
    super.key,
    this.size = CategoryTileSize.small,
    this.label = 'Phones',
    this.object = Object3d.phone,
    this.surface = Surface.iris,
    this.onPress,
  });
  final CategoryTileSize size;
  final String label;
  final Object3d object;
  final Surface surface;
  final VoidCallback? onPress;

  @override
  Widget build(BuildContext context) {
    final small = size == CategoryTileSize.small;
    final tile = small ? 78.0 : 112.0;
    final r = small ? Radii.lg : Radii.xl;
    final (ow, oh, ox, oy) = small ? (64.0, 72.0, 7.0, 5.0) : (96.0, 108.0, 8.0, 4.0);
    return Tap(
      onPress: onPress,
      child: SizedBox(
        width: tile,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(r),
            child: Container(
              width: tile,
              height: tile,
              color: context.colors.surface(surface),
              child: Stack(children: [
                Positioned(left: ox, top: oy, child: MultiplyImage(object.asset, width: ow, height: oh)),
              ]),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(width: tile, child: VText(label, variant: T.captionStrong, align: TextAlign.center)),
        ]),
      ),
    );
  }
}

// ── Collection Tile ────────────────────────────────────────────────────────
// Figma: Collection Tile (8:100) — 111 wide; sky surface, two 45px photos, "+N more", label.
class CollectionTile extends StatelessWidget {
  const CollectionTile({
    super.key,
    this.label = 'Watching for you',
    this.more = '+6 more',
    this.images = const (Photo.camera, Photo.watch),
    this.surface = Surface.sky,
    this.height,
    this.onPress,
  });
  final String label, more;
  final (Photo, Photo) images;
  final Surface surface;

  /// Fixed height (some usages are 113 tall); omit to hug content (129).
  final double? height;
  final VoidCallback? onPress;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Tap(
      onPress: onPress,
      child: Container(
        width: 111,
        height: height,
        padding: const EdgeInsets.only(top: 8, bottom: 12, left: 8, right: 8),
        decoration: BoxDecoration(color: c.surface(surface), borderRadius: BorderRadius.circular(Radii.lg)),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(mainAxisSize: MainAxisSize.min, children: [
            Img(images.$1.asset, width: 45, height: 45, radius: 10),
            const SizedBox(width: 4),
            Img(images.$2.asset, width: 45, height: 45, radius: 10),
          ]),
          const SizedBox(height: 8),
          VText(more, variant: T.captionRegular, color: c.textSecondary),
          const SizedBox(height: 8),
          SizedBox(width: double.infinity, child: VText(label, variant: T.captionStrong, align: TextAlign.center)),
        ]),
      ),
    );
  }
}

// ── Moment Card ────────────────────────────────────────────────────────────
// Figma: Moment Card (8:126) — Student budget 8:106, Creator kit 8:111, Game night 8:116, Gift it 8:121.
// 156x196 (pass `width` 171 for the categories hub).
enum MomentTheme { studentBudget, creatorKit, gameNight, giftIt }

class _MomentDef {
  const _MomentDef(this.name, this.surface, this.promise, this.promiseTop, this.tilted, this.left);
  final String name;
  final Surface surface;
  final String promise;

  /// Promise line top offset (2-line titles push it down).
  final double promiseTop;

  /// Tilted object (right) and small left object.
  final Object3d tilted, left;
}

const _moments = {
  MomentTheme.studentBudget:
      _MomentDef('Student budget', Surface.sun, 'Laptops & phones under ₹25k', 64, Object3d.laptop, Object3d.phone),
  MomentTheme.creatorKit:
      _MomentDef('Creator kit', Surface.peach, 'Cameras, mics, lights', 40, Object3d.camera, Object3d.headphones),
  MomentTheme.gameNight:
      _MomentDef('Game night', Surface.mint, 'Consoles from ₹18k', 40, Object3d.controller, Object3d.headphones),
  MomentTheme.giftIt:
      _MomentDef('Gift it', Surface.rose, 'Under ₹5,000, delivered tomorrow', 40, Object3d.watch, Object3d.sneaker),
};

class MomentCard extends StatelessWidget {
  const MomentCard({super.key, this.theme = MomentTheme.studentBudget, this.title, this.promise, this.width = 156, this.onPress});
  final MomentTheme theme;
  final String? title, promise;
  final double width;
  final VoidCallback? onPress;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = _moments[theme]!;
    // Figma keeps the title/promise width (128) and object cluster positions on the wider 171 hub cards.
    return Tap(
      onPress: onPress,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Radii.xl),
        child: Container(
          width: width,
          height: 196,
          color: c.surface(t.surface),
          child: Stack(children: [
            Positioned(left: 14, top: 14, width: 128, child: VText(title ?? t.name, variant: T.titleSmall)),
            Positioned(
              left: 14,
              top: t.promiseTop,
              width: 128,
              child: VText(promise ?? t.promise, variant: T.captionRegular, color: c.textSecondary),
            ),
            Positioned(
              left: 47.72,
              top: 92,
              width: 119.271,
              height: 130.335,
              child: Center(
                child: Transform.rotate(
                  angle: 8 * 3.141592653589793 / 180,
                  child: MultiplyImage(t.tilted.asset, width: 104, height: 117),
                ),
              ),
            ),
            Positioned(left: 8, top: 112, child: MultiplyImage(t.left.asset, width: 76, height: 85)),
          ]),
        ),
      ),
    );
  }
}

// ── Seller Row ─────────────────────────────────────────────────────────────
// Figma: Seller Row (11:30) — 354 wide, 44px avatar with verified tick, name + meta.
class SellerRow extends StatelessWidget {
  const SellerRow({
    super.key,
    this.name = 'Sold by Arjun',
    this.meta = 'Top seller · 46 sales · replies in 1 hr',
    this.avatar = Avatar.arjun,
    this.verified = true,
    this.onPress,
  });
  final String name, meta;
  final Avatar avatar;
  final bool verified;
  final VoidCallback? onPress;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Tap(
      onPress: onPress,
      button: onPress != null,
      child: Row(children: [
        SizedBox(
          width: 44,
          height: 44,
          child: Stack(clipBehavior: Clip.none, children: [
            Img(avatar.asset, width: 44, height: 44, radius: 22),
            if (verified)
              Positioned(
                left: 28,
                top: 28,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(color: c.bgPrimary, borderRadius: BorderRadius.circular(10)),
                  alignment: Alignment.center,
                  child: VIcon('verified', size: 16, color: c.iconBrand),
                ),
              ),
          ]),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            VText(name, variant: T.bodyMediumStrong, maxLines: 1),
            const SizedBox(height: 2),
            VText(meta, variant: T.bodySmall, color: c.textSecondary, maxLines: 1),
          ]),
        ),
      ]),
    );
  }
}

// ── Seller Card ────────────────────────────────────────────────────────────
// Figma: Seller Card (11:40) — 354 wide, floating elevation, avatar + 3 stats.
class SellerStat {
  const SellerStat(this.value, this.label);
  final String value, label;
}

class SellerCard extends StatelessWidget {
  const SellerCard({
    super.key,
    this.name = 'Arjun Mehta',
    this.tagline = 'Top seller',
    this.avatar = Avatar.arjun,
    this.stats = const [SellerStat('46', 'Sales'), SellerStat('4.9★', 'Rating'), SellerStat('2', 'Years selling')],
  });
  final String name, tagline;
  final Avatar avatar;
  final List<SellerStat> stats;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: c.bgPrimary,
        borderRadius: BorderRadius.circular(Radii.x2l),
        boxShadow: shadow(Elevation.floating),
      ),
      child: Row(children: [
        Expanded(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            SizedBox(
              width: 88,
              height: 88,
              child: Stack(clipBehavior: Clip.none, children: [
                Img(avatar.asset, width: 88, height: 88, radius: 44),
                Positioned(
                  left: 62,
                  top: 60,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(color: c.bgBrand, borderRadius: BorderRadius.circular(14)),
                    alignment: Alignment.center,
                    child: VIcon('verified', size: 18, color: c.textOnBrand),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 6),
            VText(name, variant: T.titleMedium),
            const SizedBox(height: 6),
            VText(tagline, variant: T.captionStrong, color: c.textSecondary),
          ]),
        ),
        const SizedBox(width: 24),
        SizedBox(
          width: 104,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: gapped(12, [
              for (var i = 0; i < stats.length; i++) ...[
                if (i > 0) Container(height: 1, color: c.borderDefault),
                Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  VText(stats[i].value, variant: T.titleSmall),
                  const SizedBox(height: 2),
                  VText(stats[i].label, variant: T.captionRegular, color: c.textSecondary),
                ]),
              ],
            ]),
          ),
        ),
      ]),
    );
  }
}

// ── Highlight Row ──────────────────────────────────────────────────────────
// Figma: Highlight Row (11:62) — 354 wide, 28px icon (trophy), gap 20, title + description.
class HighlightRow extends StatelessWidget {
  const HighlightRow({
    super.key,
    this.title = 'Top 5% of listings',
    this.description = 'Clear photos, honest condition notes and a seller who replies fast.',
    this.iconName = 'trophy',
    this.icon,
  });
  final String title, description, iconName;

  /// Custom leading node (Figma `icon` slot, 28x28).
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      icon ?? VIcon(iconName, size: 28, color: c.iconPrimary),
      const SizedBox(width: 20),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          VText(title, variant: T.bodyMediumStrong),
          const SizedBox(height: 2),
          VText(description, variant: T.bodySmall, color: c.textSecondary),
        ]),
      ),
    ]);
  }
}

// ── List Row ───────────────────────────────────────────────────────────────
// Figma: List Row (11:105) — 354x64, 24px leading icon, Body/Large label, chevron-right 20, subtle bottom border.
class ListRow extends StatelessWidget {
  const ListRow({super.key, this.label = 'Personal information', this.iconName = 'profile', this.icon, this.onPress});
  final String label, iconName;
  final Widget? icon;
  final VoidCallback? onPress;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Tap(
      onPress: onPress,
      child: Container(
        width: 354,
        height: 64,
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.borderSubtle))),
        child: Row(children: [
          icon ?? VIcon(iconName, size: 24, color: c.iconPrimary),
          const SizedBox(width: 16),
          Expanded(child: VText(label, variant: T.bodyLarge)),
          const SizedBox(width: 16),
          VIcon('chevron-right', size: 20, color: c.iconPrimary),
        ]),
      ),
    );
  }
}

// ── Rating Trio ────────────────────────────────────────────────────────────
// Figma: Rating Trio (11:70) — 354 wide, py12: rating + 5 stars | laurel "Vingo verified" | count + label.
const _leavesL = [
  'M12.07 35.1C10.4833 31.7933 8.22667 31.2467 5.3 33.46C6.89333 36.76 9.15 37.3067 12.07 35.1Z',
  'M9.28 30.03C8.29333 26.6633 6.24667 25.8 3.14 27.44C4.12667 30.8067 6.17333 31.67 9.28 30.03Z',
  'M7.45 24.77C7.09 21.4367 5.31333 20.28 2.12 21.3C2.48 24.6333 4.25667 25.79 7.45 24.77Z',
  'M6.6 19.3C6.82 16.1067 5.34667 14.7233 2.18 15.15C1.95333 18.3367 3.42667 19.72 6.6 19.3Z',
  'M6.71 13.63C7.43 10.6767 6.27 9.14333 3.23 9.03C2.51 11.9833 3.67 13.5167 6.71 13.63Z',
  'M10.46 32.42C13.0333 31.1467 13.3867 29.4233 11.52 27.25C8.94667 28.5167 8.59333 30.24 10.46 32.42Z',
  'M8.07 26.9C10.6967 26.1533 11.3233 24.6 9.95 22.24C7.31667 22.98 6.69 24.5333 8.07 26.9Z',
  'M6.77 21.14C9.35667 20.92 10.22 19.5867 9.36 17.14C6.77333 17.36 5.91 18.6933 6.77 21.14Z',
  'M6.58 15.16C9.02667 15.4067 10.0633 14.3133 9.69 11.88C7.23667 11.6333 6.2 12.7267 6.58 15.16Z',
  'M7.68 8.15C10.3667 6.76333 10.8533 4.82333 9.14 2.33C6.45333 3.71667 5.96667 5.65667 7.68 8.15Z',
];
const _leavesR = [
  'M9.93 35.1C11.5167 31.7933 13.7733 31.2467 16.7 33.46C15.1067 36.76 12.85 37.3067 9.93 35.1Z',
  'M12.72 30.03C13.7067 26.6633 15.7533 25.8 18.86 27.44C17.8733 30.8067 15.8267 31.67 12.72 30.03Z',
  'M14.55 24.77C14.91 21.4367 16.6867 20.28 19.88 21.3C19.52 24.6333 17.7433 25.79 14.55 24.77Z',
  'M15.4 19.3C15.18 16.1067 16.6533 14.7233 19.82 15.15C20.0467 18.3367 18.5733 19.72 15.4 19.3Z',
  'M15.29 13.63C14.57 10.6767 15.73 9.14333 18.77 9.03C19.49 11.9833 18.33 13.5167 15.29 13.63Z',
  'M11.54 32.42C8.96667 31.1467 8.61333 29.4233 10.48 27.25C13.0533 28.5167 13.4067 30.24 11.54 32.42Z',
  'M13.93 26.9C11.3033 26.1533 10.6767 24.6 12.05 22.24C14.6833 22.98 15.31 24.5333 13.93 26.9Z',
  'M15.23 21.14C12.6433 20.92 11.78 19.5867 12.64 17.14C15.2267 17.36 16.09 18.6933 15.23 21.14Z',
  'M15.42 15.16C12.9733 15.4067 11.9367 14.3133 12.31 11.88C14.7633 11.6333 15.8 12.7267 15.42 15.16Z',
  'M14.32 8.15C11.6333 6.76333 11.1467 4.82333 12.86 2.33C15.5467 3.71667 16.0333 5.65667 14.32 8.15Z',
];

class _Laurel extends StatelessWidget {
  const _Laurel({required this.left, required this.color});
  final bool left;
  final Color color;

  @override
  Widget build(BuildContext context) => SvgShapes(
        width: 22,
        height: 40,
        viewBox: const Size(22, 40),
        shapes: [
          SvgShape(left ? 'M15 39C6 28.3333 3.70667 17.5167 8.12 6.55' : 'M7 39C16 28.3333 18.2933 17.5167 13.88 6.55',
              stroke: color, strokeWidth: 1.3),
          for (final d in left ? _leavesL : _leavesR) SvgShape(d, fill: color),
        ],
      );
}

class RatingTrio extends StatelessWidget {
  const RatingTrio({super.key, this.rating = '4.92', this.count = '18', this.countLabel = 'Bids', this.laurelText = 'Vingo\nverified'});
  final String rating, count, countLabel;

  /// Centre text; use "\n" for the line break.
  final String laurelText;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        SizedBox(
          width: 80,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            VText(rating, variant: T.titleMedium),
            const SizedBox(height: 2),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: gapped(1, [for (var i = 0; i < 5; i++) VIcon('star', size: 10, color: c.iconPrimary)],
                  horizontal: true),
            ),
          ]),
        ),
        Row(mainAxisSize: MainAxisSize.min, children: [
          _Laurel(left: true, color: c.iconPrimary),
          const SizedBox(width: 6),
          VText(laurelText, variant: T.bodyLargeStrong.copyWith(lineHeight: 20), align: TextAlign.center),
          const SizedBox(width: 6),
          _Laurel(left: false, color: c.iconPrimary),
        ]),
        SizedBox(
          width: 80,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            VText(count, variant: T.titleMedium),
            VText(countLabel, variant: T.captionStrong),
          ]),
        ),
      ]),
    );
  }
}
