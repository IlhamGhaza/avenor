import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/domain/app_failure.dart';
import '../../../../core/domain/result.dart';
import '../../../../core/network/error_mapper.dart';
import '../../../../core/sync/outbox_dao.dart';
import '../../../../core/utils/id_gen.dart';
import '../../domain/entities/inspection_models.dart';
import '../../domain/repositories/inspection_repository.dart';

class InspectionRepositoryImpl implements InspectionRepository {
  InspectionRepositoryImpl(
    this._dio, {
    AppDatabase? Function()? dbProvider,
    void Function()? onLocalWrite,
  })  : _dbProvider = dbProvider,
        _onLocalWrite = onLocalWrite;

  final Dio _dio;
  final AppDatabase? Function()? _dbProvider;
  final void Function()? _onLocalWrite;

  Options _idempotent([String? key]) =>
      Options(headers: {'Idempotency-Key': key ?? IdGen.v7()});

  @override
  Future<Result<List<Inspection>>> listInspections({
    String? projectId,
    String? assignee,
    String? status,
  }) =>
      _guard(() async {
        final res = await _dio.get<Map<String, dynamic>>(
          '/v1/inspections',
          queryParameters: {
            if (projectId != null && projectId.isNotEmpty)
              'filter[project_id]': projectId,
            if (assignee != null && assignee.isNotEmpty)
              'filter[assignee]': assignee,
            if (status != null && status.isNotEmpty) 'filter[status]': status,
            'limit': '100',
          },
        );
        final raw = res.data?['data'];
        if (raw is! List) return const [];
        final list = raw
            .whereType<Map<String, dynamic>>()
            .map(Inspection.fromJson)
            .toList();
        await _cacheInspections(list);
        return list;
      });

  @override
  Future<Result<Inspection>> getInspection(String inspectionId) =>
      _guard(() async {
        final res = await _dio.get<Map<String, dynamic>>(
          '/v1/inspections/$inspectionId',
        );
        final data = res.data?['data'] as Map<String, dynamic>? ?? const {};
        final ins = Inspection.fromJson(data);
        await _cacheInspections([ins]);
        return ins;
      });

  @override
  Future<Result<Inspection>> scheduleInspection({
    required String id,
    required String unitId,
    required String templateVersionId,
    required String inspectorId,
    required String scheduledFor,
    String inspectionType = 'initial',
    String? parentInspectionId,
  }) =>
      _guard(() async {
        final res = await _dio.post<Map<String, dynamic>>(
          '/v1/inspections',
          data: {
            'id': id,
            'unit_id': unitId,
            'template_version_id': templateVersionId,
            'inspector_id': inspectorId,
            'inspection_type': inspectionType,
            if (parentInspectionId != null)
              'parent_inspection_id': parentInspectionId,
            'scheduled_for': scheduledFor,
          },
          options: _idempotent(),
        );
        return Inspection.fromJson(
          (res.data?['data'] as Map<String, dynamic>?) ?? const {},
        );
      });

  @override
  Future<Result<List<Map<String, dynamic>>>> bulkScheduleInspections(
    List<Map<String, dynamic>> items,
  ) =>
      _guard(() async {
        final res = await _dio.post<Map<String, dynamic>>(
          '/v1/inspections/bulk',
          data: {'items': items},
          options: _idempotent(),
        );
        final raw = res.data?['data'];
        if (raw is List) return raw.whereType<Map<String, dynamic>>().toList();
        if (raw is Map<String, dynamic>) {
          return (raw['items'] as List<dynamic>? ?? const [])
              .whereType<Map<String, dynamic>>()
              .toList();
        }
        return const [];
      });

  @override
  Stream<List<Inspection>> watchLocalInspections() {
    final db = _dbProvider?.call();
    if (db == null) return const Stream.empty();
    return (db.select(db.localInspections)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.scheduledFor)]))
        .watch()
        .map(
          (rows) => rows
              .map(
                (r) => Inspection(
                  id: r.id,
                  projectId: r.projectId,
                  unitId: r.unitId,
                  templateVersionId: r.templateVersionId,
                  status: r.status,
                  unitCode: r.unitCode,
                  buildingName: r.buildingName,
                  floorLabel: r.floorLabel,
                  inspectorId: r.inspectorId,
                  inspectionType: r.inspectionType,
                  scheduledFor: r.scheduledFor,
                  startedAt: r.startedAt,
                  submittedAt: r.submittedAt,
                  returnedReason: r.returnedReason,
                  version: r.serverVersion ?? 1,
                  syncStatus: r.syncStatus,
                ),
              )
              .toList(),
        );
  }

  @override
  Stream<List<ChecklistResponse>> watchLocalResponses(String inspectionId) {
    final db = _dbProvider?.call();
    if (db == null) return const Stream.empty();
    return (db.select(db.localChecklistResponses)
          ..where((t) => t.inspectionId.equals(inspectionId)))
        .watch()
        .map(
          (rows) => rows
              .map(
                (r) => ChecklistResponse(
                  id: r.id,
                  inspectionId: r.inspectionId,
                  checklistItemId: r.checklistItemId,
                  value: (jsonDecode(r.valueJson) as Map<String, dynamic>?) ??
                      const {},
                  note: r.note,
                  answeredAtClient: r.answeredAtClient,
                  syncStatus: r.syncStatus,
                ),
              )
              .toList(),
        );
  }

  @override
  Future<Result<void>> saveChecklistResponse({
    required String id,
    required String organizationId,
    required String projectId,
    required String inspectionId,
    required String checklistItemId,
    required Map<String, dynamic> value,
    String? note,
    bool queueSync = true,
  }) async {
    final db = _dbProvider?.call();
    final nowIso = DateTime.now().toUtc().toIso8601String();
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    if (db != null) {
      await db.transaction(() async {
        await db.into(db.localChecklistResponses).insertOnConflictUpdate(
              LocalChecklistResponsesCompanion.insert(
                id: id,
                organizationId: organizationId,
                projectId: projectId,
                inspectionId: inspectionId,
                checklistItemId: checklistItemId,
                valueJson: jsonEncode(value),
                note: Value(note),
                answeredAtClient: Value(nowIso),
                syncStatus: Value(queueSync ? 'pending' : 'local_only'),
                updatedAtLocal: nowMs,
              ),
            );
        if (queueSync) {
          await OutboxDao(db).enqueue(
            id: IdGen.v7(),
            entityType: 'checklist_response',
            entityId: id,
            opType: 'upsert',
            payload: {
              'id': id,
              'inspection_id': inspectionId,
              'checklist_item_id': checklistItemId,
              'value': value,
              if (note != null) 'note': note,
              'answered_at_client': nowIso,
            },
          );
        }
      });
      if (queueSync) _onLocalWrite?.call();
      return const Ok(null);
    }

    return _guard(() async {
      await _dio.put<dynamic>(
        '/v1/inspections/$inspectionId/responses/$checklistItemId',
        data: {
          'id': id,
          'value': value,
          if (note != null) 'note': note,
          'answered_at_client': nowIso,
        },
        options: _idempotent(),
      );
    });
  }

  @override
  Future<Result<Inspection>> transitionInspection({
    required String inspectionId,
    required String action,
    required String expectedStatus,
    String? reason,
    bool queueIfOffline = false,
  }) async {
    final db = _dbProvider?.call();
    final nowIso = DateTime.now().toUtc().toIso8601String();
    if (queueIfOffline && db != null) {
      final nextStatus = switch (action) {
        'start' || 'resume' => 'in_progress',
        'submit' => 'submitted',
        _ => expectedStatus,
      };
      await db.transaction(() async {
        await (db.update(db.localInspections)
              ..where((t) => t.id.equals(inspectionId)))
            .write(
          LocalInspectionsCompanion(
            status: Value(nextStatus),
            syncStatus: const Value('pending'),
            updatedAtLocal: Value(DateTime.now().millisecondsSinceEpoch),
          ),
        );
        await OutboxDao(db).enqueue(
          id: IdGen.v7(),
          entityType: 'inspection',
          entityId: inspectionId,
          opType: 'transition',
          payload: {
            'action': action,
            'expected_status': expectedStatus,
            'client_time': nowIso,
            if (reason != null && reason.isNotEmpty) 'reason': reason,
          },
        );
      });
      _onLocalWrite?.call();
      final row = await (db.select(db.localInspections)
            ..where((t) => t.id.equals(inspectionId)))
          .getSingleOrNull();
      return Ok(
        Inspection(
          id: inspectionId,
          projectId: row?.projectId ?? '',
          unitId: row?.unitId ?? '',
          templateVersionId: row?.templateVersionId ?? '',
          status: nextStatus,
          syncStatus: 'pending',
        ),
      );
    }

    return _guard(() async {
      final res = await _dio.post<Map<String, dynamic>>(
        '/v1/inspections/$inspectionId/transitions',
        data: {
          'action': action,
          'expected_status': expectedStatus,
          'client_time': nowIso,
          if (reason != null && reason.isNotEmpty) 'reason': reason,
        },
        options: _idempotent(),
      );
      return Inspection.fromJson(
        (res.data?['data'] as Map<String, dynamic>?) ?? const {},
      );
    });
  }

  Future<void> _cacheInspections(List<Inspection> list) async {
    final db = _dbProvider?.call();
    if (db == null || list.isEmpty) return;
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    await db.transaction(() async {
      for (final ins in list) {
        await db.into(db.localInspections).insertOnConflictUpdate(
              LocalInspectionsCompanion.insert(
                id: ins.id,
                organizationId: '',
                projectId: ins.projectId,
                unitId: ins.unitId,
                unitCode: Value(ins.unitCode),
                buildingName: Value(ins.buildingName),
                floorLabel: Value(ins.floorLabel),
                templateVersionId: ins.templateVersionId,
                inspectorId: Value(ins.inspectorId),
                inspectionType: Value(ins.inspectionType),
                status: ins.status,
                scheduledFor: Value(ins.scheduledFor),
                startedAt: Value(ins.startedAt),
                submittedAt: Value(ins.submittedAt),
                returnedReason: Value(ins.returnedReason),
                serverVersion: Value(ins.version),
                syncStatus: const Value('synced'),
                updatedAtLocal: nowMs,
              ),
            );
      }
    });
  }

  Future<Result<T>> _guard<T>(Future<T> Function() fn) async {
    try {
      return Ok(await fn());
    } on DioException catch (e) {
      return Err(ErrorMapper.fromDio(e));
    } catch (e) {
      return Err(ServerFailure(null, code: e.runtimeType.toString()));
    }
  }
}
