import 'package:dio/dio.dart';

import '../../../../core/domain/app_failure.dart';
import '../../../../core/domain/result.dart';
import '../../../../core/network/error_mapper.dart';
import '../../../../core/utils/id_gen.dart';
import '../../domain/entities/handover_models.dart';
import '../../domain/repositories/handover_repository.dart';

/// Real REST implementation of [HandoverRepository] matching
/// `avenor-be/internal/handover/handler.go`.
class HandoverRepositoryImpl implements HandoverRepository {
  HandoverRepositoryImpl(this._dio);

  final Dio _dio;

  Options _idempotent() => Options(headers: {'Idempotency-Key': IdGen.v7()});

  @override
  Future<Result<Handover>> getUnitHandover(String unitId) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/v1/units/$unitId/handover',
      );
      final data = res.data?['data'] as Map<String, dynamic>? ?? const {};
      return Ok(Handover.fromJson(data));
    } on DioException catch (e) {
      return Err(ErrorMapper.fromDio(e));
    } catch (e) {
      return Err(ServerFailure(null, code: e.runtimeType.toString()));
    }
  }

  @override
  Future<Result<Handover>> openHandover({
    required String unitId,
    required String id,
    required List<HandoverChecklistItem> checklist,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/v1/units/$unitId/handover',
        data: {
          'id': id,
          'checklist': checklist.map((c) => c.toOpenJson()).toList(),
        },
        options: _idempotent(),
      );
      final data = res.data?['data'] as Map<String, dynamic>? ?? const {};
      return Ok(Handover.fromJson(data));
    } on DioException catch (e) {
      return Err(ErrorMapper.fromDio(e));
    } catch (e) {
      return Err(ServerFailure(null, code: e.runtimeType.toString()));
    }
  }

  @override
  Future<Result<Handover>> updateChecklistItem({
    required String handoverId,
    required String itemKey,
    required bool done,
    String note = '',
  }) async {
    try {
      final res = await _dio.put<Map<String, dynamic>>(
        '/v1/handovers/$handoverId/checklist/${Uri.encodeComponent(itemKey)}',
        data: {
          'done': done,
          'note': note.trim(),
        },
        options: _idempotent(),
      );
      final data = res.data?['data'] as Map<String, dynamic>? ?? const {};
      return Ok(Handover.fromJson(data));
    } on DioException catch (e) {
      return Err(ErrorMapper.fromDio(e));
    } catch (e) {
      return Err(ServerFailure(null, code: e.runtimeType.toString()));
    }
  }

  @override
  Future<Result<Handover>> transitionHandover({
    required String handoverId,
    required String action,
    required HandoverStatus expectedStatus,
    String? documentVersionId,
    String? signaturePngBase64,
    String? reason,
  }) async {
    try {
      final payload = <String, dynamic>{
        'action': action,
        'expected_status': expectedStatus.wireValue,
        if (documentVersionId != null && documentVersionId.isNotEmpty)
          'document_version_id': documentVersionId,
        if (signaturePngBase64 != null && signaturePngBase64.isNotEmpty)
          'signature': {'image_png_base64': signaturePngBase64},
        if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
      };
      final res = await _dio.post<Map<String, dynamic>>(
        '/v1/handovers/$handoverId/transitions',
        data: payload,
        options: _idempotent(),
      );
      final data = res.data?['data'] as Map<String, dynamic>? ?? const {};
      return Ok(Handover.fromJson(data));
    } on DioException catch (e) {
      return Err(ErrorMapper.fromDio(e));
    } catch (e) {
      return Err(ServerFailure(null, code: e.runtimeType.toString()));
    }
  }
}
