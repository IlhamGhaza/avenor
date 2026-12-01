/// Pure Dart domain models for authentication & `/v1/me`.
final class AuthUser {
  const AuthUser({
    required this.id,
    required this.email,
    required this.name,
    required this.locale,
    required this.status,
    this.phone,
  });

  final String id;
  final String email;
  final String name;
  final String? phone;
  final String locale;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'name': name,
        'phone': phone,
        'locale': locale,
        'status': status,
      };

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
        id: json['id'] as String? ?? '',
        email: json['email'] as String? ?? '',
        name: json['name'] as String? ?? '',
        phone: json['phone'] as String?,
        locale: json['locale'] as String? ?? 'id',
        status: json['status'] as String? ?? 'active',
      );
}

final class AuthTokens {
  const AuthTokens({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresIn,
    required this.user,
  });

  final String accessToken;
  final String refreshToken;
  final int expiresIn;
  final AuthUser user;
}

final class MeProject {
  const MeProject({
    required this.projectId,
    required this.projectCode,
    required this.projectName,
    required this.roles,
    required this.permissions,
  });

  final String projectId;
  final String projectCode;
  final String projectName;
  final List<String> roles;
  final List<String> permissions;

  Map<String, dynamic> toJson() => {
        'project_id': projectId,
        'project_code': projectCode,
        'project_name': projectName,
        'roles': roles,
        'permissions': permissions,
      };

  factory MeProject.fromJson(Map<String, dynamic> json) => MeProject(
        projectId: json['project_id'] as String? ?? '',
        projectCode: json['project_code'] as String? ?? '',
        projectName: json['project_name'] as String? ?? '',
        roles: (json['roles'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList(),
        permissions: (json['permissions'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList(),
      );
}

final class MeOrganization {
  const MeOrganization({
    required this.id,
    required this.name,
    required this.slug,
    required this.orgRole,
    required this.permissions,
    required this.projects,
  });

  final String id;
  final String name;
  final String slug;
  final String orgRole;
  final List<String> permissions;
  final List<MeProject> projects;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'slug': slug,
        'org_role': orgRole,
        'permissions': permissions,
        'projects': projects.map((p) => p.toJson()).toList(),
      };

  factory MeOrganization.fromJson(Map<String, dynamic> json) => MeOrganization(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        slug: json['slug'] as String? ?? '',
        orgRole: json['org_role'] as String? ?? 'member',
        permissions: (json['permissions'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList(),
        projects: (json['projects'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(MeProject.fromJson)
            .toList(),
      );
}

final class MeData {
  const MeData({
    required this.user,
    required this.organizations,
  });

  final AuthUser user;
  final List<MeOrganization> organizations;

  MeData copyWithUser(AuthUser nextUser) => MeData(
        user: nextUser,
        organizations: organizations,
      );

  Map<String, dynamic> toJson() => {
        'user': user.toJson(),
        'organizations': organizations.map((o) => o.toJson()).toList(),
      };

  factory MeData.fromJson(Map<String, dynamic> json) => MeData(
        user: AuthUser.fromJson(
          (json['user'] as Map<String, dynamic>?) ?? const {},
        ),
        organizations: (json['organizations'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(MeOrganization.fromJson)
            .toList(),
      );
}

final class DevicePayload {
  const DevicePayload({
    required this.deviceId,
    required this.platform,
    required this.clientApp,
    required this.appVersion,
    required this.deviceName,
  });

  final String deviceId;
  final String platform;
  final String clientApp;
  final String appVersion;
  final String deviceName;

  Map<String, dynamic> toJson() => {
        'device_id': deviceId,
        'platform': platform,
        'client_app': clientApp,
        'app_version': appVersion,
        'device_name': deviceName,
      };
}

/// Active authenticated session (`GET /v1/me/sessions`, `FR-AUTH-07`).
final class UserSession {
  const UserSession({
    required this.id,
    required this.clientApp,
    required this.platform,
    required this.deviceId,
    required this.createdAt,
    required this.lastUsedAt,
    required this.expiresAt,
    this.deviceName,
    this.appVersion,
    this.ip,
    this.isCurrent = false,
  });

  final String id;
  final String clientApp;
  final String platform;
  final String deviceId;
  final String? deviceName;
  final String? appVersion;
  final String? ip;
  final String createdAt;
  final String lastUsedAt;
  final String expiresAt;
  final bool isCurrent;

  factory UserSession.fromJson(Map<String, dynamic> json) => UserSession(
        id: json['id'] as String? ?? '',
        clientApp: json['client_app'] as String? ?? 'field',
        platform: json['platform'] as String? ?? 'android',
        deviceId: json['device_id'] as String? ?? '',
        deviceName: json['device_name'] as String?,
        appVersion: json['app_version'] as String?,
        ip: json['ip'] as String?,
        createdAt: json['created_at'] as String? ?? '',
        lastUsedAt: json['last_used_at'] as String? ?? '',
        expiresAt: json['expires_at'] as String? ?? '',
        isCurrent: (json['is_current'] as bool?) ?? false,
      );
}
