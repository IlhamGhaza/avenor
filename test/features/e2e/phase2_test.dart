import 'dart:convert';
import 'dart:io';

import 'package:avenor/core/config/app_config.dart';
import 'package:avenor/core/database/app_database.dart';
import 'package:avenor/core/database/database_manager.dart';
import 'package:avenor/core/domain/clock.dart';
import 'package:avenor/core/domain/result.dart';
import 'package:avenor/core/network/api_client.dart';
import 'package:avenor/core/security/biometric_lock_service.dart';
import 'package:avenor/core/security/secure_store.dart';
import 'package:avenor/core/security/session_service.dart';
import 'package:avenor/core/services/app_logger.dart';
import 'package:avenor/core/services/deep_link_router.dart';
import 'package:avenor/core/services/server_clock.dart';
import 'package:avenor/core/sync/background_sync_scheduler.dart';
import 'package:avenor/core/sync/bootstrap_service.dart';
import 'package:avenor/core/sync/outbox_dao.dart';
import 'package:avenor/core/sync/storage_watchdog.dart';
import 'package:avenor/core/sync/sync_coordinator.dart';
import 'package:avenor/core/sync/sync_engine.dart';
import 'package:avenor/design_system/theme/avenor_theme.dart';
import 'package:avenor/dev/fake_remote_data_source.dart';
import 'package:avenor/features/defects/data/repositories/defect_repository_impl.dart';
import 'package:avenor/features/evidence/data/repositories/evidence_repository_impl.dart';
import 'package:avenor/features/evidence/data/services/image_compressor.dart';
import 'package:avenor/features/evidence/domain/entities/evidence_models.dart';
import 'package:avenor/features/evidence/presentation/field/evidence_viewer_annotate_page.dart';
import 'package:avenor/features/evidence/presentation/field/field_camera_page.dart';
import 'package:avenor/features/floor_plans/data/repositories/floor_plan_repository_impl.dart';
import 'package:avenor/features/inspections/domain/entities/inspection_models.dart';
import 'package:avenor/features/projects/presentation/field/field_qr_scan_page.dart';
import 'package:avenor/features/sync_center/presentation/field/conflict_resolution_page.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart' hide Value;
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

class _FakeClock implements Clock {
  _FakeClock(this.current);
  DateTime current;

  @override
  DateTime now() => current;
}

class _FakeBiometricDriver implements BiometricAuthDriver {
  bool supported = true;
  bool shouldSucceed = true;
  int authCalls = 0;

  @override
  Future<bool> isSupported() async => supported;

  @override
  Future<bool> authenticate(String localizedReason) async {
    authCalls++;
    return shouldSucceed;
  }
}

class _NoOpAuthProvider implements AuthTokenProvider {
  @override
  Future<String?> getAccessToken() async => 'test-token';

  @override
  Future<String?> getOrganizationId() async => 'org-1';

  @override
  Future<String?> refreshAccessToken() async => null;

  @override
  Future<void> onSessionInvalidated() async {}
}

void main() {
  tearDown(() {
    Get.reset();
  });

  group('Phase 2 Sync, Backoff, Conflicts & Watchdog (M2-01..03, M2-10)', () {
    test('M2-01: foreground + background engines share single-flight lease', () async {
      final db = AppDatabase.memory();
      addTearDown(db.close);

      final outbox = OutboxDao(db);
      final acquiredFg = await outbox.acquireLease(
        lockName: 'sync_cycle',
        ownerId: 'foreground',
      );
      expect(acquiredFg, isTrue);

      final dio = Dio()..httpClientAdapter = FakeRemoteDataSource();
      final bgRan = await PlatformBackgroundSyncScheduler.runBackgroundCycle(
        db: db,
        transport: DioSyncTransport(dio),
        hasInternet: () async => true,
        scopes: const [],
      );
      expect(bgRan, isFalse, reason: 'Background cycle must skip while foreground holds lease');

      await outbox.releaseLease(lockName: 'sync_cycle', ownerId: 'foreground');

      final bgRanAfter = await PlatformBackgroundSyncScheduler.runBackgroundCycle(
        db: db,
        transport: DioSyncTransport(dio),
        hasInternet: () async => true,
        scopes: const [],
      );
      expect(bgRanAfter, isTrue);
    });

    test('M2-02: Retry-After overrides backoff and 8+ attempts marks Still trying', () async {
      final clock = _FakeClock(DateTime.utc(2026, 12, 1, 10));
      final db = AppDatabase.memory();
      addTearDown(db.close);
      final outbox = OutboxDao(db, clock: clock);

      expect(
        OutboxDao.computeBackoffMs(1, retryAfterSeconds: 45),
        45000,
      );

      await outbox.enqueue(
        id: 'op-retry-1',
        entityType: 'defect',
        entityId: 'def-1',
        opType: 'create',
        payload: {'title': 'Crack'},
      );

      for (var i = 0; i < 8; i++) {
        await outbox.scheduleRetry(
          'op-retry-1',
          currentAttempts: i,
          code: 'TRANSIENT',
          message: '503 Service Unavailable',
        );
      }

      final op = await outbox.getOperation('op-retry-1');
      expect(op, isNotNull);
      expect(op!.status, 'pending');
      expect(op.attempts, 8);
      expect(OutboxDao.isStillTrying(op), isTrue);
    });

    test('M2-03: 409 VERSION_CONFLICT stores server snapshot and rebases cleanly', () async {
      final db = AppDatabase.memory();
      addTearDown(db.close);
      final outbox = OutboxDao(db);

      await outbox.enqueue(
        id: 'op-conflict-1',
        entityType: 'defect',
        entityId: 'def-1',
        opType: 'patch',
        baseVersion: 1,
        payload: {'title': 'Local edited title', 'expected_version': 1},
      );

      final fake = FakeRemoteDataSource(faultMode: FakeFaultMode.versionConflict);
      final dio = Dio(BaseOptions(baseUrl: 'http://fake.local'))
        ..httpClientAdapter = fake;
      final engine = SyncEngine(
        outbox: outbox,
        transport: DioSyncTransport(dio),
        hasInternet: () async => true,
      );
      addTearDown(engine.dispose);

      await engine.runCycle();

      final conflicted = await outbox.getOperation('op-conflict-1');
      expect(conflicted?.status, 'conflict');
      expect(conflicted?.lastErrorCode, 'VERSION_CONFLICT');
      expect(conflicted?.serverSnapshotJson, isNotNull);

      await outbox.rebaseConflict(
        'op-conflict-1',
        mergedPayload: {'title': 'Local edited title'},
        newBaseVersion: 2,
      );

      final rebased = await outbox.getOperation('op-conflict-1');
      expect(rebased?.status, 'pending');
      expect(rebased?.baseVersion, 2);
      final decoded = jsonDecode(rebased!.payload) as Map<String, dynamic>;
      expect(decoded['expected_version'], 2);
    });

    test('M2-10: StorageWatchdog thresholds and BootstrapService apply', () async {
      expect(
        StorageWatchdog.classifyFreeBytes(2 * 1024 * 1024 * 1024),
        StorageHealth.ok,
      );
      expect(
        StorageWatchdog.classifyFreeBytes(500 * 1024 * 1024),
        StorageHealth.lowWarning,
      );
      expect(
        StorageWatchdog.classifyFreeBytes(200 * 1024 * 1024),
        StorageHealth.captureBlocked,
      );

      final db = AppDatabase.memory();
      addTearDown(db.close);
      final dio = Dio(BaseOptions(baseUrl: 'http://fake.local'))
        ..httpClientAdapter = FakeRemoteDataSource();
      final bootstrap = BootstrapService(dio);

      final previewRes = await bootstrap.fetchPreview('proj-1');
      expect(previewRes, isA<Ok<BootstrapPreview>>());
      final preview = (previewRes as Ok<BootstrapPreview>).value;
      expect(preview.estimatedBytes, greaterThan(0));

      final applyRes = await bootstrap.applyBootstrap(db, preview);
      expect(applyRes, isA<Ok<void>>());
      final cursor = await OutboxDao(db).getCursor('project:proj-1');
      expect(cursor, 'bootstrap-cursor-1');
    });
  });

  group('Phase 2 Evidence Compression, GPS, Annotations & Ghost Camera (M2-04..06, M2-14)', () {
    test('M2-04: ImageCompressor resizes >2560px in isolate & cleanup deletes expired originals', () async {
      final tmpDir = await Directory.systemTemp.createTemp('avenor_m204_');
      addTearDown(() => tmpDir.delete(recursive: true));

      final largeImg = img.Image(width: 3000, height: 1500);
      img.fill(largeImg, color: img.ColorRgb8(166, 95, 63));
      final srcPath = p.join(tmpDir.path, 'orig.png');
      final outPath = p.join(tmpDir.path, 'deriv.jpg');
      await File(srcPath).writeAsBytes(img.encodePng(largeImg));

      final res = await ImageCompressor.compressToFile(
        sourcePath: srcPath,
        outputPath: outPath,
      );
      expect(res.wasCompressed, isTrue);
      expect(res.sha256.length, 64);

      final decoded = img.decodeImage(await File(outPath).readAsBytes())!;
      expect(decoded.width, 2560);
      expect(decoded.height, 1280);

      // Verify repository queues both upload and upload_original when policy on.
      final db = AppDatabase.memory();
      addTearDown(db.close);
      final dio = Dio(BaseOptions(baseUrl: 'http://fake.local'))
        ..httpClientAdapter = FakeRemoteDataSource();
      final repo = EvidenceRepositoryImpl(
        dio,
        dbProvider: () => db,
        documentsDirProvider: () async => tmpDir,
      );

      final capRes = await repo.captureAndQueue(
        organizationId: 'org-1',
        projectId: 'proj-1',
        sourcePath: srcPath,
        kind: 'before',
        defectId: 'def-1',
        gps: const GpsReading(lat: -6.2088, lng: 106.8456, accuracyMeters: 4.5),
        preserveOriginalEvidence: true,
      );
      expect(capRes, isA<Ok<EvidenceItem>>());
      final ev = (capRes as Ok<EvidenceItem>).value;
      expect(ev.hasGps, isTrue);

      final ops = await db.select(db.syncOperations).get();
      expect(ops.map((o) => o.opType), containsAll(['upload', 'upload_original']));

      // Verify expired original cleanup.
      final pastMs = DateTime.now()
          .subtract(const Duration(days: 1))
          .millisecondsSinceEpoch;
      await (db.update(db.fileBlobs)..where((t) => t.id.equals(ev.id))).write(
        FileBlobsCompanion(
          state: const Value('committed'),
          cleanupAfter: Value(pastMs),
        ),
      );
      final watchdog = StorageWatchdog();
      final cleaned = await watchdog.cleanupExpiredOriginals(db);
      expect(cleaned, 1);
    });

    test('M2-06: Annotation undo/redo and offline save preserves original', () async {
      final db = AppDatabase.memory();
      addTearDown(db.close);
      final dio = Dio(BaseOptions(baseUrl: 'http://fake.local'))
        ..httpClientAdapter = FakeRemoteDataSource();
      final repo = EvidenceRepositoryImpl(dio, dbProvider: () => db);

      await db.into(db.localEvidence).insert(
            LocalEvidenceCompanion.insert(
              id: 'ev-ann-1',
              organizationId: 'org-1',
              projectId: 'proj-1',
              kind: 'before',
              updatedAtLocal: DateTime.now().millisecondsSinceEpoch,
            ),
          );

      final ctrl = EvidenceViewerController(repo, 'ev-ann-1');
      await ctrl.load();
      ctrl.addShape(
        const AnnotationShape(
          type: 'arrow',
          colorKey: 'danger',
          from: [0.2, 0.3],
          to: [0.5, 0.6],
        ),
      );
      expect(ctrl.shapes.length, 1);
      expect(ctrl.canUndo, isTrue);
      ctrl.undo();
      expect(ctrl.shapes, isEmpty);
      expect(ctrl.canRedo, isTrue);
      ctrl.redo();
      expect(ctrl.shapes.length, 1);

      await ctrl.saveAnnotations();
      final ops = await db.select(db.syncOperations).get();
      expect(ops.any((o) => o.opType == 'annotations'), isTrue);
    });

    testWidgets('M2-14: FieldCameraPage shows ghost overlay controls & blocks when storage <300MB',
        (tester) async {
      final blockedWatchdog = StorageWatchdog(
        freeBytesProbe: () async => 100 * 1024 * 1024,
      );
      Get.put(
        FieldCameraController(
          storageWatchdog: blockedWatchdog,
          ghostOverlayUrl: 'https://example.invalid/before.jpg',
        ),
      );
      await tester.pumpWidget(
        GetMaterialApp(
          theme: AvenorTheme.light(),
          home: const FieldCameraPage(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Storage is critically low'), findsOneWidget);

      Get.reset();
      final okWatchdog = StorageWatchdog(
        freeBytesProbe: () async => 2 * 1024 * 1024 * 1024,
      );
      Get.put(
        FieldCameraController(
          storageWatchdog: okWatchdog,
          ghostOverlayUrl: 'https://example.invalid/before.jpg',
        ),
      );
      await tester.pumpWidget(
        GetMaterialApp(
          theme: AvenorTheme.light(),
          home: const FieldCameraPage(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Before ghost'), findsOneWidget);
      expect(find.text('Capture photo'), findsOneWidget);
    });
  });

  group('Phase 2 QR, Floor Plans, Comments, Reinspection, Deep Links & Biometrics (M2-07..13)', () {
    test('M2-07: QR token extraction handles URLs and raw tokens', () {
      expect(
        FieldQrScanController.extractToken(
          'https://app.avenor.id/l/units/qr/qr-unit-a1203',
        ),
        'qr-unit-a1203',
      );
      expect(
        FieldQrScanController.extractToken('qr-unit-a1203'),
        'qr-unit-a1203',
      );
    });

    test('M2-08: DeepLinkRouter resolves links, cross-org push, and unknown fallback', () {
      final defectLink = DeepLinkRouter.resolveUri(
        Uri.parse('https://app.avenor.id/l/defects/def-42'),
        flavor: AppFlavor.field,
      );
      expect(defectLink, isA<OpenRouteDecision>());
      expect((defectLink as OpenRouteDecision).route, '/field/defects/def-42');

      final crossOrg = DeepLinkRouter.resolveResource(
        resourceType: 'defect',
        resourceId: 'def-42',
        organizationId: 'org-2',
        activeOrganizationId: 'org-1',
        flavor: AppFlavor.field,
      );
      expect(crossOrg, isA<SwitchOrgRequiredDecision>());

      final unknown = DeepLinkRouter.resolveUri(
        Uri.parse('https://app.avenor.id/l/unknown'),
        flavor: AppFlavor.admin,
      );
      expect(unknown, isA<OpenInboxFallbackDecision>());
    });

    test('M2-09: FloorPlanRepository queues defect marker offline with clamped coordinates', () async {
      final db = AppDatabase.memory();
      addTearDown(db.close);
      final dio = Dio(BaseOptions(baseUrl: 'http://fake.local'))
        ..httpClientAdapter = FakeRemoteDataSource();
      final repo = FloorPlanRepositoryImpl(dio, dbProvider: () => db);

      final res = await repo.setDefectMarker(
        defectId: 'def-1',
        floorPlanId: 'fp-1',
        x: 0.42,
        y: 0.67,
      );
      expect(res, isA<Ok<void>>());

      final markers = await repo.listMarkers('fp-1');
      expect((markers as Ok).value.length, 1);
      final ops = await db.select(db.syncOperations).get();
      expect(ops.any((o) => o.opType == 'marker'), isTrue);
    });

    test('M2-11: Comments queue offline and owner view hides internal comments', () async {
      final db = AppDatabase.memory();
      addTearDown(db.close);
      final dio = Dio(BaseOptions(baseUrl: 'http://offline.invalid'))
        ..httpClientAdapter = FakeRemoteDataSource(
          faultMode: FakeFaultMode.networkTimeout,
        );
      final repo = DefectRepositoryImpl(dio, dbProvider: () => db);

      await repo.addComment(
        id: 'cmt-public',
        organizationId: 'org-1',
        projectId: 'proj-1',
        defectId: 'def-1',
        authorName: 'Rina',
        body: 'Tile arrives Thursday @Andi',
        mentions: const ['user-andi'],
        internal: false,
      );
      await repo.addComment(
        id: 'cmt-internal',
        organizationId: 'org-1',
        projectId: 'proj-1',
        defectId: 'def-1',
        authorName: 'PM',
        body: 'Internal vendor note',
        internal: true,
      );

      final allRes = await repo.listComments('def-1', ownerView: false);
      expect((allRes as Ok).value.length, 2);

      final ownerRes = await repo.listComments('def-1', ownerView: true);
      expect((ownerRes as Ok).value.length, 1);
      expect((ownerRes as Ok).value.first.id, 'cmt-public');
    });

    test('M2-12: Inspection parses reinspection parent_inspection_id', () {
      final ins = Inspection.fromJson(const {
        'id': 'ins-2',
        'project_id': 'proj-1',
        'unit_id': 'unit-1',
        'template_version_id': 'tv-1',
        'status': 'scheduled',
        'inspection_type': 'reinspection',
        'parent_inspection_id': 'ins-1',
        'defect_ids': ['def-1', 'def-2'],
      });
      expect(ins.inspectionType, 'reinspection');
      expect(ins.parentInspectionId, 'ins-1');
      expect(ins.defectIds, ['def-1', 'def-2']);
    });

    test('M2-13: BiometricLockService locks after background timeout and unlocks', () async {
      final clock = _FakeClock(DateTime.utc(2026, 12, 1, 10, 0));
      final driver = _FakeBiometricDriver();
      final store = InMemorySecureStore();
      final service = BiometricLockService(
        secureStore: store,
        driver: driver,
        clock: clock,
        lockTimeout: const Duration(minutes: 5),
      );

      final enabled = await service.setEnabled(true);
      expect(enabled, isTrue);
      expect(service.isEnabled.value, isTrue);

      service.onBackgrounded();
      clock.current = clock.current.add(const Duration(minutes: 2));
      service.onResumed();
      expect(service.isLocked.value, isFalse);

      service.onBackgrounded();
      clock.current = clock.current.add(const Duration(minutes: 6));
      service.onResumed();
      expect(service.isLocked.value, isTrue);

      final unlocked = await service.unlock();
      expect(unlocked, isTrue);
      expect(service.isLocked.value, isFalse);
    });

    testWidgets('M2-03: ConflictResolutionPage renders field-by-field diff UI',
        (tester) async {
      final store = InMemorySecureStore();
      final dbManager = DatabaseManager(
        secureStore: store,
        useInMemoryForTests: true,
      );
      final db = await dbManager.openFor(
        userId: 'user-1',
        organizationId: 'org-1',
      );
      addTearDown(dbManager.close);

      await OutboxDao(db).enqueue(
        id: 'op-ui-conflict',
        entityType: 'defect',
        entityId: 'def-1',
        opType: 'patch',
        baseVersion: 1,
        payload: {'title': 'Local bathroom tile crack', 'expected_version': 1},
      );
      await OutboxDao(db).markConflict(
        'op-ui-conflict',
        'VERSION_CONFLICT',
        'Changed on server',
        serverSnapshotJson: jsonEncode({
          'version': 2,
          'title': 'Server bathroom tile crack',
        }),
      );

      final config = AppConfig.fromEnvironment(AppFlavor.field);
      final api = ApiClient(
        config: config,
        authProvider: _NoOpAuthProvider(),
        serverClock: ServerClock(),
        adapter: FakeRemoteDataSource(),
      );
      final session = SessionService(
        secureStore: store,
        config: config,
        logger: AppLogger(variant: 'test'),
        dbManager: dbManager,
      );
      final coordinator = SyncCoordinator(
        dbManager: dbManager,
        apiClient: api,
        session: session,
      );

      Get.put(
        ConflictResolutionController(dbManager, coordinator, 'op-ui-conflict'),
      );

      await tester.pumpWidget(
        GetMaterialApp(
          theme: AvenorTheme.light(),
          home: const ConflictResolutionPage(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('On this phone'), findsOneWidget);
      expect(find.text('On server'), findsOneWidget);
      expect(find.text('Local bathroom tile crack'), findsOneWidget);
      expect(find.text('Server bathroom tile crack'), findsOneWidget);
      expect(find.text('Apply selected changes'), findsOneWidget);
    });
  });
}
