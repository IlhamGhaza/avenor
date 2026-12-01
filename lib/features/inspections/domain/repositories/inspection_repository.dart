import '../../../../core/domain/result.dart';
import '../entities/inspection_models.dart';

abstract interface class InspectionRepository {
  Future<Result<List<Inspection>>> listInspections({
    String? projectId,
    String? assignee,
    String? status,
  });
  Future<Result<Inspection>> getInspection(String inspectionId);
  Future<Result<Inspection>> scheduleInspection({
    required String id,
    required String unitId,
    required String templateVersionId,
    required String inspectorId,
    required String scheduledFor,
    String inspectionType = 'initial',
    String? parentInspectionId,
  });
  Future<Result<List<Map<String, dynamic>>>> bulkScheduleInspections(
    List<Map<String, dynamic>> items,
  );

  /// Local-first stream of inspections for Field (when DB is open).
  Stream<List<Inspection>> watchLocalInspections();
  Stream<List<ChecklistResponse>> watchLocalResponses(String inspectionId);

  Future<Result<void>> saveChecklistResponse({
    required String id,
    required String organizationId,
    required String projectId,
    required String inspectionId,
    required String checklistItemId,
    required Map<String, dynamic> value,
    String? note,
    bool queueSync = true,
  });

  Future<Result<Inspection>> transitionInspection({
    required String inspectionId,
    required String action,
    required String expectedStatus,
    String? reason,
    bool queueIfOffline = false,
  });
}
