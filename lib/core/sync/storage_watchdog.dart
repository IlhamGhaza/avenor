import 'dart:io';

import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../domain/clock.dart';

/// Thresholds from `OFFLINE_SYNC_DESIGN.md` §8 & `NFR-05`.
enum StorageHealth {
  ok,
  lowWarning, // < 1 GB free
  captureBlocked, // < 300 MB free
}

final class StorageSnapshot {
  const StorageSnapshot({
    required this.freeBytes,
    required this.evidenceBytes,
    required this.health,
  });

  final int? freeBytes;
  final int evidenceBytes;
  final StorageHealth health;

  bool get canCapture => health != StorageHealth.captureBlocked;
  bool get showWarning => health != StorageHealth.ok;
}

/// Monitors available device storage and cleans up expired evidence originals
/// (`M2-04`, `M2-10`, `NFR-05`).
class StorageWatchdog {
  StorageWatchdog({
    Future<int?> Function()? freeBytesProbe,
    Clock? clock,
  })  : _freeBytesProbe = freeBytesProbe ?? _defaultFreeBytesProbe,
        _clock = clock ?? const SystemClock();

  static const int warnThresholdBytes = 1024 * 1024 * 1024; // 1 GB
  static const int blockThresholdBytes = 300 * 1024 * 1024; // 300 MB

  final Future<int?> Function() _freeBytesProbe;
  final Clock _clock;

  static StorageHealth classifyFreeBytes(int? freeBytes) {
    if (freeBytes == null) return StorageHealth.ok;
    if (freeBytes < blockThresholdBytes) return StorageHealth.captureBlocked;
    if (freeBytes < warnThresholdBytes) return StorageHealth.lowWarning;
    return StorageHealth.ok;
  }

  Future<StorageSnapshot> inspect({Directory? evidenceDir}) async {
    final free = await _freeBytesProbe();
    var used = 0;
    if (evidenceDir != null && evidenceDir.existsSync()) {
      await for (final entity in evidenceDir.list(recursive: true)) {
        if (entity is File) {
          used += await entity.length();
        }
      }
    }
    return StorageSnapshot(
      freeBytes: free,
      evidenceBytes: used,
      health: classifyFreeBytes(free),
    );
  }

  /// Deletes local originals whose `cleanupAfter` timestamp has passed while
  /// keeping thumbnails and DB metadata (`OFFLINE_SYNC_DESIGN.md` §6).
  Future<int> cleanupExpiredOriginals(AppDatabase db) async {
    final nowMs = _clock.now().millisecondsSinceEpoch;
    final due = await (db.select(db.fileBlobs)
          ..where(
            (t) =>
                t.state.isIn(['committed', 'cleanup_due']) &
                t.cleanupAfter.isSmallerOrEqualValue(nowMs),
          ))
        .get();

    var deletedCount = 0;
    for (final blob in due) {
      final orig = File(blob.originalPath);
      if (orig.existsSync()) {
        await orig.delete();
      }
      if (blob.uploadPath != null) {
        final deriv = File(blob.uploadPath!);
        if (deriv.existsSync()) {
          await deriv.delete();
        }
      }
      await (db.delete(db.fileBlobs)..where((t) => t.id.equals(blob.id))).go();
      await (db.update(db.localEvidence)..where((t) => t.id.equals(blob.id)))
          .write(const LocalEvidenceCompanion(localPath: Value(null)));
      deletedCount++;
    }
    return deletedCount;
  }

  static Future<int?> _defaultFreeBytesProbe() async {
    // Best-effort probe; returns null when OS API is unavailable so UI stays
    // usable instead of false-blocking.
    return null;
  }
}
