final class OrgMember {
  const OrgMember({
    required this.userId,
    required this.email,
    required this.name,
    required this.orgRole,
    required this.status,
  });

  final String userId;
  final String email;
  final String name;
  final String orgRole;
  final String status;

  factory OrgMember.fromJson(Map<String, dynamic> json) => OrgMember(
        userId: (json['user_id'] ?? json['id']) as String? ?? '',
        email: json['email'] as String? ?? '',
        name: json['name'] as String? ?? '',
        orgRole: json['org_role'] as String? ?? 'member',
        status: json['status'] as String? ?? 'active',
      );
}

final class ContractorCompany {
  const ContractorCompany({
    required this.id,
    required this.name,
    this.contactEmail,
    this.contactPhone,
    this.status = 'active',
  });

  final String id;
  final String name;
  final String? contactEmail;
  final String? contactPhone;
  final String status;

  factory ContractorCompany.fromJson(Map<String, dynamic> json) =>
      ContractorCompany(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        contactEmail: json['contact_email'] as String?,
        contactPhone: json['contact_phone'] as String?,
        status: json['status'] as String? ?? 'active',
      );
}

final class ProjectMember {
  const ProjectMember({
    required this.id,
    required this.projectId,
    required this.projectRole,
    this.userId,
    this.userName,
    this.contractorCompanyId,
    this.contractorCompanyName,
  });

  final String id;
  final String projectId;
  final String projectRole;
  final String? userId;
  final String? userName;
  final String? contractorCompanyId;
  final String? contractorCompanyName;

  String get displayName =>
      userName ?? contractorCompanyName ?? userId ?? contractorCompanyId ?? id;

  factory ProjectMember.fromJson(Map<String, dynamic> json) => ProjectMember(
        id: json['id'] as String? ?? '',
        projectId: json['project_id'] as String? ?? '',
        projectRole: json['project_role'] as String? ?? '',
        userId: json['user_id'] as String?,
        userName: json['user_name'] as String?,
        contractorCompanyId: json['contractor_company_id'] as String?,
        contractorCompanyName: json['contractor_company_name'] as String?,
      );
}

/// Organization settings entity (`GET/PATCH /v1/organization`, `FR-ADM-03`).
final class OrganizationDetail {
  const OrganizationDetail({
    required this.id,
    required this.name,
    required this.slug,
    required this.status,
    this.defaultSlaHours = const {
      'critical': 24,
      'major': 72,
      'minor': 168,
      'cosmetic': 336,
    },
    this.rawSettings = const {},
  });

  final String id;
  final String name;
  final String slug;
  final String status;
  final Map<String, int> defaultSlaHours;
  final Map<String, dynamic> rawSettings;

  factory OrganizationDetail.fromJson(Map<String, dynamic> json) {
    final settings = (json['settings'] is Map<String, dynamic>)
        ? json['settings'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final rawSla = settings['default_sla_hours'];
    final sla = <String, int>{
      'critical': 24,
      'major': 72,
      'minor': 168,
      'cosmetic': 336,
    };
    if (rawSla is Map) {
      for (final entry in rawSla.entries) {
        final v = (entry.value as num?)?.toInt();
        if (v != null && v > 0) {
          sla[entry.key.toString()] = v;
        }
      }
    }
    return OrganizationDetail(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      status: json['status'] as String? ?? 'active',
      defaultSlaHours: sla,
      rawSettings: settings,
    );
  }
}
