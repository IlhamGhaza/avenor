import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

import '../database/app_database.dart';
import '../domain/app_failure.dart';
import '../domain/clock.dart';
import '../network/error_mapper.dart';
import 'outbox_dao.dart';
import 'sync_applier.dart';

/// Snapshot emitted by [SyncEngine] for badges and Sync Center.
final class SyncSummary {
  const SyncSummary({
    required this.pendingCount,
    required this.failedCount,
    required this.conflictCount,
    required this.isSyncing,
    this.lastSuccessAt,
  });

  final int pendingCount;
  final int failedCount;
  final int conflictCount;
  final bool isSyncing;
  final DateTime? lastSuccessAt;
}

/// Network transport used by [SyncEngine].
abstract interface class SyncTransport {
  Future<void> pushOperation(SyncOperation op);
  Future<({String? nextCursor, bool hasMore})> pullChanges(
    String scope,
    String? cursor,
  );
}

/// Default [Dio]-backed [SyncTransport].
class DioSyncTransport implements SyncTransport {
  DioSyncTransport(
    this._dio, {
    this.applier,
    this.onUploadProgress,
  });

  final Dio _dio;
  final SyncApplier? applier;
  final void Function(String entityId, double progress)? onUploadProgress;

  @override
  Future<void> pushOperation(SyncOperation op) async {
    final payload = jsonDecode(op.payload) as Map<String, dynamic>;
    final headers = {'Idempotency-Key': op.id};

    switch ((op.entityType, op.opType)) {
      case ('defect', 'create'):
        await _dio.post<dynamic>(
          '/v1/defects',
          data: payload,
          options: Options(headers: headers),
        );
      case ('defect', 'patch'):
        await _dio.patch<dynamic>(
          '/v1/defects/${op.entityId}',
          data: payload,
          options: Options(headers: headers),
        );
      case ('defect', 'transition'):
        await _dio.post<dynamic>(
          '/v1/defects/${op.entityId}/transitions',
          data: payload,
          options: Options(headers: headers),
        );
      case ('defect', 'comment'):
        final defectId = payload['defect_id'] as String? ?? op.entityId;
        final body = Map<String, dynamic>.from(payload)..remove('defect_id');
        await _dio.post<dynamic>(
          '/v1/defects/$defectId/comments',
          data: body,
          options: Options(headers: headers),
        );
      case ('defect', 'marker'):
        await _dio.put<dynamic>(
          '/v1/defects/${op.entityId}/marker',
          data: payload,
          options: Options(headers: headers),
        );
      case ('inspection', 'transition'):
        await _dio.post<dynamic>(
          '/v1/inspections/${op.entityId}/transitions',
          data: payload,
          options: Options(headers: headers),
        );
      case ('checklist_response', 'upsert'):
        final inspectionId = payload['inspection_id'] as String;
        final itemId = payload['checklist_item_id'] as String;
        final body = Map<String, dynamic>.from(payload)
          ..remove('inspection_id')
          ..remove('checklist_item_id');
        await _dio.put<dynamic>(
          '/v1/inspections/$inspectionId/responses/$itemId',
          data: body,
          options: Options(headers: headers),
        );
      case ('evidence', 'upload'):
        final filePath = payload['file_path'] as String;
        final metadata = jsonEncode(payload['metadata']);
        final form = FormData.fromMap({
          'file': await MultipartFile.fromFile(filePath),
          'metadata': metadata,
        });
        await _dio.post<dynamic>(
          '/v1/evidence',
          data: form,
          options: Options(headers: headers),
          onSendProgress: (sent, total) {
            if (total > 0) {
              onUploadProgress?.call(op.entityId, sent / total);
            }
          },
        );
        onUploadProgress?.call(op.entityId, 1.0);
      case ('evidence', 'upload_original'):
        final filePath = payload['file_path'] as String;
        final metadata = jsonEncode(payload['metadata']);
        final form = FormData.fromMap({
          'file': await MultipartFile.fromFile(filePath),
          'metadata': metadata,
        });
        await _dio.post<dynamic>(
          '/v1/evidence/${op.entityId}/original',
          data: form,
          options: Options(headers: headers),
          onSendProgress: (sent, total) {
            if (total > 0) {
              onUploadProgress?.call(op.entityId, sent / total);
            }
          },
        );
        onUploadProgress?.call(op.entityId, 1.0);
      case ('evidence', 'annotations'):
        await _dio.put<dynamic>(
          '/v1/evidence/${op.entityId}/annotations',
          data: payload,
          options: Options(headers: headers),
        );
      case ('evidence', 'void'):
        await _dio.post<dynamic>(
          '/v1/evidence/${op.entityId}/void',
          data: payload,
          options: Options(headers: headers),
        );
      default:
        await _dio.post<dynamic>(
          '/v1/${op.entityType}s',
          data: op.payload,
          options: Options(headers: headers),
        );
    }
  }

  @override
  Future<({String? nextCursor, bool hasMore})> pullChanges(
    String scope,
    String? cursor,
  ) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/v1/sync/changes',
      queryParameters: {
        'scope': scope,
        'cursor': ?cursor,
      },
    );
    final data = res.data?['data'] as Map<String, dynamic>?;
    final meta = res.data?['meta'] as Map<String, dynamic>?;
    if (data != null && applier != null) {
      await applier!.applyChanges(data);
    }
    return (
      nextCursor:
          (meta?['next_cursor'] as String?) ?? (data?['cursor'] as String?),
      hasMore: (meta?['has_more'] as bool?) ??
          (data?['has_more'] as bool?) ??
          false,
    );
  }
}

/// Outbox + delta-pull sync engine v1 (`OFFLINE_SYNC_DESIGN.md` §5).
class SyncEngine {
  SyncEngine({
    required OutboxDao outbox,
    required SyncTransport transport,
    required Future<bool> Function() hasInternet,
    Clock? clock,
    this.ownerId = 'foreground',
  })  : _outbox = outbox,
        _transport = transport,
        _hasInternet = hasInternet,
        _clock = clock ?? const SystemClock();

  final OutboxDao _outbox;
  final SyncTransport _transport;
  final Future<bool> Function() _hasInternet;
  final Clock _clock;
  final String ownerId;

  final _summaryController = StreamController<SyncSummary>.broadcast();
  Timer? _nudgeTimer;
  DateTime? _lastSuccessAt;

  Stream<SyncSummary> get summaryStream => _summaryController.stream;

  /// Debounced foreground trigger after local writes (2 s).
  void nudge({List<String> scopes = const []}) {
    _nudgeTimer?.cancel();
    _nudgeTimer = Timer(const Duration(seconds: 2), () {
      unawaited(runCycle(scopes: scopes));
    });
  }

  /// Runs a single-flight push + pull cycle.
  Future<bool> runCycle({List<String> scopes = const []}) async {
    if (!await _hasInternet()) return false;

    final acquired = await _outbox.acquireLease(
      lockName: 'sync_cycle',
      ownerId: ownerId,
    );
    if (!acquired) return false;

    try {
      await _emitSummary(isSyncing: true);
      final shouldPull = await _pushAll();
      if (shouldPull) {
        for (final scope in scopes) {
          await _pullScope(scope);
        }
        _lastSuccessAt = _clock.now();
      }
      return true;
    } finally {
      await _outbox.releaseLease(lockName: 'sync_cycle', ownerId: ownerId);
      await _emitSummary(isSyncing: false);
    }
  }

  Future<bool> _pushAll() async {
    while (true) {
      final op = await _outbox.claimNextPending();
      if (op == null) return true;

      try {
        await _transport.pushOperation(op);
        await _outbox.markSucceeded(op.id);
      } on DioException catch (e) {
        final failure = ErrorMapper.fromDio(e);
        switch (failure) {
          case UnauthenticatedFailure() || UpdateRequiredFailure():
            await _outbox.scheduleRetry(
              op.id,
              currentAttempts: op.attempts,
              code: 'AUTH_OR_UPDATE',
              message: 'Paused until session or app update is resolved',
              retryAfterSeconds: 60,
            );
            return false;
          case ConflictFailure(:final code, :final serverSnapshot):
            await _outbox.markConflict(
              op.id,
              code,
              'Conflict detected',
              serverSnapshotJson:
                  serverSnapshot != null ? jsonEncode(serverSnapshot) : null,
            );
          case NetworkFailure():
            await _outbox.scheduleRetry(
              op.id,
              currentAttempts: op.attempts,
              code: 'NETWORK',
              message: 'Network error',
            );
            return false;
          case RateLimitedFailure(:final retryAfterSeconds):
            await _outbox.scheduleRetry(
              op.id,
              currentAttempts: op.attempts,
              code: 'TRANSIENT',
              message: 'Rate limited or in progress',
              retryAfterSeconds: retryAfterSeconds,
            );
          case ServerFailure(:final code):
            await _outbox.scheduleRetry(
              op.id,
              currentAttempts: op.attempts,
              code: code,
              message: 'Server error',
            );
          case ForbiddenFailure(:final code):
            await _outbox.markPermanentFailure(op.id, code, 'Forbidden');
          case NotFoundFailure():
            await _outbox.markPermanentFailure(op.id, 'NOT_FOUND', 'Not found');
          case ValidationFailure(:final code, :final message):
            await _outbox.markPermanentFailure(
              op.id,
              code,
              message ?? 'Validation failed',
            );
          case StorageFailure(:final reason):
            await _outbox.markPermanentFailure(op.id, 'STORAGE', reason);
        }
      }
    }
  }

  Future<void> _pullScope(String scope) async {
    var cursor = await _outbox.getCursor(scope);
    while (true) {
      final res = await _transport.pullChanges(scope, cursor);
      if (res.nextCursor != null) {
        cursor = res.nextCursor;
        await _outbox.saveCursor(scope, cursor!);
      }
      if (!res.hasMore) break;
    }
  }

  Future<void> _emitSummary({required bool isSyncing}) async {
    if (_summaryController.isClosed) return;
    final c = await _outbox.counts();
    _summaryController.add(
      SyncSummary(
        pendingCount: c.pending,
        failedCount: c.failed,
        conflictCount: c.conflicts,
        isSyncing: isSyncing,
        lastSuccessAt: _lastSuccessAt,
      ),
    );
  }

  Future<void> dispose() async {
    _nudgeTimer?.cancel();
    await _summaryController.close();
  }
}
