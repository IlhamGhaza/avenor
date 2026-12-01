import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import 'fixtures/avenor_fixtures.dart';

enum FakeFaultMode {
  none,
  transient503,
  tokenExpiredOnce,
  versionConflict,
  networkTimeout,
}

/// Contract fake implementing `API_CONTRACT_MOBILE.md` as a Dio
/// [HttpClientAdapter] for `dev_fake` and tests (ADR-009).
///
/// Supports configurable latency, fault injection, and 72h idempotency replay.
class FakeRemoteDataSource implements HttpClientAdapter {
  FakeRemoteDataSource({
    this.latency = Duration.zero,
    this.faultMode = FakeFaultMode.none,
  });

  Duration latency;
  FakeFaultMode faultMode;

  final Map<String, _CachedResponse> _idempotencyStore = {};
  bool _didExpireOnce = false;
  int requestCount = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requestCount++;
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }

    switch (faultMode) {
      case FakeFaultMode.networkTimeout:
        throw DioException.connectionTimeout(
          timeout: const Duration(seconds: 1),
          requestOptions: options,
        );
      case FakeFaultMode.transient503:
        return _jsonResponse(
          503,
          {
            'error': {
              'code': 'UNAVAILABLE',
              'message': 'Service temporarily unavailable',
              'request_id': options.headers['X-Request-Id'] ?? 'fake-req',
            },
          },
        );
      case FakeFaultMode.tokenExpiredOnce:
        if (!_didExpireOnce) {
          _didExpireOnce = true;
          return _jsonResponse(
            401,
            {
              'error': {
                'code': 'TOKEN_EXPIRED',
                'message': 'Access token expired',
                'request_id': options.headers['X-Request-Id'] ?? 'fake-req',
              },
            },
          );
        }
      case FakeFaultMode.versionConflict:
        if (options.method == 'PATCH' || options.method == 'PUT') {
          return _jsonResponse(
            409,
            {
              'error': {
                'code': 'VERSION_CONFLICT',
                'message': 'Record changed on server',
                'details': {'server': {'server_version': 2}},
                'request_id': options.headers['X-Request-Id'] ?? 'fake-req',
              },
            },
          );
        }
      case FakeFaultMode.none:
        break;
    }

    final idempotencyKey = options.headers['Idempotency-Key'] as String?;
    final isMutation = options.method != 'GET' && options.method != 'HEAD';
    if (isMutation && idempotencyKey != null) {
      final cached = _idempotencyStore[idempotencyKey];
      if (cached != null) {
        return _jsonResponse(
          200,
          cached.body,
          headers: {
            'content-type': ['application/json'],
            'idempotent-replay': ['true'],
            'date': ['Tue, 01 Dec 2026 00:00:00 GMT'],
          },
        );
      }
    }

    final path = options.path;
    final (status, body) = _route(options.method, path);
    if (isMutation && idempotencyKey != null && status >= 200 && status < 300) {
      _idempotencyStore[idempotencyKey] = _CachedResponse(status, body);
    }

    return _jsonResponse(status, body);
  }

  (int, Map<String, Object?>) _route(String method, String path) {
    if (path == '/healthz') {
      return (200, {'status': 'ok'});
    }
    if (path == '/v1/auth/login' && method == 'POST') {
      return (
        200,
        {
          'data': {
            'access_token': 'fake-access-token',
            'refresh_token': 'fake-refresh-token',
            'expires_in': 900,
          },
          'meta': {'request_id': 'fake-login'},
        },
      );
    }
    if (path == '/v1/auth/refresh' && method == 'POST') {
      return (
        200,
        {
          'data': {
            'access_token': 'fake-access-token-refreshed',
            'refresh_token': 'fake-refresh-token-2',
            'expires_in': 900,
          },
          'meta': {'request_id': 'fake-refresh'},
        },
      );
    }
    if (path == '/v1/me' && method == 'GET') {
      return (200, AvenorFixtures.meResponse());
    }
    if (path.startsWith('/v1/sync/changes') && method == 'GET') {
      return (200, AvenorFixtures.syncChanges());
    }
    if (path.startsWith('/v1/sync/bootstrap') && method == 'GET') {
      return (
        200,
        {
          'data': {
            'estimated_bytes': 1420000,
            'cursor': 'bootstrap-cursor-1',
            'upserts': (AvenorFixtures.syncChanges()['data']
                as Map<String, Object?>)['upserts'],
            'tombstones': const <Object>[],
            'template_versions': const <Object>[],
          },
          'meta': {'request_id': 'fake-bootstrap'},
        },
      );
    }
    if (path == '/v1/me/devices' && method == 'POST') {
      return (
        201,
        {
          'data': {'registered': true},
          'meta': {'request_id': 'fake-device-reg'},
        },
      );
    }
    if (path.startsWith('/v1/me/devices/') && method == 'DELETE') {
      return (200, {'data': {'unregistered': true}});
    }
    if (path == '/v1/notifications' && method == 'GET') {
      return (
        200,
        {
          'data': [
            {
              'id': 'ntf-1',
              'organization_id': AvenorFixtures.organizationId,
              'type': 'defect_assigned',
              'title': 'New defect assigned in Unit A-1203',
              'body': 'Hairline crack on bathroom wall tile, 30 cm.',
              'resource_type': 'defect',
              'resource_id': AvenorFixtures.defectId,
              'created_at': DateTime.now().toUtc().toIso8601String(),
            },
          ],
          'meta': {'request_id': 'fake-notifications'},
        },
      );
    }
    if (path.startsWith('/v1/notifications/') && method == 'POST') {
      return (200, {'data': {'ok': true}});
    }
    if (path.endsWith('/qr') && method == 'GET') {
      return (
        200,
        {
          'data': {
            'qr_token': 'qr-unit-a1203',
            'image_url': null,
          },
        },
      );
    }
    if (path.startsWith('/v1/units/by-qr/') && method == 'GET') {
      return (
        200,
        {
          'data': {
            'id': AvenorFixtures.unitId,
            'project_id': AvenorFixtures.projectId,
            'code': 'A-1203',
            'building_name': 'Tower A',
            'floor_label': '12',
            'status': 'active',
          },
        },
      );
    }
    if (path.contains('/floor-plans') && method == 'GET') {
      return (
        200,
        {
          'data': [
            {
              'id': 'fp-type-2br',
              'project_id': AvenorFixtures.projectId,
              'name': 'Tower A — Type 2BR',
            },
          ],
        },
      );
    }
    if (path.contains('/floor-plans') && method == 'POST') {
      return (
        201,
        {
          'data': {
            'id': 'fp-uploaded-1',
            'project_id': AvenorFixtures.projectId,
            'name': 'Uploaded Plan',
          },
        },
      );
    }
    if (path.endsWith('/marker') && method == 'PUT') {
      return (200, {'data': {'ok': true}});
    }
    if (path.endsWith('/comments') && method == 'GET') {
      return (200, {'data': const <Object>[]});
    }
    if (path.endsWith('/comments') && method == 'POST') {
      return (
        201,
        {
          'data': {
            'id': 'cmt-1',
            'defect_id': AvenorFixtures.defectId,
            'author_name': 'Rina Inspector',
            'body': 'Tile batch arrives Thursday.',
            'created_at': DateTime.now().toUtc().toIso8601String(),
          },
        },
      );
    }
    if (path.startsWith('/v1/evidence') &&
        (method == 'POST' || method == 'PUT')) {
      return (
        201,
        {
          'data': {
            'id': 'ev-1',
            'server_received_at': DateTime.now().toUtc().toIso8601String(),
          },
        },
      );
    }
    if (path.startsWith('/v1/defects') && method == 'POST') {
      return (
        201,
        {
          'data': {
            'id': AvenorFixtures.defectId,
            'server_version': 1,
            'status': 'reported',
          },
          'meta': {'request_id': 'fake-defect-create'},
        },
      );
    }
    return (
      404,
      {
        'error': {
          'code': 'NOT_FOUND',
          'message': 'No fake route for $method $path',
          'request_id': 'fake-404',
        },
      },
    );
  }

  ResponseBody _jsonResponse(
    int statusCode,
    Map<String, Object?> body, {
    Map<String, List<String>>? headers,
  }) {
    return ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
      headers: headers ??
          const {
            'content-type': ['application/json'],
            'date': ['Tue, 01 Dec 2026 00:00:00 GMT'],
          },
    );
  }

  @override
  void close({bool force = false}) {}
}

final class _CachedResponse {
  const _CachedResponse(this.statusCode, this.body);
  final int statusCode;
  final Map<String, Object?> body;
}
