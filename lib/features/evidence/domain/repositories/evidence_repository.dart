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
  });

  Stream<List<EvidenceItem>> watchForDefect(String defectId);

  Future<Result<void>> voidEvidence({
    required String evidenceId,
    required String reason,
  });
}
