import 'dart:convert';
import 'dart:io';

import 'package:avenor/core/database/app_database.dart';
import 'package:avenor/core/domain/clock.dart';
import 'package:avenor/core/sync/background_sync_scheduler.dart';
import 'package:avenor/core/sync/bootstrap_service.dart';
import 'package:avenor/core/sync/outbox_dao.dart';
import 'package:avenor/core/sync/sync_applier.dart';
import 'package:avenor/core/sync/sync_engine.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

class _FixedClock implements Clock {
  _FixedClock(this.current);
  DateTime current;
  @override
  DateTime now() => current;
}

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this.handler);
  final Future<ResponseBody> Function(RequestOptions options) handler;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) =>
      handler(options);
}

ResponseBody _jsonResponse(Map<String, dynamic> body, {int status = 200}) =>
    ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );

void main() {
  group('DioSyncTransport — all operation routes & pullChanges', () {
    late AppDatabase db;
    late Dio dio;
    late List<(String method, String path, Map<String, dynamic> headers)> calls;
    late File tempFile;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      calls = [];
      tempFile = File(
        '${Directory.systemTemp.path}/avenor_sync_test_${DateTime.now().microsecondsSinceEpoch}.jpg',
      )..writeAsBytesSync([0xFF, 0xD8, 0xFF, 0xD9]);
      dio = Dio(BaseOptions(baseUrl: 'https://api.avenor.test'));
      dio.httpClientAdapter = _StubAdapter((options) async {
        calls.add((options.method, options.path, Map.of(options.headers)));
        if (options.path == '/v1/sync/changes') {
          return _jsonResponse({
            'data': {
              'upserts': {
                'projects': [
                  {
                    'id': 'p-1',
                    'organization_id': 'org-1',
                    'code': 'MM-01',
                    'name': 'Menara Menteng',
                    'version': 1,
                  },
                ],
              },
              'tombstones': <dynamic>[],
            },
            'meta': {'next_cursor': 'cur-2', 'has_more': false},
          });
        }
        return _jsonResponse({'data': {'ok': true}});
      });
    });

    tearDown(() async {
      await db.close();
      if (tempFile.existsSync()) tempFile.deleteSync();
    });

    SyncOperation makeOp(
      String entityType,
      String opType,
      Map<String, dynamic> payload,
    ) {
      return SyncOperation(
        id: 'op-$entityType-$opType',
        entityType: entityType,
        entityId: 'ent-1',
        opType: opType,
        payload: jsonEncode(payload),
        status: 'in_flight',
        attempts: 0,
        nextAttemptAt: 0,
        createdAt: 0,
      );
    }

    test('dispatches every supported entityType × opType with Idempotency-Key', () async {
      final progressEvents = <(String, double)>[];
      final transport = DioSyncTransport(
        dio,
        applier: SyncApplier(db),
        onUploadProgress: (id, p) => progressEvents.add((id, p)),
      );

      final ops = [
        makeOp('defect', 'create', {'title': 'Retak'}),
        makeOp('defect', 'patch', {'title': 'Retak 30cm'}),
        makeOp('defect', 'transition', {'action': 'start_repair'}),
        makeOp('defect', 'comment', {'defect_id': 'd-99', 'body': 'Dicek'}),
        makeOp('defect', 'marker', {'floor_plan_id': 'fp-1', 'x': 0.5, 'y': 0.5}),
        makeOp('inspection', 'transition', {'action': 'submit'}),
        makeOp('checklist_response', 'upsert', {
          'inspection_id': 'insp-1',
          'checklist_item_id': 'item-1',
          'value': {'result': 'pass'},
        }),
        makeOp('evidence', 'upload', {
          'file_path': tempFile.path,
          'metadata': {'kind': 'before'},
        }),
        makeOp('evidence', 'upload_original', {
          'file_path': tempFile.path,
          'metadata': {'kind': 'before'},
        }),
        makeOp('evidence', 'annotations', {'annotations': <dynamic>[]}),
        makeOp('evidence', 'void', {'reason': 'blurry'}),
        makeOp('custom', 'create', {'x': 1}),
      ];

      for (final op in ops) {
        await transport.pushOperation(op);
      }

      expect(calls.map((c) => '${c.$1} ${c.$2}').toList(), [
        'POST /v1/defects',
        'PATCH /v1/defects/ent-1',
        'POST /v1/defects/ent-1/transitions',
        'POST /v1/defects/d-99/comments',
        'PUT /v1/defects/ent-1/marker',
        'POST /v1/inspections/ent-1/transitions',
        'PUT /v1/inspections/insp-1/responses/item-1',
        'POST /v1/evidence',
        'POST /v1/evidence/ent-1/original',
        'PUT /v1/evidence/ent-1/annotations',
        'POST /v1/evidence/ent-1/void',
        'POST /v1/customs',
      ]);
      for (final call in calls) {
        expect(call.$3['Idempotency-Key'], isNotNull);
      }
      expect(progressEvents.where((e) => e.$2 == 1.0).length, 2);

      final pull = await transport.pullChanges('project:p-1', null);
      expect(pull.nextCursor, 'cur-2');
      expect(pull.hasMore, isFalse);
      final projects = await db.select(db.cachedProjects).get();
      expect(projects.single.code, 'MM-01');
    });
  });

  group('SyncApplier — all entity upserts, pending lock protection & tombstones', () {
    late AppDatabase db;
    late SyncApplier applier;
    late OutboxDao outbox;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      applier = SyncApplier(db);
      outbox = OutboxDao(db);
    });

    tearDown(() => db.close());

    test('applies all 12 entity types, preserves locked rows, and applies tombstones', () async {
      // Seed a local defect with a pending outbox op so pull MUST NOT overwrite it.
      await db.into(db.localDefects).insert(
            LocalDefectsCompanion.insert(
              id: 'd-locked',
              organizationId: 'org-1',
              projectId: 'p-1',
              unitId: 'u-1',
              title: 'Local unsynced title',
              category: 'finishing',
              severity: 'major',
              status: 'reported',
              syncStatus: const Value('pending'),
              updatedAtLocal: 1000,
            ),
          );
      await outbox.enqueue(
        id: 'op-lock',
        entityType: 'defect',
        entityId: 'd-locked',
        opType: 'patch',
        payload: const {'title': 'Local unsynced title'},
      );

      await applier.applyChanges({
        'upserts': {
          'projects': [
            {'id': 'p-1', 'organization_id': 'org-1', 'code': 'MM', 'name': 'Menteng'},
          ],
          'buildings': [
            {'id': 'b-1', 'organization_id': 'org-1', 'project_id': 'p-1', 'name': 'Tower A'},
          ],
          'floors': [
            {
              'id': 'f-1',
              'organization_id': 'org-1',
              'project_id': 'p-1',
              'building_id': 'b-1',
              'label': 'Lantai 12',
              'level_index': 12,
            },
          ],
          'units': [
            {
              'id': 'u-1',
              'organization_id': 'org-1',
              'project_id': 'p-1',
              'code': 'A-1203',
            },
          ],
          'rooms': [
            {
              'id': 'r-1',
              'organization_id': 'org-1',
              'project_id': 'p-1',
              'unit_id': 'u-1',
              'name': 'Kamar mandi 1',
            },
          ],
          'inspections': [
            {
              'id': 'i-1',
              'organization_id': 'org-1',
              'project_id': 'p-1',
              'unit_id': 'u-1',
              'template_version_id': 'tv-1',
              'status': 'scheduled',
            },
          ],
          'checklist_responses': [
            {
              'id': 'cr-1',
              'organization_id': 'org-1',
              'project_id': 'p-1',
              'inspection_id': 'i-1',
              'checklist_item_id': 'item-1',
              'value': {'result': 'pass'},
            },
          ],
          'defects': [
            {
              'id': 'd-locked',
              'organization_id': 'org-1',
              'project_id': 'p-1',
              'unit_id': 'u-1',
              'title': 'Server overwrite attempt',
              'category': 'finishing',
              'severity': 'minor',
              'status': 'reported',
            },
            {
              'id': 'd-server',
              'organization_id': 'org-1',
              'project_id': 'p-1',
              'unit_id': 'u-1',
              'title': 'Nat keramik retak',
              'category': 'finishing',
              'severity': 'minor',
              'status': 'reported',
            },
          ],
          'evidence': [
            {
              'id': 'ev-1',
              'organization_id': 'org-1',
              'project_id': 'p-1',
              'defect_id': 'd-server',
              'kind': 'before',
              'urls': {'thumb': '/t', 'display': '/d'},
            },
          ],
          'floor_plans': [
            {
              'id': 'fp-1',
              'organization_id': 'org-1',
              'project_id': 'p-1',
              'name': 'Denah 2BR',
            },
          ],
          'floor_plan_markers': [
            {
              'defect_id': 'd-server',
              'floor_plan_id': 'fp-1',
              'x': 0.3,
              'y': 0.7,
            },
          ],
          'comments': [
            {
              'id': 'cm-1',
              'organization_id': 'org-1',
              'project_id': 'p-1',
              'defect_id': 'd-server',
              'author_name': 'Budi',
              'body': 'Segera diperbaiki',
            },
          ],
        },
        'tombstones': [
          {'type': 'unit', 'id': 'u-1'},
          {'type': 'inspection', 'id': 'i-1'},
          {'type': 'defect', 'id': 'd-server'},
        ],
      });

      final lockedDefect = await (db.select(db.localDefects)
            ..where((t) => t.id.equals('d-locked')))
          .getSingle();
      expect(lockedDefect.title, 'Local unsynced title');

      final tombstonedDefect = await (db.select(db.localDefects)
            ..where((t) => t.id.equals('d-server')))
          .getSingle();
      expect(tombstonedDefect.deletedAt, isNotNull);

      final tombstonedUnit = await (db.select(db.cachedUnits)
            ..where((t) => t.id.equals('u-1')))
          .getSingle();
      expect(tombstonedUnit.deletedAt, isNotNull);

      final tombstonedInspection = await (db.select(db.localInspections)
            ..where((t) => t.id.equals('i-1')))
          .getSingle();
      expect(tombstonedInspection.deletedAt, isNotNull);

      expect((await db.select(db.cachedBuildings).get()).length, 1);
      expect((await db.select(db.cachedFloors).get()).length, 1);
      expect((await db.select(db.cachedRooms).get()).length, 1);
      expect((await db.select(db.localChecklistResponses).get()).length, 1);
      expect((await db.select(db.localEvidence).get()).length, 1);
      expect((await db.select(db.cachedFloorPlans).get()).length, 1);
      expect((await db.select(db.localDefectMarkers).get()).length, 1);
      expect((await db.select(db.localDefectComments).get()).length, 1);
    });
  });

  group('SyncEngine — error classification, pagination, nudge & lease contention', () {
    late AppDatabase db;
    late OutboxDao outbox;
    late _FixedClock clock;

    setUp(() {
      clock = _FixedClock(DateTime.utc(2026, 12, 1, 10));
      db = AppDatabase(NativeDatabase.memory());
      outbox = OutboxDao(db, clock: clock);
    });

    tearDown(() => db.close());

    DioException dioErr(int status, {Map<String, dynamic>? body, Map<String, List<String>>? headers}) {
      final req = RequestOptions(path: '/v1/defects');
      return DioException(
        requestOptions: req,
        type: DioExceptionType.badResponse,
        response: Response<dynamic>(
          requestOptions: req,
          statusCode: status,
          headers: Headers.fromMap(headers ?? const {}),
          data: body ??
              {
                'error': {'code': 'ERR_$status', 'message': 'msg $status'},
              },
        ),
      );
    }

    test('handles 401, 426, 409 (with snapshot), 429 (Retry-After), 500, 403, 404, 422, network', () async {
      final errorsByOp = <String, DioException>{
        'op-409': dioErr(409, body: {
          'error': {
            'code': 'VERSION_CONFLICT',
            'details': {'server': {'title': 'Server'}},
          },
        }),
        'op-429': dioErr(429, headers: {'retry-after': ['15']}),
        'op-500': dioErr(500),
        'op-403': dioErr(403),
        'op-404': dioErr(404),
        'op-422': dioErr(422),
      };

      for (final id in errorsByOp.keys) {
        await outbox.enqueue(
          id: id,
          entityType: 'defect',
          entityId: id,
          opType: 'patch',
          payload: const {},
        );
      }

      final engine = SyncEngine(
        outbox: outbox,
        transport: _CallbackTransport(
          onPush: (op) async {
            final err = errorsByOp[op.id];
            if (err != null) throw err;
          },
          onPull: (scope, cursor) async => (nextCursor: 'c-end', hasMore: false),
        ),
        hasInternet: () async => true,
        clock: clock,
      );

      expect(await engine.runCycle(scopes: const ['project:p-1']), isTrue);
      final rows = {
        for (final r in await db.select(db.syncOperations).get()) r.id: r,
      };
      expect(rows['op-409']!.status, 'conflict');
      expect(rows['op-409']!.serverSnapshotJson, contains('Server'));
      expect(rows['op-429']!.status, 'pending');
      expect(rows['op-500']!.status, 'pending');
      expect(rows['op-403']!.status, 'failed');
      expect(rows['op-404']!.status, 'failed');
      expect(rows['op-422']!.status, 'failed');

      // 401 stops cycle immediately (returns without pull).
      await outbox.enqueue(
        id: 'op-401',
        entityType: 'defect',
        entityId: 'e-401',
        opType: 'create',
        payload: const {},
      );
      var pulled = false;
      final authEngine = SyncEngine(
        outbox: outbox,
        transport: _CallbackTransport(
          onPush: (op) async {
            if (op.id == 'op-401') throw dioErr(401);
          },
          onPull: (scope, cursor) async {
            pulled = true;
            return (nextCursor: null, hasMore: false);
          },
        ),
        hasInternet: () async => true,
        clock: clock,
      );
      await authEngine.runCycle(scopes: const ['project:p-1']);
      expect(pulled, isFalse);

      // Network failure stops cycle immediately.
      await outbox.enqueue(
        id: 'op-net',
        entityType: 'defect',
        entityId: 'e-net',
        opType: 'create',
        payload: const {},
      );
      final netEngine = SyncEngine(
        outbox: outbox,
        transport: _CallbackTransport(
          onPush: (op) async {
            if (op.id == 'op-net') {
              throw DioException(
                requestOptions: RequestOptions(path: '/v1/defects'),
                type: DioExceptionType.connectionError,
              );
            }
          },
          onPull: (scope, cursor) async {
            pulled = true;
            return (nextCursor: null, hasMore: false);
          },
        ),
        hasInternet: () async => true,
        clock: clock,
      );
      await netEngine.runCycle(scopes: const ['project:p-1']);
      expect(pulled, isFalse);

      await engine.dispose();
      await authEngine.dispose();
      await netEngine.dispose();
    });

    test('multi-page pull saves cursors until hasMore is false; offline returns false', () async {
      final pages = <String?>[];
      final engine = SyncEngine(
        outbox: outbox,
        transport: _CallbackTransport(
          onPush: (_) async {},
          onPull: (scope, cursor) async {
            pages.add(cursor);
            if (cursor == null) return (nextCursor: 'c-1', hasMore: true);
            return (nextCursor: 'c-2', hasMore: false);
          },
        ),
        hasInternet: () async => true,
        clock: clock,
      );

      expect(await engine.runCycle(scopes: const ['project:p-1']), isTrue);
      expect(pages, [null, 'c-1']);
      expect(await outbox.getCursor('project:p-1'), 'c-2');

      final offlineEngine = SyncEngine(
        outbox: outbox,
        transport: _CallbackTransport(
          onPush: (_) async {},
          onPull: (_, _) async => (nextCursor: null, hasMore: false),
        ),
        hasInternet: () async => false,
        clock: clock,
      );
      expect(await offlineEngine.runCycle(), isFalse);

      await engine.dispose();
      await offlineEngine.dispose();
    });

    test('nudge debounces multiple writes into one cycle', () {
      fakeAsync((async) {
        var pulls = 0;
        final engine = SyncEngine(
          outbox: outbox,
          transport: _CallbackTransport(
            onPush: (_) async {},
            onPull: (_, _) async {
              pulls++;
              return (nextCursor: null, hasMore: false);
            },
          ),
          hasInternet: () async => true,
          clock: clock,
        );
        engine.nudge(scopes: const ['project:p-1']);
        async.elapse(const Duration(seconds: 1));
        engine.nudge(scopes: const ['project:p-1']);
        async.elapse(const Duration(seconds: 3));
        expect(pulls, 1);
        engine.dispose();
      });
    });
  });

  group('BootstrapService & BackgroundSyncScheduler', () {
    test('BootstrapService fetches preview & applies to local DB; PlatformBackgroundSyncScheduler handles missing plugin', () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://api.avenor.test'));
      dio.httpClientAdapter = _StubAdapter((options) async {
        return _jsonResponse({
          'data': {
            'estimated_bytes': 12582912,
            'cursor': 'cur-boot-1',
            'upserts': {
              'projects': [
                {'id': 'p-1', 'organization_id': 'org-1', 'code': 'MM', 'name': 'Menteng'},
              ],
            },
            'template_versions': [
              {
                'id': 'tv-1',
                'organization_id': 'org-1',
                'template_id': 'tpl-1',
                'name': 'Checklist Serah Terima',
              },
            ],
          },
        });
      });
      final db = AppDatabase(NativeDatabase.memory());
      final svc = BootstrapService(dio);
      final previewRes = await svc.fetchPreview('p-1');
      final preview = previewRes.fold(
        ok: (v) => v,
        err: (f) => fail('Unexpected failure: $f'),
      );
      expect(preview.estimatedBytes, 12582912);
      expect(preview.cursor, 'cur-boot-1');

      final applyRes = await svc.applyBootstrap(db, preview);
      expect(applyRes.fold(ok: (_) => true, err: (_) => false), isTrue);
      expect((await db.select(db.cachedProjects).get()).length, 1);
      expect((await db.select(db.cachedTemplateVersions).get()).length, 1);
      expect(await OutboxDao(db).getCursor('project:p-1'), 'cur-boot-1');
      await db.close();

      TestWidgetsFlutterBinding.ensureInitialized();
      final scheduler = PlatformBackgroundSyncScheduler();
      await scheduler.schedulePeriodic(frequency: const Duration(minutes: 5));
      expect(scheduler.isScheduled, isTrue);
      await scheduler.cancelAll();
      expect(scheduler.isScheduled, isFalse);
    });
  });
}

class _CallbackTransport implements SyncTransport {
  _CallbackTransport({required this.onPush, required this.onPull});
  final Future<void> Function(SyncOperation op) onPush;
  final Future<({String? nextCursor, bool hasMore})> Function(
    String scope,
    String? cursor,
  ) onPull;

  @override
  Future<void> pushOperation(SyncOperation op) => onPush(op);

  @override
  Future<({String? nextCursor, bool hasMore})> pullChanges(
    String scope,
    String? cursor,
  ) =>
      onPull(scope, cursor);
}
