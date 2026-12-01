import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/domain/app_failure.dart';
import '../../../../core/domain/result.dart';
import '../../../../core/network/error_mapper.dart';
import '../../../../core/sync/outbox_dao.dart';
import '../../../../core/utils/id_gen.dart';
import '../../domain/entities/defect_models.dart';
import '../../domain/repositories/defect_repository.dart';

class DefectRepositoryImpl implements DefectRepository {
  DefectRepositoryImpl(
    this._dio, {
    AppDatabase? Function()? dbProvider,
    void Function()? onLocalWrite,
  })  : _dbProvider = dbProvider,
        _onLocalWrite = onLocalWrite;

  final Dio _dio;
  final AppDatabase? Function()? _dbProvider;
  final void Function()? _onLocalWrite;

  Options _idempotent() => Options(headers: {'Idempotency-Key': IdGen.v7()});

  @override
  Future<Result<List<Defect>>> listDefects({
    String? projectId,
    String? unitId,
    String? status,
    String? severity,
    String? assigneeCompanyId,
    bool? overdue,
    String? query,
  }) =>
      _guard(() async {
        final res = await _dio.get<Map<String, dynamic>>(
          '/v1/defects',
          queryParameters: {
            if (projectId != null && projectId.isNotEmpty)
              'filter[project_id]': projectId,
            if (unitId != null && unitId.isNotEmpty) 'filter[unit_id]': unitId,
            if (status != null && status.isNotEmpty) 'filter[status]': status,
            if (severity != null && severity.isNotEmpty)
              'filter[severity]': severity,
            if (assigneeCompanyId != null && assigneeCompanyId.isNotEmpty)
              'filter[assignee_company_id]': assigneeCompanyId,
            if (overdue == true) 'filter[overdue]': 'true',
            if (query != null && query.isNotEmpty) 'q': query,
            'limit': '100',
          },
        );
        final raw = res.data?['data'];
        if (raw is! List) return const [];
        final list =
            raw.whereType<Map<String, dynamic>>().map(Defect.fromJson).toList();
        await _cacheDefects(list);
        return list;
      });

  @override
  Future<Result<Defect>> getDefect(String defectId) => _guard(() async {
        final res = await _dio.get<Map<String, dynamic>>('/v1/defects/$defectId');
        final defect = Defect.fromJson(
          (res.data?['data'] as Map<String, dynamic>?) ?? const {},
        );
        await _cacheDefects([defect]);
        return defect;
      });

  @override
  Future<Result<List<DefectEvent>>> getEvents(String defectId) =>
      _guard(() async {
        final res = await _dio.get<Map<String, dynamic>>(
          '/v1/defects/$defectId/events',
        );
        final raw = res.data?['data'];
        if (raw is! List) return const [];
        return raw
            .whereType<Map<String, dynamic>>()
            .map(DefectEvent.fromJson)
            .toList();
      });

  @override
  Stream<List<Defect>> watchLocalDefects({String? unitId, String? status}) {
    final db = _dbProvider?.call();
    if (db == null) return const Stream.empty();
    final query = db.select(db.localDefects)
      ..where((t) {
        Expression<bool> cond = t.deletedAt.isNull();
        if (unitId != null) cond = cond & t.unitId.equals(unitId);
        if (status != null) cond = cond & t.status.equals(status);
        return cond;
      })
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAtLocal)]);
    return query.watch().map(
          (rows) => rows
              .map(
                (r) => Defect(
                  id: r.id,
                  projectId: r.projectId,
                  unitId: r.unitId,
                  unitCode: r.unitCode,
                  inspectionId: r.inspectionId,
                  roomId: r.roomId,
                  roomName: r.roomName,
                  checklistItemId: r.checklistItemId,
                  code: r.code,
                  title: r.title,
                  description: r.description,
                  category: r.category,
                  severity: r.severity,
                  status: r.status,
                  ownerVisible: r.ownerVisible,
                  assigneeCompanyId: r.assigneeCompanyId,
                  assigneeCompanyName: r.assigneeCompanyName,
                  technicianUserId: r.technicianUserId,
                  deadlineAt: r.deadlineAt,
                  escalationLevel: r.escalationLevel,
                  attemptCount: r.attemptCount,
                  reportedAtClient: r.reportedAtClient,
                  version: r.serverVersion ?? 1,
                  syncStatus: r.syncStatus,
                ),
              )
              .toList(),
        );
  }

  @override
  Future<Result<Defect>> reportDefect({
    required String id,
    required String organizationId,
    required String projectId,
    required String unitId,
    required String inspectionId,
    String? roomId,
    String? checklistItemId,
    required String title,
    String? description,
    required String category,
    required String severity,
    bool queueIfOffline = true,
  }) async {
    final nowIso = DateTime.now().toUtc().toIso8601String();
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final body = {
      'id': id,
      'inspection_id': inspectionId,
      if (roomId != null) 'room_id': roomId,
      if (checklistItemId != null) 'checklist_item_id': checklistItemId,
      'title': title.trim(),
      if (description != null && description.trim().isNotEmpty)
        'description': description.trim(),
      'category': category,
      'severity': severity,
      'reported_at_client': nowIso,
    };

    final db = _dbProvider?.call();
    if (queueIfOffline && db != null) {
      await db.transaction(() async {
        await db.into(db.localDefects).insertOnConflictUpdate(
              LocalDefectsCompanion.insert(
                id: id,
                organizationId: organizationId,
                projectId: projectId,
                unitId: unitId,
                inspectionId: Value(inspectionId),
                roomId: Value(roomId),
                checklistItemId: Value(checklistItemId),
                title: title.trim(),
                description: Value(description?.trim()),
                category: category,
                severity: severity,
                status: 'reported',
                reportedAtClient: Value(nowIso),
                syncStatus: const Value('pending'),
                updatedAtLocal: nowMs,
              ),
            );
        await OutboxDao(db).enqueue(
          id: IdGen.v7(),
          entityType: 'defect',
          entityId: id,
          opType: 'create',
          payload: body,
        );
      });
      _onLocalWrite?.call();
      return Ok(
        Defect(
          id: id,
          projectId: projectId,
          unitId: unitId,
          inspectionId: inspectionId,
          roomId: roomId,
          checklistItemId: checklistItemId,
          title: title.trim(),
          description: description?.trim(),
          category: category,
          severity: severity,
          status: 'reported',
          syncStatus: 'pending',
        ),
      );
    }

    return _guard(() async {
      final res = await _dio.post<Map<String, dynamic>>(
        '/v1/defects',
        data: body,
        options: _idempotent(),
      );
      return Defect.fromJson(
        (res.data?['data'] as Map<String, dynamic>?) ?? const {},
      );
    });
  }

  @override
  Future<Result<Defect>> updateDefectFields({
    required String defectId,
    required int expectedVersion,
    String? title,
    String? description,
    String? severity,
    String? category,
    bool? ownerVisible,
  }) =>
      _guard(() async {
        final res = await _dio.patch<Map<String, dynamic>>(
          '/v1/defects/$defectId',
          data: {
            'expected_version': expectedVersion,
            if (title != null) 'title': title.trim(),
            if (description != null) 'description': description.trim(),
            if (severity != null) 'severity': severity,
            if (category != null) 'category': category,
            if (ownerVisible != null) 'owner_visible': ownerVisible,
          },
          options: _idempotent(),
        );
        return Defect.fromJson(
          (res.data?['data'] as Map<String, dynamic>?) ?? const {},
        );
      });

  @override
  Future<Result<Defect>> transitionDefect({
    required String defectId,
    required String action,
    required String expectedStatus,
    Map<String, dynamic> payload = const {},
    bool queueIfOffline = false,
  }) async {
    final db = _dbProvider?.call();
    if (queueIfOffline && db != null) {
      final nextStatus = switch (action) {
        'start_repair' || 'resume_repair' => 'in_progress',
        'submit_repair' => 'ready_for_verification',
        'verify' => 'verified',
        'reject' => 'rejected',
        'void' => 'voided',
        'reopen' => 'reopened',
        _ => expectedStatus,
      };
      await db.transaction(() async {
        await (db.update(db.localDefects)..where((t) => t.id.equals(defectId)))
            .write(
          LocalDefectsCompanion(
            status: Value(nextStatus),
            syncStatus: const Value('pending'),
            updatedAtLocal: Value(DateTime.now().millisecondsSinceEpoch),
          ),
        );
        await OutboxDao(db).enqueue(
          id: IdGen.v7(),
          entityType: 'defect',
          entityId: defectId,
          opType: 'transition',
          payload: {
            'action': action,
            'expected_status': expectedStatus,
            'payload': payload,
          },
        );
      });
      _onLocalWrite?.call();
      final row = await (db.select(db.localDefects)
            ..where((t) => t.id.equals(defectId)))
          .getSingleOrNull();
      return Ok(
        Defect(
          id: defectId,
          projectId: row?.projectId ?? '',
          unitId: row?.unitId ?? '',
          title: row?.title ?? '',
          category: row?.category ?? 'general',
          severity: row?.severity ?? 'minor',
          status: nextStatus,
          syncStatus: 'pending',
        ),
      );
    }

    return _guard(() async {
      final res = await _dio.post<Map<String, dynamic>>(
        '/v1/defects/$defectId/transitions',
        data: {
          'action': action,
          'expected_status': expectedStatus,
          'payload': payload,
        },
        options: _idempotent(),
      );
      return Defect.fromJson(
        (res.data?['data'] as Map<String, dynamic>?) ?? const {},
      );
    });
  }

  @override
  Future<Result<List<Map<String, dynamic>>>> bulkAssign({
    required List<String> defectIds,
    required String contractorCompanyId,
    String? technicianUserId,
    String? deadline,
  }) =>
      _guard(() async {
        final res = await _dio.post<Map<String, dynamic>>(
          '/v1/defects/bulk-assign',
          data: {
            'defect_ids': defectIds,
            'contractor_company_id': contractorCompanyId,
            'technician_user_id': technicianUserId,
            'deadline': deadline,
          },
          options: _idempotent(),
        );
        final raw = res.data?['data'];
        if (raw is List) return raw.whereType<Map<String, dynamic>>().toList();
        return const [];
      });

  @override
  Future<Result<List<DefectComment>>> listComments(
    String defectId, {
    bool ownerView = false,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/v1/defects/$defectId/comments',
      );
      final raw = res.data?['data'] as List<dynamic>? ?? const [];
      var list = raw
          .whereType<Map<String, dynamic>>()
          .map(DefectComment.fromJson)
          .toList();
      if (ownerView) {
        list = list.where((c) => !c.internal).toList();
      }
      final db = _dbProvider?.call();
      if (db != null && list.isNotEmpty) {
        final nowMs = DateTime.now().millisecondsSinceEpoch;
        await db.transaction(() async {
          for (final c in list) {
            await db.into(db.localDefectComments).insertOnConflictUpdate(
                  LocalDefectCommentsCompanion.insert(
                    id: c.id,
                    organizationId: '',
                    projectId: '',
                    defectId: c.defectId.isEmpty ? defectId : c.defectId,
                    authorId: Value(c.authorId),
                    authorName: c.authorName,
                    body: c.body,
                    mentionsJson: Value(jsonEncode(c.mentions)),
                    internal: Value(c.internal),
                    createdAtIso: c.createdAt ??
                        DateTime.now().toUtc().toIso8601String(),
                    syncStatus: const Value('synced'),
                    updatedAtLocal: nowMs,
                  ),
                );
          }
        });
      }
      return Ok(list);
    } on DioException catch (e) {
      final db = _dbProvider?.call();
      if (db != null) {
        final rows = await (db.select(db.localDefectComments)
              ..where((t) => t.defectId.equals(defectId))
              ..orderBy([(t) => OrderingTerm.asc(t.createdAtIso)]))
            .get();
        var list = rows
            .map(
              (r) => DefectComment(
                id: r.id,
                defectId: r.defectId,
                authorId: r.authorId,
                authorName: r.authorName,
                body: r.body,
                mentions: (jsonDecode(r.mentionsJson) as List<dynamic>)
                    .map((e) => e.toString())
                    .toList(),
                internal: r.internal,
                createdAt: r.createdAtIso,
                syncStatus: r.syncStatus,
              ),
            )
            .toList();
        if (ownerView) {
          list = list.where((c) => !c.internal).toList();
        }
        return Ok(list);
      }
      return Err(ErrorMapper.fromDio(e));
    } catch (e) {
      return Err(ServerFailure(null, code: e.runtimeType.toString()));
    }
  }

  @override
  Future<Result<DefectComment>> addComment({
    required String id,
    required String organizationId,
    required String projectId,
    required String defectId,
    required String authorName,
    required String body,
    List<String> mentions = const [],
    bool internal = false,
    bool queueIfOffline = true,
  }) async {
    final nowIso = DateTime.now().toUtc().toIso8601String();
    final trimmed = body.trim();
    final payload = {
      'id': id,
      'defect_id': defectId,
      'body': trimmed,
      'mentions': mentions,
      'internal': internal,
    };

    final db = _dbProvider?.call();
    if (queueIfOffline && db != null) {
      await db.transaction(() async {
        await db.into(db.localDefectComments).insertOnConflictUpdate(
              LocalDefectCommentsCompanion.insert(
                id: id,
                organizationId: organizationId,
                projectId: projectId,
                defectId: defectId,
                authorName: authorName,
                body: trimmed,
                mentionsJson: Value(jsonEncode(mentions)),
                internal: Value(internal),
                createdAtIso: nowIso,
                syncStatus: const Value('pending'),
                updatedAtLocal: DateTime.now().millisecondsSinceEpoch,
              ),
            );
        await OutboxDao(db).enqueue(
          id: IdGen.v7(),
          entityType: 'defect',
          entityId: defectId,
          opType: 'comment',
          payload: payload,
        );
      });
      _onLocalWrite?.call();
      return Ok(
        DefectComment(
          id: id,
          defectId: defectId,
          authorName: authorName,
          body: trimmed,
          mentions: mentions,
          internal: internal,
          createdAt: nowIso,
          syncStatus: 'pending',
        ),
      );
    }

    return _guard(() async {
      final res = await _dio.post<Map<String, dynamic>>(
        '/v1/defects/$defectId/comments',
        data: {
          'id': id,
          'body': trimmed,
          'mentions': mentions,
          'internal': internal,
        },
        options: _idempotent(),
      );
      return DefectComment.fromJson(
        (res.data?['data'] as Map<String, dynamic>?) ??
            {
              'id': id,
              'defect_id': defectId,
              'author_name': authorName,
              'body': trimmed,
              'mentions': mentions,
              'internal': internal,
              'created_at': nowIso,
            },
      );
    });
  }

  Future<void> _cacheDefects(List<Defect> list) async {
    final db = _dbProvider?.call();
    if (db == null || list.isEmpty) return;
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    await db.transaction(() async {
      for (final d in list) {
        await db.into(db.localDefects).insertOnConflictUpdate(
              LocalDefectsCompanion.insert(
                id: d.id,
                organizationId: '',
                projectId: d.projectId,
                unitId: d.unitId,
                unitCode: Value(d.unitCode),
                inspectionId: Value(d.inspectionId),
                roomId: Value(d.roomId),
                roomName: Value(d.roomName),
                checklistItemId: Value(d.checklistItemId),
                code: Value(d.code),
                title: d.title,
                description: Value(d.description),
                category: d.category,
                severity: d.severity,
                status: d.status,
                ownerVisible: Value(d.ownerVisible),
                assigneeCompanyId: Value(d.assigneeCompanyId),
                assigneeCompanyName: Value(d.assigneeCompanyName),
                technicianUserId: Value(d.technicianUserId),
                deadlineAt: Value(d.deadlineAt),
                escalationLevel: Value(d.escalationLevel),
                attemptCount: Value(d.attemptCount),
                reportedAtClient: Value(d.reportedAtClient),
                serverVersion: Value(d.version),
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
