import '../../../../core/domain/result.dart';
import '../entities/project_models.dart';

abstract interface class ProjectRepository {
  Future<Result<List<Project>>> listProjects();
  Future<Result<Project>> getProject(String projectId);
  Future<Result<Project>> createProject({
    required String id,
    required String code,
    required String name,
    String? address,
  });
  Future<Result<Project>> updateProject({
    required String projectId,
    required int expectedVersion,
    String? name,
    String? address,
    ProjectSettings? settings,
  });

  Future<Result<List<Building>>> listBuildings(String projectId);
  Future<Result<Building>> createBuilding({
    required String projectId,
    required String id,
    required String name,
    int sortOrder = 0,
  });

  Future<Result<List<Floor>>> listFloors(String buildingId);
  Future<Result<Floor>> createFloor({
    required String buildingId,
    required String id,
    required String label,
    required int levelIndex,
  });

  Future<Result<List<UnitType>>> listUnitTypes(String projectId);
  Future<Result<UnitType>> createUnitType({
    required String projectId,
    required String id,
    required String name,
    required double areaSqm,
    required List<String> roomNames,
  });

  Future<Result<List<PropertyUnit>>> listUnits(
    String projectId, {
    String? buildingId,
    String? floorId,
    String? query,
  });
  Future<Result<PropertyUnit>> getUnit(String unitId);
  Future<Result<PropertyUnit>> createUnit({
    required String floorId,
    required String id,
    required String code,
    required String unitTypeId,
  });
  Future<Result<List<BulkUnitItemResult>>> bulkCreateUnits({
    required String projectId,
    required bool dryRun,
    required String buildingId,
    required int floorFrom,
    required int floorTo,
    required int numberFrom,
    required int numberTo,
    required int pad,
    required String codePattern,
    required String unitTypeId,
  });

  Future<Result<List<Room>>> listRooms(String unitId);
  Future<Result<List<Room>>> replaceRooms(String unitId, List<Room> rooms);
  Future<Result<void>> inviteUnitOwner({
    required String unitId,
    required String email,
    required String name,
  });

  Future<Result<List<SlaPolicy>>> getSla(String projectId);
  Future<Result<List<SlaPolicy>>> updateSla(
    String projectId,
    List<SlaPolicy> policies,
  );

  Future<Result<AnalyticsOverview>> getAnalyticsOverview(
    String projectId, {
    String? buildingId,
    String? from,
    String? to,
  });

  Future<Result<ContractorsAnalytics>> getContractorAnalytics(
    String projectId, {
    String? from,
    String? to,
  });

  Future<Result<({String qrToken, String? imageUrl})>> getUnitQr(String unitId);
  Future<Result<PropertyUnit>> getUnitByQr(String qrToken);
}
