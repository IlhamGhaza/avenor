import 'dart:convert';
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
import '../services/image_compressor.dart';

/// Evidence storage + isolate compression + SHA-256 + GPS + annotations +
/// originals policy (`M1-10`, `M2-04`, `M2-05`, `M2-06`).
class EvidenceRepositoryImpl implements EvidenceRepository {
  EvidenceRepositoryImpl(
    this._dio, {
    AppDatabase? Function()? dbProvider,
    void Function()? onLocalWrite,
    Future<Directory> Function()? documentsDirProvider,
  })  : _dbProvider = dbProvider,
        _onLocalWrite = onLocalWrite,
        _documentsDirProvider =
            documentsDirProvider ?? getApplicationDocumentsDirectory;

  final Dio _dio;
  final AppDatabase? Function()? _dbProvider;
  final void Function()? _onLocalWrite;
  final Future<Directory> Function() _documentsDirProvider;

  @override
  Future<Result<EvidenceItem>> captureAndQueue({
    required String organizationId,
    required String projectId,
    required String sourcePath,
    required String kind,
    String? defectId,
    String? inspectionId,
    String? checklistItemId,
    GpsReading? gps,
    String? deviceModel,
    bool preserveOriginalEvidence = false,
  }) async {
    try {
      final sourceFile = File(sourcePath);
      final id = IdGen.v7();
      final docsDir = await _documentsDirProvider();
      final evidenceDir = Directory(p.join(docsDir.path, 'evidence'));
      if (!evidenceDir.existsSync()) {
        evidenceDir.createSync(recursive: true);
      }
      final ext = p.extension(sourceFile.path).isEmpty
          ? '.jpg'
          : p.extension(sourceFile.path);
      final originalPath = p.join(evidenceDir.path, '$id$ext');
      final savedOriginal = await sourceFile.copy(originalPath);
      final origBytes = await savedOriginal.readAsBytes();
      final originalDigest = sha256.convert(origBytes).toString();

      // Compress derivative in background isolate (A-15, M2-04).
      final derivativePath = p.join(evidenceDir.path, '${id}_upload.jpg');
      final compressed = await ImageCompressor.compressToFile(
        sourcePath: savedOriginal.path,
        outputPath: derivativePath,
      );

      final nowIso = DateTime.now().toUtc().toIso8601String();
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final uploadOpId = IdGen.v7();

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
                  localPath: Value(savedOriginal.path),
                  sha256: Value(compressed.sha256),
                  deviceCapturedAt: Value(nowIso),
                  gpsLat: Value(gps?.lat),
                  gpsLng: Value(gps?.lng),
                  gpsAccuracyMeters: Value(gps?.accuracyMeters),
                  deviceModel: Value(deviceModel),
                  syncStatus: const Value('pending'),
                  updatedAtLocal: nowMs,
                ),
              );
          await db.into(db.fileBlobs).insertOnConflictUpdate(
                FileBlobsCompanion.insert(
                  id: id,
                  originalPath: savedOriginal.path,
                  uploadPath: Value(compressed.outputPath),
                  sha256: originalDigest,
                  uploadSha256: Value(compressed.sha256),
                  sizeBytes: compressed.sizeBytes,
                  mimeType: compressed.wasCompressed
                      ? 'image/jpeg'
                      : (ext.toLowerCase() == '.png'
                          ? 'image/png'
                          : 'image/jpeg'),
                  preserveOriginal: Value(preserveOriginalEvidence),
                  state: 'ready',
                ),
              );
          await OutboxDao(db).enqueue(
            id: uploadOpId,
            entityType: 'evidence',
            entityId: id,
            opType: 'upload',
            payload: {
              'file_path': compressed.outputPath,
              'metadata': {
                'id': id,
                'kind': kind,
                if (defectId != null) 'defect_id': defectId,
                if (inspectionId != null) 'inspection_id': inspectionId,
                if (checklistItemId != null)
                  'checklist_item_id': checklistItemId,
                'source': 'camera',
                'sha256': compressed.sha256,
                'device_captured_at': nowIso,
                if (gps != null)
                  'gps': {
                    'lat': gps.lat,
                    'lng': gps.lng,
                    if (gps.accuracyMeters != null)
                      'accuracy_meters': gps.accuracyMeters,
                    'source': 'device_reported',
                  },
                if (deviceModel != null) 'device_model': deviceModel,
              },
            },
          );
          if (preserveOriginalEvidence) {
            await OutboxDao(db).enqueue(
              id: IdGen.v7(),
              entityType: 'evidence',
              entityId: id,
              opType: 'upload_original',
              dependsOn: uploadOpId,
              payload: {
                'file_path': savedOriginal.path,
                'metadata': {'sha256': originalDigest},
              },
            );
          }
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
          localPath: savedOriginal.path,
          sha256: compressed.sha256,
          deviceCapturedAt: nowIso,
          gpsLat: gps?.lat,
          gpsLng: gps?.lng,
          gpsAccuracyMeters: gps?.accuracyMeters,
          deviceModel: deviceModel,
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
        .map((rows) => rows.map(_mapRow).toList());
  }

  @override
  Future<Result<EvidenceItem>> getEvidence(String evidenceId) async {
    final db = _dbProvider?.call();
    if (db != null) {
      final row = await (db.select(db.localEvidence)
            ..where((t) => t.id.equals(evidenceId)))
          .getSingleOrNull();
      if (row != null) {
        return Ok(_mapRow(row));
      }
    }
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/v1/evidence/$evidenceId',
      );
      final data = res.data?['data'] as Map<String, dynamic>? ?? const {};
      return Ok(EvidenceItem.fromJson(data));
    } on DioException catch (e) {
      return Err(ErrorMapper.fromDio(e));
    } catch (e) {
      return Err(ServerFailure(null, code: e.runtimeType.toString()));
    }
  }

  @override
  Future<Result<void>> saveAnnotations({
    required String evidenceId,
    required List<AnnotationShape> shapes,
    required int expectedVersion,
  }) async {
    final payloadShapes = [for (final s in shapes) s.toJson()];
    final db = _dbProvider?.call();
    if (db != null) {
      try {
        final nowMs = DateTime.now().millisecondsSinceEpoch;
        await db.transaction(() async {
          await (db.update(db.localEvidence)
                ..where((t) => t.id.equals(evidenceId)))
              .write(
            LocalEvidenceCompanion(
              annotationsJson: Value(jsonEncode(payloadShapes)),
              annotationsVersion: Value(expectedVersion + 1),
              syncStatus: const Value('pending'),
              updatedAtLocal: Value(nowMs),
            ),
          );
          await OutboxDao(db).enqueue(
            id: IdGen.v7(),
            entityType: 'evidence',
            entityId: evidenceId,
            opType: 'annotations',
            baseVersion: expectedVersion,
            payload: {
              'expected_version': expectedVersion,
              'shapes': payloadShapes,
            },
          );
        });
        _onLocalWrite?.call();
        return const Ok(null);
      } catch (e) {
        return Err(StorageFailure(e.toString()));
      }
    }

    try {
      await _dio.put<dynamic>(
        '/v1/evidence/$evidenceId/annotations',
        data: {
          'expected_version': expectedVersion,
          'shapes': payloadShapes,
        },
        options: Options(headers: {'Idempotency-Key': IdGen.v7()}),
      );
      return const Ok(null);
    } on DioException catch (e) {
      return Err(ErrorMapper.fromDio(e));
    } catch (e) {
      return Err(ServerFailure(null, code: e.runtimeType.toString()));
    }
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

  EvidenceItem _mapRow(LocalEvidenceData r) {
    final shapes = <AnnotationShape>[];
    if (r.annotationsJson != null && r.annotationsJson!.isNotEmpty) {
      try {
        final decoded = jsonDecode(r.annotationsJson!);
        if (decoded is List) {
          for (final item in decoded.whereType<Map<String, dynamic>>()) {
            shapes.add(AnnotationShape.fromJson(item));
          }
        }
      } catch (_) {
        // Ignore malformed local annotation JSON.
      }
    }
    return EvidenceItem(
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
      serverReceivedAt: r.serverReceivedAt,
      gpsLat: r.gpsLat,
      gpsLng: r.gpsLng,
      gpsAccuracyMeters: r.gpsAccuracyMeters,
      deviceModel: r.deviceModel,
      annotations: shapes,
      annotationsVersion: r.annotationsVersion,
      voidedAt: r.voidedAt,
      voidReason: r.voidReason,
      syncStatus: r.syncStatus,
    );
  }
}
