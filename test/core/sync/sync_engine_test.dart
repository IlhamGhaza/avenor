import 'dart:io';
import 'dart:math';

import 'package:avenor/core/database/app_database.dart';
import 'package:avenor/core/domain/clock.dart';
import 'package:avenor/core/security/secure_store.dart';
import 'package:avenor/core/sync/outbox_dao.dart';
import 'package:avenor/core/sync/sync_engine.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeClock implements Clock {
  _FakeClock(this._now);
  DateTime _now;
  @override
  DateTime now() => _now;
  void advance(Duration d) => _now = _now.add(d);
}

class _FakeSyncTransport implements SyncTransport {
  final List<String> pushedIds = [];
  bool failTransientOnce = false;
  int pullCalls = 0;

  @override
  Future<void> pushOperation(SyncOperation op) async {
    if (failTransientOnce) {
      failTransientOnce = false;
      throw DioException(
        requestOptions: RequestOptions(path: '/v1/${op.entityType}s'),
        response: Response(
          requestOptions: RequestOptions(path: '/v1/${op.entityType}s'),
          statusCode: 503,
          data: {
            'error': {'code': 'UNAVAILABLE', 'message': 'Retry'}
          },
        ),
        type: DioExceptionType.badResponse,
      );
    }
    pushedIds.add(op.id);
  }

  @override
  Future<({String? nextCursor, bool hasMore})> pullChanges(
    String scope,
    String? cursor,
  ) async {
    pullCalls++;
    return (nextCursor: 'cur-1', hasMore: false);
  }
}

void main() {
  group('AppDatabase & Outbox + SyncEngine (M0-07, M0-08)', () {
    test('file-backed per-user/org DB opens and creates schema v1', () async {
      final tmp = Directory.systemTemp.createTempSync('avenor_db_');
      addTearDown(() => tmp.deleteSync(recursive: true));

      final store = InMemorySecureStore();
      final db = await AppDatabase.openEncrypted(
        userId: 'u-1',
        organizationId: 'org-1',
        secureStore: store,
        directory: tmp,
        requireCipher: false,
      );
      addTearDown(db.close);

      final outbox = OutboxDao(db);
      await outbox.enqueue(
        id: 'op-1',
        entityType: 'defect',
        entityId: 'def-1',
        opType: 'create',
        payload: {'title': 'Test'},
      );
      final counts = await outbox.counts();
      expect(counts.pending, 1);
    });

    test('coalesces consecutive pending patches for the same entity', () async {
      final db = AppDatabase.memory();
      addTearDown(db.close);
      final outbox = OutboxDao(db);

      await outbox.enqueue(
        id: 'op-1',
        entityType: 'defect',
        entityId: 'def-1',
        opType: 'patch',
        payload: {'title': 'Old'},
      );
      await outbox.enqueue(
        id: 'op-2',
        entityType: 'defect',
        entityId: 'def-1',
        opType: 'patch',
        payload: {'room': 'Kitchen'},
      );

      final ops = await db.select(db.syncOperations).get();
      expect(ops, hasLength(1));
      expect(ops.single.payload, contains('Kitchen'));
      expect(ops.single.payload, contains('Old'));
    });

    test('pushes FIFO respecting dependsOn and retries transient failures', () async {
      final db = AppDatabase.memory();
      addTearDown(db.close);
      final clock = _FakeClock(DateTime.utc(2026, 12, 1));
      final outbox = OutboxDao(db, clock: clock);
      final transport = _FakeSyncTransport()..failTransientOnce = true;

      await outbox.enqueue(
        id: 'op-create',
        entityType: 'defect',
        entityId: 'def-1',
        opType: 'create',
        payload: {'title': 'Crack'},
      );
      await outbox.enqueue(
        id: 'op-upload',
        entityType: 'evidence',
        entityId: 'ev-1',
        opType: 'upload',
        payload: {'file': 'a.jpg'},
        dependsOn: 'op-create',
      );

      final engine = SyncEngine(
        outbox: outbox,
        transport: transport,
        hasInternet: () async => true,
        clock: clock,
      );
      addTearDown(engine.dispose);

      // First cycle hits 503 on op-create; op-upload stays blocked by dependency.
      await engine.runCycle(scopes: ['project:p1']);
      expect(transport.pushedIds, isEmpty);

      // Advance past backoff window and run again.
      clock.advance(const Duration(seconds: 10));
      await engine.runCycle(scopes: ['project:p1']);
      expect(transport.pushedIds, ['op-create', 'op-upload']);
      expect(transport.pullCalls, 2);
      expect(await outbox.getCursor('project:p1'), 'cur-1');
    });

    test('single-flight lease prevents concurrent sync cycles', () async {
      final db = AppDatabase.memory();
      addTearDown(db.close);
      final outbox = OutboxDao(db);

      expect(
        await outbox.acquireLease(lockName: 'sync_cycle', ownerId: 'fg'),
        isTrue,
      );
      expect(
        await outbox.acquireLease(lockName: 'sync_cycle', ownerId: 'bg'),
        isFalse,
      );
      await outbox.releaseLease(lockName: 'sync_cycle', ownerId: 'fg');
      expect(
        await outbox.acquireLease(lockName: 'sync_cycle', ownerId: 'bg'),
        isTrue,
      );
    });

    test('exponential backoff honors Retry-After and bounds jitter', () {
      expect(
        OutboxDao.computeBackoffMs(1, retryAfterSeconds: 45),
        45000,
      );
      final ms = OutboxDao.computeBackoffMs(1, random: Random(42));
      expect(ms, inInclusiveRange(1600, 2400));
    });
  });
}
