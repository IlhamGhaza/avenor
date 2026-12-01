import 'package:get/get.dart';

import '../../../../app/shared_routes.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/domain/app_failure.dart';
import '../../../../core/domain/result.dart';
import '../../../../core/domain/view_state.dart';
import '../../../../core/security/permission_service.dart';
import '../../../../core/security/session_service.dart';
import '../../domain/repositories/auth_repository.dart';

class SplashController extends GetxController {
  SplashController({
    required AuthRepository authRepo,
    required SessionService session,
    required PermissionService permissions,
    required AppConfig config,
    required String Function() resolveShellRoute,
  })  : _authRepo = authRepo,
        _session = session,
        _permissions = permissions,
        _config = config,
        _resolveShellRoute = resolveShellRoute;

  final AuthRepository _authRepo;
  final SessionService _session;
  final PermissionService _permissions;
  final AppConfig _config;
  final String Function() _resolveShellRoute;

  final state = Rx<ViewState<void>>(const Loading());

  @override
  void onInit() {
    super.onInit();
    resolveLaunch();
  }

  Future<void> resolveLaunch() async {
    state.value = const Loading();
    await _session.restoreFromStorage();

    if (!_session.hasTokens) {
      Get.offAllNamed<void>(SharedRoutes.signIn);
      return;
    }

    final meResult = await _authRepo.getMe();
    switch (meResult) {
      case Ok(:final value):
        await _session.saveMe(value);
      case Err(:final failure):
        if (failure is UpdateRequiredFailure) {
          state.value = Failure(failure);
          return;
        }
        if (failure is UnauthenticatedFailure) {
          await _session.clearSession();
          Get.offAllNamed<void>(SharedRoutes.signIn);
          return;
        }
        // Offline / transient error: fall back to cached /me if present.
        if (_session.me.value == null) {
          state.value = Failure(failure);
          return;
        }
        _session.isOfflineSession.value = true;
    }

    if (!_permissions.isCompatibleWithFlavor(_config.flavor)) {
      Get.offAllNamed<void>(SharedRoutes.wrongApp);
      return;
    }

    final orgs = _session.me.value?.organizations ?? const [];
    if (orgs.length > 1 && _session.activeOrgId.value == null) {
      Get.offAllNamed<void>(SharedRoutes.organizations);
      return;
    }

    await _session.ensureDbOpen();
    Get.offAllNamed<void>(_resolveShellRoute());
  }
}
