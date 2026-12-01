/// Pure Dart domain entities for projects, property tree, SLA & analytics.
final class ProjectSettings {
  const ProjectSettings({
    this.allowGalleryEvidence = false,
    this.preserveOriginalEvidence = false,
    this.requirePmClose = false,
    this.blockingSeverities = const ['critical'],
    this.gpsTaggingEnabled = true,
    this.allowInspectorOwnerVisibility = false,
  });

  final bool allowGalleryEvidence;
  final bool preserveOriginalEvidence;
  final bool requirePmClose;
  final List<String> blockingSeverities;
  final bool gpsTaggingEnabled;
  final bool allowInspectorOwnerVisibility;

  factory ProjectSettings.fromJson(Map<String, dynamic> json) => ProjectSettings(
        allowGalleryEvidence:
            (json['allow_gallery_evidence'] as bool?) ?? false,
        preserveOriginalEvidence:
            (json['preserve_original_evidence'] as bool?) ?? false,
        requirePmClose: (json['require_pm_close'] as bool?) ?? false,
        blockingSeverities:
            (json['blocking_severities'] as List<dynamic>? ?? const ['critical'])
                .map((e) => e.toString())
                .toList(),
        gpsTaggingEnabled: (json['gps_tagging_enabled'] as bool?) ?? true,
        allowInspectorOwnerVisibility:
            (json['allow_inspector_owner_visibility'] as bool?) ?? false,
      );
}

final class Project {
  const Project({
    required this.id,
    required this.code,
    required this.name,
    this.address,
    this.status = 'active',
    this.version = 1,
    this.settings = const ProjectSettings(),
  });

  final String id;
  final String code;
  final String name;
  final String? address;
  final String status;
  final int version;
  final ProjectSettings settings;

  factory Project.fromJson(Map<String, dynamic> json) => Project(
        id: json['id'] as String? ?? '',
        code: json['code'] as String? ?? '',
        name: json['name'] as String? ?? '',
        address: json['address'] as String?,
        status: json['status'] as String? ?? 'active',
        version: (json['version'] as num?)?.toInt() ?? 1,
        settings: ProjectSettings.fromJson(
          (json['settings'] as Map<String, dynamic>?) ?? json,
        ),
      );
}

final class Building {
  const Building({
    required this.id,
    required this.projectId,
    required this.name,
    this.sortOrder = 0,
    this.version = 1,
  });

  final String id;
  final String projectId;
  final String name;
  final int sortOrder;
  final int version;

  factory Building.fromJson(Map<String, dynamic> json) => Building(
        id: json['id'] as String? ?? '',
        projectId: json['project_id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
        version: (json['version'] as num?)?.toInt() ?? 1,
      );
}

final class Floor {
  const Floor({
    required this.id,
    required this.buildingId,
    required this.label,
    required this.levelIndex,
    this.version = 1,
  });

  final String id;
  final String buildingId;
  final String label;
  final int levelIndex;
  final int version;

  factory Floor.fromJson(Map<String, dynamic> json) => Floor(
        id: json['id'] as String? ?? '',
        buildingId: json['building_id'] as String? ?? '',
        label: json['label'] as String? ?? '',
        levelIndex: (json['level_index'] as num?)?.toInt() ?? 0,
        version: (json['version'] as num?)?.toInt() ?? 1,
      );
}

final class UnitType {
  const UnitType({
    required this.id,
    required this.projectId,
    required this.name,
    required this.areaSqm,
    required this.roomNames,
  });

  final String id;
  final String projectId;
  final String name;
  final double areaSqm;
  final List<String> roomNames;

  factory UnitType.fromJson(Map<String, dynamic> json) => UnitType(
        id: json['id'] as String? ?? '',
        projectId: json['project_id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        areaSqm: (json['area_sqm'] as num?)?.toDouble() ?? 0,
        roomNames: (json['room_names'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList(),
      );
}

final class PropertyUnit {
  const PropertyUnit({
    required this.id,
    required this.projectId,
    required this.code,
    this.buildingId,
    this.buildingName,
    this.floorId,
    this.floorLabel,
    this.unitTypeId,
    this.status = 'active',
    this.handoverStatus,
    this.version = 1,
  });

  final String id;
  final String projectId;
  final String code;
  final String? buildingId;
  final String? buildingName;
  final String? floorId;
  final String? floorLabel;
  final String? unitTypeId;
  final String status;
  final String? handoverStatus;
  final int version;

  factory PropertyUnit.fromJson(Map<String, dynamic> json) => PropertyUnit(
        id: json['id'] as String? ?? '',
        projectId: json['project_id'] as String? ?? '',
        code: json['code'] as String? ?? '',
        buildingId: json['building_id'] as String?,
        buildingName: json['building_name'] as String?,
        floorId: json['floor_id'] as String?,
        floorLabel: json['floor_label'] as String?,
        unitTypeId: json['unit_type_id'] as String?,
        status: json['status'] as String? ?? 'active',
        handoverStatus: json['handover_status'] as String?,
        version: (json['version'] as num?)?.toInt() ?? 1,
      );
}

final class Room {
  const Room({
    required this.id,
    required this.unitId,
    required this.name,
    this.sortOrder = 0,
  });

  final String id;
  final String unitId;
  final String name;
  final int sortOrder;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'sort_order': sortOrder,
      };

  factory Room.fromJson(Map<String, dynamic> json) => Room(
        id: json['id'] as String? ?? '',
        unitId: json['unit_id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      );
}

final class BulkUnitItemResult {
  const BulkUnitItemResult({
    required this.code,
    required this.status,
    this.error,
  });

  final String code;
  final String status; // created | duplicate | skipped | failed | would_create
  final String? error;

  factory BulkUnitItemResult.fromJson(Map<String, dynamic> json) =>
      BulkUnitItemResult(
        code: json['code'] as String? ?? '',
        status: json['status'] as String? ?? 'created',
        error: json['error'] as String?,
      );
}

final class SlaPolicy {
  const SlaPolicy({required this.severity, required this.hours});

  final String severity;
  final int hours;

  Map<String, dynamic> toJson() => {'severity': severity, 'hours': hours};

  factory SlaPolicy.fromJson(Map<String, dynamic> json) => SlaPolicy(
        severity: json['severity'] as String? ?? 'minor',
        hours: (json['hours'] as num?)?.toInt() ?? 72,
      );
}

final class AnalyticsMetric {
  const AnalyticsMetric({
    required this.key,
    required this.label,
    required this.count,
    this.filter = const {},
  });

  final String key;
  final String label;
  final int count;
  final Map<String, dynamic> filter;
}

final class AnalyticsOverview {
  const AnalyticsOverview({
    required this.asOf,
    required this.inspectionsScheduled,
    required this.inspectionsCompleted,
    required this.inspectionsAwaitingReview,
    required this.openDefectsCritical,
    required this.openDefectsMajor,
    required this.openDefectsMinor,
    required this.openDefectsCosmetic,
    required this.overdueDefects,
    required this.readyForHandover,
  });

  final String asOf;
  final int inspectionsScheduled;
  final int inspectionsCompleted;
  final int inspectionsAwaitingReview;
  final int openDefectsCritical;
  final int openDefectsMajor;
  final int openDefectsMinor;
  final int openDefectsCosmetic;
  final int overdueDefects;
  final int readyForHandover;

  int get totalOpenDefects =>
      openDefectsCritical +
      openDefectsMajor +
      openDefectsMinor +
      openDefectsCosmetic;

  factory AnalyticsOverview.fromJson(Map<String, dynamic> json) {
    final ins = json['inspections'] as Map<String, dynamic>? ?? const {};
    final def = json['defects'] as Map<String, dynamic>? ?? const {};
    final bySev = def['by_severity'] as Map<String, dynamic>? ?? const {};
    final hnd = json['handovers'] as Map<String, dynamic>? ?? const {};
    return AnalyticsOverview(
      asOf: json['as_of'] as String? ?? '',
      inspectionsScheduled: (ins['scheduled'] as num?)?.toInt() ??
          (json['inspections_scheduled'] as num?)?.toInt() ??
          0,
      inspectionsCompleted: (ins['approved'] as num?)?.toInt() ??
          (json['inspections_completed'] as num?)?.toInt() ??
          0,
      inspectionsAwaitingReview: (ins['submitted'] as num?)?.toInt() ??
          (json['inspections_awaiting_review'] as num?)?.toInt() ??
          0,
      openDefectsCritical: (bySev['critical'] as num?)?.toInt() ?? 0,
      openDefectsMajor: (bySev['major'] as num?)?.toInt() ?? 0,
      openDefectsMinor: (bySev['minor'] as num?)?.toInt() ?? 0,
      openDefectsCosmetic: (bySev['cosmetic'] as num?)?.toInt() ?? 0,
      overdueDefects: (def['overdue'] as num?)?.toInt() ??
          (json['overdue_defects'] as num?)?.toInt() ??
          0,
      readyForHandover: (hnd['eligible'] as num?)?.toInt() ??
          (json['ready_for_handover'] as num?)?.toInt() ??
          0,
    );
  }
}
