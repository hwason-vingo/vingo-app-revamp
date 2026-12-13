import 'package:flutter/widgets.dart';

import '../icons/icon.dart';
import '../theme/theme.dart';
import '../ui/primitives.dart';
import 'basics.dart';

// ── Tab Item / Tab Bar ─────────────────────────────────────────────────────
// Figma: Tab Bar (12:142) — Mode=Buying 12:60 / Selling 12:101, 402x83. Tab Item 12:59.
enum TabBarMode { buying, selling }

/// Tab ids (buying: explore · watchlist · bids · messages · profile; selling: today · listings · offers · messages · profile).
enum TabId { explore, watchlist, bids, messages, profile, today, listings, offers }

class _TabDef {
  const _TabDef(this.id, this.label, this.icon);
  final TabId id;
  final String label, icon;
}

const _tabs = {
  TabBarMode.buying: [
    _TabDef(TabId.explore, 'Explore', 'search'),
    _TabDef(TabId.watchlist, 'Watchlist', 'heart'),
    _TabDef(TabId.bids, 'Bids', 'gavel'),
    _TabDef(TabId.messages, 'Messages', 'message'),
    _TabDef(TabId.profile, 'Profile', 'profile'),
  ],
  TabBarMode.selling: [
    _TabDef(TabId.today, 'Today', 'today'),
    _TabDef(TabId.listings, 'Listings', 'listings'),
    _TabDef(TabId.offers, 'Offers', 'tag'),
    _TabDef(TabId.messages, 'Messages', 'message'),
    _TabDef(TabId.profile, 'Profile', 'profile'),
  ],
};

class VTabBar extends StatelessWidget {
  const VTabBar({
    super.key,
    this.mode = TabBarMode.buying,
    required this.active,
    this.onTabPress,
    this.onProfileLongPress,
    this.badges = const {},
    this.showHomeIndicator = true,
    this.width = VLayout.frameWidth,
  });

  final TabBarMode mode;
  final TabId active;
  final ValueChanged<TabId>? onTabPress;

  /// Long-press on Profile opens the quick mode switch.
  final VoidCallback? onProfileLongPress;

  /// Per-tab badge: `true` = dot, int = count.
  final Map<TabId, Object> badges;

  /// Draw the 144x5 home indicator inside the bar (Figma does).
  final bool showHomeIndicator;
  final double width;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return LayoutBuilder(builder: (context, box) {
      final w = box.hasBoundedWidth ? box.maxWidth : width;
      return Container(
        width: w,
        height: VLayout.tabBarHeight,
        decoration: BoxDecoration(color: c.bgPrimary, border: Border(top: BorderSide(color: c.borderSubtle))),
        child: Stack(clipBehavior: Clip.none, children: [
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 12, right: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final t in _tabs[mode]!)
                  TabItem(
                    icon: t.icon,
                    label: t.label,
                    active: active == t.id,
                    badge: badges[t.id],
                    onPress: () => onTabPress?.call(t.id),
                    onLongPress: t.id == TabId.profile ? onProfileLongPress : null,
                  ),
              ],
            ),
          ),
          if (mode == TabBarMode.selling)
            // Selling mode ring: 32x32 iris ring around the Profile icon (left 338, top 7 in the frame).
            Positioned(
              top: 6,
              left: w - 64,
              child: IgnorePointer(
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: c.borderBrand, width: 2),
                  ),
                ),
              ),
            ),
          if (showHomeIndicator)
            Positioned(
              top: 69,
              left: (w - 144) / 2,
              child: Container(
                width: 144,
                height: 5,
                decoration: BoxDecoration(color: c.bgInverse, borderRadius: BorderRadius.circular(3)),
              ),
            ),
        ]),
      );
    });
  }
}

// Figma: Tab Item (12:59) — Active 12:49 / Inactive 12:54. 72x52.
class TabItem extends StatelessWidget {
  const TabItem({super.key, required this.icon, required this.label, this.active = false, this.badge, this.onPress, this.onLongPress});
  final String icon, label;
  final bool active;

  /// `true` = red dot, int = count pill.
  final Object? badge;
  final VoidCallback? onPress, onLongPress;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final b = badge;
    final hasBadge = b == true || (b is int && b > 0);
    return Tap(
      onPress: onPress,
      onLongPress: onLongPress,
      semanticLabel: label,
      child: SizedBox(
        width: 72,
        height: 52,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                VIcon(icon, size: 24, color: active ? c.iconBrand : c.iconSecondary),
                const SizedBox(height: 4),
                // Active label is SemiBold in Figma (inactive Medium).
                VText(label,
                    variant: T.labelTab,
                    color: active ? c.textBrand : c.textSecondary,
                    weight: active ? FontWeight.w600 : null),
              ],
            ),
          ),
          if (hasBadge)
            b is int
                ? Positioned(
                    left: 50,
                    top: 0,
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 16),
                      height: 16,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(color: c.bgLive, borderRadius: BorderRadius.circular(Radii.full)),
                      alignment: Alignment.center,
                      child: VText(b > 99 ? '99+' : '$b', variant: T.captionBadge, color: c.textOnBrand),
                    ),
                  )
                // Figma "Badge dot": 8x8, 53px from item left, 3px from item top.
                : Positioned(
                    left: 53,
                    top: 3,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(color: c.bgLive, borderRadius: BorderRadius.circular(4)),
                    ),
                  ),
        ]),
      ),
    );
  }
}

// ── Top Bar ────────────────────────────────────────────────────────────────
// Figma: Top Bar (12:190) — Overlay 12:165 / Solid 12:179. 402x56.
enum TopBarType { overlay, solid }

class VTopBar extends StatelessWidget {
  const VTopBar({super.key, this.type = TopBarType.overlay, this.onBack, this.onShare, this.onFavorite, this.favorited = false});
  final TopBarType type;
  final VoidCallback? onBack, onShare, onFavorite;

  /// Tints the heart with iconLive.
  final bool favorited;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final overlay = type == TopBarType.overlay;
    final size = overlay ? 18.0 : 20.0;

    Widget btn(String name, VoidCallback? onPress, String label, Color color) {
      final icon = VIcon(name, size: size, color: color);
      return Tap(
        onPress: onPress,
        semanticLabel: label,
        hitSlop: overlay ? 4 : 12,
        child: overlay
            ? Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: c.bgPrimary,
                  borderRadius: BorderRadius.circular(Radii.full),
                  boxShadow: shadow(Elevation.card),
                ),
                alignment: Alignment.center,
                child: icon,
              )
            : icon,
      );
    }

    return Container(
      height: 56,
      padding: EdgeInsets.symmetric(horizontal: overlay ? 16 : 24),
      decoration: overlay
          ? null
          : BoxDecoration(color: c.bgPrimary, border: Border(bottom: BorderSide(color: c.borderSubtle))),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        btn('arrow-left', onBack, 'Back', c.iconPrimary),
        Row(children: [
          btn('share', onShare, 'Share', c.iconPrimary),
          SizedBox(width: overlay ? 12 : 24),
          btn('heart', onFavorite, 'Save', favorited ? c.iconLive : c.iconPrimary),
        ]),
      ]),
    );
  }
}

// ── Action Footer ──────────────────────────────────────────────────────────
// Figma: Action Footer (12:164) — Auction 12:143, Buy now 12:150, Offer 12:157. 402x112.
enum ActionFooterType { auction, buyNow, offer }

class ActionFooter extends StatelessWidget {
  const ActionFooter({
    super.key,
    this.type = ActionFooterType.auction,
    required this.price,
    required this.note,
    this.urgency,
    this.actionLabel,
    this.onActionPress,
    this.onPricePress,
    this.disabled = false,
  });

  final ActionFooterType type;
  final String price, note;
  final String? urgency;

  /// Override CTA label (defaults: Place bid / Buy now / Make offer).
  final String? actionLabel;
  final VoidCallback? onActionPress;

  /// When provided the price is underlined and tappable (price breakdown).
  final VoidCallback? onPricePress;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final label = actionLabel ??
        switch (type) {
          ActionFooterType.auction => 'Place bid',
          ActionFooterType.buyNow => 'Buy now',
          ActionFooterType.offer => 'Make offer',
        };
    return Container(
      height: 112,
      padding: const EdgeInsets.only(top: 14, bottom: VLayout.homeIndicatorHeight, left: 24, right: 24),
      decoration: BoxDecoration(color: c.bgPrimary, border: Border(top: BorderSide(color: c.borderSubtle))),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: gapped(2, [
            Tap(
              onPress: onPricePress,
              disabled: onPricePress == null,
              child: VText(price, variant: T.priceLarge, underline: onPricePress != null),
            ),
            VText(note, variant: T.bodySmall),
            if (urgency != null && urgency!.isNotEmpty)
              VText(urgency!,
                  variant: T.captionStrong, color: type == ActionFooterType.auction ? c.textLive : c.textSecondary),
          ]),
        ),
        VButton(
          label: label,
          variant: type == ActionFooterType.offer ? ButtonVariant.dark : ButtonVariant.primary,
          size: ButtonSize.large,
          disabled: disabled,
          onPress: onActionPress,
          minWidth: 148,
        ),
      ]),
    );
  }
}

// ── Mode Switch ────────────────────────────────────────────────────────────
// Figma: Mode Switch (12:191) — floating dark pill, h48.
class ModeSwitch extends StatelessWidget {
  const ModeSwitch({super.key, this.label = 'Switch to selling', this.onPress});
  final String label;
  final VoidCallback? onPress;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Tap(
      onPress: onPress,
      builder: (context, pressed) => Opacity(
        opacity: pressed ? 0.9 : 1,
        child: Container(
          height: 48,
          padding: const EdgeInsets.only(left: 18, right: 22),
          decoration: BoxDecoration(
            color: c.bgInverse,
            borderRadius: BorderRadius.circular(Radii.full),
            boxShadow: shadow(Elevation.floating),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            VIcon('swap', size: 20, color: c.iconInverse),
            const SizedBox(width: 8),
            VText(label, variant: T.labelButtonSmall, color: c.textInverse),
          ]),
        ),
      ),
    );
  }
}

// ── Sheet Header ───────────────────────────────────────────────────────────
// Figma: Sheet Header (12:198) — 402x72, grabber + close + centred title, top radius 32.
class SheetHeader extends StatelessWidget {
  const SheetHeader({super.key, required this.title, this.onClose});
  final String title;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      height: 72,
      padding: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        color: c.bgPrimary,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(Radii.sheet)),
      ),
      child: Column(children: [
        Container(
          width: 36,
          height: 5,
          decoration: BoxDecoration(color: c.bgTertiary, borderRadius: BorderRadius.circular(3)),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Tap(
              onPress: onClose,
              semanticLabel: 'Close',
              hitSlop: 12,
              child: VIcon('close', size: 20, color: c.iconPrimary),
            ),
            VText(title, variant: T.bodyLargeStrong),
            const SizedBox(width: 20, height: 20),
          ]),
        ),
      ]),
    );
  }
}

// ── Bid Stepper ────────────────────────────────────────────────────────────
// Figma: Bid Stepper (12:205) — 354x96: minus / amount + caption / plus.
class BidStepper extends StatelessWidget {
  const BidStepper({
    super.key,
    required this.amount,
    this.caption = 'Your max bid',
    this.onMinus,
    this.onPlus,
    this.minusDisabled = false,
    this.plusDisabled = false,
  });
  final String amount, caption;
  final VoidCallback? onMinus, onPlus;

  /// Minus is disabled at the minimum next bid.
  final bool minusDisabled, plusDisabled;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget btn(String icon, String label, bool disabled, VoidCallback? onPress, Color border) => Tap(
          onPress: onPress,
          disabled: disabled,
          semanticLabel: label,
          child: Opacity(
            opacity: disabled ? 0.6 : 1,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Radii.full),
                border: Border.all(color: border),
              ),
              alignment: Alignment.center,
              child: VIcon(icon, size: 20, color: disabled ? c.iconTertiary : c.iconPrimary),
            ),
          ),
        );
    return SizedBox(
      height: 96,
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        btn('minus', 'Decrease bid', minusDisabled, onMinus, c.borderSubtle),
        Column(mainAxisSize: MainAxisSize.min, children: [
          VText(amount, variant: T.priceBid),
          const SizedBox(height: 2),
          VText(caption, variant: T.captionRegular, color: c.textSecondary),
        ]),
        btn('plus', 'Increase bid', plusDisabled, onPlus, c.borderDefault),
      ]),
    );
  }
}

// ── Outbid Strip ───────────────────────────────────────────────────────────
// Figma: Outbid Strip (12:215) — 378x60 dark card with thumbnail + Raise.
class OutbidStrip extends StatelessWidget {
  const OutbidStrip({super.key, this.title = "You've been outbid", required this.detail, this.image, this.onRaise, this.onPress});
  final String title, detail;

  /// Listing thumbnail asset path.
  final String? image;
  final VoidCallback? onRaise, onPress;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Tap(
      onPress: onPress,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 378),
        height: 60,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: c.bgInverse,
          borderRadius: BorderRadius.circular(Radii.lg),
          boxShadow: shadow(Elevation.floating),
        ),
        child: Row(children: [
          image != null
              ? Img(image!, width: 40, height: 40, radius: 10)
              : Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(color: c.bgTertiary, borderRadius: BorderRadius.circular(10)),
                ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              VText(title, variant: T.bodySmallStrong, color: c.textInverse, maxLines: 1),
              VText(detail, variant: T.captionRegular, color: c.textTertiary, maxLines: 1),
            ]),
          ),
          const SizedBox(width: 12),
          Tap(
            onPress: onRaise,
            child: Container(
              width: 72,
              height: 36,
              decoration: BoxDecoration(color: c.bgPrimary, borderRadius: BorderRadius.circular(Radii.full)),
              alignment: Alignment.center,
              child: const VText('Raise', variant: T.labelButtonSmall),
            ),
          ),
        ]),
      ),
    );
  }
}

// ── Search Bar ─────────────────────────────────────────────────────────────
// Figma: Search Bar (6:103) — Type=Home 6:86 / Results 6:91. Fills its parent's width.
enum SearchBarType { home, results }

class VSearchBar extends StatelessWidget {
  const VSearchBar({
    super.key,
    this.type = SearchBarType.home,
    this.placeholder = 'Start your search',
    this.query = 'iPhone 15 Pro',
    this.filters = 'Under ₹70k · Like new · 5 km',
    this.width,
    this.onPress,
    this.onFilterPress,
  });
  final SearchBarType type;
  final String placeholder, query, filters;

  /// Fixed width; null = fill the parent (RN `width="100%"`).
  final double? width;
  final VoidCallback? onPress, onFilterPress;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final results = type == SearchBarType.results;
    return Tap(
      onPress: onPress,
      child: Container(
        width: width ?? double.infinity,
        height: 60,
        padding: results ? const EdgeInsets.only(left: 20, right: 8) : null,
        decoration: BoxDecoration(
          color: c.bgPrimary,
          borderRadius: BorderRadius.circular(Radii.full),
          boxShadow: shadow(Elevation.search),
        ),
        child: Row(
          mainAxisAlignment: results ? MainAxisAlignment.start : MainAxisAlignment.center,
          children: results
              ? [
                  VIcon('search', size: 20, color: c.iconPrimary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                      VText(query, variant: T.bodyMediumStrong, maxLines: 1),
                      VText(filters, variant: T.captionRegular, color: c.textSecondary, maxLines: 1),
                    ]),
                  ),
                  const SizedBox(width: 12),
                  Tap(
                    onPress: onFilterPress,
                    semanticLabel: 'Filters',
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(Radii.full),
                        border: Border.all(color: c.borderDefault),
                      ),
                      alignment: Alignment.center,
                      child: VIcon('sliders', size: 18, color: c.iconPrimary),
                    ),
                  ),
                ]
              : [
                  VIcon('search', size: 20, color: c.iconPrimary),
                  const SizedBox(width: 8),
                  VText(placeholder, variant: T.bodyMediumStrong),
                ],
        ),
      ),
    );
  }
}
