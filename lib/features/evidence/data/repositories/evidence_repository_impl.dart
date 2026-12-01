import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/domain/app_failure.dart';
import '../../../../core/domain/result.dart';
import '../../../../core/network/error_mapper.dart';
import '../../../../core/sync/outbox_dao.dart';
import '../../../../core/utils/id_gen.dart';
import '../../domain/entities/evidence_models.dart';
import '../../domain/repositories/evidence_repository.dart';

/// Evidence storage + SHA-256 + multipart upload + outbox queueing (M1-10).
class EvidenceRepositoryImpl implements EvidenceRepository {
  EvidenceRepositoryImpl(
    this._dio, {
    AppDatabase? Function()? dbProvider,
    void Function()? onLocalWrite,
  })  : _dbProvider = dbProvider,
        _onLocalWrite = onLocalWrite;

  final Dio _dio;
  final AppDatabase? Function()? _dbProvider;
  final void Function()? _onLocalWrite;

  @override
  Future<Result<EvidenceItem>> captureAndQueue({
    required String organizationId,
    required String projectId,
    required String sourcePath,
    required String kind,
    String? defectId,
    String? inspectionId,
    String? checklistItemId,
  }) async {
    try {
      final sourceFile = File(sourcePath);
      final id = IdGen.v7();
      final docsDir = await getApplicationDocumentsDirectory();
      final evidenceDir = Directory(p.join(docsDir.path, 'evidence'));
      if (!evidenceDir.existsSync()) {
        evidenceDir.createSync(recursive: true);
      }
      final ext = p.extension(sourceFile.path).isEmpty
          ? '.jpg'
          : p.extension(sourceFile.path);
      final destPath = p.join(evidenceDir.path, '$id$ext');
      final savedFile = await sourceFile.copy(destPath);
      final bytes = await savedFile.readAsBytes();
      final digest = sha256.convert(bytes).toString();
      final nowIso = DateTime.now().toUtc().toIso8601String();
      final nowMs = DateTime.now().millisecondsSinceEpoch;

      final db = _dbProvider?.call();
      if (db != null) {
        await db.transaction(() async {
          await db.into(db.localEvidence).insertOnConflictUpdate(
                LocalEvidenceCompanion.insert(
                  id: id,
                  organizationId: organizationId,
                  projectId: projectId,
                  defectId: Value(defectId),
                  inspectionId: Value(inspectionId),
                  checklistItemId: Value(checklistItemId),
                  kind: kind,
                  localPath: Value(savedFile.path),
                  sha256: Value(digest),
                  deviceCapturedAt: Value(nowIso),
                  syncStatus: const Value('pending'),
                  updatedAtLocal: nowMs,
                ),
              );
          await db.into(db.fileBlobs).insertOnConflictUpdate(
                FileBlobsCompanion.insert(
                  id: id,
                  originalPath: savedFile.path,
                  sha256: digest,
                  sizeBytes: bytes.length,
                  mimeType: ext.toLowerCase() == '.png' ? 'image/png' : 'image/jpeg',
                  state: 'ready',
                ),
              );
          await OutboxDao(db).enqueue(
            id: IdGen.v7(),
            entityType: 'evidence',
            entityId: id,
            opType: 'upload',
            payload: {
              'file_path': savedFile.path,
              'metadata': {
                'id': id,
                'kind': kind,
                if (defectId != null) 'defect_id': defectId,
                if (inspectionId != null) 'inspection_id': inspectionId,
                if (checklistItemId != null) 'checklist_item_id': checklistItemId,
                'source': 'camera',
                'sha256': digest,
                'device_captured_at': nowIso,
              },
            },
          );
        });
        _onLocalWrite?.call();
      }

      return Ok(
        EvidenceItem(
          id: id,
          kind: kind,
          defectId: defectId,
          inspectionId: inspectionId,
          checklistItemId: checklistItemId,
          localPath: savedFile.path,
          sha256: digest,
          deviceCapturedAt: nowIso,
          syncStatus: 'pending',
        ),
      );
    } catch (e) {
      return Err(StorageFailure(e.toString()));
    }
  }

  @override
  Stream<List<EvidenceItem>> watchForDefect(String defectId) {
    final db = _dbProvider?.call();
    if (db == null) return const Stream.empty();
    return (db.select(db.localEvidence)
          ..where((t) => t.defectId.equals(defectId)))
        .watch()
        .map(
          (rows) => rows
              .map(
                (r) => EvidenceItem(
                  id: r.id,
                  kind: r.kind,
                  defectId: r.defectId,
                  inspectionId: r.inspectionId,
                  checklistItemId: r.checklistItemId,
                  localPath: r.localPath,
                  thumbUrl: r.thumbUrl,
                  displayUrl: r.displayUrl,
                  sha256: r.sha256,
                  deviceCapturedAt: r.deviceCapturedAt,
                  voidedAt: r.voidedAt,
                  voidReason: r.voidReason,
                  syncStatus: r.syncStatus,
                ),
              )
              .toList(),
        );
  }

  @override
  Future<Result<void>> voidEvidence({
    required String evidenceId,
    required String reason,
  }) async {
    try {
      await _dio.post<dynamic>(
        '/v1/evidence/$evidenceId/void',
        data: {'reason': reason.trim()},
        options: Options(headers: {'Idempotency-Key': IdGen.v7()}),
      );
      return const Ok(null);
    } on DioException catch (e) {
      return Err(ErrorMapper.fromDio(e));
    } catch (e) {
      return Err(ServerFailure(null, code: e.runtimeType.toString()));
    }
  }
}
