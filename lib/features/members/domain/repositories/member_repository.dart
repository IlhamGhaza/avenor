import '../../../../core/domain/result.dart';
import '../entities/member_models.dart';

abstract interface class MemberRepository {
  Future<Result<OrganizationDetail>> getOrganization();
  Future<Result<OrganizationDetail>> updateOrganization({
    String? name,
    Map<String, dynamic>? settings,
  });

  Future<Result<List<OrgMember>>> listOrgMembers({String? query});
  Future<Result<void>> inviteOrgMember({
    required String email,
    required String name,
    required String orgRole,
    List<Map<String, String>> projectRoles = const [],
  });
  Future<Result<void>> updateOrgMember({
    required String userId,
    required String orgRole,
    required String status,
  });

  Future<Result<List<ContractorCompany>>> listContractorCompanies();
  Future<Result<ContractorCompany>> createContractorCompany({
    required String id,
    required String name,
    String? contactEmail,
    String? contactPhone,
  });
  Future<Result<void>> inviteTechnician({
    required String companyId,
    required String email,
    required String name,
    bool isSupervisor = false,
  });

  Future<Result<List<ProjectMember>>> listProjectMembers(String projectId);
  Future<Result<ProjectMember>> addProjectMember({
    required String projectId,
    required String projectRole,
    String? userId,
    String? contractorCompanyId,
  });
  Future<Result<void>> removeProjectMember({
    required String projectId,
    required String projectMemberId,
  });
}
