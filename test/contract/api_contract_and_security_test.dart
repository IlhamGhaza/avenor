import 'dart:io';

import 'package:avenor/core/config/app_config.dart';
import 'package:avenor/core/database/app_database.dart';
import 'package:avenor/core/database/database_manager.dart';
import 'package:avenor/core/network/api_client.dart';
import 'package:avenor/core/network/error_mapper.dart';
import 'package:avenor/core/services/server_clock.dart';
import 'package:avenor/core/security/secure_store.dart';
import 'package:avenor/core/security/session_service.dart';
import 'package:avenor/core/services/app_logger.dart';
import 'package:avenor/core/sync/background_sync_scheduler.dart';
import 'package:avenor/core/sync/outbox_dao.dart';
import 'package:avenor/core/sync/storage_watchdog.dart';
import 'package:avenor/core/sync/sync_coordinator.dart';
import 'package:avenor/features/authentication/domain/entities/auth_models.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';

const _liveBaseUrl = String.fromEnvironment('API_BASE_URL');

void main() {
  group('Security & tenant isolation tests (TESTING_STRATEGY §5)', () {
    test('org switch closes previous DB and isolates Org A from Org B', () async {
      final store = InMemorySecureStore();
      final dbManager = DatabaseManager(
        secureStore: store,
        useInMemoryForTests: true,
      );

      final dbOrgA = await dbManager.openFor(
        userId: 'user-1',
        organizationId: 'org-A',
      );
      await dbOrgA.into(dbOrgA.localDefects).insert(
            LocalDefectsCompanion.insert(
              id: 'def-org-a',
              organizationId: 'org-A',
              projectId: 'prj-a',
              unitId: 'u-a',
              title: 'Org A confidential defect',
              category: 'structural',
              severity: 'critical',
              status: 'reported',
              updatedAtLocal: 1000,
            ),
          );
      expect((await dbOrgA.select(dbOrgA.localDefects).get()).length, 1);

      // Switching to Org B must open a separate isolated DB with zero Org A rows.
      final dbOrgB = await dbManager.openFor(
        userId: 'user-1',
        organizationId: 'org-B',
      );
      expect(await dbOrgB.select(dbOrgB.localDefects).get(), isEmpty);

      await dbManager.close();
      expect(dbManager.isOpen, isFalse);
    });

    test('env/staging.json and env/prod.json never enable USE_FAKE_API (ADR-009)', () {
      for (final envFile in const ['env/staging.json', 'env/prod.json']) {
        final content = File(envFile).readAsStringSync();
        expect(
          content.contains('"USE_FAKE_API": true'),
          isFalse,
          reason: '$envFile must never enable USE_FAKE_API',
        );
      }
    });

    test('prod entry points never reference lib/dev/ or FakeRemoteDataSource', () {
      for (final entry in const ['lib/main_field.dart', 'lib/main_admin.dart']) {
        final content = File(entry).readAsStringSync();
        expect(content.contains('lib/dev/'), isFalse, reason: '$entry imports dev');
        expect(
          content.contains('FakeRemoteDataSource'),
          isFalse,
          reason: '$entry references FakeRemoteDataSource',
        );
      }
    });

    test('SyncCoordinator activeScopes, cleanupExpiredOriginals, and storage refresh', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final store = InMemorySecureStore();
      final dbManager = DatabaseManager(
        secureStore: store,
        useInMemoryForTests: true,
      );
      final config = AppConfig(
        flavor: AppFlavor.field,
        environment: AppEnvironment.dev,
        apiBaseUrl: Uri.parse('https://api.avenor.test'),
        useFakeApi: false,
        enableHttpLogs: false,
      );
      final logger = AppLogger(variant: 'fieldDev');
      final session = SessionService(
        secureStore: store,
        config: config,
        logger: logger,
        dbManager: dbManager,
      );
      await session.saveMe(
        const MeData(
          user: AuthUser(
            id: 'u-1',
            email: 'budi@avenor.id',
            name: 'Budi',
            locale: 'id',
            status: 'active',
          ),
          organizations: [
            MeOrganization(
              id: 'org-1',
              name: 'PT Graha',
              slug: 'pt-graha',
              orgRole: 'member',
              permissions: [],
              projects: [
                MeProject(
                  projectId: 'p-1',
                  projectCode: 'MM-01',
                  projectName: 'Menara Menteng',
                  roles: ['inspector'],
                  permissions: ['inspection.perform'],
                ),
              ],
            ),
          ],
        ),
      );
      await session.setActiveOrganization('org-1');

      final apiClient = ApiClient(
        config: config,
        authProvider: session,
        serverClock: ServerClock(),
      );
      final coord = SyncCoordinator(
        dbManager: dbManager,
        apiClient: apiClient,
        session: session,
        backgroundScheduler: PlatformBackgroundSyncScheduler(),
        storageWatchdog: StorageWatchdog(
          freeBytesProbe: () async => 4 * 1024 * 1024 * 1024,
        ),
      );

      expect(coord.activeScopes(), ['project:p-1']);
      final snap = await coord.refreshStorage();
      expect(snap.canCapture, isTrue);
      expect(snap.showWarning, isFalse);
      expect(await coord.cleanupExpiredOriginals(), 0);
      expect(coord.engine, isNotNull);
      coord.nudge();

      // Pending ops count check before logout (BR-SYN-04)
      await OutboxDao(dbManager.db).enqueue(
        id: 'op-logout-check',
        entityType: 'defect',
        entityId: 'd-1',
        opType: 'create',
        payload: const {'title': 'Pending before logout'},
      );
      final counts = await OutboxDao(dbManager.db).counts();
      expect(counts.pending, 1);

      coord.onClose();
      await dbManager.close();
    });
  });

  group('Real API Contract Verification (--dart-define=API_BASE_URL)', () {
    test(
      'GET /healthz and GET /v1/documents/verify/invalid return expected contract shapes',
      () async {
        final dio = Dio(
          BaseOptions(
            baseUrl: _liveBaseUrl,
            connectTimeout: const Duration(seconds: 5),
            receiveTimeout: const Duration(seconds: 5),
            validateStatus: (_) => true,
          ),
        );

        final health = await dio.get<dynamic>('/healthz');
        expect(health.statusCode, anyOf(200, 204));

        // Public QR verification endpoint with unknown token must return 404 JSON envelope (no PII).
        final verify = await dio.get<dynamic>(
          '/v1/documents/verify/nonexistent-contract-check-token',
          options: Options(headers: {'Accept': 'application/json'}),
        );
        expect(verify.statusCode, anyOf(404, 400));
        final mapped = ErrorMapper.fromResponse(
          statusCode: verify.statusCode ?? 500,
          data: verify.data,
        );
        expect(mapped, isNotNull);
      },
      skip: _liveBaseUrl.isEmpty
          ? 'Pass --dart-define=API_BASE_URL=<staging_url> to run live contract tests'
          : false,
    );
  });
}
