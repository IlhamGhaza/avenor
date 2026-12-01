import 'package:dio/dio.dart';

import '../../../../core/domain/app_failure.dart';
import '../../../../core/domain/result.dart';
import '../../../../core/network/error_mapper.dart';
import '../../../../core/utils/id_gen.dart';
import '../../domain/entities/template_models.dart';
import '../../domain/repositories/template_repository.dart';

class TemplateRepositoryImpl implements TemplateRepository {
  TemplateRepositoryImpl(this._dio);

  final Dio _dio;

  Options _idempotent() => Options(headers: {'Idempotency-Key': IdGen.v7()});

  @override
  Future<Result<List<InspectionTemplate>>> listTemplates({
    String scope = 'org',
    String? projectId,
  }) =>
      _guard(() async {
        final res = await _dio.get<Map<String, dynamic>>(
          '/v1/templates',
          queryParameters: {
            'scope': scope,
            if (projectId != null && projectId.isNotEmpty)
              'project_id': projectId,
          },
        );
        final data = res.data?['data'];
        if (data is List) {
          return data
              .whereType<Map<String, dynamic>>()
              .map(InspectionTemplate.fromJson)
              .toList();
        }
        return const [];
      });

  @override
  Future<Result<InspectionTemplate>> getTemplate(String templateId) =>
      _guard(() async {
        final res = await _dio.get<Map<String, dynamic>>(
          '/v1/templates/$templateId',
        );
        return InspectionTemplate.fromJson(
          (res.data?['data'] as Map<String, dynamic>?) ?? const {},
        );
      });

  @override
  Future<Result<InspectionTemplate>> createTemplate({
    required String id,
    required String name,
    String? projectId,
    required List<TemplateCategory> categories,
  }) =>
      _guard(() async {
        final res = await _dio.post<Map<String, dynamic>>(
          '/v1/templates',
          data: {
            'id': id,
            'name': name.trim(),
            'project_id': projectId,
            'draft': {
              'categories': categories.map((c) => c.toJson()).toList(),
            },
          },
          options: _idempotent(),
        );
        return InspectionTemplate.fromJson(
          (res.data?['data'] as Map<String, dynamic>?) ?? const {},
        );
      });

  @override
  Future<Result<InspectionTemplate>> updateTemplate({
    required String templateId,
    required int expectedVersion,
    required String name,
    required List<TemplateCategory> categories,
  }) =>
      _guard(() async {
        final res = await _dio.patch<Map<String, dynamic>>(
          '/v1/templates/$templateId',
          data: {
            'expected_version': expectedVersion,
            'name': name.trim(),
            'draft': {
              'categories': categories.map((c) => c.toJson()).toList(),
            },
          },
          options: _idempotent(),
        );
        return InspectionTemplate.fromJson(
          (res.data?['data'] as Map<String, dynamic>?) ?? const {},
        );
      });

  @override
  Future<Result<TemplateVersion>> publishTemplate(String templateId) =>
      _guard(() async {
        final res = await _dio.post<Map<String, dynamic>>(
          '/v1/templates/$templateId/publish',
          data: const <String, dynamic>{},
          options: _idempotent(),
        );
        return TemplateVersion.fromJson(
          (res.data?['data'] as Map<String, dynamic>?) ?? const {},
        );
      });

  @override
  Future<Result<InspectionTemplate>> copyToProject({
    required String templateId,
    required String newId,
    required String projectId,
  }) =>
      _guard(() async {
        final res = await _dio.post<Map<String, dynamic>>(
          '/v1/templates/$templateId/copy',
          data: {'id': newId, 'project_id': projectId},
          options: _idempotent(),
        );
        return InspectionTemplate.fromJson(
          (res.data?['data'] as Map<String, dynamic>?) ?? const {},
        );
      });

  @override
  Future<Result<TemplateVersion>> getTemplateVersion(String templateVersionId) =>
      _guard(() async {
        final res = await _dio.get<Map<String, dynamic>>(
          '/v1/template-versions/$templateVersionId',
        );
        return TemplateVersion.fromJson(
          (res.data?['data'] as Map<String, dynamic>?) ?? const {},
        );
      });

  Future<Result<T>> _guard<T>(Future<T> Function() fn) async {
    try {
      return Ok(await fn());
    } on DioException catch (e) {
      return Err(ErrorMapper.fromDio(e));
    } catch (e) {
      return Err(ServerFailure(null, code: e.runtimeType.toString()));
    }
  }
}
