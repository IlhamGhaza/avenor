import 'package:get/get.dart';

import '../../features/authentication/domain/entities/auth_models.dart';
import '../config/app_config.dart';
import 'session_service.dart';

enum FieldShellKind { inspector, contractor, owner }

/// Server-backed permission evaluator (`AUTHORIZATION_MATRIX.md`).
///
/// UI checks `can(key, projectId)` — never `role ==`.
class PermissionService extends GetxService {
  PermissionService(this._session);

  final SessionService _session;

  /// Returns true if the active organization or [projectId] grants [key].
  bool can(String key, [String? projectId]) {
    final org = _session.activeOrganization;
    if (org == null) return false;
    if (org.permissions.contains(key)) return true;

    if (projectId != null) {
      for (final p in org.projects) {
        if (p.projectId == projectId) {
          return p.permissions.contains(key);
        }
      }
      return false;
    }

    return org.projects.any((p) => p.permissions.contains(key));
  }

  /// Checks whether the user has at least one role served by [flavor].
  bool isCompatibleWithFlavor(AppFlavor flavor) {
    final org = _session.activeOrganization ??
        _session.me.value?.organizations.firstOrNull;
    if (org == null) return false;

    final roles = _collectRoles(org);
    if (flavor == AppFlavor.admin) {
      return org.orgRole == 'org_admin' ||
          roles.contains('project_manager') ||
          roles.contains('org_admin');
    }
    return roles.contains('inspector') ||
        roles.contains('contractor') ||
        roles.contains('unit_owner') ||
        roles.contains('owner');
  }

  /// Priority: Inspector → Contractor → Owner (`NAVIGATION_SPECIFICATION.md` §3).
  FieldShellKind resolveFieldShell() {
    final org = _session.activeOrganization;
    if (org == null) return FieldShellKind.owner;
    final roles = _collectRoles(org);
    if (roles.contains('inspector') ||
        can('inspection.perform') ||
        can('repair.verify')) {
      return FieldShellKind.inspector;
    }
    if (roles.contains('contractor') || can('repair.update')) {
      return FieldShellKind.contractor;
    }
    return FieldShellKind.owner;
  }

  List<FieldShellKind> availableFieldShells() {
    final org = _session.activeOrganization;
    if (org == null) return const [];
    final roles = _collectRoles(org);
    final result = <FieldShellKind>[];
    if (roles.contains('inspector') ||
        can('inspection.perform') ||
        can('repair.verify')) {
      result.add(FieldShellKind.inspector);
    }
    if (roles.contains('contractor') || can('repair.update')) {
      result.add(FieldShellKind.contractor);
    }
    if (roles.contains('unit_owner') ||
        roles.contains('owner') ||
        (!result.contains(FieldShellKind.inspector) &&
            !result.contains(FieldShellKind.contractor))) {
      result.add(FieldShellKind.owner);
    }
    return result;
  }

  bool get isOrgAdmin {
    final org = _session.activeOrganization;
    return org?.orgRole == 'org_admin' || can('member.manage');
  }

  Set<String> _collectRoles(MeOrganization org) {
    final roles = <String>{org.orgRole};
    for (final p in org.projects) {
      roles.addAll(p.roles);
    }
    return roles;
  }
}
