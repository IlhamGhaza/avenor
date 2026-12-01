import 'dart:typed_data';

import '../../../../core/domain/result.dart';
import '../entities/document_models.dart';

/// Repository contract for server-generated PDF documents and QR verification
/// (`M3-05`, `M3-06`).
abstract interface class DocumentRepository {
  Future<Result<GenerateDocumentAccepted>> generateDocument({
    required String docType,
    required String resourceType,
    required String resourceId,
  });

  Future<Result<List<DocumentItem>>> listDocuments({
    String? resourceType,
    String? resourceId,
    String? docType,
    String? projectId,
    int limit = 50,
  });

  Future<Result<DocumentItem>> getDocument(String documentId);

  /// Polls `GET /v1/documents/{documentId}` until the target version (or latest)
  /// leaves `pending`, or [maxAttempts] is reached.
  Future<Result<DocumentItem>> pollUntilReady(
    String documentId, {
    String? versionId,
    Duration interval = const Duration(seconds: 2),
    int maxAttempts = 20,
  });

  /// Downloads PDF bytes from a short-lived signed URL (`GET /v1/files/...`).
  Future<Result<Uint8List>> downloadPdfBytes(String downloadUrl);

  /// Public, unauthenticated QR verification (`GET /v1/documents/verify/{qrToken}`).
  Future<Result<DocumentVerifyResult>> verifyByQrToken(String qrToken);
}
