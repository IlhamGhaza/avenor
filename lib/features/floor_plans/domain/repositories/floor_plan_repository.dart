import '../../../../core/domain/result.dart';
import '../entities/floor_plan_models.dart';

abstract interface class FloorPlanRepository {
  Future<Result<List<FloorPlanItem>>> listFloorPlans(String projectId);

  Future<Result<FloorPlanItem>> uploadFloorPlan({
    required String projectId,
    required String filePath,
    required String name,
    String? unitTypeId,
    String? floorId,
  });

  Future<Result<List<DefectMarker>>> listMarkers(String floorPlanId);

  Future<Result<void>> setDefectMarker({
    required String defectId,
    required String floorPlanId,
    required double x,
    required double y,
  });
}
