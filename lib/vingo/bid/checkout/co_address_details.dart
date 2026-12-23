import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTextField;
import 'package:flutter/services.dart' show TextInputAction;
import 'package:flutter/widgets.dart';

import '../../theme.dart';
import '../../widgets/primitives.dart';
import 'checkout_data.dart';
import 'checkout_flow.dart';
import 'co_widgets.dart';
import '../../widgets/gloss.dart' show Gold3D;

/// 11 Address details (1553:33180): mini map, "Deliver to" + Change, three fields, label chips,
/// "Save address". Fields are prefilled with the handoff's demo values.
class AddressDetailsPage extends StatefulWidget {
  const AddressDetailsPage({super.key, required this.session});
  final CheckoutSession session;

  @override
  State<AddressDetailsPage> createState() => _AddressDetailsPageState();
}

class _AddressDetailsPageState extends State<AddressDetailsPage> {
  late final _house = TextEditingController(text: coDemoAddress.house);
  late final _building = TextEditingController(text: coDemoAddress.building);
  late final _street = TextEditingController(text: coDemoAddress.street);
  String _label = coAddressLabels.first;

  @override
  void initState() {
    super.initState();
    for (final c in [_house, _building, _street]) {
      c.addListener(_changed);
    }
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    for (final c in [_house, _building, _street]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _valid => _house.text.trim().isNotEmpty && _street.text.trim().isNotEmpty;

  void _save() {
    FocusScope.of(context).unfocus();
    final pinCode = RegExp(r'\d{6}').firstMatch(widget.session.locality.line)?.group(0) ?? coDemoAddress.pin;
    widget.session.saveAddress(
      context,
      CoAddress(
        label: _label,
        house: _house.text.trim(),
        building: _building.text.trim(),
        street: _street.text.trim(),
        city: 'Bengaluru',
        pin: pinCode,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final place = widget.session.locality;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusScope.of(context).unfocus(),
      child: ColoredBox(
        color: VC.white,
        child: Stack(
          children: [
            Positioned.fill(
              child: SingleChildScrollView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.only(bottom: 140 + MediaQuery.viewInsetsOf(context).bottom),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CoAppBar(title: CoCopy.detailsTitle),
                    Padding(
                      // Content frame at y 112, pt 20.
                      padding: const EdgeInsets.fromLTRB(20, 112 - 54 - 40 + 20, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _MiniMap(),
                          const SizedBox(height: 18),
                          Row(
                            children: [
                              const Co3D(CoAsset.pin3d, size: 26),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(CoCopy.deliverTo, style: VFont.manrope(12, FontWeight.w500, VC.text2)),
                                    Text(
                                      place.short,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: VFont.manrope(13, FontWeight.w700, VC.ink),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Pressable(
                                onTap: () => Navigator.of(context).maybePop(),
                                child: Text(CoCopy.change, style: VFont.manrope(12, FontWeight.w700, VC.ink)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          const CoDivider(),
                          const SizedBox(height: 18),
                          _Field(label: CoCopy.house, controller: _house, action: TextInputAction.next),
                          const SizedBox(height: 18),
                          _Field(label: CoCopy.building, controller: _building, action: TextInputAction.next),
                          const SizedBox(height: 18),
                          _Field(label: CoCopy.street, controller: _street, action: TextInputAction.done),
                          const SizedBox(height: 18),
                          Text(CoCopy.saveAs, style: VFont.manrope(12, FontWeight.w700, VC.text2)),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              for (final l in coAddressLabels) ...[
                                _Chip(label: l, selected: l == _label, onTap: () => setState(() => _label = l)),
                                const SizedBox(width: 8),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: CoBottomBar(
                above: 18,
                below: 4,
                side: 20,
                child: CoButton(label: CoCopy.save, enabled: _valid, onTap: _save),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Labelled text field: 1 px border-default, r 14, 16 / 15 padding, Body/Small Strong.
/// Focused: 1.5 px ink border (border-strong) with a soft yellow halo.
class _Field extends StatefulWidget {
  const _Field({required this.label, required this.controller, required this.action});
  final String label;
  final TextEditingController controller;
  final TextInputAction action;

  @override
  State<_Field> createState() => _FieldState();
}

class _FieldState extends State<_Field> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final on = _focus.hasFocus;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: VFont.manrope(12, FontWeight.w700, on ? VC.ink : VC.text2)),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: _focus.requestFocus,
          child: AnimatedContainer(
            duration: VMotion.fast,
            curve: VMotion.out,
            height: 50.2,
            padding: EdgeInsets.symmetric(horizontal: on ? 15.5 : 16),
            alignment: Alignment.centerLeft,
            decoration: BoxDecoration(
              color: VC.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: on ? VC.ink : CoC.border, width: on ? 1.5 : 1),
              boxShadow: on ? [BoxShadow(color: VTheme.pick(const Color(0x4DFFDA2A), const Color(0x4DFFD84A)), spreadRadius: 3)] : const [],
            ),
            child: CupertinoTextField(
              controller: widget.controller,
              focusNode: _focus,
              decoration: null,
              padding: EdgeInsets.zero,
              textInputAction: widget.action,
              onSubmitted: (_) => widget.action == TextInputAction.next ? FocusScope.of(context).nextFocus() : null,
              style: VFont.manrope(13, FontWeight.w700, VC.ink),
              cursorColor: VC.ink,
              cursorHeight: 18,
              placeholder: widget.label,
              placeholderStyle: VFont.manrope(13, FontWeight.w500, CoC.text3),
            ),
          ),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final chip = AnimatedContainer(
        duration: VMotion.fast,
        curve: VMotion.out,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
        // Dark: selected = accent/yellow → soft/yellow, label form/chip-selected-text (ink);
        // unselected = form/chip-stroke night/400, label form/chip-text night/900.
        decoration: BoxDecoration(
          // Dark selected: the 3D gold button is painted behind (Gold3D).
          color: selected ? (VTheme.dark ? const Color(0x00000000) : VC.yellow500) : VC.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? VTheme.pick(VC.yellow500, const Color(0x00000000)) : CoC.border),
        ),
        child: Text(label, style: VFont.manrope(12, FontWeight.w700, selected ? VC.onLightColour : VC.ink)),
      );
    return Pressable(onTap: onTap, child: selected && VTheme.dark ? Gold3D.behind(chip) : chip);
  }
}

/// Mini map (1553:33188): 362 × 124, r 18, with the pin at (185, 60).
class _MiniMap extends StatelessWidget {
  const _MiniMap();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        height: 124,
        width: double.infinity,
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: CoMapPainter(mini: true))),
            Positioned(
              left: 185 - 30,
              top: 40,
              height: CoMapPin.heightFor(20, 22, 4),
              child: const CoMapPin(headRadius: 20, stem: 22, groundBelow: 4),
            ),
          ],
        ),
      ),
    );
  }
}
