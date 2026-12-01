import 'package:dio/dio.dart';

import '../../../../core/domain/app_failure.dart';
import '../../../../core/domain/result.dart';
import '../../../../core/network/error_mapper.dart';
import '../../domain/entities/audit_models.dart';
import '../../domain/repositories/audit_repository.dart';

/// Real REST repository for `GET /v1/projects/{projectId}/audit` (`FR-AUD-01`).
class AuditRepositoryImpl implements AuditRepository {
  AuditRepositoryImpl(this._dio);

  final Dio _dio;

  @override
  Future<Result<AuditPageResult>> listProjectAudit(
    String projectId, {
    String? actorUserId,
    String? resourceType,
    String? action,
    String? cursor,
    int limit = 50,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/v1/projects/$projectId/audit',
        queryParameters: {
          if (actorUserId != null && actorUserId.isNotEmpty)
            'filter[actor_user_id]': actorUserId,
          if (resourceType != null && resourceType.isNotEmpty)
            'filter[resource_type]': resourceType,
          if (action != null && action.isNotEmpty) 'filter[action]': action,
          if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
          'limit': '$limit',
        },
      );
      final raw = res.data?['data'];
      final meta = res.data?['meta'] as Map<String, dynamic>? ?? const {};
      final items = raw is List
          ? raw
              .whereType<Map<String, dynamic>>()
              .map(AuditEntry.fromJson)
              .toList()
          : const <AuditEntry>[];
      final nextCursor = meta['next_cursor'] as String?;
      final hasMore = (meta['has_more'] as bool?) ?? false;
      return Ok(
        AuditPageResult(
          items: items,
          nextCursor: (nextCursor != null && nextCursor.isNotEmpty)
              ? nextCursor
              : null,
          hasMore: hasMore,
        ),
      );
    } on DioException catch (e) {
      return Err(ErrorMapper.fromDio(e));
    } catch (e) {
      return Err(ServerFailure(null, code: e.runtimeType.toString()));
    }
  }
}
