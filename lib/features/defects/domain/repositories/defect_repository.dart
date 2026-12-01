import '../../../../core/domain/result.dart';
import '../entities/defect_models.dart';

abstract interface class DefectRepository {
  Future<Result<List<Defect>>> listDefects({
    String? projectId,
    String? unitId,
    String? status,
    String? severity,
    String? assigneeCompanyId,
    bool? overdue,
    String? query,
  });
  Future<Result<Defect>> getDefect(String defectId);
  Future<Result<List<DefectEvent>>> getEvents(String defectId);

  Stream<List<Defect>> watchLocalDefects({String? unitId, String? status});

  Future<Result<Defect>> reportDefect({
    required String id,
    required String organizationId,
    required String projectId,
    required String unitId,
    required String inspectionId,
    String? roomId,
    String? checklistItemId,
    required String title,
    String? description,
    required String category,
    required String severity,
    bool queueIfOffline = true,
  });

  Future<Result<Defect>> updateDefectFields({
    required String defectId,
    required int expectedVersion,
    String? title,
    String? description,
    String? severity,
    String? category,
    bool? ownerVisible,
  });

  Future<Result<Defect>> transitionDefect({
    required String defectId,
    required String action,
    required String expectedStatus,
    Map<String, dynamic> payload = const {},
    bool queueIfOffline = false,
  });

  Future<Result<List<Map<String, dynamic>>>> bulkAssign({
    required List<String> defectIds,
    required String contractorCompanyId,
    String? technicianUserId,
    String? deadline,
  });

  Future<Result<List<DefectComment>>> listComments(
    String defectId, {
    bool ownerView = false,
  });

  Future<Result<DefectComment>> addComment({
    required String id,
    required String organizationId,
    required String projectId,
    required String defectId,
    required String authorName,
    required String body,
    List<String> mentions = const [],
    bool internal = false,
    bool queueIfOffline = true,
  });
}
