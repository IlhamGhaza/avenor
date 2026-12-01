import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/domain/app_failure.dart';
import '../../../../core/domain/result.dart';
import '../../../../core/network/error_mapper.dart';
import '../../../../core/sync/outbox_dao.dart';
import '../../../../core/utils/id_gen.dart';
import '../../domain/entities/floor_plan_models.dart';
import '../../domain/repositories/floor_plan_repository.dart';

class FloorPlanRepositoryImpl implements FloorPlanRepository {
  FloorPlanRepositoryImpl(
    this._dio, {
    AppDatabase? Function()? dbProvider,
    void Function()? onLocalWrite,
  })  : _dbProvider = dbProvider,
        _onLocalWrite = onLocalWrite;

  final Dio _dio;
  final AppDatabase? Function()? _dbProvider;
  final void Function()? _onLocalWrite;

  @override
  Future<Result<List<FloorPlanItem>>> listFloorPlans(String projectId) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/v1/projects/$projectId/floor-plans',
      );
      final raw = res.data?['data'] as List<dynamic>? ?? const [];
      final items = raw
          .whereType<Map<String, dynamic>>()
          .map(FloorPlanItem.fromJson)
          .toList();
      final db = _dbProvider?.call();
      if (db != null) {
        for (final item in items) {
          await db.into(db.cachedFloorPlans).insertOnConflictUpdate(
                CachedFloorPlansCompanion.insert(
                  id: item.id,
                  organizationId: '',
                  projectId: item.projectId.isEmpty ? projectId : item.projectId,
                  unitTypeId: Value(item.unitTypeId),
                  floorId: Value(item.floorId),
                  name: item.name,
                  thumbUrl: Value(item.thumbUrl),
                  displayUrl: Value(item.displayUrl),
                ),
              );
        }
      }
      return Ok(items);
    } on DioException catch (e) {
      final db = _dbProvider?.call();
      if (db != null) {
        final cached = await (db.select(db.cachedFloorPlans)
              ..where((t) => t.projectId.equals(projectId) & t.deletedAt.isNull()))
            .get();
        if (cached.isNotEmpty) {
          return Ok([
            for (final r in cached)
              FloorPlanItem(
                id: r.id,
                projectId: r.projectId,
                name: r.name,
                unitTypeId: r.unitTypeId,
                floorId: r.floorId,
                thumbUrl: r.thumbUrl,
                displayUrl: r.displayUrl,
                localPath: r.localPath,
              ),
          ]);
        }
      }
      return Err(ErrorMapper.fromDio(e));
    } catch (e) {
      return Err(ServerFailure(null, code: e.runtimeType.toString()));
    }
  }

  @override
  Future<Result<FloorPlanItem>> uploadFloorPlan({
    required String projectId,
    required String filePath,
    required String name,
    String? unitTypeId,
    String? floorId,
  }) async {
    try {
      final id = IdGen.v7();
      final bytes = await File(filePath).readAsBytes();
      final digest = sha256.convert(bytes).toString();
      final metadata = jsonEncode({
        'id': id,
        'name': name.trim(),
        'sha256': digest,
        if (unitTypeId != null) 'unit_type_id': unitTypeId,
        if (floorId != null) 'floor_id': floorId,
      });
      final form = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath),
        'metadata': metadata,
      });
      final res = await _dio.post<Map<String, dynamic>>(
        '/v1/projects/$projectId/floor-plans',
        data: form,
        options: Options(headers: {'Idempotency-Key': IdGen.v7()}),
      );
      final data = res.data?['data'] as Map<String, dynamic>? ?? const {};
      return Ok(
        FloorPlanItem.fromJson({
          'id': id,
          'project_id': projectId,
          'name': name.trim(),
          ...data,
        }),
      );
    } on DioException catch (e) {
      return Err(ErrorMapper.fromDio(e));
    } catch (e) {
      return Err(ServerFailure(null, code: e.runtimeType.toString()));
    }
  }

  @override
  Future<Result<List<DefectMarker>>> listMarkers(String floorPlanId) async {
    final db = _dbProvider?.call();
    if (db == null) return const Ok([]);
    final markers = await (db.select(db.localDefectMarkers)
          ..where((t) => t.floorPlanId.equals(floorPlanId)))
        .get();
    final result = <DefectMarker>[];
    for (final m in markers) {
      final defect = await (db.select(db.localDefects)
            ..where((t) => t.id.equals(m.defectId)))
          .getSingleOrNull();
      result.add(
        DefectMarker(
          defectId: m.defectId,
          floorPlanId: m.floorPlanId,
          x: m.x,
          y: m.y,
          defectCode: defect?.code,
          defectTitle: defect?.title,
          severity: defect?.severity ?? 'minor',
          syncStatus: m.syncStatus,
        ),
      );
    }
    return Ok(result);
  }

  @override
  Future<Result<void>> setDefectMarker({
    required String defectId,
    required String floorPlanId,
    required double x,
    required double y,
  }) async {
    final clampedX = x.clamp(0.0, 1.0);
    final clampedY = y.clamp(0.0, 1.0);
    final db = _dbProvider?.call();
    if (db != null) {
      try {
        final nowMs = DateTime.now().millisecondsSinceEpoch;
        await db.transaction(() async {
          await db.into(db.localDefectMarkers).insertOnConflictUpdate(
                LocalDefectMarkersCompanion.insert(
                  defectId: defectId,
                  floorPlanId: floorPlanId,
                  x: clampedX,
                  y: clampedY,
                  syncStatus: const Value('pending'),
                  updatedAtLocal: nowMs,
                ),
              );
          await OutboxDao(db).enqueue(
            id: IdGen.v7(),
            entityType: 'defect',
            entityId: defectId,
            opType: 'marker',
            payload: {
              'floor_plan_id': floorPlanId,
              'x': clampedX,
              'y': clampedY,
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
        '/v1/defects/$defectId/marker',
        data: {
          'floor_plan_id': floorPlanId,
          'x': clampedX,
          'y': clampedY,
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
}
