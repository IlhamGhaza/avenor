import 'package:dio/dio.dart';

import '../domain/app_failure.dart';

/// Maps [DioException] and backend error envelopes (`API_CONTRACT_MOBILE.md` §2)
/// into typed [AppFailure]s.
abstract final class ErrorMapper {
  static AppFailure fromDio(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
      case DioExceptionType.transformTimeout:
        return const NetworkFailure();
      case DioExceptionType.cancel:
        return const NetworkFailure();
      case DioExceptionType.badCertificate:
        return const NetworkFailure();
      case DioExceptionType.badResponse:
      case DioExceptionType.unknown:
        final response = error.response;
        if (response == null) return const NetworkFailure();
        return fromResponse(
          statusCode: response.statusCode ?? 500,
          data: response.data,
          headers: response.headers.map,
        );
    }
  }

  static AppFailure fromResponse({
    required int statusCode,
    required Object? data,
    Map<String, List<String>> headers = const {},
  }) {
    final errorObj = _extractErrorMap(data);
    final code = errorObj?['code'] as String?;
    final message = errorObj?['message'] as String?;
    final requestId = errorObj?['request_id'] as String?;
    final details = errorObj?['details'];

    if (statusCode == 401) {
      if (code == 'INVALID_CREDENTIALS') {
        return const UnauthenticatedFailure(isInvalidCredentials: true);
      }
      return const UnauthenticatedFailure();
    }

    if (statusCode == 403) {
      return ForbiddenFailure(code: code ?? 'FORBIDDEN');
    }

    if (statusCode == 404) {
      return const NotFoundFailure();
    }

    if (statusCode == 409) {
      if (code == 'VERSION_CONFLICT' || code == 'STATUS_CONFLICT') {
        final snapshot = details is Map ? details['server'] : null;
        return ConflictFailure(code!, serverSnapshot: snapshot);
      }
      if (code == 'HAS_DEPENDENTS') {
        return ValidationFailure(
          const {},
          message: message,
          code: 'HAS_DEPENDENTS',
        );
      }
      if (code == 'IDEMPOTENCY_IN_PROGRESS') {
        return RateLimitedFailure(retryAfterSeconds: _retryAfter(headers));
      }
      if (code == 'DUPLICATE') {
        return ValidationFailure(
          const {},
          message: message,
          code: 'DUPLICATE',
        );
      }
    }

    if (statusCode == 413 || statusCode == 415 || statusCode == 422) {
      if (code == 'IDEMPOTENCY_KEY_REUSED') {
        return ServerFailure(requestId, code: code!);
      }
      final fieldErrors = <String, String>{};
      if (details is List) {
        for (final item in details) {
          if (item is Map) {
            final field = item['field'] as String?;
            final msg = item['message'] as String?;
            if (field != null && msg != null) {
              fieldErrors[field] = msg;
            }
          }
        }
      }
      return ValidationFailure(
        fieldErrors,
        message: message,
        code: code ?? 'VALIDATION_FAILED',
      );
    }

    if (statusCode == 426) {
      final minVer = details is Map ? details['min_version'] as String? : null;
      final storeUrl = details is Map ? details['store_url'] as String? : null;
      return UpdateRequiredFailure(minVersion: minVer, storeUrl: storeUrl);
    }

    if (statusCode == 429) {
      return RateLimitedFailure(retryAfterSeconds: _retryAfter(headers));
    }

    return ServerFailure(requestId, code: code ?? 'INTERNAL');
  }

  static Map<String, Object?>? _extractErrorMap(Object? data) {
    if (data is Map) {
      final err = data['error'];
      if (err is Map) {
        return err.cast<String, Object?>();
      }
    }
    return null;
  }

  static int? _retryAfter(Map<String, List<String>> headers) {
    for (final entry in headers.entries) {
      if (entry.key.toLowerCase() == 'retry-after' && entry.value.isNotEmpty) {
        return int.tryParse(entry.value.first.trim());
      }
    }
    return null;
  }
}
