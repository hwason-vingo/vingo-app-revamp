import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../widgets/edge.dart';
import '../pdp/general_pdp.dart';
import '../widgets/primitives.dart';
import 'home_data.dart';
import 'home_style.dart';
import 'product_card.dart';

void _noop() {}

/// Horizontal rail used by every scrolling row: 20 px side insets, iOS bounce, no clipping of
/// the press-scale.
class _Rail extends StatelessWidget {
  const _Rail({required this.gap, required this.children});
  final double gap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      clipBehavior: Clip.none,
      padding: const EdgeInsets.symmetric(horizontal: HL.padX),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) SizedBox(width: gap),
            children[i],
          ],
        ],
      ),
    );
  }
}

// ── Home/Section header (930:904) ────────────────────────────────────────

/// Title Bold 20 #222, optional subtitle Medium 13 #6A6A6A (2 px gap), 34 px round action (#EBEBEB)
/// with an 18 px arrow.
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.subtitle, this.onAction});
  final String title;
  final String? subtitle;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: HL.padX),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, maxLines: 1, style: HT.sectionTitle),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis, style: HT.sectionSubtitle),
                ],
              ],
            ),
          ),
          Pressable(
            scale: 0.9,
            onTap: onAction ?? _noop,
            child: Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: HC.grey75, shape: BoxShape.circle),
              child: VSvg(HA.arrow18, size: 18, color: HC.icon),
            ),
          ),
        ],
      ),
    );
  }
}

/// Plain head (title + optional subtitle, no action) used by Sold near you.
class _TextHead extends StatelessWidget {
  const _TextHead({required this.title, required this.subtitle, this.titleStyle, this.gap = 2});
  final String title, subtitle;
  final TextStyle? titleStyle;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: HL.padX),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, maxLines: 1, style: titleStyle ?? HT.sectionTitle),
          SizedBox(height: gap),
          Text(subtitle, maxLines: 1, style: HT.sectionSubtitle),
        ],
      ),
    );
  }
}

// ── 04 Picked for you (930:984) ──────────────────────────────────────────

/// Section header (with subtitle) + 2-column grid: 20 px margins, 8 px column gap, 22 px row gap.
class PickedForYouSection extends StatelessWidget {
  const PickedForYouSection({super.key, required this.subtitle, required this.products});
  final String subtitle;
  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < products.length; i += 2) {
      if (i > 0) rows.add(const SizedBox(height: 22));
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: ProductCard(key: ValueKey(products[i].title), product: products[i])),
            const SizedBox(width: 8),
            Expanded(
              child: i + 1 < products.length
                  ? ProductCard(key: ValueKey(products[i + 1].title), product: products[i + 1])
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: HomeCopy.pickedTitle, subtitle: subtitle),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: HL.padX),
          child: Column(children: rows),
        ),
      ],
    );
  }
}

// ── 05 Browse categories (932:1032) ──────────────────────────────────────

class BrowseCategoriesSection extends StatelessWidget {
  const BrowseCategoriesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(title: HomeCopy.browseTitle),
        const SizedBox(height: 14),
        _Rail(gap: 14, children: [for (final c in kCategoryShortcuts) _CategoryItem(c)]),
        const SizedBox(height: 14),
        _Rail(gap: 12, children: [for (final c in kCollections) _CollectionTile(c)]),
      ],
    );
  }
}

/// Home/Category item (932:1025): 64 px tinted circle with the 48 px 3D asset, SemiBold 12 label 6 below.
class _CategoryItem extends StatelessWidget {
  const _CategoryItem(this.c);
  final CategoryShortcut c;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: _noop,
      child: SizedBox(
        width: 64,
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: c.circle, shape: BoxShape.circle),
              child: Image.asset(c.asset, width: 48, height: 48, fit: BoxFit.contain),
            ),
            const SizedBox(height: 6),
            Text(c.label, maxLines: 1, softWrap: false, overflow: TextOverflow.visible, style: HT.itemName),
          ],
        ),
      ),
    );
  }
}

/// Home/Collection tile (932:1026): 111 wide, r16, tint/for-you #EEE8FC; two 45 px thumbs (r10, 4 gap),
/// "+N more" Manrope Medium 12, title Manrope Bold 12.
class _CollectionTile extends StatelessWidget {
  const _CollectionTile(this.c);
  final CollectionData c;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: _noop,
      child: Container(
        width: 111,
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
        decoration: BoxDecoration(color: HC.forYouTint, borderRadius: BorderRadius.circular(16)),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < c.thumbs.length; i++) ...[
                  if (i > 0) const SizedBox(width: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(c.thumbs[i], width: 45, height: 45, fit: BoxFit.cover),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            Text(c.more, maxLines: 1, style: VFont.manrope(12, FontWeight.w500, VC.text2)),
            const SizedBox(height: 8),
            Text(
              c.title,
              maxLines: 1,
              softWrap: false,
              textAlign: TextAlign.center,
              style: VFont.manrope(12, FontWeight.w700, VC.ink),
            ),
          ],
        ),
      ),
    );
  }
}

// ── 09 Recently viewed (981:2050, Layout=Cards) ──────────────────────────

class RecentlyViewedSection extends StatelessWidget {
  const RecentlyViewedSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: HL.padX),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(HomeCopy.recentTitle, style: HT.sectionTitle),
              Pressable(onTap: _noop, child: Text(HomeCopy.seeAll, style: HT.sectionLink)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _Rail(gap: 10, children: [for (final r in kRecent) _RecentCard(r)]),
      ],
    );
  }
}

/// Home/Recent card (981:1960): 132 × 124 photo (r16) with the tinted condition chip 8 px in,
/// name (1 line), price ExtraBold 14 + "% off" Bold 11 on a baseline row.
class _RecentCard extends StatelessWidget {
  const _RecentCard(this.r);
  final RecentItem r;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: () => openGeneralPdp(context, title: r.name, subtitle: r.condition.label, price: r.price, was: '', photo: r.photo),
      child: SizedBox(
        width: 132,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 124,
              width: 132,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(r.photo, fit: BoxFit.cover),
                    if (VTheme.dark) const PhotoEdge(radius: 16),
                    Positioned(left: 8, bottom: 8, child: GlassChip(r.condition, small: true)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(r.name, maxLines: 1, softWrap: false, overflow: TextOverflow.ellipsis, style: HT.itemName),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(r.price, style: VFont.pjs(14, FontWeight.w800, HC.grey875)),
                const SizedBox(width: 5),
                Text(r.discount, style: VFont.pjs(11, FontWeight.w700, VC.sale)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── 12 Sell banner (993:2339) ────────────────────────────────────────────

/// Ink → plum gradient card (r26, 132 tall): title / subtitle / white pill on the left, 120 px 3D
/// image on the right overlapping the copy column by 16.
class SellBannerSection extends StatelessWidget {
  const SellBannerSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: HL.padX),
      child: Pressable(
        scale: 0.98,
        onTap: _noop,
        child: Container(
          height: 132,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: LinearGradient(colors: [HC.sellStart, HC.sellEnd]),
          ),
          clipBehavior: Clip.antiAlias,
          child: LayoutBuilder(
            builder: (context, c) {
              final textW = c.maxWidth - 22 - 6 - 120 + 16;
              return Stack(
                children: [
                  Positioned(
                    left: 22,
                    bottom: 2,
                    width: textW,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 24, bottom: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            HomeCopy.sellBannerTitle,
                            maxLines: 1,
                            softWrap: false,
                            style: VFont.pjs(18, FontWeight.w800, VC.onColour, ls: -0.18),
                          ),
                          const SizedBox(height: 3),
                          Text(HomeCopy.sellBannerSubtitle, maxLines: 1, style: VFont.pjs(13, FontWeight.w500, HC.sellSubtitle)),
                          const SizedBox(height: 16),
                          const _PillButton(HomeCopy.sellBannerCta),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    right: 6,
                    bottom: 2,
                    width: 120,
                    height: 120,
                    child: Image.asset(HA.cameras3d, fit: BoxFit.cover),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Home/Pill button (993:2329): white, 32 tall, r20, Bold 13 ink label — the same in dark (12 Sell banner).
class _PillButton extends StatelessWidget {
  const _PillButton(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(color: VC.onColour, borderRadius: BorderRadius.circular(20)),
      child: Center(widthFactor: 1, child: Text(label, style: VFont.pjs(13, FontWeight.w700, HC.sellButtonFg))),
    );
  }
}

// ── 11 Collector boxes (984:2044) ────────────────────────────────────────

class CollectorBoxesSection extends StatelessWidget {
  const CollectorBoxesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: HL.padX),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
        decoration: BoxDecoration(
          color: VC.bg3,
          border: Border.all(color: VC.line),
          borderRadius: BorderRadius.circular(26),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [for (final t in kCollectorTiles) _CollectorTile(t)],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(HomeCopy.collectorTitle, maxLines: 1, style: VFont.manrope(13, FontWeight.w700, VC.ink)),
                      Text(HomeCopy.collectorSubtitle, maxLines: 1, style: VFont.manrope(12, FontWeight.w500, VC.text2)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Pressable(
                  scale: 0.92,
                  onTap: _noop,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: HC.collectorChipBg, borderRadius: BorderRadius.circular(15)),
                    child: Text(HomeCopy.collectorMore, style: VFont.manrope(12, FontWeight.w700, VC.text2)),
                  ),
                ),
                const SizedBox(width: 8),
                Pressable(
                  scale: 0.92,
                  onTap: _noop,
                  child: Container(
                    height: 32,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: HC.collectorChipBg,
                      border: Border.all(color: HC.collectorSeeAllBorder),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(HomeCopy.seeAll, style: VFont.manrope(12, FontWeight.w700, VC.ink)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Home/Collector tile (984:2043): 72 px squircle (r22) with a vertical tint gradient, drop shadow
/// 0 6 12 #00000024 and a 2 px white top highlight; 58 px photo 6 from the top; seller avatar
/// overlapping the bottom by 12.
class _CollectorTile extends StatelessWidget {
  const _CollectorTile(this.t);
  final CollectorTileData t;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: _noop,
      child: SizedBox(
        width: 72,
        height: 72 - 12 + 24,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                boxShadow: const [BoxShadow(color: Color(0x24000000), offset: Offset(0, 6), blurRadius: 12)],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: CustomPaint(
                  painter: _TileGradient(t.top, t.bottom),
                  foregroundPainter: const _TopHighlight(22),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.asset(t.photo, width: 58, height: 58, fit: BoxFit.cover),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 60,
              child: Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: HC.collectorAvatarBg,
                  shape: BoxShape.circle,
                  border: Border.all(color: HC.collectorAvatarRim, width: 2),
                ),
                child: Text(t.initial, style: VFont.onest(11, FontWeight.w600, HC.collectorAvatarFg)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TileGradient extends CustomPainter {
  const _TileGradient(this.top, this.bottom);
  final Color top, bottom;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    canvas.drawRect(
      r,
      Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [top, bottom]).createShader(r),
    );
  }

  @override
  bool shouldRepaint(_TileGradient old) => old.top != top || old.bottom != bottom;
}

/// Inner shadow 0 2 0 #FFFFFF99: the rounded shape minus itself shifted 2 px down.
class _TopHighlight extends CustomPainter {
  const _TopHighlight(this.radius);
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rr = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius));
    final band = Path.combine(PathOperation.difference, Path()..addRRect(rr), Path()..addRRect(rr.shift(const Offset(0, 2))));
    canvas.drawPath(band, Paint()..color = const Color(0x99FFFFFF));
  }

  @override
  bool shouldRepaint(_TopHighlight old) => old.radius != radius;
}

// ── 10 Sold near you (983:2005) ──────────────────────────────────────────

class SoldNearYouSection extends StatelessWidget {
  const SoldNearYouSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _TextHead(title: HomeCopy.soldTitle, subtitle: HomeCopy.soldSubtitle),
        const SizedBox(height: 16),
        _Rail(gap: 14, children: [for (final s in kSold) _SoldItem(s)]),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: HL.padX),
          child: Pressable(
            scale: 0.98,
            onTap: _noop,
            child: Container(
              height: 50,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border.all(color: HC.grey875, width: 1.5),
                borderRadius: BorderRadius.circular(28),
              ),
              child: Text(HomeCopy.soldCta, style: VFont.pjs(15, FontWeight.w700, HC.grey875)),
            ),
          ),
        ),
      ],
    );
  }
}

/// Home/Sold item (983:1996): 76 px round photo with a 2 px red ring, SOLD pill overlapping the
/// bottom by 10, name SemiBold 12 #6A6A6A, sold price ExtraBold 15 red.
class _SoldItem extends StatelessWidget {
  const _SoldItem(this.s);
  final SoldItem s;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: _noop,
      child: SizedBox(
        width: 76,
        child: Column(
          children: [
            // Photo + pill: the SOLD pill overlaps the photo's bottom edge by 10.
            Stack(
              alignment: Alignment.topCenter,
              children: [
                Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: VC.sold, width: 2)),
                  child: ClipOval(child: Image.asset(s.photo, fit: BoxFit.cover)),
                ),
                Column(
                  children: [
                    const SizedBox(width: 76, height: 76 - 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: HC.soldPillBg,
                        border: Border.all(color: VC.white, width: 2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(HomeCopy.soldPill, style: VFont.pjs(10, FontWeight.w800, VC.onColour)),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(s.name, maxLines: 1, softWrap: false, style: VFont.pjs(12, FontWeight.w600, HC.grey550)),
            const SizedBox(height: 6),
            Text(s.price, maxLines: 1, softWrap: false, style: VFont.pjs(15, FontWeight.w800, VC.sold)),
          ],
        ),
      ),
    );
  }
}

// ── 13 Sell categories (994:2361) ────────────────────────────────────────

class SellCategoriesSection extends StatelessWidget {
  const SellCategoriesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TextHead(
          title: HomeCopy.sellCatTitle,
          subtitle: HomeCopy.sellCatSubtitle,
          gap: 3,
          titleStyle: VFont.pjs(22, FontWeight.w800, HC.grey950, ls: -0.22),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: HL.padX),
          child: LayoutBuilder(
            builder: (context, c) {
              final tileW = ((c.maxWidth - 16) / 3).floorToDouble(); // 115 on a 402 screen
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [for (final s in kSellCategories) _SellTile(s, width: tileW)],
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: HL.padX),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Pressable(
              onTap: _noop,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(HomeCopy.sellCatLink, style: VFont.pjs(13, FontWeight.w700, HC.brand)),
                  const SizedBox(width: 4),
                  VSvg(HA.arrow14, size: 14, color: HC.brand),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Home/Sell category tile (994:2355): 115 × 110, r22, pastel tint, 60 px 3D asset, Bold 13 label.
class _SellTile extends StatelessWidget {
  const _SellTile(this.s, {required this.width});
  final SellCategory s;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: _noop,
      child: Container(
        width: width,
        height: 110,
        padding: const EdgeInsets.only(top: 14, bottom: 12),
        decoration: BoxDecoration(color: s.tint, borderRadius: BorderRadius.circular(22)),
        child: Column(
          children: [
            Image.asset(s.asset, width: 60, height: 60, fit: BoxFit.cover),
            const SizedBox(height: 8),
            Text(s.label, maxLines: 1, style: VFont.pjs(13, FontWeight.w700, HC.grey950)),
          ],
        ),
      ),
    );
  }
}
