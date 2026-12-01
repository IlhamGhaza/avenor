import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';

import '../database/database_manager.dart';
import '../network/api_client.dart';
import '../security/session_service.dart';
import 'outbox_dao.dart';
import 'sync_applier.dart';
import 'sync_engine.dart';

/// Coordinates [SyncEngine] lifecycle for the active per-user/org DB.
class SyncCoordinator extends GetxService {
  SyncCoordinator({
    required DatabaseManager dbManager,
    required ApiClient apiClient,
    required SessionService session,
  })  : _dbManager = dbManager,
        _apiClient = apiClient,
        _session = session;

  final DatabaseManager _dbManager;
  final ApiClient _apiClient;
  final SessionService _session;

  SyncEngine? _engine;
  StreamSubscription<SyncSummary>? _summarySub;

  final summary = const SyncSummary(
    pendingCount: 0,
    failedCount: 0,
    conflictCount: 0,
    isSyncing: false,
  ).obs;

  SyncEngine? get engine => _ensureEngine();

  SyncEngine? _ensureEngine() {
    if (!_dbManager.isOpen) return null;
    if (_engine != null) return _engine;
    final db = _dbManager.db;
    final outbox = OutboxDao(db);
    final applier = SyncApplier(db);
    final engine = SyncEngine(
      outbox: outbox,
      transport: DioSyncTransport(_apiClient.raw, applier: applier),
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

  List<String> _activeScopes() {
    final org = _session.activeOrganization;
    if (org == null) return const [];
    return [for (final p in org.projects) 'project:${p.projectId}'];
  }

  void nudge() {
    _ensureEngine()?.nudge(scopes: _activeScopes());
  }

  Future<bool> syncNow() async {
    final eng = _ensureEngine();
    if (eng == null) return false;
    return eng.runCycle(scopes: _activeScopes());
  }

  @override
  void onClose() {
    _summarySub?.cancel();
    _engine?.dispose();
    super.onClose();
  }
}
