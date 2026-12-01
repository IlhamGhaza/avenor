import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import '../security/secure_store.dart';
import 'tables/domain_tables.dart';
import 'tables/sync_tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    SyncOperations,
    FileBlobs,
    SyncCursors,
    SyncLeases,
    CachedProjects,
    CachedBuildings,
    CachedFloors,
    CachedUnits,
    CachedRooms,
    CachedTemplateVersions,
    LocalInspections,
    LocalChecklistResponses,
    LocalDefects,
    LocalEvidence,
    CachedFloorPlans,
    LocalDefectMarkers,
    LocalDefectComments,
    CachedNotifications,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// In-memory database for unit tests.
  factory AppDatabase.memory() {
    return AppDatabase(NativeDatabase.memory());
  }

  /// Opens a per-user/org SQLCipher-encrypted database (ADR-016).
  static Future<AppDatabase> openEncrypted({
    required String userId,
    required String organizationId,
    required SecureStore secureStore,
    Directory? directory,
    bool requireCipher = true,
  }) async {
    final dir = directory ?? await getApplicationDocumentsDirectory();
    final scopeHash = sha256
        .convert(utf8.encode('$userId:$organizationId'))
        .toString()
        .substring(0, 24);
    final dbFile = File(p.join(dir.path, 'avenor_$scopeHash.db'));
    final key = await secureStore.getOrCreateDbKey('db_key_$scopeHash');
    final escapedKey = key.replaceAll("'", "''");

    final executor = NativeDatabase.createInBackground(
      dbFile,
      setup: (Database rawDb) {
        if (requireCipher) {
          final hasCipher = rawDb.select('PRAGMA cipher;').isNotEmpty;
          assert(hasCipher, 'SQLCipher / SQLite3MultipleCiphers not loaded');
          if (hasCipher) {
            rawDb.execute("PRAGMA key = '$escapedKey';");
          }
        }
        rawDb.execute('PRAGMA foreign_keys = ON;');
      },
    );

    return AppDatabase(executor);
  }

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < 2) {
            await m.createTable(cachedProjects);
            await m.createTable(cachedBuildings);
            await m.createTable(cachedFloors);
            await m.createTable(cachedUnits);
            await m.createTable(cachedRooms);
            await m.createTable(cachedTemplateVersions);
            await m.createTable(localInspections);
            await m.createTable(localChecklistResponses);
            await m.createTable(localDefects);
            await m.createTable(localEvidence);
          }
          if (from < 3) {
            await m.addColumn(
              syncOperations,
              syncOperations.serverSnapshotJson,
            );
            await m.addColumn(fileBlobs, fileBlobs.uploadSha256);
            await m.addColumn(fileBlobs, fileBlobs.preserveOriginal);
            await m.addColumn(
              localInspections,
              localInspections.parentInspectionId,
            );
            await m.addColumn(localEvidence, localEvidence.serverReceivedAt);
            await m.addColumn(localEvidence, localEvidence.gpsLat);
            await m.addColumn(localEvidence, localEvidence.gpsLng);
            await m.addColumn(localEvidence, localEvidence.gpsAccuracyMeters);
            await m.addColumn(localEvidence, localEvidence.deviceModel);
            await m.addColumn(localEvidence, localEvidence.annotationsJson);
            await m.addColumn(localEvidence, localEvidence.annotationsVersion);
            await m.createTable(cachedFloorPlans);
            await m.createTable(localDefectMarkers);
            await m.createTable(localDefectComments);
            await m.createTable(cachedNotifications);
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON;');
        },
      );
}
