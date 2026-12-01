import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../database/database_manager.dart';
import '../network/api_client.dart';
import '../security/session_service.dart';
import 'background_sync_scheduler.dart';
import 'bootstrap_service.dart';
import 'outbox_dao.dart';
import 'storage_watchdog.dart';
import 'sync_applier.dart';
import 'sync_engine.dart';

/// Coordinates [SyncEngine] lifecycle, connectivity/resume triggers, background
/// scheduler, upload progress, bootstrap, and storage watchdog (`M2-01`..`M2-10`).
class SyncCoordinator extends GetxService with WidgetsBindingObserver {
  SyncCoordinator({
    required DatabaseManager dbManager,
    required ApiClient apiClient,
    required SessionService session,
    BackgroundSyncScheduler? backgroundScheduler,
    StorageWatchdog? storageWatchdog,
  })  : _dbManager = dbManager,
        _apiClient = apiClient,
        _session = session,
        _backgroundScheduler =
            backgroundScheduler ?? PlatformBackgroundSyncScheduler(),
        storageWatchdog = storageWatchdog ?? StorageWatchdog(),
        bootstrapService = BootstrapService(apiClient.raw);

  final DatabaseManager _dbManager;
  final ApiClient _apiClient;
  final SessionService _session;
  final BackgroundSyncScheduler _backgroundScheduler;
  final StorageWatchdog storageWatchdog;
  final BootstrapService bootstrapService;

  SyncEngine? _engine;
  StreamSubscription<SyncSummary>? _summarySub;
  StreamSubscription<List<ConnectivityResult>>? _connSub;

  final summary = const SyncSummary(
    pendingCount: 0,
    failedCount: 0,
    conflictCount: 0,
    isSyncing: false,
  ).obs;

  final uploadProgress = <String, double>{}.obs;
  final storageSnapshot = Rxn<StorageSnapshot>();

  SyncEngine? get engine => _ensureEngine();

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _connSub = Connectivity().onConnectivityChanged.listen((results) {
      if (!results.contains(ConnectivityResult.none)) {
        unawaited(syncNow());
      }
    });
    unawaited(_backgroundScheduler.schedulePeriodic());
    unawaited(refreshStorage());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(syncNow());
      unawaited(refreshStorage());
    }
  }

  SyncEngine? _ensureEngine() {
    if (!_dbManager.isOpen) return null;
    if (_engine != null) return _engine;
    final db = _dbManager.db;
    final outbox = OutboxDao(db);
    final applier = SyncApplier(db);
    final engine = SyncEngine(
      outbox: outbox,
      transport: DioSyncTransport(
        _apiClient.raw,
        applier: applier,
        onUploadProgress: (id, progress) {
          uploadProgress[id] = progress;
          if (progress >= 1.0) {
            Future<void>.delayed(
              const Duration(seconds: 2),
              () => uploadProgress.remove(id),
            );
          }
        },
      ),
      hasInternet: () async {
        final results = await Connectivity().checkConnectivity();
        return !results.contains(ConnectivityResult.none);
      },
    );
    _summarySub?.cancel();
    _summarySub = engine.summaryStream.listen((s) => summary.value = s);
    _engine = engine;
    return engine;
  }

  List<String> activeScopes() {
    final org = _session.activeOrganization;
    if (org == null) return const [];
    return [for (final p in org.projects) 'project:${p.projectId}'];
  }

  void nudge() {
    _ensureEngine()?.nudge(scopes: activeScopes());
  }

  Future<bool> syncNow() async {
    final eng = _ensureEngine();
    if (eng == null) return false;
    final ok = await eng.runCycle(scopes: activeScopes());
    if (ok && _dbManager.isOpen) {
      await storageWatchdog.cleanupExpiredOriginals(_dbManager.db);
      await refreshStorage();
    }
    return ok;
  }

  Future<StorageSnapshot> refreshStorage() async {
    Directory? evDir;
    try {
      final docs = await getApplicationDocumentsDirectory();
      evDir = Directory(p.join(docs.path, 'evidence'));
    } catch (_) {
      evDir = null;
    }
    final snap = await storageWatchdog.inspect(evidenceDir: evDir);
    storageSnapshot.value = snap;
    return snap;
  }

  Future<int> cleanupExpiredOriginals() async {
    if (!_dbManager.isOpen) return 0;
    final count = await storageWatchdog.cleanupExpiredOriginals(_dbManager.db);
    await refreshStorage();
    return count;
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _connSub?.cancel();
    _summarySub?.cancel();
    _engine?.dispose();
    super.onClose();
  }
}
