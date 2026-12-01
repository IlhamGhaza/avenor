import 'package:dio/dio.dart';
import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/domain/app_failure.dart';
import '../../../../core/domain/result.dart';
import '../../../../core/network/error_mapper.dart';
import '../../../../core/utils/id_gen.dart';
import '../../domain/entities/notification_models.dart';
import '../../domain/repositories/notification_repository.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  NotificationRepositoryImpl(
    this._dio, {
    AppDatabase? Function()? dbProvider,
  }) : _dbProvider = dbProvider;

  final Dio _dio;
  final AppDatabase? Function()? _dbProvider;

  Options _idempotent() => Options(headers: {'Idempotency-Key': IdGen.v7()});

  @override
  Future<Result<List<NotificationItem>>> listNotifications({
    bool unreadOnly = false,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/v1/notifications',
        queryParameters: {
          if (unreadOnly) 'filter[unread]': 'true',
          'limit': 50,
        },
      );
      final raw = res.data?['data'] as List<dynamic>? ?? const [];
      final items = raw
          .whereType<Map<String, dynamic>>()
          .map(NotificationItem.fromJson)
          .toList();

      final db = _dbProvider?.call();
      if (db != null && items.isNotEmpty) {
        final nowMs = DateTime.now().millisecondsSinceEpoch;
        await db.transaction(() async {
          for (final n in items) {
            await db.into(db.cachedNotifications).insertOnConflictUpdate(
                  CachedNotificationsCompanion.insert(
                    id: n.id,
                    organizationId: n.organizationId,
                    type: n.type,
                    title: n.title,
                    body: n.body,
                    resourceType: Value(n.resourceType),
                    resourceId: Value(n.resourceId),
                    readAt: Value(n.readAt),
                    createdAtIso: n.createdAt,
                    updatedAtLocal: nowMs,
                  ),
                );
          }
        });
      }
      return Ok(items);
    } on DioException catch (e) {
      final db = _dbProvider?.call();
      if (db != null) {
        final rows = await (db.select(db.cachedNotifications)
              ..orderBy([(t) => OrderingTerm.desc(t.createdAtIso)]))
            .get();
        var list = rows
            .map(
              (r) => NotificationItem(
                id: r.id,
                organizationId: r.organizationId,
                type: r.type,
                title: r.title,
                body: r.body,
                resourceType: r.resourceType,
                resourceId: r.resourceId,
                readAt: r.readAt,
                createdAt: r.createdAtIso,
              ),
            )
            .toList();
        if (unreadOnly) {
          list = list.where((n) => n.isUnread).toList();
        }
        return Ok(list);
      }
      return Err(ErrorMapper.fromDio(e));
    } catch (e) {
      return Err(ServerFailure(null, code: e.runtimeType.toString()));
    }
  }

  @override
  Future<Result<void>> markRead(String notificationId) async {
    try {
      await _dio.post<dynamic>(
        '/v1/notifications/$notificationId/read',
        options: _idempotent(),
      );
      final db = _dbProvider?.call();
      if (db != null) {
        await (db.update(db.cachedNotifications)
              ..where((t) => t.id.equals(notificationId)))
            .write(
          CachedNotificationsCompanion(
            readAt: Value(DateTime.now().toUtc().toIso8601String()),
          ),
        );
      }
      return const Ok(null);
    } on DioException catch (e) {
      return Err(ErrorMapper.fromDio(e));
    } catch (e) {
      return Err(ServerFailure(null, code: e.runtimeType.toString()));
    }
  }

  @override
  Future<Result<void>> markAllRead() async {
    try {
      await _dio.post<dynamic>(
        '/v1/notifications/read-all',
        options: _idempotent(),
      );
      final db = _dbProvider?.call();
      if (db != null) {
        await db.update(db.cachedNotifications).write(
              CachedNotificationsCompanion(
                readAt: Value(DateTime.now().toUtc().toIso8601String()),
              ),
            );
      }
      return const Ok(null);
    } on DioException catch (e) {
      return Err(ErrorMapper.fromDio(e));
    } catch (e) {
      return Err(ServerFailure(null, code: e.runtimeType.toString()));
    }
  }

  @override
  Future<Result<void>> registerDevice({
    required String deviceId,
    required String clientApp,
    required String platform,
    required String fcmToken,
  }) async {
    try {
      await _dio.post<dynamic>(
        '/v1/me/devices',
        data: {
          'device_id': deviceId,
          'client_app': clientApp,
          'platform': platform,
          'fcm_token': fcmToken,
        },
        options: _idempotent(),
      );
      return const Ok(null);
    } on DioException catch (e) {
      return Err(ErrorMapper.fromDio(e));
    } catch (e) {
      return Err(ServerFailure(null, code: e.runtimeType.toString()));
    }
  }

  @override
  Future<Result<void>> unregisterDevice({
    required String deviceId,
    required String clientApp,
  }) async {
    try {
      await _dio.delete<dynamic>(
        '/v1/me/devices/$deviceId',
        queryParameters: {'client_app': clientApp},
        options: _idempotent(),
      );
      return const Ok(null);
    } on DioException catch (e) {
      return Err(ErrorMapper.fromDio(e));
    } catch (e) {
      return Err(ServerFailure(null, code: e.runtimeType.toString()));
    }
  }
}
