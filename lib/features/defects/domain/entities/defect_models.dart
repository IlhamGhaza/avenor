final class Defect {
  const Defect({
    required this.id,
    required this.projectId,
    required this.unitId,
    required this.title,
    required this.category,
    required this.severity,
    required this.status,
    this.unitCode,
    this.inspectionId,
    this.roomId,
    this.roomName,
    this.checklistItemId,
    this.code,
    this.description,
    this.ownerVisible = true,
    this.assigneeCompanyId,
    this.assigneeCompanyName,
    this.technicianUserId,
    this.deadlineAt,
    this.escalationLevel = 0,
    this.attemptCount = 0,
    this.reportedAtClient,
    this.version = 1,
    this.syncStatus = 'synced',
  });

  final String id;
  final String projectId;
  final String unitId;
  final String title;
  final String category;
  final String severity; // critical | major | minor | cosmetic
  final String status;
  final String? unitCode;
  final String? inspectionId;
  final String? roomId;
  final String? roomName;
  final String? checklistItemId;
  final String? code;
  final String? description;
  final bool ownerVisible;
  final String? assigneeCompanyId;
  final String? assigneeCompanyName;
  final String? technicianUserId;
  final String? deadlineAt;
  final int escalationLevel;
  final int attemptCount;
  final String? reportedAtClient;
  final int version;
  final String syncStatus;

  factory Defect.fromJson(Map<String, dynamic> json) {
    final assignee = json['assignee'] as Map<String, dynamic>?;
    return Defect(
      id: json['id'] as String? ?? '',
      projectId: json['project_id'] as String? ?? '',
      unitId: json['unit_id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      category: json['category'] as String? ?? 'general',
      severity: json['severity'] as String? ?? 'minor',
      status: json['status'] as String? ?? 'reported',
      unitCode: json['unit_code'] as String?,
      inspectionId: json['inspection_id'] as String?,
      roomId: json['room_id'] as String?,
      roomName: json['room_name'] as String?,
      checklistItemId: json['checklist_item_id'] as String?,
      code: json['code'] as String?,
      description: json['description'] as String?,
      ownerVisible: (json['owner_visible'] as bool?) ?? true,
      assigneeCompanyId: (assignee?['company_id'] as String?) ??
          json['assignee_company_id'] as String?,
      assigneeCompanyName: (assignee?['company_name'] as String?) ??
          json['assignee_company_name'] as String?,
      technicianUserId: (assignee?['technician_user_id'] as String?) ??
          json['technician_user_id'] as String?,
      deadlineAt:
          (json['deadline'] as String?) ?? (json['deadline_at'] as String?),
      escalationLevel: (json['escalation_level'] as num?)?.toInt() ?? 0,
      attemptCount: (json['attempt'] as num?)?.toInt() ??
          (json['attempt_count'] as num?)?.toInt() ??
          0,
      reportedAtClient: json['reported_at_client'] as String?,
      version: (json['version'] as num?)?.toInt() ?? 1,
    );
  }
}

final class DefectEvent {
  const DefectEvent({
    required this.id,
    required this.action,
    required this.createdAt,
    this.actorName,
    this.fromStatus,
    this.toStatus,
    this.reason,
  });

  final String id;
  final String action;
  final String createdAt;
  final String? actorName;
  final String? fromStatus;
  final String? toStatus;
  final String? reason;

  factory DefectEvent.fromJson(Map<String, dynamic> json) => DefectEvent(
        id: json['id'] as String? ?? '',
        action: json['action'] as String? ?? '',
        createdAt: json['created_at'] as String? ?? '',
        actorName: json['actor_name'] as String?,
        fromStatus: json['from_status'] as String?,
        toStatus: json['to_status'] as String?,
        reason: json['reason'] as String?,
      );
}

final class DefectComment {
  const DefectComment({
    required this.id,
    required this.defectId,
    required this.authorName,
    required this.body,
    this.authorId,
    this.mentions = const [],
    this.internal = false,
    this.createdAt,
    this.syncStatus = 'synced',
  });

  final String id;
  final String defectId;
  final String? authorId;
  final String authorName;
  final String body;
  final List<String> mentions;
  final bool internal;
  final String? createdAt;
  final String syncStatus;

  factory DefectComment.fromJson(Map<String, dynamic> json) => DefectComment(
        id: json['id'] as String? ?? '',
        defectId: json['defect_id'] as String? ?? '',
        authorId: json['author_id'] as String?,
        authorName: json['author_name'] as String? ?? 'Member',
        body: json['body'] as String? ?? '',
        mentions: (json['mentions'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList(),
        internal: (json['internal'] as bool?) ?? false,
        createdAt: json['created_at'] as String?,
      );
}
