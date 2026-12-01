import 'dart:convert';
import 'dart:typed_data';

import 'package:avenor/core/config/app_config.dart';
import 'package:avenor/core/database/app_database.dart';
import 'package:avenor/core/domain/result.dart';
import 'package:avenor/core/network/api_client.dart';
import 'package:avenor/core/services/server_clock.dart';
import 'package:avenor/core/sync/outbox_dao.dart';
import 'package:avenor/core/sync/sync_applier.dart';
import 'package:avenor/core/sync/sync_engine.dart';
import 'package:avenor/core/utils/id_gen.dart';
import 'package:avenor/design_system/components/before_after_compare.dart';
import 'package:avenor/design_system/components/k_answer_control.dart';
import 'package:avenor/design_system/components/sla_countdown.dart';
import 'package:avenor/design_system/theme/avenor_theme.dart';
import 'package:avenor/features/defects/data/repositories/defect_repository_impl.dart';
import 'package:avenor/features/defects/domain/entities/defect_models.dart';
import 'package:avenor/features/inspections/data/repositories/inspection_repository_impl.dart';
import 'package:avenor/features/inspections/domain/entities/inspection_models.dart';
import 'package:avenor/features/projects/data/datasources/project_remote_data_source.dart';
import 'package:avenor/features/projects/data/repositories/project_repository_impl.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _StubAuthProvider implements AuthTokenProvider {
  @override
  Future<String?> getAccessToken() async => 'test-token';
  @override
  Future<String?> getOrganizationId() async => 'org-1';
  @override
  Future<String?> refreshAccessToken() async => null;
  @override
  Future<void> onSessionInvalidated() async {}
}

class _WalkingSkeletonAdapter implements HttpClientAdapter {
  final List<String> calls = [];
  String defectStatus = 'reported';
  String inspectionStatus = 'scheduled';

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls.add('${options.method} ${options.path}');

    if (options.path == '/v1/projects' && options.method == 'POST') {
      return _ok(201, {'id': 'p1', 'code': 'AUR-TWR', 'name': 'Tower Aurora'});
    }
    if (options.path == '/v1/inspections' && options.method == 'POST') {
      return _ok(201, {
        'id': 'ins1',
        'project_id': 'p1',
        'unit_id': 'u1',
        'template_version_id': 'tv1',
        'status': inspectionStatus,
      });
    }
    if (options.path.endsWith('/responses/item1') && options.method == 'PUT') {
      return _ok(200, {'id': 'resp1'});
    }
    if (options.path == '/v1/inspections/ins1/transitions') {
      inspectionStatus = 'submitted';
      return _ok(200, {
        'id': 'ins1',
        'project_id': 'p1',
        'unit_id': 'u1',
        'template_version_id': 'tv1',
        'status': inspectionStatus,
      });
    }
    if (options.path == '/v1/defects' && options.method == 'POST') {
      return _ok(201, {
        'id': 'def1',
        'project_id': 'p1',
        'unit_id': 'u1',
        'title': 'Crack on wall',
        'category': 'walls',
        'severity': 'major',
        'status': defectStatus,
      });
    }
    if (options.path == '/v1/defects/bulk-assign' && options.method == 'POST') {
      defectStatus = 'assigned';
      return _ok(200, [
        {'id': 'def1', 'status': 'assigned'},
      ]);
    }
    if (options.path == '/v1/defects/def1/transitions') {
      defectStatus = 'verified';
      return _ok(200, {
        'id': 'def1',
        'project_id': 'p1',
        'unit_id': 'u1',
        'title': 'Crack on wall',
        'category': 'walls',
        'severity': 'major',
        'status': defectStatus,
      });
    }
    if (options.path == '/v1/sync/changes') {
      return _ok(
        200,
        {
          'upserts': <String, Object?>{},
          'tombstones': <Object?>[],
        },
        meta: {'next_cursor': 'c1', 'has_more': false},
      );
    }
    return _ok(200, <String, Object?>{});
  }

  ResponseBody _ok(
    int code,
    Object data, {
    Map<String, Object?>? meta,
  }) {
    return ResponseBody.fromString(
      jsonEncode({
        'data': data,
        if (meta != null) 'meta': meta,
      }),
      code,
      headers: const {
        'content-type': ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('M1-20 walking skeleton: Admin + Field offline-first outbox -> sync -> verify', () async {
    final adapter = _WalkingSkeletonAdapter();
    final client = ApiClient(
      config: AppConfig(
        flavor: AppFlavor.field,
        environment: AppEnvironment.dev,
        apiBaseUrl: Uri.parse('http://localhost:8080'),
        useFakeApi: false,
        enableHttpLogs: false,
      ),
      authProvider: _StubAuthProvider(),
      serverClock: ServerClock(),
      adapter: adapter,
    );

    final db = AppDatabase.memory();
    final outbox = OutboxDao(db);
    final engine = SyncEngine(
      outbox: outbox,
      transport: DioSyncTransport(client.raw, applier: SyncApplier(db)),
      hasInternet: () async => true,
    );

    final projects = ProjectRepositoryImpl(ProjectRemoteDataSource(client.raw));
    final inspections = InspectionRepositoryImpl(
      client.raw,
      dbProvider: () => db,
    );
    final defects = DefectRepositoryImpl(
      client.raw,
      dbProvider: () => db,
    );

    // 1. Admin creates project & schedules inspection
    final pRes = await projects.createProject(
      id: 'p1',
      code: 'AUR-TWR',
      name: 'Tower Aurora',
    );
    expect(pRes, isA<Ok<dynamic>>());

    final schedRes = await inspections.scheduleInspection(
      id: 'ins1',
      unitId: 'u1',
      templateVersionId: 'tv1',
      inspectorId: 'insp1',
      scheduledFor: '2026-12-01',
    );
    expect(schedRes, isA<Ok<Inspection>>());

    // 2. Inspector answers checklist item & reports defect offline (queued to outbox)
    await inspections.saveChecklistResponse(
      id: IdGen.v7(),
      organizationId: 'org-1',
      projectId: 'p1',
      inspectionId: 'ins1',
      checklistItemId: 'item1',
      value: {'result': 'fail'},
    );
    final defRes = await defects.reportDefect(
      id: 'def1',
      organizationId: 'org-1',
      projectId: 'p1',
      unitId: 'u1',
      inspectionId: 'ins1',
      title: 'Crack on wall',
      category: 'walls',
      severity: 'major',
      queueIfOffline: true,
    );
    expect(defRes, isA<Ok<Defect>>());
    expect((await outbox.counts()).pending, 2);

    // 3. SyncEngine flushes outbox to backend
    final synced = await engine.runCycle(scopes: ['project:p1']);
    expect(synced, isTrue);
    expect((await outbox.counts()).pending, 0);

    // 4. Admin bulk assigns defect & Inspector verifies repair
    final assignRes = await defects.bulkAssign(
      defectIds: ['def1'],
      contractorCompanyId: 'comp1',
    );
    expect(assignRes, isA<Ok<dynamic>>());

    final verifyRes = await defects.transitionDefect(
      defectId: 'def1',
      action: 'verify',
      expectedStatus: 'ready_for_verification',
      payload: {'verification_id': IdGen.v7()},
    );
    expect(verifyRes, isA<Ok<Defect>>());

    expect(adapter.calls, contains('PUT /v1/inspections/ins1/responses/item1'));
    expect(adapter.calls, contains('POST /v1/defects'));
    expect(adapter.calls, contains('POST /v1/defects/bulk-assign'));
    expect(adapter.calls, contains('POST /v1/defects/def1/transitions'));

    await engine.dispose();
    await db.close();
  });

  testWidgets('Phase 1 components: KAnswerControl, SlaCountdown, BeforeAfterCompare', (tester) async {
    ChecklistAnswer? selected;
    await tester.pumpWidget(
      MaterialApp(
        theme: AvenorTheme.light(),
        home: Scaffold(
          body: Column(
            children: [
              KAnswerControl(
                selected: ChecklistAnswer.pass,
                onChanged: (v) => selected = v,
              ),
              SlaCountdown(
                deadline: DateTime(2026, 12, 2, 12),
                now: DateTime(2026, 12, 1, 12),
              ),
              const BeforeAfterCompare(
                before: Text('Before photo'),
                after: Text('After photo'),
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Pass'), findsOneWidget);
    expect(find.text('Fail'), findsOneWidget);
    expect(find.text('N/A'), findsOneWidget);
    expect(find.text('Due in 1d 0h'), findsOneWidget);
    expect(find.text('Before photo'), findsOneWidget);
    expect(find.text('After photo'), findsOneWidget);

    await tester.tap(find.text('Fail'));
    expect(selected, ChecklistAnswer.fail);
  });
}
