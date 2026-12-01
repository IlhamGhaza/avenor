import 'package:avenor/core/config/app_config.dart';
import 'package:avenor/core/network/api_client.dart';
import 'package:avenor/core/services/server_clock.dart';
import 'package:avenor/dev/fake_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _NoopAuth implements AuthTokenProvider {
  @override
  Future<String?> getAccessToken() async => 'fake-token';

  @override
  Future<String?> getOrganizationId() async => 'org-1';

  @override
  Future<String?> refreshAccessToken() async => 'refreshed';

  @override
  Future<void> onSessionInvalidated() async {}
}

void main() {
  final config = AppConfig(
    flavor: AppFlavor.field,
    environment: AppEnvironment.dev,
    apiBaseUrl: Uri.parse('http://localhost:8080'),
    useFakeApi: true,
    enableHttpLogs: false,
  );

  group('FakeRemoteDataSource (M0-06)', () {
    test('replays identical Idempotency-Key mutations with 200', () async {
      final fake = FakeRemoteDataSource();
      final client = ApiClient(
        config: config,
        authProvider: _NoopAuth(),
        serverClock: ServerClock(),
        adapter: fake,
      );

      final first = await client.raw.post<dynamic>(
        '/v1/defects',
        data: {'title': 'Crack'},
        options: Options(headers: {'Idempotency-Key': 'op-1'}),
      );
      final replay = await client.raw.post<dynamic>(
        '/v1/defects',
        data: {'title': 'Crack'},
        options: Options(headers: {'Idempotency-Key': 'op-1'}),
      );

      expect(first.statusCode, 201);
      expect(replay.statusCode, 200);
      expect(replay.headers.value('idempotent-replay'), 'true');
    });

    test('supports fault injection modes', () async {
      final fake = FakeRemoteDataSource(faultMode: FakeFaultMode.transient503);
      final client = ApiClient(
        config: config,
        authProvider: _NoopAuth(),
        serverClock: ServerClock(),
        adapter: fake,
      );

      expect(
        () => client.raw.get<dynamic>('/v1/me'),
        throwsA(isA<DioException>()),
      );
    });
  });
}
