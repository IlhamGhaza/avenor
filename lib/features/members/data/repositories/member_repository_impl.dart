import 'package:dio/dio.dart';

import '../../../../core/domain/app_failure.dart';
import '../../../../core/domain/result.dart';
import '../../../../core/network/error_mapper.dart';
import '../../../../core/utils/id_gen.dart';
import '../../domain/entities/member_models.dart';
import '../../domain/repositories/member_repository.dart';

class MemberRepositoryImpl implements MemberRepository {
  MemberRepositoryImpl(this._dio);

  final Dio _dio;

  Options _idempotent() => Options(headers: {'Idempotency-Key': IdGen.v7()});

  @override
  Future<Result<OrganizationDetail>> getOrganization() => _guard(() async {
        final res = await _dio.get<Map<String, dynamic>>('/v1/organization');
        return OrganizationDetail.fromJson(
          (res.data?['data'] as Map<String, dynamic>?) ?? const {},
        );
      });

  @override
  Future<Result<OrganizationDetail>> updateOrganization({
    String? name,
    Map<String, dynamic>? settings,
  }) =>
      _guard(() async {
        final res = await _dio.patch<Map<String, dynamic>>(
          '/v1/organization',
          data: {
            if (name != null) 'name': name.trim(),
            if (settings != null) 'settings': settings,
          },
          options: _idempotent(),
        );
        return OrganizationDetail.fromJson(
          (res.data?['data'] as Map<String, dynamic>?) ?? const {},
        );
      });

  @override
  Future<Result<List<OrgMember>>> listOrgMembers({String? query}) => _guard(() async {
        final res = await _dio.get<Map<String, dynamic>>(
          '/v1/organization/members',
          queryParameters: {
            'filter[status]': 'active',
            if (query != null && query.isNotEmpty) 'q': query,
            'limit': '100',
          },
        );
        return _list(res.data).map(OrgMember.fromJson).toList();
      });

  @override
  Future<Result<void>> inviteOrgMember({
    required String email,
    required String name,
    required String orgRole,
    List<Map<String, String>> projectRoles = const [],
  }) =>
      _guard(() async {
        await _dio.post<dynamic>(
          '/v1/organization/invitations',
          data: {
            'email': email.trim(),
            'name': name.trim(),
            'org_role': orgRole,
            if (projectRoles.isNotEmpty) 'project_roles': projectRoles,
          },
          options: _idempotent(),
        );
      });

  @override
  Future<Result<void>> updateOrgMember({
    required String userId,
    required String orgRole,
    required String status,
  }) =>
      _guard(() async {
        await _dio.patch<dynamic>(
          '/v1/organization/members/$userId',
          data: {'org_role': orgRole, 'status': status},
          options: _idempotent(),
        );
      });

  @override
  Future<Result<List<ContractorCompany>>> listContractorCompanies() =>
      _guard(() async {
        final res = await _dio.get<Map<String, dynamic>>(
          '/v1/contractor-companies',
        );
        return _list(res.data).map(ContractorCompany.fromJson).toList();
      });

  @override
  Future<Result<ContractorCompany>> createContractorCompany({
    required String id,
    required String name,
    String? contactEmail,
    String? contactPhone,
  }) =>
      _guard(() async {
        final res = await _dio.post<Map<String, dynamic>>(
          '/v1/contractor-companies',
          data: {
            'id': id,
            'name': name.trim(),
            if (contactEmail != null && contactEmail.isNotEmpty)
              'contact_email': contactEmail.trim(),
            if (contactPhone != null && contactPhone.isNotEmpty)
              'contact_phone': contactPhone.trim(),
          },
          options: _idempotent(),
        );
        return ContractorCompany.fromJson(
          (res.data?['data'] as Map<String, dynamic>?) ?? const {},
        );
      });

  @override
  Future<Result<void>> inviteTechnician({
    required String companyId,
    required String email,
    required String name,
    bool isSupervisor = false,
  }) =>
      _guard(() async {
        await _dio.post<dynamic>(
          '/v1/contractor-companies/$companyId/invitations',
          data: {
            'email': email.trim(),
            'name': name.trim(),
            'is_supervisor': isSupervisor,
          },
          options: _idempotent(),
        );
      });

  @override
  Future<Result<List<ProjectMember>>> listProjectMembers(String projectId) =>
      _guard(() async {
        final res = await _dio.get<Map<String, dynamic>>(
          '/v1/projects/$projectId/members',
        );
        return _list(res.data).map(ProjectMember.fromJson).toList();
      });

  @override
  Future<Result<ProjectMember>> addProjectMember({
    required String projectId,
    required String projectRole,
    String? userId,
    String? contractorCompanyId,
  }) =>
      _guard(() async {
        final res = await _dio.post<Map<String, dynamic>>(
          '/v1/projects/$projectId/members',
          data: {
            'project_role': projectRole,
            if (userId != null) 'user_id': userId,
            if (contractorCompanyId != null)
              'contractor_company_id': contractorCompanyId,
          },
          options: _idempotent(),
        );
        return ProjectMember.fromJson(
          (res.data?['data'] as Map<String, dynamic>?) ?? const {},
        );
      });

  @override
  Future<Result<void>> removeProjectMember({
    required String projectId,
    required String projectMemberId,
  }) =>
      _guard(() async {
        await _dio.delete<dynamic>(
          '/v1/projects/$projectId/members/$projectMemberId',
          options: _idempotent(),
        );
      });

  List<Map<String, dynamic>> _list(Map<String, dynamic>? raw) {
    final data = raw?['data'];
    if (data is List) return data.whereType<Map<String, dynamic>>().toList();
    return const [];
  }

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
