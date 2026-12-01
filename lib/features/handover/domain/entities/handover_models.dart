/// Handover workflow statuses (`WORKFLOW_STATE_MACHINES.md` §3,
/// `avenor-be/internal/handover/statemachine.go`).
enum HandoverStatus {
  preparing('preparing'),
  eligible('eligible'),
  inspectorApproved('inspector_approved'),
  pmApproved('pm_approved'),
  ownerReview('owner_review'),
  accepted('accepted'),
  ownerRejected('owner_rejected'),
  completed('completed'),
  unknown('unknown');

  const HandoverStatus(this.wireValue);

  final String wireValue;

  static HandoverStatus fromWire(String? raw) {
    for (final v in values) {
      if (v.wireValue == raw) return v;
    }
    return HandoverStatus.unknown;
  }

  bool get isTerminal => this == HandoverStatus.completed;
}

/// Handover transition action wire keys.
abstract final class HandoverAction {
  static const approveInspector = 'approve_inspector';
  static const approvePm = 'approve_pm';
  static const accept = 'accept';
  static const reject = 'reject';
  static const resume = 'resume';
}

/// Server-computed handover eligibility (`BR-HND-01`).
final class HandoverEligibility {
  const HandoverEligibility({
    required this.passed,
    this.reasons = const [],
  });

  final bool passed;
  final List<String> reasons;

  factory HandoverEligibility.fromJson(Map<String, dynamic> json) {
    final rawReasons = json['reasons'] as List<dynamic>? ?? const [];
    return HandoverEligibility(
      passed: json['passed'] as bool? ?? false,
      reasons: rawReasons.map((e) => e.toString()).toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'passed': passed,
        'reasons': reasons,
      };
}

/// Single item on a handover checklist (`keys`, `meters`, etc.).
final class HandoverChecklistItem {
  const HandoverChecklistItem({
    required this.id,
    required this.label,
    this.done = false,
    this.note = '',
    this.doneBy,
    this.doneAt,
  });

  final String id;
  final String label;
  final bool done;
  final String note;
  final String? doneBy;
  final String? doneAt;

  factory HandoverChecklistItem.fromJson(Map<String, dynamic> json) {
    return HandoverChecklistItem(
      id: json['id']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
      done: json['done'] as bool? ?? false,
      note: json['note']?.toString() ?? '',
      doneBy: json['done_by']?.toString(),
      doneAt: json['done_at']?.toString(),
    );
  }

  Map<String, dynamic> toOpenJson() => {
        'id': id,
        'label': label,
      };

  HandoverChecklistItem copyWith({
    String? id,
    String? label,
    bool? done,
    String? note,
    String? doneBy,
    String? doneAt,
  }) {
    return HandoverChecklistItem(
      id: id ?? this.id,
      label: label ?? this.label,
      done: done ?? this.done,
      note: note ?? this.note,
      doneBy: doneBy ?? this.doneBy,
      doneAt: doneAt ?? this.doneAt,
    );
  }
}

/// Recorded approval / rejection entry on a handover.
final class HandoverApproval {
  const HandoverApproval({
    required this.id,
    required this.approverRole,
    required this.decision,
    required this.decidedBy,
    required this.createdAt,
    this.reason,
    this.documentVersionId,
    this.invalidatedAt,
    this.signatureUrl,
    this.signedAt,
  });

  final String id;
  final String approverRole;
  final String decision;
  final String? reason;
  final String decidedBy;
  final String? documentVersionId;
  final String? invalidatedAt;
  final String? signatureUrl;
  final String? signedAt;
  final String createdAt;

  bool get isInvalidated =>
      invalidatedAt != null && invalidatedAt!.isNotEmpty;

  factory HandoverApproval.fromJson(Map<String, dynamic> json) {
    return HandoverApproval(
      id: json['id']?.toString() ?? '',
      approverRole: json['approver_role']?.toString() ?? '',
      decision: json['decision']?.toString() ?? '',
      reason: json['reason']?.toString(),
      decidedBy: json['decided_by']?.toString() ?? '',
      documentVersionId: json['document_version_id']?.toString(),
      invalidatedAt: json['invalidated_at']?.toString(),
      signatureUrl: json['signature_url']?.toString(),
      signedAt: json['signed_at']?.toString(),
      createdAt: json['created_at']?.toString() ?? '',
    );
  }
}

/// Digital handover aggregate (`DOMAIN_MODEL.md` §3, `avenor-be` `HandoverDTO`).
final class Handover {
  const Handover({
    required this.id,
    required this.projectId,
    required this.unitId,
    required this.status,
    required this.eligibility,
    this.checklist = const [],
    this.statusReason,
    required this.openedBy,
    this.completedAt,
    this.approvals = const [],
    this.allowedActions = const [],
    this.createdAt = '',
    this.updatedAt = '',
    this.version = 1,
  });

  final String id;
  final String projectId;
  final String unitId;
  final HandoverStatus status;
  final HandoverEligibility eligibility;
  final List<HandoverChecklistItem> checklist;
  final String? statusReason;
  final String openedBy;
  final String? completedAt;
  final List<HandoverApproval> approvals;
  final List<String> allowedActions;
  final String createdAt;
  final String updatedAt;
  final int version;

  int get completedChecklistCount => checklist.where((c) => c.done).length;

  bool get hasResetNotice =>
      statusReason != null && statusReason!.trim().isNotEmpty;

  factory Handover.fromJson(Map<String, dynamic> json) {
    final rawChecklist = json['checklist'] as List<dynamic>? ?? const [];
    final rawApprovals = json['approvals'] as List<dynamic>? ?? const [];
    final rawActions = json['allowed_actions'] as List<dynamic>? ?? const [];
    final eligMap = json['eligibility'] as Map<String, dynamic>? ?? const {};

    return Handover(
      id: json['id']?.toString() ?? '',
      projectId: json['project_id']?.toString() ?? '',
      unitId: json['unit_id']?.toString() ?? '',
      status: HandoverStatus.fromWire(json['status']?.toString()),
      eligibility: HandoverEligibility.fromJson(eligMap),
      checklist: rawChecklist
          .whereType<Map<String, dynamic>>()
          .map(HandoverChecklistItem.fromJson)
          .toList(),
      statusReason: json['status_reason']?.toString(),
      openedBy: json['opened_by']?.toString() ?? '',
      completedAt: json['completed_at']?.toString(),
      approvals: rawApprovals
          .whereType<Map<String, dynamic>>()
          .map(HandoverApproval.fromJson)
          .toList(),
      allowedActions: rawActions.map((e) => e.toString()).toList(),
      createdAt: json['created_at']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString() ?? '',
      version: (json['version'] as num?)?.toInt() ?? 1,
    );
  }

  /// Default starter checklist offered when a PM opens a new handover.
  static List<HandoverChecklistItem> defaultChecklist() => const [
        HandoverChecklistItem(
          id: 'keys',
          label: 'Keys handed over (3 sets)',
        ),
        HandoverChecklistItem(
          id: 'meters',
          label: 'Electricity & water meter readings recorded',
        ),
        HandoverChecklistItem(
          id: 'manuals',
          label: 'Access cards, warranties & manuals delivered',
        ),
      ];
}
