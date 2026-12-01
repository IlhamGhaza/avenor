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
    this.voidedAt,
    this.voidReason,
    this.syncStatus = 'pending',
  });

  final String id;
  final String kind; // before | after | progress | checklist
  final String? defectId;
  final String? inspectionId;
  final String? checklistItemId;
  final String? localPath;
  final String? thumbUrl;
  final String? displayUrl;
  final String? sha256;
  final String? deviceCapturedAt;
  final String? voidedAt;
  final String? voidReason;
  final String syncStatus;

  bool get isVoided => voidedAt != null;

  factory EvidenceItem.fromJson(Map<String, dynamic> json) {
    final urls = json['urls'] as Map<String, dynamic>?;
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
      voidedAt: json['voided_at'] as String?,
      voidReason: json['void_reason'] as String?,
      syncStatus: 'synced',
    );
  }
}
