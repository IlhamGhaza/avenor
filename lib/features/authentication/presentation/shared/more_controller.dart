import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/shared_routes.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/database/database_manager.dart';
import '../../../../core/security/permission_service.dart';
import '../../../../core/security/session_service.dart';
import '../../../../core/services/app_preferences.dart';
import '../../../../core/sync/outbox_dao.dart';

class MoreController extends GetxController {
  MoreController({
    required this.session,
    required this.permissions,
    required this.preferences,
    required this.config,
    required this.dbManager,
  });

  final SessionService session;
  final PermissionService permissions;
  final AppPreferences preferences;
  final AppConfig config;
  final DatabaseManager dbManager;

  Future<int> pendingOperationsCount() async {
    if (!dbManager.isOpen) return 0;
    final counts = await OutboxDao(dbManager.db).counts();
    return counts.pending + counts.failed + counts.conflicts;
  }

  Future<void> signOut({bool discardLocal = false}) async {
    if (discardLocal && dbManager.isOpen) {
      await OutboxDao(dbManager.db).clearAll();
    }
    await session.clearSession(callRemoteLogout: true);
    Get.deleteAll(force: false);
    Get.offAllNamed<void>(SharedRoutes.signIn);
  }

  Future<void> setThemeMode(ThemeMode mode) => preferences.setThemeMode(mode);
  Future<void> setLocale(String code) => preferences.setLocale(code);
}
