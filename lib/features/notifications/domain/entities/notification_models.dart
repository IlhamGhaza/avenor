final class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.organizationId,
    required this.type,
    required this.title,
    required this.body,
    required this.createdAt,
    this.resourceType,
    this.resourceId,
    this.readAt,
  });

  final String id;
  final String organizationId;
  final String type;
  final String title;
  final String body;
  final String? resourceType;
  final String? resourceId;
  final String? readAt;
  final String createdAt;

  bool get isUnread => readAt == null || readAt!.isEmpty;

  NotificationItem copyWith({String? readAt}) => NotificationItem(
        id: id,
        organizationId: organizationId,
        type: type,
        title: title,
        body: body,
        resourceType: resourceType,
        resourceId: resourceId,
        readAt: readAt ?? this.readAt,
        createdAt: createdAt,
      );

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    final titleKey = json['title_key'] as String?;
    final rawArgs = json['args'];
    final argsSummary = rawArgs is Map && rawArgs.isNotEmpty
        ? rawArgs.entries.map((e) => '${e.key}: ${e.value}').join(', ')
        : '';
    final resolvedTitle = (json['title'] as String?) ??
        switch (titleKey) {
          'notif.comment.mention' => 'You were mentioned in a defect comment',
          'notif.defect.assigned' => 'New defect assigned',
          'notif.repair.submitted' => 'Repair ready for verification',
          'notif.repair.rejected' => 'Repair rejected',
          'notif.inspection.returned' => 'Inspection returned',
          'notif.sla.overdue' => 'Defect SLA overdue',
          _ => titleKey ?? 'Notification',
        };
    return NotificationItem(
      id: json['id'] as String? ?? '',
      organizationId: json['organization_id'] as String? ?? '',
      type: json['type'] as String? ?? 'info',
      title: resolvedTitle,
      body: (json['body'] as String?) ?? argsSummary,
      resourceType: json['resource_type'] as String?,
      resourceId: json['resource_id'] as String?,
      readAt: json['read_at'] as String?,
      createdAt: json['created_at'] as String? ??
          DateTime.now().toUtc().toIso8601String(),
    );
  }
}

/// Wire-format FCM push payload (`NAVIGATION_SPECIFICATION.md` §7).
final class PushPayload {
  const PushPayload({
    required this.type,
    this.resourceType,
    this.resourceId,
    this.organizationId,
  });

  final String type;
  final String? resourceType;
  final String? resourceId;
  final String? organizationId;

  factory PushPayload.fromMap(Map<String, dynamic> map) => PushPayload(
        type: map['type'] as String? ?? '',
        resourceType: map['resource_type'] as String?,
        resourceId: map['resource_id'] as String?,
        organizationId: map['organization_id'] as String?,
      );
}
