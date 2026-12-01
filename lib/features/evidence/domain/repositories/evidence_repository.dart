import '../../../../core/domain/result.dart';
import '../entities/evidence_models.dart';

abstract interface class EvidenceRepository {
  Future<Result<EvidenceItem>> captureAndQueue({
    required String organizationId,
    required String projectId,
    required String sourcePath,
    required String kind,
    String? defectId,
    String? inspectionId,
    String? checklistItemId,
    GpsReading? gps,
    String? deviceModel,
    bool preserveOriginalEvidence = false,
  });

  Stream<List<EvidenceItem>> watchForDefect(String defectId);

  Future<Result<EvidenceItem>> getEvidence(String evidenceId);

  Future<Result<void>> saveAnnotations({
    required String evidenceId,
    required List<AnnotationShape> shapes,
    required int expectedVersion,
  });

  Future<Result<void>> voidEvidence({
    required String evidenceId,
    required String reason,
  });
}
