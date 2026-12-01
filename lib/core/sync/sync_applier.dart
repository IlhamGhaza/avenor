import 'dart:convert';

import 'package:drift/drift.dart';

import '../database/app_database.dart';

/// Applies `/v1/sync/changes` upserts and tombstones into [AppDatabase]
/// without overwriting rows that have pending local operations (`OFFLINE_SYNC_DESIGN.md` §5).
class SyncApplier {
  SyncApplier(this._db);

  final AppDatabase _db;

  Future<void> applyChanges(Map<String, dynamic> data) async {
    final upsertsRaw = data['upserts'];
    final tombstonesRaw = data['tombstones'] as List<dynamic>? ?? const [];
    final nowMs = DateTime.now().millisecondsSinceEpoch;

    await _db.transaction(() async {
      final pendingRows = await (_db.select(_db.syncOperations)
            ..where(
              (t) =>
                  t.status.isIn(['pending', 'in_flight', 'conflict', 'failed']),
            ))
          .get();
      final lockedEntities = <String>{
        for (final op in pendingRows) '${op.entityType}:${op.entityId}',
      };

      if (upsertsRaw is Map<String, dynamic>) {
        await _applyUpsertsMap(upsertsRaw, lockedEntities, nowMs);
      }

      for (final raw in tombstonesRaw.whereType<Map<String, dynamic>>()) {
        final type = raw['type'] as String? ?? '';
        final id = raw['id'] as String? ?? '';
        if (id.isEmpty) continue;
        await _applyTombstone(type, id, nowMs);
      }
    });
  }

  Future<void> _applyUpsertsMap(
    Map<String, dynamic> upserts,
    Set<String> locked,
    int nowMs,
  ) async {
    for (final row in _listOf(upserts, 'projects')) {
      await _db.into(_db.cachedProjects).insertOnConflictUpdate(
            CachedProjectsCompanion.insert(
              id: row['id'] as String,
              organizationId: row['organization_id'] as String? ?? '',
              code: row['code'] as String? ?? '',
              name: row['name'] as String? ?? '',
              address: Value(row['address'] as String?),
              status: Value(row['status'] as String? ?? 'active'),
              settingsJson: Value(
                jsonEncode(row['settings'] ?? const <String, dynamic>{}),
              ),
              serverVersion: Value((row['version'] as num?)?.toInt() ?? 1),
            ),
          );
    }

    for (final row in _listOf(upserts, 'buildings')) {
      await _db.into(_db.cachedBuildings).insertOnConflictUpdate(
            CachedBuildingsCompanion.insert(
              id: row['id'] as String,
              organizationId: row['organization_id'] as String? ?? '',
              projectId: row['project_id'] as String? ?? '',
              name: row['name'] as String? ?? '',
              sortOrder: Value((row['sort_order'] as num?)?.toInt() ?? 0),
              serverVersion: Value((row['version'] as num?)?.toInt() ?? 1),
            ),
          );
    }

    for (final row in _listOf(upserts, 'floors')) {
      await _db.into(_db.cachedFloors).insertOnConflictUpdate(
            CachedFloorsCompanion.insert(
              id: row['id'] as String,
              organizationId: row['organization_id'] as String? ?? '',
              projectId: row['project_id'] as String? ?? '',
              buildingId: row['building_id'] as String? ?? '',
              label: row['label'] as String? ?? '',
              levelIndex: Value((row['level_index'] as num?)?.toInt() ?? 0),
              serverVersion: Value((row['version'] as num?)?.toInt() ?? 1),
            ),
          );
    }

    for (final row in _listOf(upserts, 'units')) {
      await _db.into(_db.cachedUnits).insertOnConflictUpdate(
            CachedUnitsCompanion.insert(
              id: row['id'] as String,
              organizationId: row['organization_id'] as String? ?? '',
              projectId: row['project_id'] as String? ?? '',
              buildingId: Value(row['building_id'] as String?),
              floorId: Value(row['floor_id'] as String?),
              unitTypeId: Value(row['unit_type_id'] as String?),
              code: row['code'] as String? ?? '',
              buildingName: Value(row['building_name'] as String?),
              floorLabel: Value(row['floor_label'] as String?),
              status: Value(row['status'] as String? ?? 'active'),
              handoverStatus: Value(row['handover_status'] as String?),
              serverVersion: Value((row['version'] as num?)?.toInt() ?? 1),
            ),
          );
    }

    for (final row in _listOf(upserts, 'rooms')) {
      await _db.into(_db.cachedRooms).insertOnConflictUpdate(
            CachedRoomsCompanion.insert(
              id: row['id'] as String,
              organizationId: row['organization_id'] as String? ?? '',
              projectId: row['project_id'] as String? ?? '',
              unitId: row['unit_id'] as String? ?? '',
              name: row['name'] as String? ?? '',
              sortOrder: Value((row['sort_order'] as num?)?.toInt() ?? 0),
            ),
          );
    }

    for (final row in _listOf(upserts, 'inspections')) {
      final id = row['id'] as String;
      if (locked.contains('inspection:$id')) continue;
      await _db.into(_db.localInspections).insertOnConflictUpdate(
            LocalInspectionsCompanion.insert(
              id: id,
              organizationId: row['organization_id'] as String? ?? '',
              projectId: row['project_id'] as String? ?? '',
              unitId: row['unit_id'] as String? ?? '',
              unitCode: Value(row['unit_code'] as String?),
              buildingName: Value(row['building_name'] as String?),
              floorLabel: Value(row['floor_label'] as String?),
              templateVersionId: row['template_version_id'] as String? ?? '',
              inspectorId: Value(row['inspector_id'] as String?),
              inspectionType: Value(
                row['inspection_type'] as String? ?? 'initial',
              ),
              parentInspectionId: Value(row['parent_inspection_id'] as String?),
              status: row['status'] as String? ?? 'scheduled',
              scheduledFor: Value(row['scheduled_for'] as String?),
              startedAt: Value(row['started_at'] as String?),
              submittedAt: Value(row['submitted_at'] as String?),
              returnedReason: Value(row['returned_reason'] as String?),
              serverVersion: Value((row['version'] as num?)?.toInt()),
              syncStatus: const Value('synced'),
              updatedAtLocal: nowMs,
            ),
          );
    }

    for (final row in _listOf(upserts, 'checklist_responses')) {
      final id = row['id'] as String;
      if (locked.contains('checklist_response:$id')) continue;
      await _db.into(_db.localChecklistResponses).insertOnConflictUpdate(
            LocalChecklistResponsesCompanion.insert(
              id: id,
              organizationId: row['organization_id'] as String? ?? '',
              projectId: row['project_id'] as String? ?? '',
              inspectionId: row['inspection_id'] as String? ?? '',
              checklistItemId: row['checklist_item_id'] as String? ?? '',
              valueJson: jsonEncode(row['value'] ?? const <String, dynamic>{}),
              note: Value(row['note'] as String?),
              answeredAtClient: Value(row['answered_at_client'] as String?),
              syncStatus: const Value('synced'),
              updatedAtLocal: nowMs,
            ),
          );
    }

    for (final row in _listOf(upserts, 'defects')) {
      final id = row['id'] as String;
      if (locked.contains('defect:$id')) continue;
      await _db.into(_db.localDefects).insertOnConflictUpdate(
            LocalDefectsCompanion.insert(
              id: id,
              organizationId: row['organization_id'] as String? ?? '',
              projectId: row['project_id'] as String? ?? '',
              unitId: row['unit_id'] as String? ?? '',
              unitCode: Value(row['unit_code'] as String?),
              inspectionId: Value(row['inspection_id'] as String?),
              roomId: Value(row['room_id'] as String?),
              roomName: Value(row['room_name'] as String?),
              checklistItemId: Value(row['checklist_item_id'] as String?),
              code: Value(row['code'] as String?),
              title: row['title'] as String? ?? '',
              description: Value(row['description'] as String?),
              category: row['category'] as String? ?? 'general',
              severity: row['severity'] as String? ?? 'minor',
              status: row['status'] as String? ?? 'reported',
              ownerVisible: Value((row['owner_visible'] as bool?) ?? true),
              assigneeCompanyId: Value(row['assignee_company_id'] as String?),
              assigneeCompanyName: Value(
                row['assignee_company_name'] as String?,
              ),
              technicianUserId: Value(row['technician_user_id'] as String?),
              deadlineAt: Value(row['deadline_at'] as String?),
              escalationLevel: Value(
                (row['escalation_level'] as num?)?.toInt() ?? 0,
              ),
              attemptCount: Value((row['attempt_count'] as num?)?.toInt() ?? 0),
              reportedAtClient: Value(row['reported_at_client'] as String?),
              serverVersion: Value((row['version'] as num?)?.toInt()),
              syncStatus: const Value('synced'),
              updatedAtLocal: nowMs,
            ),
          );
    }

    for (final row in _listOf(upserts, 'evidence')) {
      final id = row['id'] as String;
      if (locked.contains('evidence:$id')) continue;
      final urls = row['urls'] as Map<String, dynamic>?;
      await _db.into(_db.localEvidence).insertOnConflictUpdate(
            LocalEvidenceCompanion.insert(
              id: id,
              organizationId: row['organization_id'] as String? ?? '',
              projectId: row['project_id'] as String? ?? '',
              defectId: Value(row['defect_id'] as String?),
              inspectionId: Value(row['inspection_id'] as String?),
              checklistItemId: Value(row['checklist_item_id'] as String?),
              kind: row['kind'] as String? ?? 'before',
              thumbUrl: Value(urls?['thumb'] as String?),
              displayUrl: Value(urls?['display'] as String?),
              sha256: Value(row['sha256'] as String?),
              deviceCapturedAt: Value(row['device_captured_at'] as String?),
              serverReceivedAt: Value(row['server_received_at'] as String?),
              gpsLat: Value((row['gps_lat'] as num?)?.toDouble()),
              gpsLng: Value((row['gps_lng'] as num?)?.toDouble()),
              gpsAccuracyMeters: Value(
                (row['gps_accuracy_meters'] as num?)?.toDouble(),
              ),
              deviceModel: Value(row['device_model'] as String?),
              annotationsJson: Value(
                row['annotations'] != null ? jsonEncode(row['annotations']) : null,
              ),
              annotationsVersion: Value(
                (row['annotations_version'] as num?)?.toInt() ?? 0,
              ),
              voidedAt: Value(row['voided_at'] as String?),
              voidReason: Value(row['void_reason'] as String?),
              syncStatus: const Value('synced'),
              updatedAtLocal: nowMs,
            ),
          );
    }

    for (final row in _listOf(upserts, 'floor_plans')) {
      final urls = row['urls'] as Map<String, dynamic>?;
      await _db.into(_db.cachedFloorPlans).insertOnConflictUpdate(
            CachedFloorPlansCompanion.insert(
              id: row['id'] as String,
              organizationId: row['organization_id'] as String? ?? '',
              projectId: row['project_id'] as String? ?? '',
              unitTypeId: Value(row['unit_type_id'] as String?),
              floorId: Value(row['floor_id'] as String?),
              name: row['name'] as String? ?? 'Floor plan',
              thumbUrl: Value(urls?['thumb'] as String? ?? row['thumb_url'] as String?),
              displayUrl: Value(
                urls?['display'] as String? ?? row['display_url'] as String?,
              ),
            ),
          );
    }

    for (final row in _listOf(upserts, 'floor_plan_markers')) {
      final defectId = row['defect_id'] as String? ?? '';
      if (defectId.isEmpty || locked.contains('defect:$defectId')) continue;
      await _db.into(_db.localDefectMarkers).insertOnConflictUpdate(
            LocalDefectMarkersCompanion.insert(
              defectId: defectId,
              floorPlanId: row['floor_plan_id'] as String? ?? '',
              x: (row['x'] as num?)?.toDouble() ?? 0.5,
              y: (row['y'] as num?)?.toDouble() ?? 0.5,
              syncStatus: const Value('synced'),
              updatedAtLocal: nowMs,
            ),
          );
    }

    for (final row in _listOf(upserts, 'comments')) {
      final id = row['id'] as String? ?? '';
      if (id.isEmpty || locked.contains('comment:$id')) continue;
      await _db.into(_db.localDefectComments).insertOnConflictUpdate(
            LocalDefectCommentsCompanion.insert(
              id: id,
              organizationId: row['organization_id'] as String? ?? '',
              projectId: row['project_id'] as String? ?? '',
              defectId: row['defect_id'] as String? ?? '',
              authorId: Value(row['author_id'] as String?),
              authorName: row['author_name'] as String? ?? 'Member',
              body: row['body'] as String? ?? '',
              mentionsJson: Value(jsonEncode(row['mentions'] ?? const [])),
              internal: Value((row['internal'] as bool?) ?? false),
              createdAtIso: row['created_at'] as String? ??
                  DateTime.now().toUtc().toIso8601String(),
              syncStatus: const Value('synced'),
              updatedAtLocal: nowMs,
            ),
          );
    }
  }

  Future<void> _applyTombstone(String type, String id, int nowMs) async {
    switch (type) {
      case 'units' || 'unit':
        await (_db.update(_db.cachedUnits)..where((t) => t.id.equals(id)))
            .write(CachedUnitsCompanion(deletedAt: Value(nowMs)));
      case 'inspections' || 'inspection':
        await (_db.update(_db.localInspections)..where((t) => t.id.equals(id)))
            .write(LocalInspectionsCompanion(deletedAt: Value(nowMs)));
      case 'defects' || 'defect':
        await (_db.update(_db.localDefects)..where((t) => t.id.equals(id)))
            .write(LocalDefectsCompanion(deletedAt: Value(nowMs)));
    }
  }

  List<Map<String, dynamic>> _listOf(Map<String, dynamic> map, String key) {
    final raw = map[key];
    if (raw is! List) return const [];
    return raw.whereType<Map<String, dynamic>>().toList();
  }
}
