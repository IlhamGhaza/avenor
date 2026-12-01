import 'package:drift/drift.dart';

/// Outbox operations queue (`OFFLINE_SYNC_DESIGN.md` §3).
@TableIndex(name: 'idx_sync_ops_status_next', columns: {#status, #nextAttemptAt})
@TableIndex(name: 'idx_sync_ops_entity', columns: {#entityType, #entityId})
class SyncOperations extends Table {
  TextColumn get id => text()(); // UUIDv7, also Idempotency-Key
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  TextColumn get opType => text()(); // create, patch, upsert, transition, upload, void
  TextColumn get payload => text()(); // JSON
  IntColumn get baseVersion => integer().nullable()();
  TextColumn get dependsOn => text().nullable()();
  TextColumn get status =>
      text()(); // pending, in_flight, succeeded, failed, conflict, cancelled
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  IntColumn get nextAttemptAt => integer()(); // epoch ms
  IntColumn get leaseUntil => integer().nullable()();
  TextColumn get lastErrorCode => text().nullable()();
  TextColumn get lastErrorMessage => text().nullable()();
  TextColumn get serverSnapshotJson => text().nullable()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Evidence file state machine (`OFFLINE_SYNC_DESIGN.md` §3 & §6).
class FileBlobs extends Table {
  TextColumn get id => text()(); // evidence id
  TextColumn get originalPath => text()();
  TextColumn get uploadPath => text().nullable()();
  TextColumn get sha256 => text()();
  TextColumn get uploadSha256 => text().nullable()();
  IntColumn get sizeBytes => integer()();
  TextColumn get mimeType => text()();
  BoolColumn get preserveOriginal =>
      boolean().withDefault(const Constant(false))();
  TextColumn get state =>
      text()(); // stored, compressing, ready, uploading, committed, cleanup_due
  IntColumn get cleanupAfter => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Delta pull cursors per scope (`project:<id>`).
class SyncCursors extends Table {
  TextColumn get scope => text()();
  TextColumn get cursor => text()();
  IntColumn get lastPulledAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {scope};
}

/// Single-flight sync cycle lease lock shared across foreground & background.
class SyncLeases extends Table {
  TextColumn get lockName => text()();
  TextColumn get ownerId => text()();
  IntColumn get expiresAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {lockName};
}
