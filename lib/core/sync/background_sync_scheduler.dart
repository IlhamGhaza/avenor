import 'package:flutter/services.dart';

import '../database/app_database.dart';
import '../domain/clock.dart';
import 'outbox_dao.dart';
import 'sync_engine.dart';

/// Schedules periodic background sync (Android WorkManager ≥ 15 min with
/// network constraint / iOS BGProcessingTask best-effort, `M2-01`).
abstract interface class BackgroundSyncScheduler {
  Future<void> schedulePeriodic({
    Duration frequency = const Duration(minutes: 15),
  });

  Future<void> cancelAll();
}

/// Platform channel adapter for native WorkManager / BGTaskScheduler.
/// Falls back cleanly to a no-op when native handlers are absent (tests/desktop).
class PlatformBackgroundSyncScheduler implements BackgroundSyncScheduler {
  PlatformBackgroundSyncScheduler({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel('id.avenor/background_sync');

  final MethodChannel _channel;
  bool _isScheduled = false;

  bool get isScheduled => _isScheduled;

  @override
  Future<void> schedulePeriodic({
    Duration frequency = const Duration(minutes: 15),
  }) async {
    final effectiveMinutes = frequency.inMinutes < 15 ? 15 : frequency.inMinutes;
    try {
      await _channel.invokeMethod<void>('schedulePeriodic', {
        'frequency_minutes': effectiveMinutes,
        'requires_network': true,
      });
    } on MissingPluginException {
      // Safe fallback in unit tests or unsupported desktop hosts.
    }
    _isScheduled = true;
  }

  @override
  Future<void> cancelAll() async {
    try {
      await _channel.invokeMethod<void>('cancelAll');
    } on MissingPluginException {
      // Safe fallback.
    }
    _isScheduled = false;
  }

  /// Entry point invoked by background worker; shares the DB single-flight
  /// lease (`ownerId: 'background'`) so foreground and background never overlap.
  static Future<bool> runBackgroundCycle({
    required AppDatabase db,
    required SyncTransport transport,
    required Future<bool> Function() hasInternet,
    required List<String> scopes,
    Clock? clock,
  }) async {
    final engine = SyncEngine(
      outbox: OutboxDao(db, clock: clock),
      transport: transport,
      hasInternet: hasInternet,
      clock: clock,
      ownerId: 'background',
    );
    try {
      return await engine.runCycle(scopes: scopes);
    } finally {
      await engine.dispose();
    }
  }
}
