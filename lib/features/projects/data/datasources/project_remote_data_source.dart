import 'package:dio/dio.dart';

import '../../../../core/utils/id_gen.dart';
import '../../domain/entities/project_models.dart';

class ProjectRemoteDataSource {
  ProjectRemoteDataSource(this._dio);

  final Dio _dio;

  Options _idempotent() => Options(headers: {'Idempotency-Key': IdGen.v7()});

  Future<List<Project>> listProjects() async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/v1/projects',
      queryParameters: {'filter[status]': 'active'},
    );
    return _list(res.data).map(Project.fromJson).toList();
  }

  Future<Project> getProject(String projectId) async {
    final res = await _dio.get<Map<String, dynamic>>('/v1/projects/$projectId');
    return Project.fromJson(_obj(res.data));
  }

  Future<Project> createProject({
    required String id,
    required String code,
    required String name,
    String? address,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/v1/projects',
      data: {
        'id': id,
        'code': code.trim(),
        'name': name.trim(),
        if (address != null && address.trim().isNotEmpty)
          'address': address.trim(),
      },
      options: _idempotent(),
    );
    return Project.fromJson(_obj(res.data));
  }

  Future<Project> updateProject({
    required String projectId,
    required int expectedVersion,
    String? name,
    String? address,
    ProjectSettings? settings,
  }) async {
    final res = await _dio.patch<Map<String, dynamic>>(
      '/v1/projects/$projectId',
      data: {
        'expected_version': expectedVersion,
        if (name != null) 'name': name.trim(),
        if (address != null) 'address': address.trim(),
        if (settings != null) ...{
          'allow_gallery_evidence': settings.allowGalleryEvidence,
          'preserve_original_evidence': settings.preserveOriginalEvidence,
          'require_pm_close': settings.requirePmClose,
          'blocking_severities': settings.blockingSeverities,
          'gps_tagging_enabled': settings.gpsTaggingEnabled,
          'allow_inspector_owner_visibility':
              settings.allowInspectorOwnerVisibility,
        },
      },
      options: _idempotent(),
    );
    return Project.fromJson(_obj(res.data));
  }

  Future<List<Building>> listBuildings(String projectId) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/v1/projects/$projectId/buildings',
    );
    return _list(res.data).map(Building.fromJson).toList();
  }

  Future<Building> createBuilding({
    required String projectId,
    required String id,
    required String name,
    int sortOrder = 0,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/v1/projects/$projectId/buildings',
      data: {'id': id, 'name': name.trim(), 'sort_order': sortOrder},
      options: _idempotent(),
    );
    return Building.fromJson(_obj(res.data));
  }

  Future<List<Floor>> listFloors(String buildingId) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/v1/buildings/$buildingId/floors',
    );
    return _list(res.data).map(Floor.fromJson).toList();
  }

  Future<Floor> createFloor({
    required String buildingId,
    required String id,
    required String label,
    required int levelIndex,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/v1/buildings/$buildingId/floors',
      data: {'id': id, 'label': label.trim(), 'level_index': levelIndex},
      options: _idempotent(),
    );
    return Floor.fromJson(_obj(res.data));
  }

  Future<List<UnitType>> listUnitTypes(String projectId) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/v1/projects/$projectId/unit-types',
    );
    return _list(res.data).map(UnitType.fromJson).toList();
  }

  Future<UnitType> createUnitType({
    required String projectId,
    required String id,
    required String name,
    required double areaSqm,
    required List<String> roomNames,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/v1/projects/$projectId/unit-types',
      data: {
        'id': id,
        'name': name.trim(),
        'area_sqm': areaSqm,
        'room_names': roomNames,
      },
      options: _idempotent(),
    );
    return UnitType.fromJson(_obj(res.data));
  }

  Future<List<PropertyUnit>> listUnits(
    String projectId, {
    String? buildingId,
    String? floorId,
    String? query,
  }) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/v1/projects/$projectId/units',
      queryParameters: {
        if (buildingId != null && buildingId.isNotEmpty)
          'filter[building_id]': buildingId,
        if (floorId != null && floorId.isNotEmpty) 'filter[floor_id]': floorId,
        if (query != null && query.isNotEmpty) 'q': query,
        'limit': '100',
      },
    );
    return _list(res.data).map(PropertyUnit.fromJson).toList();
  }

  Future<PropertyUnit> getUnit(String unitId) async {
    final res = await _dio.get<Map<String, dynamic>>('/v1/units/$unitId');
    return PropertyUnit.fromJson(_obj(res.data));
  }

  Future<PropertyUnit> createUnit({
    required String floorId,
    required String id,
    required String code,
    required String unitTypeId,
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/v1/floors/$floorId/units',
      data: {'id': id, 'code': code.trim(), 'unit_type_id': unitTypeId},
      options: _idempotent(),
    );
    return PropertyUnit.fromJson(_obj(res.data));
  }

  Future<List<BulkUnitItemResult>> bulkCreateUnits({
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
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      '/v1/projects/$projectId/units/bulk',
      queryParameters: {'dry_run': dryRun ? 'true' : 'false'},
      data: {
        'building_id': buildingId,
        'floors': {'from': floorFrom, 'to': floorTo},
        'numbers': {'from': numberFrom, 'to': numberTo, 'pad': pad},
        'code_pattern': codePattern,
        'unit_type_id': unitTypeId,
      },
      options: _idempotent(),
    );
    final raw = res.data?['data'];
    if (raw is List) {
      return raw
          .whereType<Map<String, dynamic>>()
          .map(BulkUnitItemResult.fromJson)
          .toList();
    }
    if (raw is Map<String, dynamic>) {
      final items = raw['items'] as List<dynamic>? ?? const [];
      return items
          .whereType<Map<String, dynamic>>()
          .map(BulkUnitItemResult.fromJson)
          .toList();
    }
    return const [];
  }

  Future<List<Room>> listRooms(String unitId) async {
    final res = await _dio.get<Map<String, dynamic>>('/v1/units/$unitId/rooms');
    return _list(res.data).map(Room.fromJson).toList();
  }

  Future<List<Room>> replaceRooms(String unitId, List<Room> rooms) async {
    final res = await _dio.put<Map<String, dynamic>>(
      '/v1/units/$unitId/rooms',
      data: {'rooms': rooms.map((r) => r.toJson()).toList()},
      options: _idempotent(),
    );
    return _list(res.data).map(Room.fromJson).toList();
  }

  Future<void> inviteUnitOwner({
    required String unitId,
    required String email,
    required String name,
  }) async {
    await _dio.post<dynamic>(
      '/v1/units/$unitId/owners/invitations',
      data: {'email': email.trim(), 'name': name.trim()},
      options: _idempotent(),
    );
  }

  Future<List<SlaPolicy>> getSla(String projectId) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/v1/projects/$projectId/sla',
    );
    return _list(res.data).map(SlaPolicy.fromJson).toList();
  }

  Future<List<SlaPolicy>> updateSla(
    String projectId,
    List<SlaPolicy> policies,
  ) async {
    final res = await _dio.put<Map<String, dynamic>>(
      '/v1/projects/$projectId/sla',
      data: {'policies': policies.map((p) => p.toJson()).toList()},
      options: _idempotent(),
    );
    return _list(res.data).map(SlaPolicy.fromJson).toList();
  }

  Future<AnalyticsOverview> getAnalyticsOverview(
    String projectId, {
    String? buildingId,
    String? from,
    String? to,
  }) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/v1/projects/$projectId/analytics/overview',
      queryParameters: {
        if (buildingId != null && buildingId.isNotEmpty)
          'building_id': buildingId,
        if (from != null && from.isNotEmpty) 'from': from,
        if (to != null && to.isNotEmpty) 'to': to,
      },
    );
    return AnalyticsOverview.fromJson(_obj(res.data));
  }

  Future<ContractorsAnalytics> getContractorAnalytics(
    String projectId, {
    String? from,
    String? to,
  }) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/v1/projects/$projectId/analytics/contractors',
      queryParameters: {
        if (from != null && from.isNotEmpty) 'from': from,
        if (to != null && to.isNotEmpty) 'to': to,
      },
    );
    return ContractorsAnalytics.fromJson(_obj(res.data));
  }

  Future<({String qrToken, String? imageUrl})> getUnitQr(String unitId) async {
    final res = await _dio.get<Map<String, dynamic>>('/v1/units/$unitId/qr');
    final data = _obj(res.data);
    return (
      qrToken: data['qr_token'] as String? ?? unitId,
      imageUrl: data['image_url'] as String?,
    );
  }

  Future<PropertyUnit> getUnitByQr(String qrToken) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/v1/units/by-qr/${Uri.encodeComponent(qrToken)}',
    );
    return PropertyUnit.fromJson(_obj(res.data));
  }

  List<Map<String, dynamic>> _list(Map<String, dynamic>? raw) {
    final data = raw?['data'];
    if (data is List) return data.whereType<Map<String, dynamic>>().toList();
    return const [];
  }

  Map<String, dynamic> _obj(Map<String, dynamic>? raw) {
    final data = raw?['data'];
    if (data is Map<String, dynamic>) return data;
    return const {};
  }
}
