import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../core/config/app_config.dart';
import '../../core/security/permission_service.dart';
import '../../core/security/session_service.dart';
import '../shared_routes.dart';

/// Redirects unauthenticated users to `/sign-in?redirect=<route>` (UX only).
class AuthMiddleware extends GetMiddleware {
  AuthMiddleware({int? priority}) : super(priority: priority ?? 1);

  @override
  RouteSettings? redirect(String? route) {
    final session = Get.find<SessionService>();
    if (!session.hasTokens) {
      final target = route ?? '';
      return RouteSettings(
        name: target.isEmpty
            ? SharedRoutes.signIn
            : '${SharedRoutes.signIn}?redirect=${Uri.encodeComponent(target)}',
      );
    }
    return null;
  }
}

/// Ensures the user has a role served by the current app flavor.
class AppCompatibilityMiddleware extends GetMiddleware {
  AppCompatibilityMiddleware({int? priority}) : super(priority: priority ?? 2);

  @override
  RouteSettings? redirect(String? route) {
    final config = Get.find<AppConfig>();
    final perms = Get.find<PermissionService>();
    final session = Get.find<SessionService>();
    if (session.me.value != null && !perms.isCompatibleWithFlavor(config.flavor)) {
      return const RouteSettings(name: SharedRoutes.wrongApp);
    }
    return null;
  }
}

/// Ensures an active organization is selected before entering shell routes.
class OrgContextMiddleware extends GetMiddleware {
  OrgContextMiddleware({int? priority}) : super(priority: priority ?? 3);

  @override
  RouteSettings? redirect(String? route) {
    final session = Get.find<SessionService>();
    if (session.activeOrgId.value == null) {
      return const RouteSettings(name: SharedRoutes.organizations);
    }
    return null;
  }
}

/// Checks a permission key (UX convenience; backend enforces on every request).
class PermissionMiddleware extends GetMiddleware {
  PermissionMiddleware(this.permissionKey, {int? priority})
      : super(priority: priority ?? 4);

  final String permissionKey;

  @override
  RouteSettings? redirect(String? route) {
    final perms = Get.find<PermissionService>();
    final projectId = Get.parameters['projectId'] ?? Get.parameters['id'];
    if (!perms.can(permissionKey, projectId)) {
      return const RouteSettings(name: SharedRoutes.forbidden);
    }
    return null;
  }
}
