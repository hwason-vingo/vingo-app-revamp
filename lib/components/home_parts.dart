import 'package:flutter/widgets.dart';

import '../icons/icon.dart';
import '../theme/theme.dart';
import '../ui/primitives.dart';

// ── Category icons ─────────────────────────────────────────────────────────
// Figma: Category icon set (43:3) — All 43:9, Phones 43:13, Laptops 43:17, Watches 43:22,
// Cameras 43:26, Audio 43:31, Gaming 43:37, Sneakers 43:42, Music 43:47.
// 24px, 1.6 stroke, round caps/joins, paths copied from Figma export.
enum CategoryIconName { all, phones, laptops, watches, cameras, audio, gaming, sneakers, music }

extension CategoryIconLabel on CategoryIconName {
  String get label => '${name[0].toUpperCase()}${name.substring(1)}';
}

const _catStroke = {
  CategoryIconName.all: [
    'M5.3 3.5H8.7C9.69411 3.5 10.5 4.30589 10.5 5.3V8.7C10.5 9.69411 9.69411 10.5 8.7 10.5H5.3C4.30589 10.5 3.5 9.69411 3.5 8.7V5.3C3.5 4.30589 4.30589 3.5 5.3 3.5Z',
    'M15.3 3.5H18.7C19.6941 3.5 20.5 4.30589 20.5 5.3V8.7C20.5 9.69411 19.6941 10.5 18.7 10.5H15.3C14.3059 10.5 13.5 9.69411 13.5 8.7V5.3C13.5 4.30589 14.3059 3.5 15.3 3.5Z',
    'M15.3 13.5H18.7C19.6941 13.5 20.5 14.3059 20.5 15.3V18.7C20.5 19.6941 19.6941 20.5 18.7 20.5H15.3C14.3059 20.5 13.5 19.6941 13.5 18.7V15.3C13.5 14.3059 14.3059 13.5 15.3 13.5Z',
    'M5.3 13.5H8.7C9.69411 13.5 10.5 14.3059 10.5 15.3V18.7C10.5 19.6941 9.69411 20.5 8.7 20.5H5.3C4.30589 20.5 3.5 19.6941 3.5 18.7V15.3C3.5 14.3059 4.30589 13.5 5.3 13.5Z',
  ],
  CategoryIconName.phones: [
    'M9 2.5H15C16.3807 2.5 17.5 3.61929 17.5 5V19C17.5 20.3807 16.3807 21.5 15 21.5H9C7.61929 21.5 6.5 20.3807 6.5 19V5C6.5 3.61929 7.61929 2.5 9 2.5Z',
    'M10.5 18.5H13.5',
  ],
  CategoryIconName.laptops: [
    'M5.5 5H18.5C19.3284 5 20 5.67157 20 6.5V14.5C20 15.3284 19.3284 16 18.5 16H5.5C4.67157 16 4 15.3284 4 14.5V6.5C4 5.67157 4.67157 5 5.5 5Z',
    'M2 19H22',
  ],
  CategoryIconName.watches: [
    'M17.5 12C17.5 15.0376 15.0376 17.5 12 17.5C8.96243 17.5 6.5 15.0376 6.5 12C6.5 8.96243 8.96243 6.5 12 6.5C15.0376 6.5 17.5 8.96243 17.5 12Z',
    'M12 9.5V12L13.5 13.5',
    'M9 7.2L9.6 3H14.4L15 7.2M9 16.8L9.6 21H14.4L15 16.8',
  ],
  CategoryIconName.cameras: [
    'M3 8.5C3 8.10218 3.15804 7.72064 3.43934 7.43934C3.72064 7.15804 4.10218 7 4.5 7H7.3L8.8 4.5H15.2L16.7 7H19.5C19.8978 7 20.2794 7.15804 20.5607 7.43934C20.842 7.72064 21 8.10218 21 8.5V17.5C21 17.8978 20.842 18.2794 20.5607 18.5607C20.2794 18.842 19.8978 19 19.5 19H4.5C4.10218 19 3.72064 18.842 3.43934 18.5607C3.15804 18.2794 3 17.8978 3 17.5V8.5Z',
    'M15.5 13C15.5 14.933 13.933 16.5 12 16.5C10.067 16.5 8.5 14.933 8.5 13C8.5 11.067 10.067 9.5 12 9.5C13.933 9.5 15.5 11.067 15.5 13Z',
  ],
  CategoryIconName.audio: [
    'M4 15V12C4 9.87827 4.84285 7.84344 6.34315 6.34315C7.84344 4.84285 9.87827 4 12 4C14.1217 4 16.1566 4.84285 17.6569 6.34315C19.1571 7.84344 20 9.87827 20 12V15',
    'M4.5 14H6C6.82843 14 7.5 14.6716 7.5 15.5V19C7.5 19.8284 6.82843 20.5 6 20.5H4.5C3.67157 20.5 3 19.8284 3 19V15.5C3 14.6716 3.67157 14 4.5 14Z',
    'M18 14H19.5C20.3284 14 21 14.6716 21 15.5V19C21 19.8284 20.3284 20.5 19.5 20.5H18C17.1716 20.5 16.5 19.8284 16.5 19V15.5C16.5 14.6716 17.1716 14 18 14Z',
  ],
  CategoryIconName.gaming: [
    'M7 7H17C17.677 6.99812 18.3457 7.149 18.9562 7.44141C19.5668 7.73382 20.1035 8.16022 20.5264 8.68885C20.9493 9.21749 21.2475 9.83472 21.3988 10.4946C21.55 11.1545 21.5504 11.8399 21.4 12.5L20.4 16.8C20.2965 17.2461 20.0724 17.6552 19.7522 17.9827C19.432 18.3101 19.028 18.5433 18.5843 18.6568C18.1406 18.7703 17.6743 18.7598 17.2362 18.6263C16.7981 18.4928 16.405 18.2416 16.1 17.9L14.5 16H9.5L7.9 17.9C7.59495 18.2416 7.20193 18.4928 6.76383 18.6263C6.32573 18.7598 5.85939 18.7703 5.41569 18.6568C4.972 18.5433 4.56801 18.3101 4.24782 17.9827C3.92763 17.6552 3.70354 17.2461 3.6 16.8L2.6 12.5C2.44956 11.8399 2.44998 11.1545 2.60123 10.4946C2.75248 9.83472 3.05066 9.21749 3.47357 8.68885C3.89647 8.16022 4.4332 7.73382 5.04377 7.44141C5.65434 7.149 6.32302 6.99812 7 7Z',
    'M8 10V13M6.5 11.5H9.5',
  ],
  CategoryIconName.sneakers: [
    'M3 16.5V9.5C3 8.9 3.5 8.5 4 8.5H5.6C6.1 8.5 6.5 8.8 6.6 9.3C7 10.7 8 11.5 9.5 11.5L11.5 11.4L13.9 13L18.5 14.2C19.1003 14.2858 19.6606 14.5515 20.1069 14.9621C20.5532 15.3727 20.8646 15.9089 21 16.5H3Z',
    'M3 16.5V18C3 18.2652 3.10536 18.5196 3.29289 18.7071C3.48043 18.8946 3.73478 19 4 19H20C20.2652 19 20.5196 18.8946 20.7071 18.7071C20.8946 18.5196 21 18.2652 21 18V16.5',
    'M11 11.6L12 10M13.3 12.9L14.3 11.4',
  ],
  CategoryIconName.music: [
    'M14 10L20 4M18 2.5L21.5 6',
    'M11.4 9.6C10.7156 9.21842 9.92542 9.07055 9.14937 9.17883C8.37332 9.28712 7.65379 9.64565 7.1 10.2C6.3 11 6.1 12 6.2 12.9C4.8 12.9 3.6 13.4 2.9 14.3C1.5 16 2.1 18.9 4.3 20.5C6.5 22.1 9.3 22.1 10.7 20.4C11.4 19.5 11.6 18.4 11.4 17.3C12.3 17.4 13.2 17.1 13.9 16.4C14.4543 15.8462 14.8129 15.1267 14.9212 14.3506C15.0295 13.5746 14.8816 12.7844 14.5 12.1',
    'M11 15C11 15.8284 10.3284 16.5 9.5 16.5C8.67157 16.5 8 15.8284 8 15C8 14.1716 8.67157 13.5 9.5 13.5C10.3284 13.5 11 14.1716 11 15Z',
  ],
};

const _catFill = {
  CategoryIconName.gaming: [
    'M15.5 11.7C15.9971 11.7 16.4 11.2971 16.4 10.8C16.4 10.3029 15.9971 9.9 15.5 9.9C15.0029 9.9 14.6 10.3029 14.6 10.8C14.6 11.2971 15.0029 11.7 15.5 11.7Z',
    'M17.2 13.7C17.6971 13.7 18.1 13.2971 18.1 12.8C18.1 12.3029 17.6971 11.9 17.2 11.9C16.7029 11.9 16.3 12.3029 16.3 12.8C16.3 13.2971 16.7029 13.7 17.2 13.7Z',
  ],
};

class CategoryIcon extends StatelessWidget {
  const CategoryIcon(this.name, {super.key, this.size = 24, this.color});
  final CategoryIconName name;
  final double size;

  /// Stroke colour; defaults to the `iconPrimary` token.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final col = color ?? context.colors.iconPrimary;
    return SvgShapes(width: size, height: size, viewBox: const Size(24, 24), shapes: [
      for (final d in _catStroke[name]!) SvgShape(d, stroke: col, strokeWidth: 1.6),
      for (final d in _catFill[name] ?? const <String>[]) SvgShape(d, fill: col),
    ]);
  }
}

// ── Subcategory Item / Home Category ───────────────────────────────────────
// Figma: Subcategory Item (43:62) — Default 43:48 / Selected 43:55. 72x60.
// Selected = raised white card; always Light-mode per Figma note (sits on a dark header).
// Figma: Category · X instance on Home (46:644) — same, padding top 10 / bottom 4.
class HomeCategory extends StatelessWidget {
  const HomeCategory({super.key, this.category = CategoryIconName.all, this.label, this.selected = false, this.onPress, this.icon, this.subcategory = false});
  final CategoryIconName category;

  /// Defaults to the category name.
  final String? label;
  final bool selected;
  final VoidCallback? onPress;

  /// Custom 24px icon (Subcategory Item slot).
  final Widget? icon;

  /// Subcategory Item padding (py10) instead of the Home instance (pt10 pb4).
  final bool subcategory;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Tap(
      onPress: onPress,
      child: Container(
        width: 72,
        height: 60,
        padding: EdgeInsets.only(left: 4, right: 4, top: 10, bottom: subcategory ? 10 : 4),
        decoration: selected
            ? BoxDecoration(
                color: lightColors.bgPrimary,
                borderRadius: BorderRadius.circular(Radii.lg),
                boxShadow: shadow(Elevation.card),
              )
            : null,
        child: OverflowBox(
          alignment: Alignment.topCenter,
          maxHeight: double.infinity,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            SizedBox.square(
              dimension: 24,
              child: icon ?? CategoryIcon(category, color: selected ? lightColors.iconPrimary : c.iconPrimary),
            ),
            const SizedBox(height: 6),
            VText(
              label ?? category.label,
              variant: selected ? T.captionStrong : T.captionRegular,
              maxLines: 1,
              color: selected ? lightColors.textPrimary : null,
            ),
          ]),
        ),
      ),
    );
  }
}

class SubcategoryItem extends StatelessWidget {
  const SubcategoryItem({super.key, this.label = 'All', this.selected = false, this.icon, this.onPress});
  final String label;
  final bool selected;
  final Widget? icon;
  final VoidCallback? onPress;

  @override
  Widget build(BuildContext context) => HomeCategory(
        label: label,
        selected: selected,
        icon: icon,
        onPress: onPress,
        subcategory: true,
      );
}

// ── Home Tab ───────────────────────────────────────────────────────────────
// Figma: Home Tab (43:73) — Default 43:63 (glass pill) / Selected 43:68 (inverse pill).
// 30px white icon circle (16px icon), label Body/Medium Strong; pl4 pr14 py6 gap6.
class HomeTab extends StatelessWidget {
  const HomeTab({super.key, this.label = 'Home', this.selected = false, this.icon, this.onPress});
  final String label;
  final bool selected;

  /// 16px icon node shown in the white circle (default: Icon/home).
  final Widget? icon;
  final VoidCallback? onPress;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Tap(
      onPress: onPress,
      child: Container(
        padding: const EdgeInsets.only(left: 4, right: 14, top: 6, bottom: 6),
        decoration: BoxDecoration(
          color: selected ? c.bgInverse : c.bgGlass,
          borderRadius: BorderRadius.circular(Radii.full),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 30,
            height: 30,
            decoration: const BoxDecoration(color: Neutral.n0, shape: BoxShape.circle),
            clipBehavior: Clip.antiAlias,
            alignment: Alignment.center,
            child: icon ?? VIcon('home', size: 16, color: lightColors.iconPrimary),
          ),
          const SizedBox(width: 6),
          VText(label, variant: T.bodyMediumStrong, color: selected ? c.textInverse : c.textPrimary),
        ]),
      ),
    );
  }
}

// ── Home Search ────────────────────────────────────────────────────────────
// Figma: Home Search (43:74) — 370x52 white pill, search icon 22, placeholder Body/Large secondary.
// Always Light mode (stays white on coloured headers).
class HomeSearch extends StatelessWidget {
  const HomeSearch({super.key, this.placeholder = 'Search for "iPhone 15 Pro"', this.onPress, this.width = 370});
  final String placeholder;
  final VoidCallback? onPress;

  /// null = fill the parent.
  final double? width;

  @override
  Widget build(BuildContext context) => Tap(
        onPress: onPress,
        child: Container(
          width: width,
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            color: lightColors.bgPrimary,
            borderRadius: BorderRadius.circular(Radii.full),
            boxShadow: shadow(Elevation.search),
          ),
          child: Row(children: [
            VIcon('search', size: 22, color: lightColors.iconPrimary),
            const SizedBox(width: 12),
            Expanded(child: VText(placeholder, variant: T.bodyLarge, maxLines: 1, color: lightColors.textSecondary)),
          ]),
        ),
      );
}
