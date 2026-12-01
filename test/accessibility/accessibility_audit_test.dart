import 'package:avenor/core/domain/enums.dart';
import 'package:avenor/design_system/components/k_answer_control.dart';
import 'package:avenor/design_system/components/k_button.dart';
import 'package:avenor/design_system/components/k_list_row.dart';
import 'package:avenor/design_system/components/k_progress_ruler.dart';
import 'package:avenor/design_system/components/k_text_field.dart';
import 'package:avenor/design_system/components/severity_badge.dart';
import 'package:avenor/design_system/components/status_chip.dart';
import 'package:avenor/design_system/components/sync_badge.dart';
import 'package:avenor/design_system/theme/avenor_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

Widget _harness({
  required Widget child,
  required ThemeData theme,
  double textScale = 1.0,
  bool disableAnimations = false,
}) {
  return MaterialApp(
    theme: theme,
    home: MediaQuery(
      data: MediaQueryData(
        size: const Size(360, 640),
        textScaler: TextScaler.linear(textScale),
        disableAnimations: disableAnimations,
      ),
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ),
      ),
    ),
  );
}

Widget _sampleAuditColumn() {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      KButton(
        label: 'Submit inspection',
        onPressed: () {},
      ),
      const SizedBox(height: 12),
      KButton(
        label: 'Save draft',
        variant: KButtonVariant.secondary,
        onPressed: () {},
      ),
      const SizedBox(height: 12),
      const KTextField(
        label: 'Defect description',
        hint: 'Hairline crack on bathroom wall tile, 30 cm',
      ),
      const SizedBox(height: 12),
      KAnswerControl(
        selected: ChecklistAnswer.pass,
        onChanged: (_) {},
      ),
      const SizedBox(height: 12),
      const KProgressRuler(
        current: 16,
        total: 20,
        summaryLabel: '16 of 20 items answered',
        semanticsLabel: 'Inspection progress 16 of 20 items',
      ),
      const SizedBox(height: 12),
      const Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          SeverityBadge(severity: DefectSeverity.critical, label: 'Critical'),
          SeverityBadge(severity: DefectSeverity.major, label: 'Major'),
          StatusChip(
            label: 'Ready for verification',
            icon: LucideIcons.circleCheck,
            tone: KStatusTone.info,
          ),
        ],
      ),
      const SizedBox(height: 12),
      SyncBadge(
        state: SyncState.pending,
        label: '2 pending changes',
        onTap: () {},
      ),
      const SizedBox(height: 12),
      KListRow(
        title: 'Unit A-1203 · Kamar mandi 1',
        supporting: 'Retak rambut pada keramik dinding kamar mandi',
        trailing: const SeverityBadge(
          severity: DefectSeverity.major,
          label: 'Major',
        ),
        showChevron: true,
        onTap: () {},
      ),
    ],
  );
}

void main() {
  group('M5-03 Accessibility audit (NFR-02 — TalkBack/VoiceOver/200%/Reduced Motion)', () {
    for (final entry in {
      'light': AvenorTheme.light(),
      'dark': AvenorTheme.dark(),
    }.entries) {
      testWidgets('meets Android/iOS tap target & labeled tap target guidelines (${entry.key})', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _harness(theme: entry.value, child: _sampleAuditColumn()),
        );

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      });

      testWidgets('renders at 200% text scale on 360x640 without overflow (${entry.key})', (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          _harness(
            theme: entry.value,
            textScale: 2.0,
            child: _sampleAuditColumn(),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('SyncBadge respects reduced motion (disableAnimations = true)', (tester) async {
      await tester.pumpWidget(
        _harness(
          theme: AvenorTheme.light(),
          disableAnimations: true,
          child: const SyncBadge(
            state: SyncState.syncing,
            label: 'Syncing',
          ),
        ),
      );
      await tester.pump();
      expect(
        find.descendant(
          of: find.byType(SyncBadge),
          matching: find.byType(RotationTransition),
        ),
        findsNothing,
      );
    });

    testWidgets('KProgressRuler and KAnswerControl expose TalkBack/VoiceOver semantics', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _harness(
          theme: AvenorTheme.light(),
          child: Column(
            children: [
              const KProgressRuler(
                current: 10,
                total: 20,
                summaryLabel: '10 of 20',
                semanticsLabel: 'Checklist progress',
              ),
              KAnswerControl(
                selected: ChecklistAnswer.fail,
                onChanged: (_) {},
              ),
            ],
          ),
        ),
      );

      final rulerNode = tester.getSemantics(find.byType(KProgressRuler));
      expect(rulerNode.label, contains('Checklist progress'));
      expect(rulerNode.value, '50%');

      final failNode = tester.getSemantics(find.text('Fail'));
      expect(failNode.flagsCollection.isSelected, isNotNull);
      handle.dispose();
    });
  });
}
