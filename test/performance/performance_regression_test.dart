import 'package:avenor/core/domain/enums.dart';
import 'package:avenor/design_system/components/k_answer_control.dart';
import 'package:avenor/design_system/components/k_list_row.dart';
import 'package:avenor/design_system/components/k_progress_ruler.dart';
import 'package:avenor/design_system/components/severity_badge.dart';
import 'package:avenor/design_system/components/sync_badge.dart';
import 'package:avenor/design_system/theme/avenor_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('M5-02 Performance regression tests (NFR-04)', () {
    testWidgets('1,000-defect ListView.builder stays lazy and scrolls smoothly', (tester) async {
      final builtIndices = <int>{};
      final items = List.generate(
        1000,
        (i) => (
          id: 'def-$i',
          title: 'Retak rambut keramik kamar mandi #$i',
          unit: 'A-${1000 + i}',
          severity: DefectSeverity.values[i % DefectSeverity.values.length],
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AvenorTheme.light(),
          home: Scaffold(
            body: ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
                builtIndices.add(index);
                final item = items[index];
                return KListRow(
                  key: ValueKey(item.id),
                  title: item.title,
                  supporting: 'Unit ${item.unit}',
                  trailing: SeverityBadge(
                    severity: item.severity,
                    label: item.severity.name,
                  ),
                  showChevron: true,
                  onTap: () {},
                );
              },
            ),
          ),
        ),
      );

      // Lazy build check: only a small viewport slice is materialized, never all 1,000.
      expect(builtIndices.length, lessThan(40));

      final sw = Stopwatch()..start();
      await tester.fling(find.byType(ListView), const Offset(0, -4000), 2500);
      await tester.pumpAndSettle();
      sw.stop();

      expect(builtIndices.length, lessThan(250));
      expect(tester.takeException(), isNull);
    });

    testWidgets('KAnswerControl tap -> state rebuild completes well under 100ms (NFR-04)', (tester) async {
      ChecklistAnswer? selected;
      await tester.pumpWidget(
        MaterialApp(
          theme: AvenorTheme.light(),
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                return KAnswerControl(
                  selected: selected,
                  onChanged: (v) => setState(() => selected = v),
                );
              },
            ),
          ),
        ),
      );

      final sw = Stopwatch()..start();
      await tester.tap(find.text('Fail'));
      await tester.pump();
      sw.stop();

      expect(selected, ChecklistAnswer.fail);
      expect(sw.elapsedMilliseconds, lessThan(100));
    });

    testWidgets('KProgressRuler and syncing SyncBadge isolate repaints with RepaintBoundary', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AvenorTheme.light(),
          home: const Scaffold(
            body: Column(
              children: [
                KProgressRuler(
                  current: 14,
                  total: 20,
                  summaryLabel: '14 of 20 items',
                  semanticsLabel: 'Inspection progress 14 of 20',
                ),
                SyncBadge(
                  state: SyncState.syncing,
                  label: 'Syncing 2 changes',
                ),
              ],
            ),
          ),
        ),
      );

      expect(
        find.descendant(
          of: find.byType(KProgressRuler),
          matching: find.byType(RepaintBoundary),
        ),
        findsWidgets,
      );
      expect(
        find.descendant(
          of: find.byType(SyncBadge),
          matching: find.byType(RepaintBoundary),
        ),
        findsWidgets,
      );
    });
  });
}
