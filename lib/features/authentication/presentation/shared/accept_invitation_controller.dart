import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/shared_routes.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/domain/result.dart';
import '../../../../core/domain/ui_effect.dart';
import '../../../../core/security/permission_service.dart';
import '../../../../core/security/session_service.dart';
import '../../domain/repositories/auth_repository.dart';

class AcceptInvitationController extends GetxController {
  AcceptInvitationController({
    required AuthRepository authRepo,
    required SessionService session,
    required PermissionService permissions,
    required AppConfig config,
    required String Function() resolveShellRoute,
    String? initialToken,
  })  : _authRepo = authRepo,
        _session = session,
        _permissions = permissions,
        _config = config,
        _resolveShellRoute = resolveShellRoute {
    if (initialToken != null) {
      tokenController.text = initialToken;
    }
  }

  final AuthRepository _authRepo;
  final SessionService _session;
  final PermissionService _permissions;
  final AppConfig _config;
  final String Function() _resolveShellRoute;

  final tokenController = TextEditingController();
  final nameController = TextEditingController();
  final passwordController = TextEditingController();

  final isSubmitting = false.obs;
  final effects = UiEffectBus();

  Future<void> accept() async {
    if (isSubmitting.value) return;
    final token = tokenController.text.trim();
    final name = nameController.text.trim();
    final password = passwordController.text;
    if (token.isEmpty || name.isEmpty || password.length < 10) return;

    isSubmitting.value = true;
    final device = await _session.buildDevicePayload();
    final res = await _authRepo.acceptInvitation(
      invitationToken: token,
      name: name,
      password: password,
      device: device,
    );

    switch (res) {
      case Err(:final failure):
        isSubmitting.value = false;
        effects.emit(ShowFailure(failure));
        return;
      case Ok(:final value):
        await _session.saveTokens(value);
    }

    final meRes = await _authRepo.getMe();
    isSubmitting.value = false;
    switch (meRes) {
      case Err(:final failure):
        await _session.clearSession();
        effects.emit(ShowFailure(failure));
        return;
      case Ok(:final value):
        await _session.saveMe(value);
    }

    if (!_permissions.isCompatibleWithFlavor(_config.flavor)) {
      effects.emit(const NavigateTo(SharedRoutes.wrongApp));
      return;
    }

    await _session.ensureDbOpen();
    effects.emit(NavigateTo(_resolveShellRoute()));
  }

  @override
  void onClose() {
    tokenController.dispose();
    nameController.dispose();
    passwordController.dispose();
    effects.dispose();
    super.onClose();
  }
}
