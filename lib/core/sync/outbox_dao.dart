import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../domain/clock.dart';

/// Outbox persistence & single-flight lease management (`OFFLINE_SYNC_DESIGN.md`).
class OutboxDao {
  OutboxDao(this._db, {Clock? clock})
      : _clock = clock ?? const SystemClock();

  final AppDatabase _db;
  final Clock _clock;

  /// Enqueues an operation, coalescing consecutive `pending` `patch`/`upsert`
  /// ops for the same entity (`OFFLINE_SYNC_DESIGN.md` §4).
  Future<void> enqueue({
    required String id,
    required String entityType,
    required String entityId,
    required String opType,
    required Map<String, Object?> payload,
    int? baseVersion,
    String? dependsOn,
  }) async {
    final nowMs = _clock.now().millisecondsSinceEpoch;

    if (opType == 'patch' || opType == 'upsert') {
      final existing = await (_db.select(_db.syncOperations)
            ..where(
              (t) =>
                  t.entityType.equals(entityType) &
                  t.entityId.equals(entityId) &
                  t.opType.equals(opType) &
                  t.status.equals('pending'),
            )
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
            ..limit(1))
          .getSingleOrNull();

      if (existing != null) {
        final merged = <String, Object?>{
          ...(jsonDecode(existing.payload) as Map<String, dynamic>)
              .cast<String, Object?>(),
          ...payload,
        };
        await (_db.update(_db.syncOperations)
              ..where((t) => t.id.equals(existing.id)))
            .write(
          SyncOperationsCompanion(
            payload: Value(jsonEncode(merged)),
            nextAttemptAt: Value(nowMs),
          ),
        );
        return;
      }
    }

    await _db.into(_db.syncOperations).insert(
          SyncOperationsCompanion.insert(
            id: id,
            entityType: entityType,
            entityId: entityId,
            opType: opType,
            payload: jsonEncode(payload),
            baseVersion: Value(baseVersion),
            dependsOn: Value(dependsOn),
            status: 'pending',
            nextAttemptAt: nowMs,
            createdAt: nowMs,
          ),
        );
  }

  /// Acquires a single-flight lease lock (`expiresAt` prevents stuck locks).
  Future<bool> acquireLease({
    required String lockName,
    required String ownerId,
    Duration ttl = const Duration(minutes: 2),
  }) async {
    final nowMs = _clock.now().millisecondsSinceEpoch;
    final expiresAt = nowMs + ttl.inMilliseconds;

    return _db.transaction(() async {
      final existing = await (_db.select(_db.syncLeases)
            ..where((t) => t.lockName.equals(lockName)))
          .getSingleOrNull();

      if (existing != null &&
          existing.expiresAt > nowMs &&
          existing.ownerId != ownerId) {
        return false;
      }

      await _db.into(_db.syncLeases).insertOnConflictUpdate(
            SyncLeasesCompanion.insert(
              lockName: lockName,
              ownerId: ownerId,
              expiresAt: expiresAt,
            ),
          );
      return true;
    });
  }

  Future<void> releaseLease({
    required String lockName,
    required String ownerId,
  }) async {
    await (_db.delete(_db.syncLeases)
          ..where(
            (t) => t.lockName.equals(lockName) & t.ownerId.equals(ownerId),
          ))
        .go();
  }

  /// Claims the next eligible pending operation whose dependency (if any) has
  /// already `succeeded`.
  Future<SyncOperation?> claimNextPending({
    Duration lease = const Duration(minutes: 2),
  }) async {
    final nowMs = _clock.now().millisecondsSinceEpoch;

    return _db.transaction(() async {
      final candidates = await (_db.select(_db.syncOperations)
            ..where(
              (t) =>
                  t.status.equals('pending') &
                  t.nextAttemptAt.isSmallerOrEqualValue(nowMs),
            )
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .get();

      for (final op in candidates) {
        if (op.dependsOn != null) {
          final dep = await (_db.select(_db.syncOperations)
                ..where((t) => t.id.equals(op.dependsOn!)))
              .getSingleOrNull();
          if (dep == null || dep.status != 'succeeded') {
            continue;
          }
        }

        await (_db.update(_db.syncOperations)
              ..where((t) => t.id.equals(op.id)))
            .write(
          SyncOperationsCompanion(
            status: const Value('in_flight'),
            leaseUntil: Value(nowMs + lease.inMilliseconds),
          ),
        );
        return op;
      }
      return null;
    });
  }

  Future<void> markSucceeded(String opId) async {
    await (_db.update(_db.syncOperations)..where((t) => t.id.equals(opId)))
        .write(
      const SyncOperationsCompanion(
        status: Value('succeeded'),
        leaseUntil: Value(null),
      ),
    );
  }

  Future<void> markConflict(
    String opId,
    String code,
    String message, {
    String? serverSnapshotJson,
  }) async {
    await (_db.update(_db.syncOperations)..where((t) => t.id.equals(opId)))
        .write(
      SyncOperationsCompanion(
        status: const Value('conflict'),
        leaseUntil: const Value(null),
        lastErrorCode: Value(code),
        lastErrorMessage: Value(message),
        serverSnapshotJson: Value(serverSnapshotJson),
      ),
    );
  }

  Future<SyncOperation?> getOperation(String opId) {
    return (_db.select(_db.syncOperations)..where((t) => t.id.equals(opId)))
        .getSingleOrNull();
  }

  /// Rebases a conflicted field-edit op onto the server's latest version
  /// (`OFFLINE_SYNC_DESIGN.md` §7, `M2-03`).
  Future<void> rebaseConflict(
    String opId, {
    required Map<String, Object?> mergedPayload,
    required int newBaseVersion,
  }) async {
    final nowMs = _clock.now().millisecondsSinceEpoch;
    final payload = <String, Object?>{
      ...mergedPayload,
      'expected_version': newBaseVersion,
    };
    await (_db.update(_db.syncOperations)..where((t) => t.id.equals(opId)))
        .write(
      SyncOperationsCompanion(
        status: const Value('pending'),
        payload: Value(jsonEncode(payload)),
        baseVersion: Value(newBaseVersion),
        nextAttemptAt: Value(nowMs),
        leaseUntil: const Value(null),
        lastErrorCode: const Value(null),
        lastErrorMessage: const Value(null),
        serverSnapshotJson: const Value(null),
      ),
    );
  }

  /// Whether a transient error has hit the 8-attempt "Still trying" threshold.
  static bool isStillTrying(SyncOperation op) =>
      op.status == 'pending' && op.attempts >= 8;

  Future<void> markPermanentFailure(
    String opId,
    String code,
    String message,
  ) async {
    await (_db.update(_db.syncOperations)..where((t) => t.id.equals(opId)))
        .write(
      SyncOperationsCompanion(
        status: const Value('failed'),
        leaseUntil: const Value(null),
        lastErrorCode: Value(code),
        lastErrorMessage: Value(message),
      ),
    );
  }

  Future<void> scheduleRetry(
    String opId, {
    required int currentAttempts,
    required String code,
    required String message,
    int? retryAfterSeconds,
    Random? random,
  }) async {
    final nextAttempts = currentAttempts + 1;
    final delayMs = computeBackoffMs(
      nextAttempts,
      retryAfterSeconds: retryAfterSeconds,
      random: random,
    );
    final nextAt = _clock.now().millisecondsSinceEpoch + delayMs;

    await (_db.update(_db.syncOperations)..where((t) => t.id.equals(opId)))
        .write(
      SyncOperationsCompanion(
        status: const Value('pending'),
        attempts: Value(nextAttempts),
        nextAttemptAt: Value(nextAt),
        leaseUntil: const Value(null),
        lastErrorCode: Value(code),
        lastErrorMessage: Value(message),
      ),
    );
  }

  /// Exponential backoff: `min(15m, 2s * 2^(attempts-1)) * jitter(0.8..1.2)`.
  static int computeBackoffMs(
    int attempts, {
    int? retryAfterSeconds,
    Random? random,
  }) {
    if (retryAfterSeconds != null && retryAfterSeconds > 0) {
      return retryAfterSeconds * 1000;
    }
    const baseMs = 2000;
    const capMs = 15 * 60 * 1000;
    final exp = min(attempts - 1, 16);
    final raw = min(capMs, baseMs * (1 << exp));
    final rng = random ?? Random();
    final jitter = 0.8 + (rng.nextDouble() * 0.4);
    return (raw * jitter).round();
  }

  Future<String?> getCursor(String scope) async {
    final row = await (_db.select(_db.syncCursors)
          ..where((t) => t.scope.equals(scope)))
        .getSingleOrNull();
    return row?.cursor;
  }

  Future<void> saveCursor(String scope, String cursor) async {
    await _db.into(_db.syncCursors).insertOnConflictUpdate(
          SyncCursorsCompanion.insert(
            scope: scope,
            cursor: cursor,
            lastPulledAt: _clock.now().millisecondsSinceEpoch,
          ),
        );
  }

  Future<({int pending, int failed, int conflicts})> counts() async {
    final all = await _db.select(_db.syncOperations).get();
    var pending = 0;
    var failed = 0;
    var conflicts = 0;
    for (final op in all) {
      switch (op.status) {
        case 'pending' || 'in_flight':
          pending++;
        case 'failed':
          failed++;
        case 'conflict':
          conflicts++;
      }
    }
    return (pending: pending, failed: failed, conflicts: conflicts);
  }

  Stream<List<SyncOperation>> watchOperations() {
    return (_db.select(_db.syncOperations)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  Future<void> retryOperation(String opId) async {
    final nowMs = _clock.now().millisecondsSinceEpoch;
    await (_db.update(_db.syncOperations)..where((t) => t.id.equals(opId)))
        .write(
      SyncOperationsCompanion(
        status: const Value('pending'),
        nextAttemptAt: Value(nowMs),
        leaseUntil: const Value(null),
      ),
    );
  }

  Future<void> discardOperation(String opId) async {
    await (_db.update(_db.syncOperations)..where((t) => t.id.equals(opId)))
        .write(
      const SyncOperationsCompanion(
        status: Value('cancelled'),
        leaseUntil: Value(null),
      ),
    );
  }

  Future<void> clearAll() async {
    await _db.delete(_db.syncOperations).go();
    await _db.delete(_db.syncCursors).go();
  }
}
