import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../../core/domain/app_failure.dart';
import '../../../../core/domain/result.dart';
import '../../../../core/network/error_mapper.dart';
import '../../../../core/utils/id_gen.dart';
import '../../domain/entities/document_models.dart';
import '../../domain/repositories/document_repository.dart';

/// Real REST implementation of [DocumentRepository] matching
/// `avenor-be/internal/document/handler.go`.
class DocumentRepositoryImpl implements DocumentRepository {
  DocumentRepositoryImpl(
    this._dio, {
    Dio? publicDio,
  }) : _publicDio = publicDio ??
            Dio(
              BaseOptions(
                baseUrl: _dio.options.baseUrl,
                connectTimeout: _dio.options.connectTimeout,
                receiveTimeout: _dio.options.receiveTimeout,
                headers: const {'Accept': 'application/json'},
              ),
            ) {
    if (publicDio == null) {
      _publicDio.httpClientAdapter = _dio.httpClientAdapter;
    }
  }

  final Dio _dio;
  final Dio _publicDio;

  Options _idempotent() => Options(headers: {'Idempotency-Key': IdGen.v7()});

  @override
  Future<Result<GenerateDocumentAccepted>> generateDocument({
    required String docType,
    required String resourceType,
    required String resourceId,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/v1/documents/generate',
        data: {
          'doc_type': docType,
          'resource_type': resourceType,
          'resource_id': resourceId,
        },
        options: _idempotent(),
      );
      final data = res.data?['data'] as Map<String, dynamic>? ?? const {};
      return Ok(GenerateDocumentAccepted.fromJson(data));
    } on DioException catch (e) {
      return Err(ErrorMapper.fromDio(e));
    } catch (e) {
      return Err(ServerFailure(null, code: e.runtimeType.toString()));
    }
  }

  @override
  Future<Result<List<DocumentItem>>> listDocuments({
    String? resourceType,
    String? resourceId,
    String? docType,
    String? projectId,
    int limit = 50,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/v1/documents',
        queryParameters: {
          if (resourceType != null && resourceType.isNotEmpty)
            'resource_type': resourceType,
          if (resourceId != null && resourceId.isNotEmpty)
            'resource_id': resourceId,
          if (docType != null && docType.isNotEmpty) 'doc_type': docType,
          if (projectId != null && projectId.isNotEmpty)
            'project_id': projectId,
          'limit': limit,
        },
      );
      final raw = res.data?['data'] as List<dynamic>? ?? const [];
      final items = raw
          .whereType<Map<String, dynamic>>()
          .map(DocumentItem.fromJson)
          .toList();
      return Ok(items);
    } on DioException catch (e) {
      return Err(ErrorMapper.fromDio(e));
    } catch (e) {
      return Err(ServerFailure(null, code: e.runtimeType.toString()));
    }
  }

  @override
  Future<Result<DocumentItem>> getDocument(String documentId) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/v1/documents/$documentId',
      );
      final data = res.data?['data'] as Map<String, dynamic>? ?? const {};
      return Ok(DocumentItem.fromJson(data));
    } on DioException catch (e) {
      return Err(ErrorMapper.fromDio(e));
    } catch (e) {
      return Err(ServerFailure(null, code: e.runtimeType.toString()));
    }
  }

  @override
  Future<Result<DocumentItem>> pollUntilReady(
    String documentId, {
    String? versionId,
    Duration interval = const Duration(seconds: 2),
    int maxAttempts = 20,
  }) async {
    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      final res = await getDocument(documentId);
      switch (res) {
        case Err():
          return res;
        case Ok(:final value):
          final target = _findVersion(value, versionId) ?? value.latestVersion;
          if (target == null || !target.status.isPending) {
            return Ok(value);
          }
      }
      if (attempt < maxAttempts - 1 && interval > Duration.zero) {
        await Future<void>.delayed(interval);
      }
    }
    return getDocument(documentId);
  }

  DocumentVersion? _findVersion(DocumentItem doc, String? versionId) {
    if (versionId == null || versionId.isEmpty) return doc.latestVersion;
    for (final v in doc.versions) {
      if (v.id == versionId) return v;
    }
    if (doc.latestVersion?.id == versionId) return doc.latestVersion;
    return null;
  }

  @override
  Future<Result<Uint8List>> downloadPdfBytes(String downloadUrl) async {
    try {
      // Signed URLs must not include Authorization header (`API_CONTRACT_MOBILE.md` §3).
      final res = await _publicDio.get<List<int>>(
        downloadUrl,
        options: Options(
          responseType: ResponseType.bytes,
          headers: const {'Accept': 'application/pdf'},
        ),
      );
      final bytes = res.data;
      if (bytes == null || bytes.isEmpty) {
        return const Err(ServerFailure(null, code: 'EMPTY_PDF'));
      }
      return Ok(Uint8List.fromList(bytes));
    } on DioException catch (e) {
      return Err(ErrorMapper.fromDio(e));
    } catch (e) {
      return Err(ServerFailure(null, code: e.runtimeType.toString()));
    }
  }

  @override
  Future<Result<DocumentVerifyResult>> verifyByQrToken(String qrToken) async {
    try {
      final clean = qrToken.trim();
      final res = await _publicDio.get<Map<String, dynamic>>(
        '/v1/documents/verify/${Uri.encodeComponent(clean)}',
        options: Options(headers: const {'Accept': 'application/json'}),
      );
      final data = res.data?['data'] as Map<String, dynamic>? ?? const {};
      return Ok(DocumentVerifyResult.fromJson(data));
    } on DioException catch (e) {
      return Err(ErrorMapper.fromDio(e));
    } catch (e) {
      return Err(ServerFailure(null, code: e.runtimeType.toString()));
    }
  }
}
