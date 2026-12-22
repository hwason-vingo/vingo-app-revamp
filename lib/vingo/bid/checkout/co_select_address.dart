import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../theme.dart';
import '../../widgets/primitives.dart';
import '../dark_paint.dart';
import 'checkout_data.dart';
import 'checkout_flow.dart';
import 'co_widgets.dart';

/// 09 Select address (1553:32792) — bottom sheet content (sheet 402 × 354 at y 520, r 32).
/// Pops a [CoAddressPick] (or null when closed).
class SelectAddressSheet extends StatelessWidget {
  const SelectAddressSheet({super.key});

  @override
  Widget build(BuildContext context) {
    void pick(CoAddressPick p) => Navigator.of(context).pop(p);
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 30, 20, bottom + 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(CoCopy.sheetTitle, style: VFont.pjs(24, FontWeight.w600, VC.ink, height: 1.2, ls: -0.48)),
              ),
              const SizedBox(width: 12),
              CoRoundButton(
                size: 36,
                darkFill: DarkInk.night300, // sheet/close-bg
                onTap: () => Navigator.of(context).pop(),
                child: Transform.rotate(
                  angle: -math.pi / 4,
                  child: VSvg(CoAsset.plus, size: 18, color: darkTint(DarkInk.night900)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Pressable(
            scale: 0.98,
            onTap: () => pick(const CoPickNew()),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: VC.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: CoC.border),
              ),
              child: Row(
                children: [
                  VSvg(CoAsset.pin, size: 16, color: VTheme.pick(CoC.icon3, DarkInk.night700)),
                  const SizedBox(width: 10),
                  Text(CoCopy.search, style: VFont.manrope(13, FontWeight.w500, CoC.text3)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          CoInfoRow(
            icon: const Co3D(CoAsset.pin3d),
            title: CoCopy.useCurrent,
            subtitle: 'Chikkabellandur, Bengaluru 560035',
            chevron: true,
            onTap: () => pick(const CoPickNew()),
          ),
          const SizedBox(height: 16),
          const CoDivider(),
          const SizedBox(height: 16),
          CoInfoRow(
            icon: SizedBox(width: 20, height: 20, child: VSvg(CoAsset.plus, size: 20, color: darkTint(DarkInk.night900))),
            title: CoCopy.addNew,
            chevron: true,
            onTap: () => pick(const CoPickNew()),
          ),
          const SizedBox(height: 16),
          const CoDivider(),
          const SizedBox(height: 16),
          Text(CoCopy.saved, style: VFont.manrope(12, FontWeight.w700, VC.text2)),
          const SizedBox(height: 4),
          ValueListenableBuilder<List<CoAddress>>(
            valueListenable: coSavedAddresses,
            builder: (context, saved, _) {
              if (saved.isEmpty) {
                return Text(CoCopy.noSaved, style: VFont.manrope(13, FontWeight.w500, CoC.text3));
              }
              return Column(
                children: [
                  for (final a in saved.reversed) ...[
                    const SizedBox(height: 8),
                    CoInfoRow(
                      icon: const Co3D(CoAsset.pin3d),
                      title: a.label,
                      subtitle: a.full,
                      chevron: true,
                      onTap: () => pick(CoPickSaved(a)),
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
