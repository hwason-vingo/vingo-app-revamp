import 'package:flutter/material.dart' show Switch;
import 'package:flutter/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

import '../components/components.dart';
import '../theme/theme.dart';
import 'chrome.dart';
import 'registry.dart';
import 'types.dart';

const kFigmaFile = '5O9okqX3nC2RU5GPTQ0YRO';
String figmaUrl(String nodeId) =>
    'https://www.figma.com/design/$kFigmaFile/Vingo?node-id=${nodeId.replaceFirst(':', '-')}';

/// Designer review index: every Figma frame, its node id, and a one-tap jump to it.
/// Opens on launch; reopen from the web side panel or by shaking the device (debug builds).
class Gallery extends StatelessWidget {
  const Gallery({super.key, required this.onOpen, required this.onRun});
  final ValueChanged<String> onOpen;
  final VoidCallback onRun;

  @override
  Widget build(BuildContext context) {
    final theme = VTheme.of(context);
    final c = theme.colors;
    final top = Chrome.of(context).top;
    final groups = <String, List<ScreenDef>>{};
    for (final s in screens) {
      (groups[s.group] ??= []).add(s);
    }

    return ColoredBox(
      color: c.bgSecondary,
      child: VScroll(
        padding: EdgeInsets.only(top: top + 12, bottom: 48, left: 24, right: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: gapped(24, [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const VText('Vingo', variant: T.titleXL),
              const SizedBox(height: 4),
              VText(
                'Design review build · ${screens.length} screens mapped to Figma file ${kFigmaFile.substring(0, 6)}…',
                variant: T.bodySmall,
                color: c.textSecondary,
              ),
            ]),
            VButton(label: 'Run the app from the start', fullWidth: true, onPress: onRun),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: c.bgPrimary, borderRadius: BorderRadius.circular(Radii.lg)),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const VText('Dark mode', variant: T.bodyMediumStrong),
                Switch.adaptive(
                  value: theme.isDark,
                  activeTrackColor: c.bgBrand,
                  onChanged: (v) => theme.setScheme(v ? Scheme.dark : Scheme.light),
                ),
              ]),
            ),
            for (final MapEntry(key: group, value: items) in groups.entries)
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                VText(group.toUpperCase(),
                    variant: T.captionBadge.copyWith(letterSpacing: 0.6), color: c.textSecondary),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(Radii.lg),
                  child: ColoredBox(
                    color: c.bgPrimary,
                    child: Column(children: [
                      for (var i = 0; i < items.length; i++)
                        Tap(
                          onPress: () => onOpen(items[i].id),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              border: i > 0 ? Border(top: BorderSide(color: c.borderSubtle)) : null,
                            ),
                            child: Row(children: [
                              Expanded(
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  VText(items[i].title, variant: T.bodyMediumStrong),
                                  const SizedBox(height: 2),
                                  VText(
                                    '${items[i].figmaFrame} · ${items[i].figmaNodeId} · ${items[i].kind.name}',
                                    variant: T.captionRegular,
                                    color: c.textSecondary,
                                  ),
                                ]),
                              ),
                              const SizedBox(width: 12),
                              Tap(
                                hitSlop: 10,
                                onPress: () => launchUrl(Uri.parse(figmaUrl(items[i].figmaNodeId))),
                                child: VText('Figma ↗', variant: T.captionStrong, color: c.textBrand),
                              ),
                              const SizedBox(width: 12),
                              VIcon('chevron-right', size: 18, color: c.iconTertiary),
                            ]),
                          ),
                        ),
                    ]),
                  ),
                ),
              ]),
          ]),
        ),
      ),
    );
  }
}
