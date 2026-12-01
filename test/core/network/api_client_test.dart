import 'dart:convert';
import 'dart:typed_data';

import 'package:avenor/core/config/app_config.dart';
import 'package:avenor/core/domain/app_failure.dart';
import 'package:avenor/core/network/api_client.dart';
import 'package:avenor/core/network/error_mapper.dart';
import 'package:avenor/core/services/server_clock.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAuthProvider implements AuthTokenProvider {
  String? accessToken = 'initial-token';
  String? orgId = 'org-1';
  int refreshCalls = 0;
  bool invalidated = false;

  @override
  Future<String?> getAccessToken() async => accessToken;

  @override
  Future<String?> getOrganizationId() async => orgId;

  @override
  Future<String?> refreshAccessToken() async {
    refreshCalls++;
    await Future<void>.delayed(const Duration(milliseconds: 20));
    accessToken = 'refreshed-token';
    return accessToken;
  }

  @override
  Future<void> onSessionInvalidated() async {
    invalidated = true;
  }
}

class _MockAdapter implements HttpClientAdapter {
  _MockAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) =>
      handler(options);

  @override
  void close({bool force = false}) {}
}

void main() {
  final config = AppConfig(
    flavor: AppFlavor.field,
    environment: AppEnvironment.dev,
    apiBaseUrl: Uri.parse('https://api.dev.avenor.id'),
    useFakeApi: false,
    enableHttpLogs: false,
    appVersion: '1.0.0+1',
  );

  group('ApiClient + interceptors + ServerClock', () {
    test('injects required headers and updates ServerClock from Date', () async {
      final auth = _FakeAuthProvider();
      final clock = ServerClock();
      late RequestOptions captured;

      final client = ApiClient(
        config: config,
        authProvider: auth,
        serverClock: clock,
        languageCode: 'id',
        adapter: _MockAdapter((options) async {
          captured = options;
          return ResponseBody.fromString(
            jsonEncode({'data': {'ok': true}}),
            200,
            headers: const {
              'content-type': ['application/json'],
              'date': ['Tue, 01 Dec 2026 12:00:00 GMT'],
            },
          );
        }),
      );

      await client.raw.get<dynamic>('/v1/projects');

      expect(captured.headers['X-Request-Id'], isNotNull);
      expect(captured.headers['Authorization'], 'Bearer initial-token');
      expect(captured.headers['X-Organization-Id'], 'org-1');
      expect(captured.headers['X-Client-App'], 'field');
      expect(captured.headers['X-Client-Version'], '1.0.0+1');
      expect(captured.headers['Accept-Language'], 'id');
      expect(clock.offset, isNot(Duration.zero));
    });

    test('concurrent 401 TOKEN_EXPIRED triggers single-flight refresh once', () async {
      final auth = _FakeAuthProvider();
      final clock = ServerClock();

      final client = ApiClient(
        config: config,
        authProvider: auth,
        serverClock: clock,
        adapter: _MockAdapter((options) async {
          if (options.headers['Authorization'] == 'Bearer initial-token') {
            return ResponseBody.fromString(
              jsonEncode({
                'error': {'code': 'TOKEN_EXPIRED', 'message': 'Expired'}
              }),
              401,
              headers: const {'content-type': ['application/json']},
            );
          }
          return ResponseBody.fromString(
            jsonEncode({'data': {'ok': true}}),
            200,
            headers: const {'content-type': ['application/json']},
          );
        }),
      );

      final responses = await Future.wait([
        client.raw.get<dynamic>('/v1/projects'),
        client.raw.get<dynamic>('/v1/defects'),
        client.raw.get<dynamic>('/v1/inspections'),
      ]);

      expect(auth.refreshCalls, 1);
      expect(responses.every((r) => r.statusCode == 200), isTrue);
    });
  });

  group('ErrorMapper', () {
    test('maps API_CONTRACT §2 error codes to AppFailure', () {
      expect(
        ErrorMapper.fromResponse(statusCode: 401, data: {'error': {'code': 'INVALID_CREDENTIALS'}}),
        isA<UnauthenticatedFailure>().having((e) => e.isInvalidCredentials, 'creds', isTrue),
      );
      expect(
        ErrorMapper.fromResponse(statusCode: 403, data: {'error': {'code': 'TENANT_MISMATCH'}}),
        isA<ForbiddenFailure>().having((e) => e.code, 'code', 'TENANT_MISMATCH'),
      );
      expect(
        ErrorMapper.fromResponse(statusCode: 404, data: null),
        isA<NotFoundFailure>(),
      );
      expect(
        ErrorMapper.fromResponse(
          statusCode: 409,
          data: {
            'error': {
              'code': 'VERSION_CONFLICT',
              'details': {'server': {'version': 3}},
            }
          },
        ),
        isA<ConflictFailure>().having((e) => e.code, 'code', 'VERSION_CONFLICT'),
      );
      expect(
        ErrorMapper.fromResponse(
          statusCode: 422,
          data: {
            'error': {
              'code': 'VALIDATION_FAILED',
              'details': [
                {'field': 'title', 'message': 'Too short'}
              ],
            }
          },
        ),
        isA<ValidationFailure>().having((e) => e.fieldErrors['title'], 'title', 'Too short'),
      );
      expect(
        ErrorMapper.fromResponse(
          statusCode: 426,
          data: {'error': {'code': 'CLIENT_UPDATE_REQUIRED'}},
        ),
        isA<UpdateRequiredFailure>(),
      );
      expect(
        ErrorMapper.fromResponse(
          statusCode: 429,
          data: {'error': {'code': 'RATE_LIMITED'}},
          headers: const {'Retry-After': ['30']},
        ),
        isA<RateLimitedFailure>().having((e) => e.retryAfterSeconds, 'retry', 30),
      );
      expect(
        ErrorMapper.fromResponse(
          statusCode: 500,
          data: {'error': {'code': 'INTERNAL', 'request_id': 'req-99'}},
        ),
        isA<ServerFailure>().having((e) => e.requestId, 'reqId', 'req-99'),
      );
    });
  });
}
