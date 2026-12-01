final class ChecklistResponse {
  const ChecklistResponse({
    required this.id,
    required this.inspectionId,
    required this.checklistItemId,
    required this.value,
    this.note,
    this.answeredAtClient,
    this.syncStatus = 'synced',
  });

  final String id;
  final String inspectionId;
  final String checklistItemId;
  final Map<String, dynamic> value;
  final String? note;
  final String? answeredAtClient;
  final String syncStatus;

  String? get result => value['result'] as String?;

  factory ChecklistResponse.fromJson(Map<String, dynamic> json) =>
      ChecklistResponse(
        id: json['id'] as String? ?? '',
        inspectionId: json['inspection_id'] as String? ?? '',
        checklistItemId: json['checklist_item_id'] as String? ?? '',
        value: (json['value'] as Map<String, dynamic>?) ?? const {},
        note: json['note'] as String?,
        answeredAtClient: json['answered_at_client'] as String?,
        syncStatus: json['sync_status'] as String? ?? 'synced',
      );
}

final class Inspection {
  const Inspection({
    required this.id,
    required this.projectId,
    required this.unitId,
    required this.templateVersionId,
    required this.status,
    this.unitCode,
    this.buildingName,
    this.floorLabel,
    this.inspectorId,
    this.inspectorName,
    this.inspectionType = 'initial',
    this.parentInspectionId,
    this.scheduledFor,
    this.startedAt,
    this.submittedAt,
    this.returnedReason,
    this.version = 1,
    this.syncStatus = 'synced',
    this.responses = const [],
    this.defectIds = const [],
  });

  final String id;
  final String projectId;
  final String unitId;
  final String templateVersionId;
  final String status;
  final String? unitCode;
  final String? buildingName;
  final String? floorLabel;
  final String? inspectorId;
  final String? inspectorName;
  final String inspectionType;
  final String? parentInspectionId;
  final String? scheduledFor;
  final String? startedAt;
  final String? submittedAt;
  final String? returnedReason;
  final int version;
  final String syncStatus;
  final List<ChecklistResponse> responses;
  final List<String> defectIds;

  factory Inspection.fromJson(Map<String, dynamic> json) => Inspection(
        id: json['id'] as String? ?? '',
        projectId: json['project_id'] as String? ?? '',
        unitId: json['unit_id'] as String? ?? '',
        templateVersionId: json['template_version_id'] as String? ?? '',
        status: json['status'] as String? ?? 'scheduled',
        unitCode: json['unit_code'] as String?,
        buildingName: json['building_name'] as String?,
        floorLabel: json['floor_label'] as String?,
        inspectorId: json['inspector_id'] as String?,
        inspectorName: json['inspector_name'] as String?,
        inspectionType: json['inspection_type'] as String? ?? 'initial',
        parentInspectionId: json['parent_inspection_id'] as String?,
        scheduledFor: json['scheduled_for'] as String?,
        startedAt: json['started_at'] as String?,
        submittedAt: json['submitted_at'] as String?,
        returnedReason: json['returned_reason'] as String?,
        version: (json['version'] as num?)?.toInt() ?? 1,
        responses: (json['responses'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(ChecklistResponse.fromJson)
            .toList(),
        defectIds: [
          ...(json['defect_ids'] as List<dynamic>? ?? const [])
              .map((e) => e.toString()),
          ...(json['parent_open_defects'] as List<dynamic>? ?? const [])
              .whereType<Map<String, dynamic>>()
              .map((e) => e['id']?.toString() ?? '')
              .where((id) => id.isNotEmpty),
        ],
      );
}
