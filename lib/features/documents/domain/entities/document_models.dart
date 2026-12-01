/// Lifecycle status of a generated PDF document version (`DOMAIN_MODEL.md` §3).
enum DocumentVersionStatus {
  pending('pending'),
  ready('ready'),
  failed('failed'),
  superseded('superseded'),
  unknown('unknown');

  const DocumentVersionStatus(this.wireValue);

  final String wireValue;

  static DocumentVersionStatus fromWire(String? raw) {
    for (final v in values) {
      if (v.wireValue == raw) return v;
    }
    return DocumentVersionStatus.unknown;
  }

  bool get isPending => this == DocumentVersionStatus.pending;
  bool get isReady => this == DocumentVersionStatus.ready;
  bool get isSuperseded => this == DocumentVersionStatus.superseded;
  bool get isFailed => this == DocumentVersionStatus.failed;
}

/// Supported server document types (`avenor-be/internal/document/service.go`).
abstract final class DocumentType {
  static const handoverReport = 'handover_report';
  static const inspectionReport = 'inspection_report';
  static const defectReport = 'defect_report';
  static const repairReport = 'repair_report';
}

/// Single immutable version of a document (`DocumentVersionDTO`).
final class DocumentVersion {
  const DocumentVersion({
    required this.id,
    required this.versionNo,
    required this.status,
    required this.qrToken,
    required this.requestedBy,
    required this.createdAt,
    this.sha256,
    this.failureReason,
    this.generatedAt,
    this.downloadUrl,
    this.urlsExpireAt,
  });

  final String id;
  final int versionNo;
  final DocumentVersionStatus status;
  final String qrToken;
  final String? sha256;
  final String? failureReason;
  final String requestedBy;
  final String? generatedAt;
  final String createdAt;
  final String? downloadUrl;
  final String? urlsExpireAt;

  /// Canonical verification URL encoded in the document QR (`Q-21`).
  String get verifyUrl => 'https://app.avenor.id/l/verify/$qrToken';

  factory DocumentVersion.fromJson(Map<String, dynamic> json) {
    return DocumentVersion(
      id: json['id']?.toString() ?? '',
      versionNo: (json['version_no'] as num?)?.toInt() ?? 1,
      status: DocumentVersionStatus.fromWire(json['status']?.toString()),
      qrToken: json['qr_token']?.toString() ?? '',
      sha256: json['sha256']?.toString(),
      failureReason: json['failure_reason']?.toString(),
      requestedBy: json['requested_by']?.toString() ?? '',
      generatedAt: json['generated_at']?.toString(),
      createdAt: json['created_at']?.toString() ?? '',
      downloadUrl: json['download_url']?.toString(),
      urlsExpireAt: json['urls_expire_at']?.toString(),
    );
  }
}

/// Document aggregate (`DocumentDTO`).
final class DocumentItem {
  const DocumentItem({
    required this.id,
    required this.projectId,
    required this.docType,
    required this.resourceType,
    required this.resourceId,
    required this.number,
    required this.createdAt,
    this.latestVersion,
    this.versions = const [],
  });

  final String id;
  final String projectId;
  final String docType;
  final String resourceType;
  final String resourceId;
  final String number;
  final String createdAt;
  final DocumentVersion? latestVersion;
  final List<DocumentVersion> versions;

  /// Latest version that is ready to view/sign, if any.
  DocumentVersion? get latestReadyVersion {
    if (latestVersion != null && latestVersion!.status.isReady) {
      return latestVersion;
    }
    for (final v in versions) {
      if (v.status.isReady) return v;
    }
    return null;
  }

  factory DocumentItem.fromJson(Map<String, dynamic> json) {
    final rawLatest = json['latest_version'] as Map<String, dynamic>?;
    final rawVersions = json['versions'] as List<dynamic>? ?? const [];
    final versions = rawVersions
        .whereType<Map<String, dynamic>>()
        .map(DocumentVersion.fromJson)
        .toList();
    return DocumentItem(
      id: json['id']?.toString() ?? '',
      projectId: json['project_id']?.toString() ?? '',
      docType: json['doc_type']?.toString() ?? '',
      resourceType: json['resource_type']?.toString() ?? '',
      resourceId: json['resource_id']?.toString() ?? '',
      number: json['number']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
      latestVersion: rawLatest != null
          ? DocumentVersion.fromJson(rawLatest)
          : (versions.isNotEmpty ? versions.first : null),
      versions: versions,
    );
  }
}

/// Accepted response from `POST /v1/documents/generate` (HTTP 202).
final class GenerateDocumentAccepted {
  const GenerateDocumentAccepted({
    required this.documentId,
    required this.versionId,
    required this.versionNo,
    required this.number,
    required this.status,
  });

  final String documentId;
  final String versionId;
  final int versionNo;
  final String number;
  final DocumentVersionStatus status;

  factory GenerateDocumentAccepted.fromJson(Map<String, dynamic> json) {
    return GenerateDocumentAccepted(
      documentId: json['document_id']?.toString() ?? '',
      versionId: json['version_id']?.toString() ?? '',
      versionNo: (json['version_no'] as num?)?.toInt() ?? 1,
      number: json['number']?.toString() ?? '',
      status: DocumentVersionStatus.fromWire(json['status']?.toString()),
    );
  }
}

/// Public verification response from `GET /v1/documents/verify/{qrToken}` (`Q-21`).
final class DocumentVerifyResult {
  const DocumentVerifyResult({
    required this.number,
    required this.docType,
    required this.versionNo,
    required this.status,
    required this.isCurrent,
    required this.issuedAt,
    required this.projectCode,
    required this.sha256,
    this.unitCode,
  });

  final String number;
  final String docType;
  final int versionNo;
  final DocumentVersionStatus status;
  final bool isCurrent;
  final String issuedAt;
  final String projectCode;
  final String? unitCode;
  final String sha256;

  factory DocumentVerifyResult.fromJson(Map<String, dynamic> json) {
    return DocumentVerifyResult(
      number: json['number']?.toString() ?? '',
      docType: json['doc_type']?.toString() ?? '',
      versionNo: (json['version_no'] as num?)?.toInt() ?? 1,
      status: DocumentVersionStatus.fromWire(json['status']?.toString()),
      isCurrent: json['is_current'] as bool? ?? false,
      issuedAt: json['issued_at']?.toString() ?? '',
      projectCode: json['project_code']?.toString() ?? '',
      unitCode: json['unit_code']?.toString(),
      sha256: json['sha256']?.toString() ?? '',
    );
  }
}
