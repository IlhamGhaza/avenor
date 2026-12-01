import 'package:avenor/core/domain/enums.dart';
import 'package:avenor/design_system/components/k_button.dart';
import 'package:avenor/design_system/components/k_list_row.dart';
import 'package:avenor/design_system/components/k_progress_ruler.dart';
import 'package:avenor/design_system/components/k_section.dart';
import 'package:avenor/design_system/components/k_title_block.dart';
import 'package:avenor/design_system/components/severity_badge.dart';
import 'package:avenor/design_system/components/status_chip.dart';
import 'package:avenor/design_system/components/sync_badge.dart';
import 'package:avenor/design_system/theme/avenor_theme.dart';
import 'package:avenor/design_system/tokens/k_spacing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

Widget _goldenSurface({required ThemeData theme, required Size size}) {
  return MediaQuery(
    data: MediaQueryData(size: size),
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(KSpacing.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const KTitleBlock(
                code: 'Unit A-1203',
                locationLine: 'Tower A, Floor 12',
                status: StatusChip(
                  label: 'In progress',
                  icon: LucideIcons.refreshCw,
                  tone: KStatusTone.info,
                ),
                ruler: KProgressRuler(
                  current: 34,
                  total: 52,
                  summaryLabel: '34 / 52 answered',
                  semanticsLabel: '34 of 52 answered',
                ),
              ),
              const SizedBox(height: KSpacing.s16),
              KSection(
                title: 'Bathroom 1',
                trailing: const SyncBadge(
                  state: SyncState.pending,
                  label: 'Waiting to sync',
                ),
                children: [
                  KListRow(
                    title: 'Hairline crack on wall tile',
                    supporting: 'PT Karya Bangun',
                    trailing: const SeverityBadge(
                      severity: DefectSeverity.major,
                      label: 'Major',
                    ),
                    showChevron: true,
                    onTap: () {},
                  ),
                ],
              ),
              const SizedBox(height: KSpacing.s16),
              KButton(label: 'Submit inspection', onPressed: () {}),
            ],
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('M0-04 core components golden (Compact light & dark)', (tester) async {
    tester.view.physicalSize = const Size(390, 560);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      _goldenSurface(theme: AvenorTheme.light(), size: const Size(390, 560)),
    );
    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/core_components_compact_light.png'),
    );

    await tester.pumpWidget(
      _goldenSurface(theme: AvenorTheme.dark(), size: const Size(390, 560)),
    );
    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/core_components_compact_dark.png'),
    );
  });
}
