/// Pure Dart domain models for project audit logs (`GET /v1/projects/{id}/audit`).
final class AuditEntry {
  const AuditEntry({
    required this.id,
    required this.action,
    required this.resourceType,
    required this.resourceId,
    required this.createdAt,
    this.actorUserId,
    this.actorName,
    this.fromState,
    this.toState,
    this.changes = const {},
    this.metadata = const {},
    this.ownerVisible = false,
  });

  final int id;
  final String action;
  final String resourceType;
  final String resourceId;
  final String? actorUserId;
  final String? actorName;
  final String? fromState;
  final String? toState;
  final Map<String, dynamic> changes;
  final Map<String, dynamic> metadata;
  final bool ownerVisible;
  final String createdAt;

  bool get hasTransition =>
      (fromState != null && fromState!.isNotEmpty) ||
      (toState != null && toState!.isNotEmpty);

  factory AuditEntry.fromJson(Map<String, dynamic> json) => AuditEntry(
        id: (json['id'] as num?)?.toInt() ?? 0,
        action: json['action'] as String? ?? '',
        resourceType: json['resource_type'] as String? ?? '',
        resourceId: json['resource_id'] as String? ?? '',
        actorUserId: json['actor_user_id'] as String?,
        actorName: json['actor_name'] as String?,
        fromState: json['from_state'] as String?,
        toState: json['to_state'] as String?,
        changes: (json['changes'] is Map<String, dynamic>)
            ? json['changes'] as Map<String, dynamic>
            : const {},
        metadata: (json['metadata'] is Map<String, dynamic>)
            ? json['metadata'] as Map<String, dynamic>
            : const {},
        ownerVisible: (json['owner_visible'] as bool?) ?? false,
        createdAt: json['created_at'] as String? ?? '',
      );
}

final class AuditPageResult {
  const AuditPageResult({
    required this.items,
    this.nextCursor,
    this.hasMore = false,
  });

  final List<AuditEntry> items;
  final String? nextCursor;
  final bool hasMore;
}
