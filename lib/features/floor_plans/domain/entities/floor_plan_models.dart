final class FloorPlanItem {
  const FloorPlanItem({
    required this.id,
    required this.projectId,
    required this.name,
    this.unitTypeId,
    this.floorId,
    this.thumbUrl,
    this.displayUrl,
    this.localPath,
  });

  final String id;
  final String projectId;
  final String name;
  final String? unitTypeId;
  final String? floorId;
  final String? thumbUrl;
  final String? displayUrl;
  final String? localPath;

  factory FloorPlanItem.fromJson(Map<String, dynamic> json) {
    final urls = json['urls'] as Map<String, dynamic>?;
    return FloorPlanItem(
      id: json['id'] as String? ?? '',
      projectId: json['project_id'] as String? ?? '',
      name: json['name'] as String? ?? 'Floor plan',
      unitTypeId: json['unit_type_id'] as String?,
      floorId: json['floor_id'] as String?,
      thumbUrl: urls?['thumb'] as String? ?? json['thumb_url'] as String?,
      displayUrl: urls?['display'] as String? ?? json['display_url'] as String?,
    );
  }
}

/// Defect location pin on a floor plan with normalized coordinates `[0..1]`.
final class DefectMarker {
  const DefectMarker({
    required this.defectId,
    required this.floorPlanId,
    required this.x,
    required this.y,
    this.defectCode,
    this.defectTitle,
    this.severity = 'minor',
    this.syncStatus = 'synced',
  });

  final String defectId;
  final String floorPlanId;
  final double x;
  final double y;
  final String? defectCode;
  final String? defectTitle;
  final String severity;
  final String syncStatus;
}
