import 'package:dio/dio.dart';

import '../../../../core/domain/app_failure.dart';
import '../../../../core/domain/result.dart';
import '../../../../core/network/error_mapper.dart';
import '../../domain/entities/project_models.dart';
import '../../domain/repositories/project_repository.dart';
import '../datasources/project_remote_data_source.dart';

class ProjectRepositoryImpl implements ProjectRepository {
  ProjectRepositoryImpl(this._remote);

  final ProjectRemoteDataSource _remote;

  @override
  Future<Result<List<Project>>> listProjects() => _guard(_remote.listProjects);

  @override
  Future<Result<Project>> getProject(String projectId) =>
      _guard(() => _remote.getProject(projectId));

  @override
  Future<Result<Project>> createProject({
    required String id,
    required String code,
    required String name,
    String? address,
  }) =>
      _guard(
        () => _remote.createProject(
          id: id,
          code: code,
          name: name,
          address: address,
        ),
      );

  @override
  Future<Result<Project>> updateProject({
    required String projectId,
    required int expectedVersion,
    String? name,
    String? address,
    ProjectSettings? settings,
  }) =>
      _guard(
        () => _remote.updateProject(
          projectId: projectId,
          expectedVersion: expectedVersion,
          name: name,
          address: address,
          settings: settings,
        ),
      );

  @override
  Future<Result<List<Building>>> listBuildings(String projectId) =>
      _guard(() => _remote.listBuildings(projectId));

  @override
  Future<Result<Building>> createBuilding({
    required String projectId,
    required String id,
    required String name,
    int sortOrder = 0,
  }) =>
      _guard(
        () => _remote.createBuilding(
          projectId: projectId,
          id: id,
          name: name,
          sortOrder: sortOrder,
        ),
      );

  @override
  Future<Result<List<Floor>>> listFloors(String buildingId) =>
      _guard(() => _remote.listFloors(buildingId));

  @override
  Future<Result<Floor>> createFloor({
    required String buildingId,
    required String id,
    required String label,
    required int levelIndex,
  }) =>
      _guard(
        () => _remote.createFloor(
          buildingId: buildingId,
          id: id,
          label: label,
          levelIndex: levelIndex,
        ),
      );

  @override
  Future<Result<List<UnitType>>> listUnitTypes(String projectId) =>
      _guard(() => _remote.listUnitTypes(projectId));

  @override
  Future<Result<UnitType>> createUnitType({
    required String projectId,
    required String id,
    required String name,
    required double areaSqm,
    required List<String> roomNames,
  }) =>
      _guard(
        () => _remote.createUnitType(
          projectId: projectId,
          id: id,
          name: name,
          areaSqm: areaSqm,
          roomNames: roomNames,
        ),
      );

  @override
  Future<Result<List<PropertyUnit>>> listUnits(
    String projectId, {
    String? buildingId,
    String? floorId,
    String? query,
  }) =>
      _guard(
        () => _remote.listUnits(
          projectId,
          buildingId: buildingId,
          floorId: floorId,
          query: query,
        ),
      );

  @override
  Future<Result<PropertyUnit>> getUnit(String unitId) =>
      _guard(() => _remote.getUnit(unitId));

  @override
  Future<Result<PropertyUnit>> createUnit({
    required String floorId,
    required String id,
    required String code,
    required String unitTypeId,
  }) =>
      _guard(
        () => _remote.createUnit(
          floorId: floorId,
          id: id,
          code: code,
          unitTypeId: unitTypeId,
        ),
      );

  @override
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
  }) =>
      _guard(
        () => _remote.bulkCreateUnits(
          projectId: projectId,
          dryRun: dryRun,
          buildingId: buildingId,
          floorFrom: floorFrom,
          floorTo: floorTo,
          numberFrom: numberFrom,
          numberTo: numberTo,
          pad: pad,
          codePattern: codePattern,
          unitTypeId: unitTypeId,
        ),
      );

  @override
  Future<Result<List<Room>>> listRooms(String unitId) =>
      _guard(() => _remote.listRooms(unitId));

  @override
  Future<Result<List<Room>>> replaceRooms(String unitId, List<Room> rooms) =>
      _guard(() => _remote.replaceRooms(unitId, rooms));

  @override
  Future<Result<void>> inviteUnitOwner({
    required String unitId,
    required String email,
    required String name,
  }) =>
      _guard(
        () => _remote.inviteUnitOwner(unitId: unitId, email: email, name: name),
      );

  @override
  Future<Result<List<SlaPolicy>>> getSla(String projectId) =>
      _guard(() => _remote.getSla(projectId));

  @override
  Future<Result<List<SlaPolicy>>> updateSla(
    String projectId,
    List<SlaPolicy> policies,
  ) =>
      _guard(() => _remote.updateSla(projectId, policies));

  @override
  Future<Result<AnalyticsOverview>> getAnalyticsOverview(
    String projectId, {
    String? buildingId,
    String? from,
    String? to,
  }) =>
      _guard(
        () => _remote.getAnalyticsOverview(
          projectId,
          buildingId: buildingId,
          from: from,
          to: to,
        ),
      );

  @override
  Future<Result<ContractorsAnalytics>> getContractorAnalytics(
    String projectId, {
    String? from,
    String? to,
  }) =>
      _guard(
        () => _remote.getContractorAnalytics(
          projectId,
          from: from,
          to: to,
        ),
      );

  @override
  Future<Result<({String qrToken, String? imageUrl})>> getUnitQr(
    String unitId,
  ) =>
      _guard(() => _remote.getUnitQr(unitId));

  @override
  Future<Result<PropertyUnit>> getUnitByQr(String qrToken) =>
      _guard(() => _remote.getUnitByQr(qrToken));

  Future<Result<T>> _guard<T>(Future<T> Function() fn) async {
    try {
      return Ok(await fn());
    } on DioException catch (e) {
      return Err(ErrorMapper.fromDio(e));
    } catch (e) {
      return Err(ServerFailure(null, code: e.runtimeType.toString()));
    }
  }
}
