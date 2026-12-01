import 'dart:convert';

import 'package:dio/dio.dart';

import '../database/app_database.dart';
import '../domain/app_failure.dart';
import '../domain/result.dart';
import '../network/error_mapper.dart';
import 'outbox_dao.dart';
import 'sync_applier.dart';

/// Preview returned by `GET /v1/sync/bootstrap` before committing to local DB.
final class BootstrapPreview {
  const BootstrapPreview({
    required this.scope,
    required this.estimatedBytes,
    required this.cursor,
    required this.payload,
  });

  final String scope;
  final int estimatedBytes;
  final String? cursor;
  final Map<String, dynamic> payload;
}

/// "Prepare for offline" bootstrap service (`M2-10`, `FR-SYNC-07`).
class BootstrapService {
  BootstrapService(this._dio);

  final Dio _dio;

  Future<Result<BootstrapPreview>> fetchPreview(String projectId) async {
    final scope = 'project:$projectId';
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/v1/sync/bootstrap',
        queryParameters: {'scope': scope},
      );
      final data = res.data?['data'] as Map<String, dynamic>? ?? const {};
      return Ok(
        BootstrapPreview(
          scope: scope,
          estimatedBytes: (data['estimated_bytes'] as num?)?.toInt() ?? 0,
          cursor: data['cursor'] as String? ?? data['next_cursor'] as String?,
          payload: data,
        ),
      );
    } on DioException catch (e) {
      return Err(ErrorMapper.fromDio(e));
    } catch (e) {
      return Err(ServerFailure(null, code: e.runtimeType.toString()));
    }
  }

  Future<Result<void>> applyBootstrap(
    AppDatabase db,
    BootstrapPreview preview,
  ) async {
    try {
      final applier = SyncApplier(db);
      final upserts = preview.payload['upserts'] is Map<String, dynamic>
          ? preview.payload
          : <String, dynamic>{'upserts': preview.payload, 'tombstones': const []};
      await applier.applyChanges(upserts);

      // Cache immutable template versions included in bootstrap payload.
      final templates = preview.payload['template_versions'] as List<dynamic>? ??
          const <dynamic>[];
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      for (final raw in templates.whereType<Map<String, dynamic>>()) {
        final id = raw['id'] as String?;
        if (id == null || id.isEmpty) continue;
        await db.into(db.cachedTemplateVersions).insertOnConflictUpdate(
              CachedTemplateVersionsCompanion.insert(
                id: id,
                organizationId: raw['organization_id'] as String? ?? '',
                templateId: raw['template_id'] as String? ?? '',
                name: raw['name'] as String? ?? 'Template',
                treeJson: jsonEncode(raw),
                cachedAt: nowMs,
              ),
            );
      }

      if (preview.cursor != null && preview.cursor!.isNotEmpty) {
        await OutboxDao(db).saveCursor(preview.scope, preview.cursor!);
      }
      return const Ok(null);
    } catch (e) {
      return Err(StorageFailure(e.toString()));
    }
  }
}
