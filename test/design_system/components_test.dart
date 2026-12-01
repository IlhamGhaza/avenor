import 'package:avenor/core/domain/app_failure.dart';
import 'package:avenor/core/domain/enums.dart';
import 'package:avenor/core/domain/ui_effect.dart';
import 'package:avenor/core/domain/view_state.dart';
import 'package:avenor/design_system/components/k_button.dart';
import 'package:avenor/design_system/components/k_effect_listener.dart';
import 'package:avenor/design_system/components/k_progress_ruler.dart';
import 'package:avenor/design_system/components/k_state_view.dart';
import 'package:avenor/design_system/components/k_text_field.dart';
import 'package:avenor/design_system/components/severity_badge.dart';
import 'package:avenor/design_system/components/status_chip.dart';
import 'package:avenor/design_system/components/sync_badge.dart';
import 'package:avenor/design_system/layout/adaptive_scaffold.dart';
import 'package:avenor/design_system/layout/list_detail_layout.dart';
import 'package:avenor/design_system/theme/avenor_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

Widget _wrap({
  required Widget child,
  ThemeData? theme,
  Size size = const Size(390, 844),
  double textScale = 1.0,
}) {
  return MediaQuery(
    data: MediaQueryData(
      size: size,
      textScaler: TextScaler.linear(textScale),
    ),
    child: MaterialApp(
      theme: theme ?? AvenorTheme.light(),
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  group('M0-04 core components', () {
    testWidgets('KButton respects touch target >= 48 and disabled state', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        _wrap(
          child: Column(
            children: [
              KButton(label: 'Submit inspection', onPressed: () => tapped = true),
              const KButton(
                label: 'Disabled action',
                onPressed: null,
                disabledReason: 'Connect to sign',
              ),
            ],
          ),
        ),
      );

      final size = tester.getSize(find.widgetWithText(TextButton, 'Submit inspection'));
      expect(size.height, greaterThanOrEqualTo(48));

      await tester.tap(find.text('Submit inspection'));
      expect(tapped, isTrue);
      expect(find.text('Connect to sign'), findsOneWidget);
    });

    testWidgets('KTextField renders visible label above and error text', (tester) async {
      await tester.pumpWidget(
        _wrap(
          child: const KTextField(
            label: 'Unit code',
            errorText: 'Required field',
          ),
        ),
      );

      expect(find.text('Unit code'), findsOneWidget);
      expect(find.text('Required field'), findsOneWidget);
    });

    testWidgets('StatusChip, SeverityBadge, SyncBadge render icon + label', (tester) async {
      await tester.pumpWidget(
        _wrap(
          child: const Column(
            children: [
              StatusChip(
                label: 'Verified',
                icon: LucideIcons.check,
                tone: KStatusTone.success,
              ),
              SeverityBadge(
                severity: DefectSeverity.critical,
                label: 'Critical',
              ),
              SyncBadge(state: SyncState.synced, label: 'Synced', hideWhenSynced: true),
              SyncBadge(state: SyncState.pending, label: 'Waiting to sync'),
            ],
          ),
        ),
      );

      expect(find.text('Verified'), findsOneWidget);
      expect(find.text('Critical'), findsOneWidget);
      expect(find.text('Synced'), findsNothing);
      expect(find.text('Waiting to sync'), findsOneWidget);
    });

    testWidgets('KProgressRuler exposes semantics and scales at 2.0x text', (tester) async {
      await tester.pumpWidget(
        _wrap(
          textScale: 2.0,
          child: const KProgressRuler(
            current: 34,
            total: 52,
            summaryLabel: '34 / 52 answered',
            semanticsLabel: '34 of 52 items answered',
          ),
        ),
      );

      expect(find.text('34 / 52 answered'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('KStateView renders all sealed ViewState cases', (tester) async {
      for (final state in <ViewState<String>>[
        const Loading(),
        const Empty(),
        const Offline(),
        const Forbidden(),
        const Failure(NetworkFailure()),
        const Success('Done'),
      ]) {
        await tester.pumpWidget(
          _wrap(
            child: KStateView<String>(
              state: state,
              onRetry: () {},
              builder: (_, data) => Text(data),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
      }
      expect(find.text('Done'), findsOneWidget);
    });

    testWidgets('KEffectListener renders snackbar on ShowMessage', (tester) async {
      final bus = UiEffectBus();
      addTearDown(bus.dispose);

      await tester.pumpWidget(
        _wrap(
          child: KEffectListener(
            bus: bus,
            messageMapper: (_) => 'Inspection submitted',
            child: const SizedBox.shrink(),
          ),
        ),
      );

      bus.emit(const ShowMessage(MessageKey.inspectionSubmitted));
      await tester.pump();

      expect(find.text('Inspection submitted'), findsOneWidget);
    });

    testWidgets('AdaptiveScaffold uses NavigationBar on Compact and NavigationRail on Expanded', (tester) async {
      const destinations = [
        AdaptiveDestination(
          icon: LucideIcons.inbox,
          selectedIcon: LucideIcons.inbox,
          label: 'Today',
        ),
        AdaptiveDestination(
          icon: LucideIcons.check,
          selectedIcon: LucideIcons.check,
          label: 'Units',
        ),
      ];

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        _wrap(
          size: const Size(390, 844),
          child: AdaptiveScaffold(
            destinations: destinations,
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            body: const Text('Body'),
          ),
        ),
      );
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);

      tester.view.physicalSize = const Size(1024, 800);
      await tester.pumpWidget(
        _wrap(
          size: const Size(1024, 800),
          child: AdaptiveScaffold(
            destinations: destinations,
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            body: const Text('Body'),
          ),
        ),
      );
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
    });

    testWidgets('ListDetailLayout shows two panes on Expanded dark mode', (tester) async {
      tester.view.physicalSize = const Size(1024, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        _wrap(
          theme: AvenorTheme.dark(),
          size: const Size(1024, 800),
          child: const ListDetailLayout(
            hasSelection: true,
            listPane: Text('List Pane'),
            detailPane: Text('Detail Pane'),
          ),
        ),
      );

      expect(find.text('List Pane'), findsOneWidget);
      expect(find.text('Detail Pane'), findsOneWidget);
    });
  });
}
