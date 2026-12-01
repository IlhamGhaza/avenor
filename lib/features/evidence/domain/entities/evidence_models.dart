/// Device-reported GPS reading captured alongside evidence (`FR-EVD-02`).
final class GpsReading {
  const GpsReading({
    required this.lat,
    required this.lng,
    this.accuracyMeters,
  });

  final double lat;
  final double lng;
  final double? accuracyMeters;
}

/// Draft returned by `FieldCameraPage` (`F-EVD-01`).
final class EvidenceDraft {
  const EvidenceDraft({
    required this.sourcePath,
    this.gps,
    this.deviceModel,
  });

  final String sourcePath;
  final GpsReading? gps;
  final String? deviceModel;
}

/// Vector annotation shape overlaid on evidence (`FR-EVD-07`, `M2-06`).
/// All coordinates are normalized `[0.0 .. 1.0]` relative to image bounds.
final class AnnotationShape {
  const AnnotationShape({
    required this.type,
    required this.colorKey,
    this.from,
    this.to,
    this.points = const [],
    this.at,
    this.text,
    this.stroke = 0.006,
  });

  final String type; // arrow | circle | rectangle | freehand | text
  final String colorKey; // danger | warning | info | structural
  final List<double>? from; // [x, y]
  final List<double>? to; // [x, y]
  final List<List<double>> points; // for freehand
  final List<double>? at; // [x, y] for text
  final String? text;
  final double stroke;

  Map<String, Object?> toJson() => {
        'type': type,
        'color': colorKey,
        'stroke': stroke,
        if (from != null) 'from': from,
        if (to != null) 'to': to,
        if (points.isNotEmpty) 'points': points,
        if (at != null) 'at': at,
        if (text != null) 'text': text,
      };

  factory AnnotationShape.fromJson(Map<String, dynamic> json) {
    List<double>? pair(Object? raw) {
      if (raw is List && raw.length >= 2) {
        return [
          (raw[0] as num).toDouble(),
          (raw[1] as num).toDouble(),
        ];
      }
      return null;
    }

    final rawPts = json['points'];
    final pts = <List<double>>[];
    if (rawPts is List) {
      for (final p in rawPts) {
        final parsed = pair(p);
        if (parsed != null) pts.add(parsed);
      }
    }

    return AnnotationShape(
      type: json['type'] as String? ?? 'arrow',
      colorKey: json['color'] as String? ?? 'danger',
      from: pair(json['from']),
      to: pair(json['to']),
      points: pts,
      at: pair(json['at']),
      text: json['text'] as String?,
      stroke: (json['stroke'] as num?)?.toDouble() ?? 0.006,
    );
  }
}

final class EvidenceItem {
  const EvidenceItem({
    required this.id,
    required this.kind,
    this.defectId,
    this.inspectionId,
    this.checklistItemId,
    this.localPath,
    this.thumbUrl,
    this.displayUrl,
    this.sha256,
    this.deviceCapturedAt,
    this.serverReceivedAt,
    this.gpsLat,
    this.gpsLng,
    this.gpsAccuracyMeters,
    this.deviceModel,
    this.annotations = const [],
    this.annotationsVersion = 0,
    this.voidedAt,
    this.voidReason,
    this.syncStatus = 'pending',
  });

  final String id;
  final String kind; // before | after | progress | checklist | verification
  final String? defectId;
  final String? inspectionId;
  final String? checklistItemId;
  final String? localPath;
  final String? thumbUrl;
  final String? displayUrl;
  final String? sha256;
  final String? deviceCapturedAt;
  final String? serverReceivedAt;
  final double? gpsLat;
  final double? gpsLng;
  final double? gpsAccuracyMeters;
  final String? deviceModel;
  final List<AnnotationShape> annotations;
  final int annotationsVersion;
  final String? voidedAt;
  final String? voidReason;
  final String syncStatus;

  bool get isVoided => voidedAt != null;
  bool get hasGps => gpsLat != null && gpsLng != null;

  factory EvidenceItem.fromJson(Map<String, dynamic> json) {
    final urls = json['urls'] as Map<String, dynamic>?;
    final rawAnn = json['annotations'];
    final shapes = <AnnotationShape>[];
    if (rawAnn is List) {
      for (final item in rawAnn.whereType<Map<String, dynamic>>()) {
        shapes.add(AnnotationShape.fromJson(item));
      }
    }
    return EvidenceItem(
      id: json['id'] as String? ?? '',
      kind: json['kind'] as String? ?? 'before',
      defectId: json['defect_id'] as String?,
      inspectionId: json['inspection_id'] as String?,
      checklistItemId: json['checklist_item_id'] as String?,
      thumbUrl: urls?['thumb'] as String?,
      displayUrl: urls?['display'] as String?,
      sha256: json['sha256'] as String?,
      deviceCapturedAt: json['device_captured_at'] as String?,
      serverReceivedAt: json['server_received_at'] as String?,
      gpsLat: (json['gps_lat'] as num?)?.toDouble(),
      gpsLng: (json['gps_lng'] as num?)?.toDouble(),
      gpsAccuracyMeters: (json['gps_accuracy_meters'] as num?)?.toDouble(),
      deviceModel: json['device_model'] as String?,
      annotations: shapes,
      annotationsVersion: (json['annotations_version'] as num?)?.toInt() ?? 0,
      voidedAt: json['voided_at'] as String?,
      voidReason: json['void_reason'] as String?,
      syncStatus: 'synced',
    );
  }
}
